class_name Pointer
extends Node
## a finger or a mouse: it presses, it holds, and it leads him to wherever it came down. menus and pages
## look after themselves.

## how far off it may come down and still mean the thing.
const NEAR: float = 18.0
const THERE: float = 2.0
## steering starts this far from the thing and is all the way over at twice that.
const SLACK: float = 5.0
const LOOK_AGAIN: float = 0.2
const STUCK_AFTER: float = 0.4

static var _lean: Vector2 = Vector2.ZERO

var stage: Stage

var _at: Vector2 = Vector2.ZERO
var _down: bool = false
var _holding: bool = false
var _way: PackedVector2Array = []
var _errand: Spot
var _until_look: float = 0.0
var _stood_for: float = 0.0
var _was_at: Vector2 = Vector2.INF

## which way the player wants, whatever is in their hands. a finger has its own say here instead of
## pressing the four keys, so there is no key left to let go when they change to the keyboard.
static func way() -> Vector2:
	return _lean if _lean != Vector2.ZERO else Input.get_vector("move_left", "move_right", "move_up", "move_down")

func _notification(what: int) -> void:
	# nobody says that the finger came up somewhere else
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_EXIT_TREE:
		_let_go()
		_stay()
		_lean = Vector2.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if stage.telling == null or get_tree().paused:
		return
	if _is_press(event) and event.is_pressed():
		get_viewport().set_input_as_handled()
		_at = (event as InputEventMouseButton).position
		_down = true
		_touch()
	elif event is InputEventMouseMotion and _down:
		_at = (event as InputEventMouseMotion).position

## a finger may come up over a menu that opened in the meantime, so this has to see it first.
func _input(event: InputEvent) -> void:
	if _is_press(event) and not event.is_pressed():
		_let_go()

func _physics_process(delta: float) -> void:
	_lean = Vector2.ZERO
	if stage.telling == null or get_tree().paused or not Hud.is_pointing():
		_stay()
		return
	var act: Act = Act.newest()
	if act != null and act.how == Act.How.STEER:
		_stay()
		act.finger = _at if _down else Vector2.INF
		if _down:
			_lean = (_at - act.here).limit_length(SLACK * 2.0) / SLACK
			_lean = _lean.normalized() * maxf(0.0, _lean.length() - 1.0)
	elif act != null and act.how == Act.How.STILL:
		_lean = Vector2.UP if _down else Vector2.ZERO
	elif stage.on_foot():
		_lean = _lead(delta)
	else:
		_stay()

func _touch() -> void:
	var act: Act = Act.newest()
	if act != null and _is_meant(act):
		_answer(act)
	elif stage.on_foot():
		_set_out()

## where he can walk, most of the screen is floor. anywhere else there is only the one thing to do.
func _is_meant(act: Act) -> bool:
	if act.how == Act.How.STILL or act.how == Act.How.STEER or act.lasted < act.hint_after:
		return false
	var spot: Spot = act.get_parent() as Spot
	return spot == null or stage.hud.frame_of(act).grow(6.0).has_point(_at) or spot.distance_from(stage.room.top_left() + _at) < NEAR

func _answer(act: Act) -> void:
	_stay()
	if act.how == Act.How.HOLD:
		if _down:
			_holding = true
			_press(true)
		return
	if act.pointed_at.is_valid():
		act.pointed_at.call(_at)
	_press(true)
	_press(false)

func _let_go() -> void:
	_down = false
	if _holding:
		_holding = false
		_press(false)

func _press(down: bool) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = "interact"
	event.pressed = down
	Input.parse_input_event(event)

func _stay() -> void:
	_way.clear()
	_errand = null

func _set_out() -> void:
	var room: Room = stage.room
	var floor_there: Vector2 = room.top_left() + _at
	var to: Vector2 = floor_there
	var nearest: float = NEAR
	for goal: Vector2 in stage.hud.goals():
		var off: float = stage.hud.shown_at(goal).distance_to(_at)
		if off < nearest:
			nearest = off
			to = goal
	_errand = null
	for spot: Spot in room.open_spots():
		if spot.position == to or spot.distance_from(floor_there) < nearest:
			nearest = spot.distance_from(floor_there)
			to = spot.position
			_errand = spot
	_way = room.ways.between(room.jack.position, to)
	_until_look = LOOK_AGAIN
	_stood_for = 0.0

## along the way a corner at a time. while the finger stays down he follows it around.
func _lead(delta: float) -> Vector2:
	var jack: Jack = stage.room.jack
	_until_look -= delta
	if _down and _errand == null and _until_look <= 0.0 and not _holding:
		_set_out()
	while not _way.is_empty() and jack.position.distance_to(_way[0]) < THERE:
		_way.remove_at(0)
	_stood_for = _stood_for + delta if jack.position.distance_to(_was_at) < 0.1 else 0.0
	_was_at = jack.position
	if _stood_for > STUCK_AFTER:
		_way.clear()
	if not _way.is_empty():
		return jack.position.direction_to(_way[0])
	if _errand != null:
		# whoever sent him there meant the thing itself, not the floor next to it
		if _errand.act != null and _errand.act == Act.newest():
			_answer(_errand.act)
		_errand = null
	return Vector2.ZERO

func _is_press(event: InputEvent) -> bool:
	return event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
