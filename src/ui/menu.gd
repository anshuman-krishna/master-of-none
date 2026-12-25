class_name Menu
extends Control
## a column of rows that works the same with keys, a pad, a mouse and a finger. a row is a dictionary:
## "text", and any of "press" (what confirming does), "turn" (what left and right do, given -1 or 1),
## "value" (what stands on the right, a string or a fraction to draw as a bar) and "slide" (what happens
## when somebody takes hold of that bar, given the new fraction).

signal backed_out

const MARK: PackedVector2Array = [Vector2(0, 0), Vector2(3, 2), Vector2(0, 4)]
## a finger that moves further than this pulls the list along and presses nothing.
const PULL: float = 6.0

enum Grip { NONE, ROW, BAR, LIST }

var rows: Array[Dictionary] = []
var picked: int = 0
var centred: bool = false
var ink: Color = Palette.ASH
var lit: Color = Palette.HEARTH
## stays what it was when the page opened, so that no row moves away under the first touch.
var for_fingers: bool = Hud.hands == Hud.Hands.FINGER

var _top: int = 0
var _grip: Grip = Grip.NONE
var _held_at: Vector2 = Vector2.ZERO
var _top_before: int = 0

static func press_row(text: String, press: Callable) -> Dictionary:
	return {"text": text, "press": press}

static func switch_row(text: String, option: String) -> Dictionary:
	var flip: Callable = func(_step: int = 0) -> void: Settings.put(option, not Settings.on(option))
	return {"text": text, "press": flip, "turn": flip, "value": func() -> Variant: return "yes" if Settings.on(option) else "no"}

static func slider_row(text: String, option: String, step: float) -> Dictionary:
	var span: Vector2 = Settings.RANGES[option]
	return {
		"text": text,
		"turn": func(way: int) -> void: Settings.put(option, clampf(snappedf(Settings.amount(option) + way * step, step), span.x, span.y)),
		"slide": func(share: float) -> void: Settings.put(option, clampf(snappedf(lerpf(span.x, span.y, share), step), span.x, span.y)),
		"value": func() -> Variant: return inverse_lerp(span.x, span.y, Settings.amount(option)),
	}

func _ready() -> void:
	Settings.changed.connect(queue_redraw)

func fill(new_rows: Array[Dictionary], start_at: int = 0) -> void:
	rows = new_rows
	picked = clampi(start_at, 0, rows.size() - 1)
	_top = 0
	_keep_in_view()

func row_height() -> int:
	return Lettering.line_height(Lettering.Face.SPOKEN) + (14 if for_fingers else 4)

func _fits() -> int:
	return maxi(1, int(size.y / row_height()))

func _keep_in_view() -> void:
	_top = clampi(_top, picked - _fits() + 1, picked)
	_top = clampi(_top, 0, maxi(0, rows.size() - _fits()))
	queue_redraw()

func _move(step: int) -> void:
	picked = wrapi(picked + step, 0, rows.size())
	Sound.tick()
	_keep_in_view()

func _press() -> void:
	if rows[picked].has("press"):
		Sound.tick()
		rows[picked]["press"].call()
	queue_redraw()

func _turn(step: int) -> void:
	if rows[picked].has("turn"):
		Sound.tick()
		rows[picked]["turn"].call(step)
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or rows.is_empty():
		return
	# the engine's own ui actions cannot be rebound, so a menu can always be used
	var answer: Callable = Callable()
	if event.is_action_pressed("move_down", true) or event.is_action_pressed("ui_down", true):
		answer = _move.bind(1)
	elif event.is_action_pressed("move_up", true) or event.is_action_pressed("ui_up", true):
		answer = _move.bind(-1)
	elif event.is_action_pressed("move_right", true) or event.is_action_pressed("ui_right", true):
		answer = _turn.bind(1)
	elif event.is_action_pressed("move_left", true) or event.is_action_pressed("ui_left", true):
		answer = _turn.bind(-1)
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		answer = _press
	elif event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		answer = backed_out.emit
	if answer.is_valid():
		# first this: the answer may well take the menu off the screen
		get_viewport().set_input_as_handled()
		answer.call()

