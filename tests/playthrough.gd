extends Node
## plays the whole chapter, from the title to the end, by reading what the screen asks for and pressing
## that. it knows nothing else about any scene, so if a scene forgets to say what it wants, this gets as
## stuck as a player would.
##
## godot --headless --fixed-fps 60 --path . res://tests/playthrough.tscn -- girl
##   girl     plays as the girl, otherwise as the boy
##   resume   goes back to the title at some point in every scene and continues from the save
##   mash     presses everything at random for a while before every scene
##   skip     skips every scene that can be skipped
##   from=rain    starts at that scene
##   until=rain   stops after it
##   shots=C:/somewhere   saves what is on screen every two seconds. needs a window, so no --headless
##   every=0.5    more or fewer of those
##   sound=C:/somewhere.wav   keeps what one would have heard. takes as long as playing does, so no --fixed-fps

## an error anywhere during the run is a failure too, even when the chapter carries on.
class Listener extends Logger:
	var heard: Array[String] = []

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool,
			_error_type: int, _traces: Array[ScriptBacktrace]) -> void:
		heard.append("%s:%d %s: %s" % [file, line, function, rationale if not rationale.is_empty() else code])

const SAVES: String = "user://test_playthrough_%s"
const PATIENCE: float = 150.0
const WAYS: Array[String] = ["move_left", "move_right", "move_up", "move_down"]
const NAMES: Array[String] = ["ash", "Björn", "tea"]

var _listener: Listener = Listener.new()
var _stage: Stage
var _options: PackedStringArray = OS.get_cmdline_user_args()
var _beats: Array[String] = []
var _in_beat: float = 0.0
var _total: float = 0.0
var _down: Dictionary = {}
var _grid: AStarGrid2D
var _charted_for: Array = []
var _names_given: int = 0
var _saw_the_map: bool = false
var _left_once: Dictionary = {}
var _leaves_at: float = 0.0
var _dice: RandomNumberGenerator = RandomNumberGenerator.new()
var _shake: float = 0.0
var _way: Vector2 = Vector2.ZERO
var _tick: int = 0
var _recorder: AudioEffectRecord

func _ready() -> void:
	OS.add_logger(_listener)
	SaveManager.folder = SAVES % ("_".join(_options).validate_filename())
	Settings.path = "user://test_playthrough_settings.json"
	Settings.load_file()
	for slot: int in range(1, SaveManager.SLOTS + 1):
		SaveManager.erase(slot)
	_dice.seed = 7
	seed(7)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_stage = (load("res://src/stage/stage.tscn") as PackedScene).instantiate()
	add_child(_stage)
	if not _option("from").is_empty():
		_jump_to(_option("from"))
	if not _option("sound").is_empty():
		_recorder = AudioEffectRecord.new()
		AudioServer.add_bus_effect(AudioServer.get_bus_index("Master"), _recorder)
		_recorder.set_recording_active(true)

func _option(called: String) -> String:
	for option: String in _options:
		if option.begins_with(called + "="):
			return option.trim_prefix(called + "=")
	return ""

func _jump_to(beat: String) -> void:
	GameState.reset()
	GameState.set_pronoun(GameState.Pronoun.GIRL if _options.has("girl") else GameState.Pronoun.BOY)
	for i: int in range(3):
		GameState.set_player_token(GameState.KITTEN_TOKEN_KEYS[i], NAMES[i])
	SaveManager.slot = 1
	GameState.beat = beat
	_stage.go_on()

func _take_shot() -> void:
	var called: String = "%s_%05.1f.png" % [_beats[-1] if not _beats.is_empty() else "title", _in_beat]
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_option("shots").path_join(called))

func _physics_process(delta: float) -> void:
	_tick += 1
	_total += delta
	_in_beat += delta
	if _stage.telling != null and _stage.telling.beat != null:
		var now: String = GameState.beat
		if _beats.is_empty() or _beats[-1] != now:
			if not _beats.is_empty():
				print("  %-14s %5.1f s" % [_beats[-1], _in_beat])
			_beats.append(now)
			_in_beat = 0.0
			_leaves_at = _dice.randf_range(0.1, 12.0)
	if not _option("shots").is_empty() and _tick % int(60.0 * (float(_option("every")) if not _option("every").is_empty() else 2.0)) == 0:
		_take_shot()
	if not _option("until").is_empty() and _beats.has(_option("until")) and _beats[-1] != _option("until"):
		_stage.to_title()
		_quit(0)
		return
	if _in_beat > PATIENCE:
		_fail()
		return
	if _options.has("mash") and _stage.telling != null and not _stage.menus.is_open() and _in_beat < 12.0:
		_mash()
		return
	if _options.has("resume") and _wants_a_break():
		_left_once[GameState.beat] = true
		_let_go()
		_stage.to_title()
		return
	_play()

