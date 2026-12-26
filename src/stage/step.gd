class_name Step
extends RefCounted
## one step through a menu, a sheet of letters or a box of things: with arrows, a cross or a stick. a
## stick says something at every hair it moves, so it has to come back before it counts again.

const WAYS: Dictionary = {"left": Vector2i.LEFT, "right": Vector2i.RIGHT, "up": Vector2i.UP, "down": Vector2i.DOWN}
const OVER: float = 0.6
const BACK: float = 0.35

static var _leaning: Vector2i = Vector2i.ZERO

## with repeats, a key that is held down goes on stepping.
static func of(event: InputEvent, repeats: bool = false) -> Vector2i:
	if event is InputEventJoypadMotion:
		return _lean((event as InputEventJoypadMotion).device)
	# the engine's own ui actions cannot be rebound, so a menu can always be used
	for way: String in WAYS:
		if event.is_action_pressed("move_" + way, repeats) or event.is_action_pressed("ui_" + way, repeats):
			return WAYS[way]
	return Vector2i.ZERO

## the way it leans most, and only once.
static func _lean(device: int) -> Vector2i:
	var stick: Vector2 = Vector2(Input.get_joy_axis(device, JOY_AXIS_LEFT_X), Input.get_joy_axis(device, JOY_AXIS_LEFT_Y))
	var before: Vector2i = _leaning
	if stick.length() < BACK:
		_leaning = Vector2i.ZERO
	elif stick.length() > OVER:
		_leaning = Vector2i(roundi(signf(stick.x)), 0) if absf(stick.x) > absf(stick.y) else Vector2i(0, roundi(signf(stick.y)))
	return _leaning if _leaning != before else Vector2i.ZERO
