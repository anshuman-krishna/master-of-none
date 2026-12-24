class_name Actor
extends AnimatedSprite2D
## somebody or something with a sheet of frames named "pose_facing". standing on its position.

signal arrived

const FACING: Dictionary = {"down": Vector2.DOWN, "right": Vector2.RIGHT, "up": Vector2.UP, "left": Vector2.LEFT}

@export var facing: String = "down":
	set(value):
		facing = value
		_show()
@export var pose: String = "idle":
	set(value):
		pose = value
		_show()
## how far from the bottom of a frame the feet are.
@export var feet: int = 2

var _path: Array[Vector2] = []
var _speed: float = 0.0
var _rest: String = "idle"

func _ready() -> void:
	centered = false
	_place_feet()
	_show()

func use(sheet: String) -> void:
	sprite_frames = load(sheet)
	_place_feet()
	_show()

func face(toward: Vector2) -> void:
	var way: Vector2 = toward - global_position
	if way.length() > 0.5:
		facing = facing_of(way)

static func facing_of(way: Vector2) -> String:
	if absf(way.x) > absf(way.y):
		return "right" if way.x > 0.0 else "left"
	return "down" if way.y > 0.0 else "up"

## walks there in a straight line and then does something else.
func go(to: Vector2, speed: float, gait: String = "walk", then: String = "idle") -> void:
	go_along([to], speed, gait, then)

func go_along(points: Array[Vector2], speed: float, gait: String = "walk", then: String = "idle") -> void:
	_path = points.duplicate()
	_speed = speed
	_rest = then
	pose = gait

func halt(then: String = "idle") -> void:
	_path.clear()
	pose = then

func is_going() -> bool:
	return not _path.is_empty()

func _process(delta: float) -> void:
	if _path.is_empty():
		return
	var way: Vector2 = _path[0] - position
	if way.length() <= _speed * delta:
		position = _path.pop_front()
		if _path.is_empty():
			pose = _rest
			arrived.emit()
		return
	facing = facing_of(way)
	position += way.normalized() * _speed * delta

func _place_feet() -> void:
	if sprite_frames == null:
		return
	var cell: Vector2 = sprite_frames.get_frame_texture(sprite_frames.get_animation_names()[0], 0).get_size()
	offset = Vector2(-floorf(cell.x * 0.5), feet - cell.y)

func _show() -> void:
	if sprite_frames == null or not is_node_ready():
		return
	var wanted: String = "%s_%s" % [pose, facing]
	if not sprite_frames.has_animation(wanted):
		wanted = pose
	if animation != wanted or not is_playing():
		play(wanted)
