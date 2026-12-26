extends Node
## plays the whole chapter, from the title to the end, by reading what the screen asks for and doing
## that. it knows nothing else about any scene, so if a scene forgets to say what it wants, this gets as
## stuck as a player would.
##
## godot --headless --fixed-fps 60 --path . res://tests/playthrough.tscn -- girl
##   girl     plays as the girl, otherwise as the boy
##   touch    plays with one finger, otherwise with the keys
##   pad      plays with a pad and never touches anything else
##   resume   goes back to the title at some point in every scene and continues from the save
##   mash     presses everything at random for a while before every scene
##   skip     skips every scene that can be skipped
##   curious  looks into the far end of every room first, and also does what nobody has to do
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
const ByKeys: GDScript = preload("res://tests/by_keys.gd")
const ByPad: GDScript = preload("res://tests/by_pad.gd")
const ByTouch: GDScript = preload("res://tests/by_touch.gd")

var _listener: Listener = Listener.new()
var _stage: Stage
var _options: PackedStringArray = OS.get_cmdline_user_args()
var _player: RefCounted
## the pixel letters have no umlaut and the sheet of letters neither, so that one needs a keyboard.
var _names: Array[String] = ["ash", "bjorn" if _options.has("touch") or _options.has("pad") else "Björn", "tea"]
var _beats: Array[String] = []
var _in_beat: float = 0.0
var _total: float = 0.0
var _left_once: Dictionary = {}
var _leaves_at: float = 0.0
var _dice: RandomNumberGenerator = RandomNumberGenerator.new()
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
	_player = (ByTouch if _options.has("touch") else ByPad if _options.has("pad") else ByKeys).new()
	_player.stage = _stage
	_player.girl = _options.has("girl")
	_player.skips = _options.has("skip")
	_player.curious = _options.has("curious")
	_player.dice = _dice
	_player.names = _names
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
		GameState.set_player_token(GameState.KITTEN_TOKEN_KEYS[i], _names[i])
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
		_player.mash(delta)
		return
	if _options.has("resume") and _wants_a_break():
		_left_once[GameState.beat] = true
		_player.let_go()
		_stage.to_title()
		return
	if _is_over():
		_finish()
	else:
		_player.play(delta)

func _wants_a_break() -> bool:
	return _stage.telling != null and _stage.telling.beat != null and _in_beat > _leaves_at and not _left_once.has(GameState.beat)

## the page after the last scene.
func _is_over() -> bool:
	var page: Control = _stage.menus.top()
	return page is MenuPage and not _beats.is_empty() and (page as MenuPage).menu.rows.any(func(row: Dictionary) -> bool: return row["text"] == "who made this")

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
	if GameState.get_player_token("kitten_2") != _names[1] or GameState.road.is_empty():
		problems.append("a name or the drawn road was lost")
	if not _player.saw_the_map:
		problems.append("the map was never there to look at")
	if _options.has("curious"):
		for detour: String in _player.detours:
			if not _player.detours[detour]:
				problems.append("never got to the %s" % detour)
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
