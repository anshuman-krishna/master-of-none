class_name Steering
extends RefCounted
## which way the player wants, whatever is in their hands. it knows nobody else, so that everything that
## moves can ask.

## a finger or a mouse. it has its own say here instead of pressing the four keys, so there is no key left
## to let go when they change to the keyboard.
static var by_finger: Vector2 = Vector2.ZERO

static func way() -> Vector2:
	return by_finger if by_finger != Vector2.ZERO else Input.get_vector("move_left", "move_right", "move_up", "move_down")
