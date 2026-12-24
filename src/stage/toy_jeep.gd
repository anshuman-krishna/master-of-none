class_name ToyJeep
extends CharacterBody2D
## the jeep on the kitchen floor. a little slow to start and a little slow to stop.

const TOP_SPEED: float = 92.0
const DIRECTIONS: int = 16
const CELL: Vector2 = Vector2(26, 22)
## how fast it comes around, in radians a second.
const LOCK: float = 9.0

var driven: float = 0.0
var driving: bool = true

var _heading: float = PI * 0.5

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var shape: CollisionShape2D = CollisionShape2D.new()
	shape.shape = CircleShape2D.new()
	(shape.shape as CircleShape2D).radius = 4.0
	shape.position = Vector2(0, -3)
	add_child(shape)

func _physics_process(delta: float) -> void:
	var way: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down") if driving else Vector2.ZERO
	velocity = velocity.move_toward(way * TOP_SPEED, (220.0 if way != Vector2.ZERO else 160.0) * delta)
	var before: Vector2 = position
	move_and_slide()
	driven += position.distance_to(before)
	if velocity.length() > 6.0:
		# the sheet starts facing the viewer and turns to the right from there
		_heading = rotate_toward(_heading, atan2(velocity.x, velocity.y), LOCK * delta)
	Sound.during("motor", velocity.length() > 6.0)
	Sound.turn("motor", 0.55 + 0.5 * velocity.length() / TOP_SPEED)
	queue_redraw()

func _exit_tree() -> void:
	Sound.during("motor", false)

func _draw() -> void:
	var frame: int = posmod(roundi(_heading / TAU * DIRECTIONS), DIRECTIONS)
	draw_rect(Rect2(-7, -3, 14, 4), Color(Palette.INK, 0.45))
	draw_texture_rect_region(preload("res://assets/sprites/house/jeep.png"), Rect2(-CELL.x * 0.5, 4 - CELL.y, CELL.x, CELL.y), Rect2(frame * CELL.x, 0, CELL.x, CELL.y))
