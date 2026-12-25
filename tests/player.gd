extends RefCounted
## somebody at the game who knows nothing about any scene: reads what the screen asks for and does that.
## by_keys.gd and by_touch.gd say how.

var stage: Stage
var girl: bool = false
var skips: bool = false
var dice: RandomNumberGenerator
var names: Array[String] = []
var names_given: int = 0
var saw_the_map: bool = false

var _tick: int = 0
var _delta: float = 0.0

func play(delta: float) -> void:
	_tick += 1
	_delta = delta
	if stage.menus.is_open():
		_use_menu(stage.menus.top())
		return
	if GameState.get_flag("has_map") and not saw_the_map:
		_open_map()
		return
	for box: Node in stage.speech.get_children():
		if box is Naming:
			_type_name(box as Naming)
			return
		if box is Speech and (box as Speech).waiting and Act.newest() == null:
			_go_on()
			return
	var act: Act = Act.newest()
	if act != null and act.how != Act.How.STILL:
		_do(act)
	elif act == null and stage.on_foot() and not stage.hud.goals().is_empty():
		_walk()
	else:
		let_go()

func _use_menu(page: Control) -> void:
	if page is WhoPage:
		_choose_who(page as WhoPage)
	elif page is MapSheet:
		saw_the_map = true
		_close_map()
	else:
		var menu: Menu = page.get("menu")
		_choose(menu, _wanted_row(menu.rows.map(func(row: Dictionary) -> String: return row["text"])))

func _wanted_row(words: Array) -> int:
	for wanted: String in ["skip it" if skips else "play it", "go on" if saw_the_map or not GameState.get_flag("has_map") else "look at the map", "go on"]:
		if words.has(wanted):
			return words.find(wanted)
	return words.find("begin")

func _nearest_goal() -> Vector2:
	var at: Vector2 = stage.room.jack.position
	var nearest: Vector2 = Vector2.INF
	for goal: Vector2 in stage.hud.goals():
		if at.distance_to(goal) < at.distance_to(nearest):
			nearest = goal
	return nearest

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

func _walk() -> void:
	pass

func _type_name(_form: Naming) -> void:
	pass
