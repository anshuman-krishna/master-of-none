class_name KeysPage
extends Control
## which key and which pad button does what. confirming a row waits for the new one.

signal closed

const NAMES: Dictionary = {
	"move_up": "up", "move_down": "down", "move_left": "left", "move_right": "right",
	"interact": "do, say, go on", "open_map": "look at the map", "pause": "pause",
}

var menu: Menu = Menu.new()

var _waiting_for: String = ""
var _said: String = ""

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(menu)
	menu.backed_out.connect(closed.emit)
	Settings.changed.connect(_lay_out)
	_lay_out()

func _lay_out() -> void:
	var rows: Array[Dictionary] = []
	for action: String in Settings.REBINDABLE:
		rows.append({"text": NAMES[action], "press": _wait_for.bind(action), "value": _describe.bind(action)})
	rows.append(Menu.press_row("put them all back", Settings.reset_bindings))
	rows.append(Menu.press_row("done", closed.emit))
	MenuPage.put_in_column(menu, MenuPage.HIGHEST + _heading().size() * Lettering.line_height(Lettering.Face.SPOKEN) + 8.0)
	menu.fill(rows, menu.picked)

func _heading() -> PackedStringArray:
	var wide: float = MenuPage.column().y - MenuPage.column().x
	return Lettering.wrap("keys and buttons" if _said.is_empty() else _said, Lettering.Face.SPOKEN, wide)

func _describe(action: String) -> String:
	if _waiting_for == action:
		return "press the new one"
	return "%s / %s" % [Hud.key_name(action), Hud.pad_name(action)]

func _wait_for(action: String) -> void:
	# the press that chose this row must not become the new key
	await get_tree().process_frame
	_waiting_for = action
	_said = ""
	queue_redraw()

func _input(event: InputEvent) -> void:
	if _waiting_for.is_empty() or not is_visible_in_tree() or not event.is_pressed() or event.is_echo():
		return
	var swapped: String = ""
	if event is InputEventKey:
		if (event as InputEventKey).physical_keycode != KEY_ESCAPE or _waiting_for == "pause":
			swapped = Settings.bind_key(_waiting_for, (event as InputEventKey).physical_keycode)
	elif event is InputEventJoypadButton:
		swapped = Settings.bind_button(_waiting_for, (event as InputEventJoypadButton).button_index)
	else:
		return
	_said = "" if swapped.is_empty() else "%s and %s have changed places" % [NAMES[_waiting_for], NAMES[swapped]]
	_waiting_for = ""
	_lay_out()
	queue_redraw()
	get_viewport().set_input_as_handled()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Palette.NIGHT, 0.92))
	var lines: PackedStringArray = _heading()
	for i: int in range(lines.size()):
		var at: Vector2 = Vector2(MenuPage.column().x, MenuPage.HIGHEST + i * Lettering.line_height(Lettering.Face.SPOKEN))
		Lettering.draw(self, at, lines[i], Lettering.Face.SPOKEN, Palette.FROST)