func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouse or rows.is_empty():
		return
	accept_event()
	var at: Vector2 = (event as InputEventMouse).position
	var button: MouseButton = (event as InputEventMouseButton).button_index if event is InputEventMouseButton else MOUSE_BUTTON_NONE
	if button == MOUSE_BUTTON_NONE:
		_drag(at)
	elif button == MOUSE_BUTTON_LEFT and event.is_pressed():
		_point_at(_row_under(at))
		_held_at = at
		_top_before = _top
		_grip = Grip.BAR if rows[picked].has("slide") and _bar(picked).grow(8.0).has_point(at) else Grip.ROW
		_drag(at)
	elif button == MOUSE_BUTTON_LEFT:
		# not before it is up again, because until then it may still turn out to be pulling the list along
		if _grip == Grip.ROW and _row_under(at) == picked:
			_press()
		_grip = Grip.NONE
	elif event.is_pressed() and button in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_move(1 if button == MOUSE_BUTTON_WHEEL_DOWN else -1)

func _drag(to: Vector2) -> void:
	if _grip == Grip.ROW and absf(to.y - _held_at.y) > PULL:
		_grip = Grip.LIST
	match _grip:
		Grip.NONE:
			_point_at(_row_under(to))
		Grip.BAR:
			var bar: Rect2 = _bar(picked)
			rows[picked]["slide"].call(clampf(inverse_lerp(bar.position.x, bar.end.x, to.x), 0.0, 1.0))
		Grip.LIST:
			_top = clampi(_top_before - roundi((to.y - _held_at.y) / row_height()), 0, maxi(0, rows.size() - _fits()))
			picked = clampi(picked, _top, mini(_top + _fits(), rows.size()) - 1)
	queue_redraw()

func _row_under(at: Vector2) -> int:
	return _top + floori(at.y / row_height())

func _point_at(row: int) -> void:
	if row >= _top and row < mini(rows.size(), _top + _fits()):
		picked = row

func _bar(row: int) -> Rect2:
	return Rect2(size.x - 62, (row - _top) * row_height() + row_height() * 0.5 - 3, 60, 5)

func _draw() -> void:
	var spoken: Lettering.Face = Lettering.Face.SPOKEN
	for i: int in range(_top, mini(rows.size(), _top + _fits())):
		var row: Dictionary = rows[i]
		var color: Color = lit if i == picked else ink
		var y: float = (i - _top) * row_height() + (row_height() - Lettering.line_height(spoken)) * 0.5
		var width: float = Lettering.measure(row["text"], spoken)
		var x: float = floorf((size.x - width) * 0.5) if centred else 10.0
		if i == picked:
			var mark: PackedVector2Array = MARK.duplicate()
			for corner: int in range(mark.size()):
				mark[corner] = Vector2(x - 8, y + Lettering.line_height(spoken) * 0.5 - 3) + mark[corner] * Lettering.scale()
			draw_colored_polygon(mark, lit)
		Lettering.draw(self, Vector2(x, y), row["text"], spoken, color)
		if row.has("value"):
			var value: Variant = row["value"].call()
			if value is String:
				Lettering.draw(self, Vector2(size.x - 2 - Lettering.measure(value, spoken), y), value, spoken, color)
			else:
				var bar: Rect2 = _bar(i)
				draw_rect(bar, Palette.SLATE)
				draw_rect(Rect2(bar.position, Vector2(roundf(bar.size.x * value), bar.size.y)), color)
	if _top > 0:
		draw_colored_polygon([Vector2(size.x * 0.5 - 4, -3), Vector2(size.x * 0.5 + 4, -3), Vector2(size.x * 0.5, -7)], ink)
	if _top + _fits() < rows.size():
		var bottom: float = _fits() * row_height() + 2
		draw_colored_polygon([Vector2(size.x * 0.5 - 4, bottom), Vector2(size.x * 0.5 + 4, bottom), Vector2(size.x * 0.5, bottom + 4)], ink)
