extends RefCounted
## somebody at the game who knows nothing about any scene: reads what the screen asks for and does that.
## by_keys.gd and by_touch.gd say how.

const ENOUGH: int = 3
const A_LOOK: float = 3.0

var stage: Stage
var girl: bool = false
var skips: bool = false
## looks into the far end of every room first, and does what nobody has to do as well, a few times over.
var curious: bool = false
var dice: RandomNumberGenerator
var names: Array[String] = []
var names_given: int = 0
var saw_the_map: bool = false
var saw_the_names: bool = false
## what there was besides, and whether it was ever done.
var detours: Dictionary = {}

var _tick: int = 0
var _delta: float = 0.0
var _times: Dictionary = {}
var _looked_at: Room
var _far_end: Vector2 = Vector2.INF
var _look_left: float = 0.0

func play(delta: float) -> void:
	_tick += 1
	_delta = delta
	if stage.menus.is_open():
		_use_menu(stage.menus.top())
		return
	if _wants_the_map():
		_open_map()
		return
	for box: Node in stage.speech.get_children():
		if box is Naming:
			_type_name(box as Naming)
			return
		if box is Speech and (box as Speech).waiting and Act.newest() == null:
			_go_on()
			return
	_look_around()
	var act: Act = Act.newest()
	if act != null and _can_wait(act):
		act = null
	elif act != null and act.how != Act.How.STILL:
		_do(act)
		return
	var goal: Vector2 = _next_goal() if act == null and stage.on_foot() else Vector2.INF
	if goal != Vector2.INF:
		_walk(goal)
	else:
		let_go()

## once when there is one, and once more when somebody has written on it.
func _wants_the_map() -> bool:
	if not GameState.get_flag("has_map"):
		return false
	return not saw_the_map or (curious and not saw_the_names and stage.on_foot() and _has_names())

func _has_names() -> bool:
	return not GameState.get_player_token("kitten_3").is_empty()

func _look_around() -> void:
	if stage.room == null:
		return
	for spot: Spot in stage.room.open_spots():
		var id: int = spot.get_instance_id()
		if not spot.optional or _times.has(id):
			continue
		var called: String = "%s in %s" % [spot.name, GameState.beat]
		_times[id] = 0
		detours[called] = detours.get(called, false)
		spot.used.connect(func() -> void:
			_times[id] += 1
			detours[called] = true)

func _is_tempting(spot: Spot) -> bool:
	return spot.optional and curious and _times.get(spot.get_instance_id(), 0) < ENOUGH

## for whoever does only what they must, or has had enough of this one.
func _can_wait(act: Act) -> bool:
	var spot: Spot = act.get_parent() as Spot
	return spot != null and spot.optional and not _is_tempting(spot)

func _use_menu(page: Control) -> void:
	if page is WhoPage:
		_choose_who(page as WhoPage)
	elif page is MapSheet:
		saw_the_map = true
		saw_the_names = _has_names()
		_close_map()
	else:
		var menu: Menu = page.get("menu")
		_choose(menu, _wanted_row(menu.rows.map(func(row: Dictionary) -> String: return row["text"])))

func _wanted_row(words: Array) -> int:
	for wanted: String in ["skip it" if skips else "play it", "look at the map" if _wants_the_map() else "go on", "go on"]:
		if words.has(wanted):
			return words.find(wanted)
	return words.find("begin")

func _next_goal() -> Vector2:
	var at: Vector2 = stage.room.jack.position
	if curious and _is_looking(at):
		return _far_end
	var nearest: Vector2 = Vector2.INF
	var goals: Array[Vector2] = []
	for spot: Spot in stage.room.open_spots():
		if _is_tempting(spot):
			goals.append(spot.position)
	for goal: Vector2 in (stage.hud.goals() if goals.is_empty() else goals):
		if at.distance_to(goal) < at.distance_to(nearest):
			nearest = goal
	return nearest

func _is_looking(from: Vector2) -> bool:
	if stage.room != _looked_at:
		_looked_at = stage.room
		_look_left = A_LOOK
		_far_end = from
		for place: Marker2D in stage.room.get_node("Places").get_children():
			if from.distance_to(place.position) > from.distance_to(_far_end):
				_far_end = place.position
	_look_left -= _delta
	return _look_left > 0.0 and from.distance_to(_far_end) > 8.0

func let_go() -> void:
	pass

func _choose(_menu: Menu, _row: int) -> void:
	pass

func _choose_who(_page: WhoPage) -> void:
	pass

func _open_map() -> void:
	pass

func _close_map() -> void:
	pass

func _go_on() -> void:
	pass

func _do(_act: Act) -> void:
	pass

func _walk(_goal: Vector2) -> void:
	pass

func _type_name(_form: Naming) -> void:
	pass
