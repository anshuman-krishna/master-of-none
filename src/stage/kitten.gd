class_name Kitten
extends Actor
## too small to walk straight. what it does depends on what it is after.

enum Mind { ASLEEP, IDLE, FOLLOW, CHASE, HELD }

const SMALL: Dictionary = {"kit_ginger": 0.0, "kit_grey": 1.7, "kit_patch": 3.1, "kit_calico": 4.4}
const SHEET: String = "res://assets/sprites/cats/%s.tres"

var coat: String = "kit_calico"
var mind: Mind = Mind.IDLE
var after: Node2D
var home: Vector2
## how far it strays, and how sure it is on its feet.
var roam: float = 26.0
var pace: float = 26.0

var _rest_left: float = 0.0
var _dice: RandomNumberGenerator = RandomNumberGenerator.new()

static func born(new_coat: String, at: Vector2) -> Kitten:
	var kitten: Kitten = Kitten.new()
	kitten.coat = new_coat
	kitten.sprite_frames = load(SHEET % new_coat)
	kitten.position = at
	kitten.home = at
	kitten.pose = "loaf"
	return kitten

func _ready() -> void:
	super()
	_dice.seed = hash(coat)
	_rest_left = _dice.randf_range(0.3, 2.0)

func sleep() -> void:
	mind = Mind.ASLEEP
	halt("sleep")

func _process(delta: float) -> void:
	super(delta)
	match mind:
		Mind.IDLE:
			_wander(delta)
		Mind.FOLLOW:
			_keep_up(20.0 + SMALL.get(coat, 0.0) * 4.0, pace * 1.7)
		Mind.CHASE:
			_keep_up(7.0 + SMALL.get(coat, 0.0), pace * 2.6)

func _wander(delta: float) -> void:
	if is_going():
		return
	_rest_left -= delta
	if _rest_left > 0.0:
		return
	_rest_left = _dice.randf_range(0.8, 3.6)
	if _dice.randf() < 0.35:
		pose = ["sit", "look", "bat", "loaf"][_dice.randi_range(0, 3)]
	else:
		go(home + Vector2.from_angle(_dice.randf() * TAU) * roam * Vector2(1.0, 0.6) * _dice.randf(), pace)

func _keep_up(near: float, speed: float) -> void:
	if after == null:
		return
	var goal: Vector2 = after.position + Vector2.from_angle(SMALL.get(coat, 0.0) * 1.4) * near * Vector2(1.0, 0.6)
	var away: float = position.distance_to(goal)
	if away > 12.0:
		go(goal, speed if away < 60.0 else speed * 1.5, "run" if speed > 50.0 else "walk", "bat" if mind == Mind.CHASE else "look")
