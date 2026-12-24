class_name Jack
extends CharacterBody2D
## the one the player moves.

signal arrived

const SHEET: String = "res://assets/sprites/people/jack%s_%s.tres"
const PACE: Dictionary = {9: 56.0, 16: 64.0}
const CORNER: int = 7

@onready var body: Actor = $Body

## the player is in charge of his legs.
var free: bool = true:
	set(value):
		free = value
		if not value:
			velocity = Vector2.ZERO
			_settle()
## "cat", "board", "box", or nothing.
var carrying: String = "":
	set(value):
		carrying = value
		_settle()
var runs: bool = false
var pace: float = 56.0
var surface: Callable = func(_at: Vector2) -> String: return "wood"

var _target: Vector2 = Vector2.INF
var _patience: float = 0.0
var _walked: float = 0.0

func dress(age: int, coat: bool = false) -> void:
	var who: String = "girl" if GameState.pronoun == GameState.Pronoun.GIRL else "boy"
	body.use(SHEET % ["%02d%s" % [age, "_coat" if coat else ""], who])
	pace = PACE.get(age, 60.0) * UpkeepSystem.get_action_speed_modifier()

func is_moving() -> bool:
	return velocity.length() > 1.0

## goes there by himself. gives up on the walk, not on the scene, if something is in the way.
func walk_to(to: Vector2) -> void:
	free = false
	_target = to
	_patience = global_position.distance_to(to) / pace + 1.5
	await arrived

func act(pose: String) -> void:
	body.pose = _with_load("idle") if pose == "idle" else pose

func face(toward: Vector2) -> void:
	body.face(toward)

func _physics_process(delta: float) -> void:
	var way: Vector2 = Vector2.ZERO
	if _target != Vector2.INF:
		way = _target - global_position
		_patience -= delta
		if way.length() <= pace * delta or _patience <= 0.0:
			global_position = _target
			_target = Vector2.INF
			velocity = Vector2.ZERO
			_settle()
			arrived.emit()
			return
		way = way.normalized()
	elif free:
		way = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	else:
		return
	velocity = way * pace * (1.55 if runs else 1.0)
	var before: Vector2 = global_position
	move_and_slide()
	if global_position.distance_to(before) < pace * delta * 0.3:
		_slip_past_corner(way, pace * delta)
	if way == Vector2.ZERO:
		_settle()
		return
	body.facing = Actor.facing_of(way)
	body.pose = _with_load("run" if runs and carrying.is_empty() else "walk")
	_walked += global_position.distance_to(before)
	if _walked > (13.0 if runs else 10.0):
		_walked = 0.0
		Sound.step(surface.call(global_position))

## nobody should snag on a door frame. if a small step aside would clear the way, take it.
func _slip_past_corner(way: Vector2, step: float) -> void:
	var ahead: Vector2 = Vector2(signf(way.x), 0) if absf(way.x) > absf(way.y) else Vector2(0, signf(way.y))
	for aside: int in range(1, CORNER + 1):
		for side: Vector2 in [ahead.orthogonal(), -ahead.orthogonal()]:
			if not test_move(global_transform.translated(side * aside), ahead * 2.0) and not test_move(global_transform, side * step):
				global_position += side * minf(step, aside)
				return

func _settle() -> void:
	if body != null and (body.pose.begins_with("walk") or body.pose.begins_with("run") or body.pose.begins_with("idle")):
		body.pose = _with_load("idle")

func _with_load(pose: String) -> String:
	return pose if carrying.is_empty() else "%s_%s" % [pose, carrying]
