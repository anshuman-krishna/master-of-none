class_name Room
extends Node2D
## somewhere to be. the scene file holds the picture, the furniture, the places people stand and the
## spots where something can be done. this keeps the camera on jack and offers him the nearest spot.

const JACK: PackedScene = preload("res://src/stage/jack.tscn")
const VIEW: Vector2 = Vector2(480, 270)

@export var extent: Vector2 = VIEW
@export var ground: String = "wood"
## where on the screen nothing is lost when words stand in front of it. empty when that keeps changing.
@export var words: Rect2

var jack: Jack
## worked out when it is first asked for. whoever moves something solid puts null here.
var ways: Footpath:
	get:
		if ways == null:
			ways = Footpath.new(self)
		return ways

var _near: Spot
var _busy: bool = false
var _hum: String = ""

@onready var actors: Node2D = $Actors
@onready var camera: Camera2D = $Camera

func put_jack(at: String, age: int) -> Jack:
	jack = JACK.instantiate()
	jack.position = place(at)
	jack.surface = surface_at
	actors.add_child(jack)
	jack.dress(age)
	_aim_camera(1.0)
	return jack

func place(place_name: String) -> Vector2:
	return ($Places.get_node(place_name) as Marker2D).position

func spot(spot_name: String) -> Spot:
	return $Spots.get_node(spot_name)

func open_spots() -> Array[Spot]:
	var found: Array[Spot] = []
	for candidate: Spot in $Spots.get_children():
		if candidate.open:
			found.append(candidate)
	return found

func surface_at(_at: Vector2) -> String:
	return ground

func on_screen(at: Vector2) -> Vector2:
	return at - top_left()

func top_left() -> Vector2:
	return (camera.position - VIEW * 0.5).round()

func add_actor(sheet: String, at: Vector2, facing: String = "down", pose: String = "idle") -> Actor:
	var actor: Actor = Actor.new()
	actor.sprite_frames = load(sheet)
	actor.position = at
	actor.facing = facing
	actor.pose = pose
	actors.add_child(actor)
	return actor

func _process(delta: float) -> void:
	_aim_camera(1.0 - exp(-delta * 5.0))
	_offer_nearest()

func _exit_tree() -> void:
	_sound_like("")

func _aim_camera(share: float) -> void:
	var middle: Vector2 = extent * 0.5
	if jack != null:
		middle = jack.position + Vector2(0, -16)
	middle = middle.clamp(VIEW * 0.5, extent - VIEW * 0.5)
	camera.position = camera.position.lerp(middle, share)

func _offer_nearest() -> void:
	if jack == null:
		return
	var nearest: Spot = _near if _busy else _nearest_spot()
	if nearest != null and not nearest.open:
		nearest = null
	if nearest != _near and _near != null:
		_near.withdraw()
	_near = nearest
	if _near != null and _near.act == null:
		_near.offer(on_screen(_near.position + _near.label))
	if _near != null:
		_near.act.at = on_screen(_near.position + _near.label)
	_be_busy(_near != null and _near.act.how == Act.How.HOLD and _near.act.busy)

func _nearest_spot() -> Spot:
	if not jack.free:
		return null
	var best: float = INF
	var found: Spot = null
	for candidate: Spot in open_spots():
		var away: float = candidate.position.distance_to(jack.position)
		if away <= candidate.reach and away < best:
			best = away
			found = candidate
	return found

## while a button is held for something in the room, his legs wait.
func _be_busy(value: bool) -> void:
	if value == _busy:
		return
	_busy = value
	jack.free = not value
	if value:
		jack.face(_near.position)
		jack.act(_near.pose)
		_sound_like(_near.sound)
	else:
		jack.act("idle")
		_sound_like("")

func _sound_like(work: String) -> void:
	if not _hum.is_empty():
		Sound.during(_hum, false)
	_hum = work
	if not _hum.is_empty():
		Sound.during(_hum, true)
