class_name Naming
extends Control
## a name for whoever sits on the sheet, typed on a keyboard or picked out letter by letter with a pad,
## a mouse or a finger.

signal named(value: String)

const LETTERS: String = "abcdefghijklmnopqrstuvwxyz"
const ACROSS: int = 9
const EXTRA: Array[String] = ["take one away", "that's the one"]
## the sheet, the line for the name, where whoever it is for sits, the first letter and its cell. one for
## each size of text.
const LAYOUTS: Array[Dictionary] = [
	{"sheet": Rect2(98, 114, 284, 150), "line": Rect2(174, 154, 196, 1), "seat": Vector2(138, 162), "letters": Vector2(109, 176), "cell": Vector2(29, 19)},
	{"sheet": Rect2(38, 70, 404, 192), "line": Rect2(146, 120, 284, 1), "seat": Vector2(94, 126), "letters": Vector2(51, 134), "cell": Vector2(42, 28)},
]

var typed: String = ""

var _picked: int = 0
var _by_hand: bool = false
var _who: Actor = Actor.new()
var _time: float = 0.0
var _is_put_away: bool = false

func _init(who: SpriteFrames) -> void:
	_who.sprite_frames = who

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_who.scale = Vector2(2, 2)
	_who.pose = "sit"
	add_child(_who)
	Settings.changed.connect(_sit_down)
	_sit_down()

func _sit_down() -> void:
	if not _is_put_away:
		_who.position = _layout()["seat"]
	queue_redraw()

static func _layout() -> Dictionary:
	return LAYOUTS[Lettering.scale() - 1]

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

## one letter, and whoever it was for has left the sheet.
func lose() -> void:
	var patience: float = 6.0
	while typed.is_empty() and patience > 0.0:
		await get_tree().process_frame
		patience -= get_process_delta_time()
	_is_put_away = true
	_who.go(Vector2(540, _who.position.y - 8), 260.0, "run")
	Sound.play("rustle")
	await _who.arrived
	_who.hide()
	await get_tree().create_timer(1.6, false).timeout

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed():
		var key: InputEventKey = event
		if key.physical_keycode == KEY_BACKSPACE:
			_take_away()
		elif key.physical_keycode in [KEY_ENTER, KEY_KP_ENTER]:
			if _by_hand:
				_choose()
			else:
				_finish()
		elif key.unicode >= 0x20 and not (key.unicode == 0x20 and _by_hand):
			_by_hand = false
			_add(char(key.unicode))
		else:
			_move(event)
	elif event.is_action_pressed("interact"):
		_choose()
	else:
		_move(event)
	get_viewport().set_input_as_handled()

func _move(event: InputEvent) -> void:
	var way: Vector2i = Step.of(event, true)
	if way == Vector2i.ZERO:
		return
	_by_hand = true
	_picked = _next(way)
	Sound.tick()

## the two long buttons lie under the letters, one under each half of them.
func _next(way: Vector2i) -> int:
	var last: int = LETTERS.length() + EXTRA.size() - 1
	if way.x != 0:
		return clampi(_picked + way.x, 0, last)
	var from: Vector2 = _cell(_picked).get_center()
	var nearest: int = _picked
	var least: float = INF
	for i: int in range(last + 1):
		# a row further away is worse than any distance along the next one
		var off: Vector2 = (_cell(i).get_center() - from) * Vector2(1.0, 8.0)
		if signf(off.y) == way.y and off.length() < least:
			least = off.length()
			nearest = i
	return nearest

func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouse:
		return
	for i: int in range(LETTERS.length() + EXTRA.size()):
		if _cell(i).has_point((event as InputEventMouse).position):
			_picked = i
			if event is InputEventMouseButton and event.is_pressed() and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				_choose()
	accept_event()

func _choose() -> void:
	if _picked < LETTERS.length():
		_add(LETTERS[_picked])
	elif _picked == LETTERS.length():
		_take_away()
	else:
		_finish()

func _add(letter: String) -> void:
	if typed.length() < GameState.MAX_TOKEN_LENGTH and not _is_put_away:
		typed += letter
		Sound.tick()

func _take_away() -> void:
	if not _is_put_away:
		typed = typed.left(-1)

func _finish() -> void:
	if not GameState.clean_name(typed).is_empty() and not _is_put_away:
		named.emit(typed)

func _cell(i: int) -> Rect2:
	var from: Vector2 = _layout()["letters"]
	var cell: Vector2 = _layout()["cell"]
	if i < LETTERS.length():
		return Rect2(from + Vector2(i % ACROSS, i / ACROSS) * cell, cell)
	var half: float = ACROSS * cell.x * 0.5
	return Rect2(from + Vector2((i - LETTERS.length()) * half, 3 * cell.y + 6), Vector2(half, cell.y))

## a long name is written smaller, so that it stays on the line.
func _name_scale() -> int:
	var by: int = Lettering.scale() + 1
	return by if Lettering.measure(typed, Lettering.Face.SPOKEN, by) <= _layout()["line"].size.x - 8 else by - 1

func _draw() -> void:
	var face: Lettering.Face = Lettering.Face.SPOKEN
	var by: int = _name_scale()
	var line: Rect2 = _layout()["line"]
	Frames.paper(self, _layout()["sheet"])
	draw_rect(line, Palette.STONE)
	var stands: Vector2 = line.position + Vector2(4, -5)
	Lettering.draw(self, stands - Vector2(0, Lettering.foot(by)), typed, face, Palette.POND, by, false, 1)
	if fmod(_time, 1.0) < 0.6 and not _is_put_away:
		draw_rect(Rect2(stands + Vector2(Lettering.measure(typed, face, by) + 1, 1 - 7 * by), Vector2(2, 7 * by + 1)), Palette.POND)
	for i: int in range(LETTERS.length() + EXTRA.size()):
		var cell: Rect2 = _cell(i)
		var word: String = LETTERS[i] if i < LETTERS.length() else EXTRA[i - LETTERS.length()]
		if i == _picked:
			draw_rect(cell, Palette.PAPER_MID)
		var up: Vector2 = Vector2(Lettering.measure(word, face), Lettering.line_height(face)) * 0.5
		Lettering.draw(self, (cell.get_center() - up).floor(), word, face, Palette.EMBER_DARK if i == _picked else Palette.INK)
