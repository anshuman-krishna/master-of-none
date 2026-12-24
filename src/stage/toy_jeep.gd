class_name ToyJeep
extends CharacterBody2D
## the jeep on the kitchen floor. a little slow to start and a little slow to stop.

const TOP_SPEED: float = 92.0

var driven: float = 0.0
var driving: bool = true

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
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-6, -8, 12, 8), Palette.RUST_ORANGE)
