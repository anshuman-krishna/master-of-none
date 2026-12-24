class_name Naming
extends Control
## a name, typed on a keyboard or picked out letter by letter with a pad or a mouse.

signal named(value: String)

const LETTERS: String = "abcdefghijklmnopqrstuvwxyz"
const ACROSS: int = 9
const CELL: Vector2 = Vector2(22, 17)
const EXTRA: Array[String] = ["take one away", "that's the one"]

var typed: String = ""

var _picked: int = 0
var _by_hand: bool = false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Settings.changed.connect(queue_redraw)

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
	var total: int = LETTERS.length() + EXTRA.size()
	var step: int = 0
	if event.is_action_pressed("ui_right", true):
		step = 1
	elif event.is_action_pressed("ui_left", true):
		step = -1
	elif event.is_action_pressed("ui_down", true):
		step = ACROSS if _picked < LETTERS.length() else 0
	elif event.is_action_pressed("ui_up", true):
		step = -ACROSS if _picked < LETTERS.length() else -1
	if step != 0:
		_by_hand = true
		_picked = clampi(_picked + step, 0, total - 1)
		Sound.tick()
		queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouse:
		return
	for i: int in range(LETTERS.length() + EXTRA.size()):
		if _cell(i).has_point((event as InputEventMouse).position):
			if _picked != i:
				_picked = i
				queue_redraw()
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
	if typed.length() < GameState.MAX_TOKEN_LENGTH:
		typed += letter
		Sound.tick()
		queue_redraw()

func _take_away() -> void:
	typed = typed.left(-1)
	queue_redraw()

func _finish() -> void:
	if not GameState.clean_name(typed).is_empty():
		named.emit(typed)

func _cell(i: int) -> Rect2:
	var top_left: Vector2 = Vector2(240 - ACROSS * CELL.x * 0.5, 172)
	if i < LETTERS.length():
		return Rect2(top_left + Vector2(i % ACROSS, i / ACROSS) * CELL, CELL)
	return Rect2(top_left + Vector2((i - LETTERS.length()) * ACROSS * CELL.x * 0.5, 3 * CELL.y + 4), Vector2(ACROSS * CELL.x * 0.5, CELL.y))

func _draw() -> void:
	var face: Lettering.Face = Lettering.Face.SPOKEN
	Frames.paper(self, Rect2(120, 132, 240, 132))
	draw_rect(Rect2(170, 160, 140, 1), Palette.STONE)
	Lettering.draw(self, Vector2(floorf(240 - Lettering.measure(typed, face, 2) * 0.5), 140), typed, face, Palette.POND, 2, false, 1)
	for i: int in range(LETTERS.length() + EXTRA.size()):
		var cell: Rect2 = _cell(i)
		var word: String = LETTERS[i] if i < LETTERS.length() else EXTRA[i - LETTERS.length()]
		if i == _picked:
			draw_rect(cell, Palette.PAPER_MID)
		Lettering.draw(self, (cell.get_center() - Vector2(Lettering.measure(word, face, 1) * 0.5, 5)).floor(), word, face, Palette.EMBER if i == _picked else Palette.INK, 1)
