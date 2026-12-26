extends "res://tests/by_keys.gd"
## with a pad and nothing else. half of the time with the cross, half of the time with a stick, which
## never goes from one place to another in one step and never keeps quite still.

const AXES: Dictionary = {
	"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0],
	"move_up": [JOY_AXIS_LEFT_Y, -1.0], "move_down": [JOY_AXIS_LEFT_Y, 1.0],
}

var _on_the_stick: Dictionary = {}

func play(delta: float) -> void:
	super(delta)
	for action: String in _on_the_stick:
		if _down.get(action, false) and _on_the_stick[action]:
			_lean(action, dice.randf_range(0.9, 1.0))

func _type_name(form: Naming) -> void:
	let_go()
	if _tick % 8 != 0:
		return
	var name_now: String = names[names_given % names.size()]
	var is_whole: bool = form.typed == name_now
	var to: int = Naming.LETTERS.length() + 1 if is_whole else Naming.LETTERS.find(name_now[form.typed.length()])
	var off: Vector2 = form._cell(to).get_center() - form._cell(form._picked).get_center()
	if form._picked == to:
		names_given += 1 if is_whole else 0
		_tap("interact")
	elif absf(off.y) > 1.0:
		_tap("move_down" if off.y > 0.0 else "move_up")
	else:
		_tap("move_right" if off.x > 0.0 else "move_left")

func _send(action: String, pressed: bool) -> void:
	if pressed:
		_on_the_stick[action] = AXES.has(action) and dice.randf() < 0.5
	if _on_the_stick.get(action, false):
		for share: float in ([0.2, 0.5, 0.8, 1.0] if pressed else [0.7, 0.3, 0.0]):
			_lean(action, share)
		return
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.button_index = Settings.first_button(action)
	event.pressed = pressed
	Input.parse_input_event(event)

func _lean(action: String, share: float) -> void:
	var event: InputEventJoypadMotion = InputEventJoypadMotion.new()
	event.axis = AXES[action][0]
	event.axis_value = AXES[action][1] * share
	Input.parse_input_event(event)