func _wants_a_break() -> bool:
	return _stage.telling != null and _stage.telling.beat != null and _in_beat > _leaves_at and not _left_once.has(GameState.beat)

func _play() -> void:
	if _stage.menus.is_open():
		_use_menu()
		return
	if GameState.get_flag("has_map") and not _saw_the_map:
		_saw_the_map = true
		_tap("open_map")
		return
	for box: Node in _stage.speech.get_children():
		if box is Naming:
			_type_name(box as Naming)
			return
		if box is Speech and (box as Speech).waiting and Act.newest() == null:
			_tap("interact")
			return
	var act: Act = Act.newest()
	if act != null and act.how != Act.How.STILL:
		_do(act)
	elif act != null:
		_let_go()
	elif _stage.room != null and _stage.room.jack != null and _stage.room.jack.free and not _stage.hud.goals().is_empty():
		_walk()
	else:
		_let_go()

func _do(act: Act) -> void:
	match act.how:
		Act.How.TAP:
			_steer(Vector2.ZERO)
			# the hand in the wooden box starts on the wrong thing more often than not
			if _tick % 90 == 0:
				_tap("move_right")
			elif _tick % 12 == 0:
				_tap("interact")
		Act.How.HOLD:
			_steer(Vector2.ZERO)
			# still leaning on the button from before: let go and press again, as anybody would
			if _down.get("interact", false) and not act.busy and _tick % 30 == 0:
				_release("interact")
			else:
				_hold("interact")
		Act.How.STEER:
			_shake -= get_physics_process_delta_time()
			if _shake <= 0.0:
				_shake = _dice.randf_range(0.15, 1.8)
				var with: String = act.actions[_dice.randi_range(0, act.actions.size() - 1)]
				_way = {"move_left": Vector2.LEFT, "move_right": Vector2.RIGHT, "move_up": Vector2.UP, "move_down": Vector2.DOWN}[with]
			_steer(_way)

func _walk() -> void:
	_release("interact")
	var jack: Jack = _stage.room.jack
	var nearest: Vector2 = Vector2.INF
	for goal: Vector2 in _stage.hud.goals():
		if jack.position.distance_to(goal) < jack.position.distance_to(nearest):
			nearest = goal
	# doors open between one errand and the next
	if _charted_for != [_stage.room, nearest]:
		_charted_for = [_stage.room, nearest]
		_chart(_stage.room)
	var path: PackedVector2Array = _grid.get_point_path(_open_cell(jack.position), _open_cell(nearest), true)
	var next: Vector2 = path[mini(1, path.size() - 1)] if path.size() > 1 else nearest
	if path.size() > 2 and jack.position.distance_to(path[1]) < 4.0:
		next = path[2]
	_steer(jack.position.direction_to(next))

## a grid over the room, solid wherever jack's feet would not fit.
func _chart(room: Room) -> void:
	_grid = AStarGrid2D.new()
	_grid.cell_size = Vector2(6, 6)
	_grid.offset = Vector2(3, 3)
	_grid.region = Rect2i(Vector2i.ZERO, Vector2i(room.extent / 6.0))
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	var feet: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
	feet.shape = RectangleShape2D.new()
	(feet.shape as RectangleShape2D).size = Vector2(9, 5)
	feet.exclude = [room.jack.get_rid()]
	var space: PhysicsDirectSpaceState2D = room.get_world_2d().direct_space_state
	for y: int in range(_grid.region.size.y):
		for x: int in range(_grid.region.size.x):
			feet.transform = Transform2D(0.0, _grid.get_point_position(Vector2i(x, y)) + Vector2(0, -2))
			_grid.set_point_solid(Vector2i(x, y), not space.intersect_shape(feet, 1).is_empty())

func _open_cell(at: Vector2) -> Vector2i:
	var cell: Vector2i = Vector2i(at / 6.0).clamp(Vector2i.ZERO, _grid.region.size - Vector2i.ONE)
	for ring: int in range(5):
		for y: int in range(-ring, ring + 1):
			for x: int in range(-ring, ring + 1):
				var near: Vector2i = cell + Vector2i(x, y)
				if maxi(absi(x), absi(y)) == ring and _grid.is_in_boundsv(near) and not _grid.is_point_solid(near):
					return near
	return cell

