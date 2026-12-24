class_name Menu
extends Control
## a column of rows that works the same with keys, a pad and a mouse. a row is a dictionary: "text",
## and any of "press" (what confirming does), "turn" (what left and right do, given -1 or 1) and
## "value" (what stands on the right, a string or a fraction to draw as a bar).

signal backed_out

const MARK: PackedVector2Array = [Vector2(0, 0), Vector2(3, 2), Vector2(0, 4)]

var rows: Array[Dictionary] = []
var picked: int = 0
var centred: bool = false
var ink: Color = Palette.ASH
var lit: Color = Palette.HEARTH

var _top: int = 0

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
	return Lettering.line_height(Lettering.Face.SPOKEN) + 4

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
	var under: int = _top + int((event as InputEventMouse).position.y / row_height())
	if event is InputEventMouseMotion:
		if under < rows.size() and under < _top + _fits() and under != picked:
			picked = under
			queue_redraw()
	elif event is InputEventMouseButton and event.is_pressed():
		match (event as InputEventMouseButton).button_index:
			MOUSE_BUTTON_LEFT:
				if under == picked and rows[picked].has("press"):
					_press()
				elif under == picked:
					_turn(1 if (event as InputEventMouse).position.x > _bar(under).get_center().x else -1)
			MOUSE_BUTTON_WHEEL_DOWN:
				_move(1)
			MOUSE_BUTTON_WHEEL_UP:
				_move(-1)
	accept_event()

func _bar(row: int) -> Rect2:
	return Rect2(size.x - 62, (row - _top) * row_height() + row_height() * 0.5 - 3, 60, 5)

func _draw() -> void:
	var spoken: Lettering.Face = Lettering.Face.SPOKEN
	for i: int in range(_top, mini(rows.size(), _top + _fits())):
		var row: Dictionary = rows[i]
		var color: Color = lit if i == picked else ink
		var y: float = (i - _top) * row_height() + 2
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