func _use_menu() -> void:
	_steer(Vector2.ZERO)
	if _tick % 8 != 0:
		return
	var page: Control = _stage.menus.top()
	if page is WhoPage:
		if _options.has("girl") and (page as WhoPage)._picked == 0:
			_tap("move_right")
		else:
			_tap("interact")
		return
	if page is MapSheet:
		_tap("open_map")
		return
	var menu: Menu = page.get("menu")
	var words: Array = menu.rows.map(func(row: Dictionary) -> String: return row["text"])
	if words.has("who made this") and words.has("back to the title"):
		_finish()
		return
	for wanted: String in ["skip it"] if _options.has("skip") else ["play it"]:
		if words.has(wanted):
			_choose(menu, words.find(wanted))
			return
	_choose(menu, maxi(0, words.find("go on")) if words.has("go on") else words.find("begin"))

func _choose(menu: Menu, row: int) -> void:
	if menu.picked == row:
		_tap("interact")
	else:
		_tap("move_down")

func _type_name(form: Naming) -> void:
	_let_go()
	if _tick % 6 != 0:
		return
	var name_now: String = NAMES[_names_given % NAMES.size()]
	var key: InputEventKey = InputEventKey.new()
	key.pressed = true
	if form.typed.length() < name_now.length():
		key.unicode = name_now.unicode_at(form.typed.length())
		key.physical_keycode = KEY_E
	else:
		key.physical_keycode = KEY_ENTER
		_names_given += 1
	Input.parse_input_event(key)

func _mash() -> void:
	_shake -= get_physics_process_delta_time()
	if _shake > 0.0:
		return
	_shake = _dice.randf_range(0.03, 0.4)
	for action: String in WAYS + (["interact"] as Array[String]):
		if _dice.randf() < 0.4:
			_hold(action)
		else:
			_release(action)

func _tap(action: String) -> void:
	_release(action)
	_send(action, true)
	_send(action, false)

func _hold(action: String) -> void:
	if not _down.get(action, false):
		_down[action] = true
		_send(action, true)

func _release(action: String) -> void:
	if _down.get(action, false):
		_down[action] = false
		_send(action, false)

func _steer(way: Vector2) -> void:
	for pair: Array in [["move_left", way.x < -0.38], ["move_right", way.x > 0.38], ["move_up", way.y < -0.38], ["move_down", way.y > 0.38]]:
		if pair[1]:
			_hold(pair[0])
		else:
			_release(pair[0])

func _let_go() -> void:
	for action: String in WAYS + (["interact"] as Array[String]):
		_release(action)

func _send(action: String, pressed: bool) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)

func _finish() -> void:
	set_physics_process(false)
	print("  %-14s %5.1f s" % [_beats[-1], _in_beat])
	var missing: Array = Chapter.BEATS.map(func(entry: Dictionary) -> String: return entry["id"]).filter(func(id: String) -> bool: return not _beats.has(id))
	var saved: Dictionary = SaveManager.look(1)
	var problems: Array[String] = []
	if not missing.is_empty():
		problems.append("never reached %s" % [missing])
	if saved["health"] != SaveManager.Health.GOOD or not saved["run"]["beat"].is_empty():
		problems.append("the finished save is not marked finished")
	if (saved["run"].get("pronoun") == "girl") != _options.has("girl"):
		problems.append("the save is for the wrong child")
	if GameState.get_player_token("kitten_2") != NAMES[1] or GameState.road.is_empty():
		problems.append("a name or the drawn road was lost")
	if not _saw_the_map:
		problems.append("the map was never there to look at")
	if _options.has("resume") and _left_once.size() < Chapter.BEATS.size() - 2:
		problems.append("only left and came back %d times" % _left_once.size())
	if not _listener.heard.is_empty():
		problems.append("%d errors on the way, the first one: %s" % [_listener.heard.size(), _listener.heard[0]])
	for slot: int in range(1, SaveManager.SLOTS + 1):
		SaveManager.erase(slot)
	OS.remove_logger(_listener)
	for problem: String in problems:
		printerr("FAIL: %s" % problem)
	print("playthrough (%s): %s, %d:%02d of play" % [" ".join(_options), "finished" if problems.is_empty() else "failed", int(_total) / 60, int(_total) % 60])
	_quit(0 if problems.is_empty() else 1)

func _quit(code: int) -> void:
	set_physics_process(false)
	await Sound.fall_silent()
	if _recorder != null:
		_recorder.set_recording_active(false)
		_recorder.get_recording().save_to_wav(_option("sound"))
	get_tree().quit(code)

func _fail() -> void:
	set_physics_process(false)
	var act: Act = Act.newest()
	var jack: Jack = _stage.room.jack if _stage.room != null else null
	printerr("FAIL: stuck in %s for %d s. asked: %s. goals: %s. jack: %s" % [_beats[-1] if not _beats.is_empty() else "the menus", int(_in_beat),
		"nothing" if act == null else "%s %s %.2f" % [Act.How.keys()[act.how], act.verb, act.progress], _stage.hud.goals(),
		"nowhere" if jack == null else "%s, free %s" % [jack.position, jack.free]])
	_quit(1)
