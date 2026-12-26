extends Node
## checks for the systems behind the game and for the files it writes.
## godot --headless --path . res://tests/system_tests.tscn
##
## saves and settings go to files of their own, so running this never touches a real player's.

const Rules = preload("text_rules.gd")
const EXAMPLE: String = "res://tests/fixtures/every_kind_of_node.json"
const SAVES: String = "user://test_saves"
const SETTINGS: String = "user://test_settings.json"

var _pass_count: int = 0
var _fail_count: int = 0

func _ready() -> void:
	SaveManager.folder = SAVES
	_clear_saves()
	GameState.reset()
	Settings.path = SETTINGS

	_test_everything_loads("res://src")
	_test_input_map()
	_test_token_resolver()
	_test_player_tokens()
	_test_text_rules()
	_test_words_after_a_skipped_scene()
	_test_leaving_lets_go()
	_test_save_round_trip()
	_test_save_survives_a_crash()
	_test_save_refuses_bad_files()
	_test_save_checks_every_field()
	_test_upkeep_system()
	_test_skill_system()
	_test_letter_system()
	_test_calendar_system()
	_test_settings()
	_test_rebinding()
	_test_window()
	_test_what_is_printed_on_a_pad()
	_test_event_registry()
	_test_sounds()
	_test_footpaths()
	_test_menus_by_hand()
	await _test_a_finger()
	_test_speech_is_under_the_mouse()
	_test_letters()
	await _test_every_page_fits()
	_test_a_name_fits_on_its_sheet()
	_test_words_stand_beside_the_picture()
	await _test_what_is_unfolded_stays()
	await _test_volumes_are_heard()

	DirAccess.remove_absolute(SETTINGS)
	_clear_saves()
	await Sound.fall_silent()

	if _fail_count > 0:
		printerr("system_tests: %d failed, %d passed" % [_fail_count, _pass_count])
		get_tree().quit(1)
	else:
		print("system_tests: all clear (%d checks)" % _pass_count)
		get_tree().quit(0)

func _check(check_name: String, condition: bool) -> void:
	if condition:
		_pass_count += 1
	else:
		_fail_count += 1
		printerr("FAIL: %s" % check_name)

## for the errors a test wants. any other one fails the run, see tests/run.sh.
func _hushed(does: Callable) -> Variant:
	Engine.print_error_messages = false
	var answer: Variant = does.call()
	Engine.print_error_messages = true
	return answer

func _clear_saves() -> void:
	DirAccess.make_dir_recursive_absolute(SAVES)
	for file_name: String in DirAccess.get_files_at(SAVES):
		DirAccess.remove_absolute(SAVES.path_join(file_name))

## a script that no longer compiles only shows up when somebody reaches the scene that uses it.
func _test_everything_loads(folder: String) -> void:
	for file_name: String in ResourceLoader.list_directory(folder):
		var path: String = folder.path_join(file_name)
		if file_name.ends_with("/"):
			_test_everything_loads(path.trim_suffix("/"))
		elif file_name.get_extension() in ["gd", "tscn", "tres", "gdshader"]:
			var resource: Resource = load(path)
			_check("loads: %s" % path, resource != null
				and (not resource is GDScript or (resource as GDScript).can_instantiate())
				and (not resource is PackedScene or (resource as PackedScene).can_instantiate()))

func _test_input_map() -> void:
	for action: StringName in InputMap.get_actions():
		if action.begins_with("ui_") or action.begins_with("spatial_editor"):
			continue
		var events: Array[InputEvent] = InputMap.action_get_events(action)
		_check("input: %s has a key" % action,
			events.any(func(e: InputEvent) -> bool: return e is InputEventKey))
		_check("input: %s works on a pad" % action,
			events.any(func(e: InputEvent) -> bool: return e is InputEventJoypadButton))
	var enter: InputEventKey = InputEventKey.new()
	enter.physical_keycode = KEY_ENTER
	enter.pressed = true
	_check("input: enter does what space does", enter.is_action_pressed("interact"))

func _test_token_resolver() -> void:
	_check("token resolver: boy pronoun set",
		TokenResolver.resolve("{they} said {theirs}.", 0) == "he said his.")
	_check("token resolver: girl pronoun set",
		TokenResolver.resolve("{they} said {theirs}.", 1) == "she said hers.")
	_check("token resolver: player token substitution",
		TokenResolver.resolve("hello {kitten_1}", 0, {"kitten_1": "ash"}) == "hello ash")
	_check("token resolver: text with no tokens is untouched",
		TokenResolver.resolve("no tokens here", 0) == "no tokens here")
	_check("token resolver: unknown token is left in place",
		TokenResolver.resolve("has {missing_token} in it", 0) == "has {missing_token} in it")
	_check("token resolver: full_name lowercase outside document context",
		TokenResolver.resolve("{full_name} is here.", 0, {}, false) == "jacob is here.")
	_check("token resolver: full_name capitalises at the start of a document",
		TokenResolver.resolve("{full_name} is here.", 0, {}, true) == "Jacob is here.")

func _test_player_tokens() -> void:
	_check("game state: player token trims whitespace",
		GameState.set_player_token("kitten_1", "  ash  ") and GameState.get_player_token("kitten_1") == "ash")
	_check("game state: whitespace-only token is rejected",
		not GameState.set_player_token("kitten_2", "   "))
	var long_input: String = "x".repeat(30)
	GameState.set_player_token("kitten_3", long_input)
	_check("game state: player token caps at 16 characters",
		GameState.get_player_token("kitten_3").length() == GameState.MAX_TOKEN_LENGTH)
	GameState.set_player_token("kitten_1", "a" + char(0x01) + "b" + char(0x7f) + "c")
	_check("game state: control characters are stripped",
		GameState.get_player_token("kitten_1") == "abc")

func _test_text_rules() -> void:
	var speakers: Dictionary = {"father": ["father_neutral"], "mother": ["mother_neutral"], "jack": ["jack09_neutral"]}
	var example: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EXAMPLE))
	_check("text rules: the example scene is clean", Rules.in_scene(example, speakers).is_empty())
	var breaks: Dictionary = {
		"a token belongs": {"text": "he said it."},
		"'son' where": {"text": "my son."},
		"which nothing fills in": {"text": "{thier} coat."},
		"em dash": {"text": "wait \u2014 no."},
		"capital letter": {"text": "Wait."},
		"over 120": {"text": "a".repeat(121)},
		"unknown speaker": {"speaker": "nobody"},
		"unknown portrait": {"portrait": "father_smiling"},
		"unknown type": {"type": "shout"},
		"never reached": {"next": "n03"},
		"does not exist": {"next": "n99"},
	}
	for expected: String in breaks:
		var broken: Dictionary = example.duplicate(true)
		(broken["nodes"][0] as Dictionary).merge(breaks[expected], true)
		_check("text rules: catches %s" % breaks[expected],
			" ".join(Rules.in_scene(broken, speakers)).contains(expected))
	_check("text rules: a line may be about the father",
		Rules.in_line("he put the paper down.", true).is_empty())
	_check("text rules: catch a sentence in a script",
		not Rules.in_script("\tsummary = \"he ran.\"").is_empty())
	_check("text rules: leave comments and single words in a script alone",
		Rules.in_script("## he runs.\n\tvar who: String = \"boy\"").is_empty())
	_check("text rules: know every event", Rules.EVENTS == EventRegistry.REGISTERED_EVENTS)
	_check("text rules: know every name the player gives", Rules.PLAYER_TOKENS == PackedStringArray(GameState.KITTEN_TOKEN_KEYS))

func _test_words_after_a_skipped_scene() -> void:
	var other_child: Array[RegEx] = [RegEx.create_from_string("\\b(she|her|hers|daughter|girl)\\b"), RegEx.create_from_string("\\b(he|him|his|son|boy)\\b")]
	for pronoun: int in [GameState.Pronoun.BOY, GameState.Pronoun.GIRL]:
		GameState.set_pronoun(pronoun)
		for entry: Dictionary in Chapter.BEATS:
			var beat: Beat = Chapter.script_of(entry["id"]).new()
			if beat.hard:
				var cover: Cover = Cover.new()
				add_child(cover)
				cover.write(beat.summary)
				var shown: String = (cover.get_child(0) as TextBlock).text
				_check("skipping %s says something" % entry["id"], shown.length() > 20)
				_check("skipping %s fills in every token: %s" % [entry["id"], shown], not shown.contains("{"))
				_check("skipping %s is about the child who was picked: %s" % [entry["id"], shown], other_child[pronoun].search(shown) == null)
				cover.free()
			beat.free()

## leaving in the middle of something frees whatever was still waiting for the player.
func _test_leaving_lets_go() -> void:
	var before: int = int(Performance.get_monitor(Performance.OBJECT_COUNT))
	for how: Callable in [
		func(under: Node) -> void: await Act.tap(under, "press"),
		func(under: Node) -> void: await Act.hold(under, "hold", 1.0),
		func(under: Node) -> void: await Act.still(under, "wait", 1.0),
		func(under: Node) -> void: await Act.steer(under, "steer", ["move_left"], func(_act: Act) -> void: pass),
	]:
		var somebody: Node = Node.new()
		add_child(somebody)
		how.call(somebody)
		somebody.free()
	_check("leaving in the middle of an act leaves nothing behind", int(Performance.get_monitor(Performance.OBJECT_COUNT)) <= before)

func _write(file_name: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(SAVES.path_join(file_name), FileAccess.WRITE)
	file.store_string(text)
	file.close()

func _read(file_name: String) -> String:
	return FileAccess.get_file_as_string(SAVES.path_join(file_name))

func _a_run(day: int) -> void:
	GameState.reset()
	GameState.beat = "somewhere"
	GameState.pronoun = GameState.Pronoun.GIRL
	GameState.current_day = day
	GameState.hunger = 61.5
	GameState.set_flag("tins_watered", 3)
	GameState.set_flag("door_open", true)
	GameState.set_player_token("kitten_1", "ash")
	SkillSystem.increase_level("repair", 1)
	LetterSystem.receive_letter("water")

func _test_save_round_trip() -> void:
	_check("saves: an empty slot says so", SaveManager.look(1)["health"] == SaveManager.Health.EMPTY and SaveManager.latest() == 0)
	SaveManager.slot = 1
	_a_run(4)
	_check("saves: writing works", SaveManager.save_game())
	SaveManager.slot = 2
	_a_run(9)
	_check("saves: a second slot works", SaveManager.save_game())
	GameState.reset()
	_check("saves: slot one loads", SaveManager.load_game(1) == SaveManager.Health.GOOD and SaveManager.slot == 1)
	_check("saves: everything comes back", GameState.current_day == 4 and GameState.beat == "somewhere"
		and GameState.pronoun == GameState.Pronoun.GIRL and is_equal_approx(GameState.hunger, 61.5)
		and GameState.get_flag("tins_watered") == 3 and GameState.get_flag("door_open") == true
		and GameState.get_player_token("kitten_1") == "ash" and SkillSystem.get_level("repair") == 1
		and LetterSystem.get_unopened_count() == 1)
	_check("saves: slots do not share", SaveManager.load_game(2) == SaveManager.Health.GOOD and GameState.current_day == 9)
	SaveManager.erase(2)
	_check("saves: erasing one leaves the other", SaveManager.look(2)["health"] == SaveManager.Health.EMPTY
		and SaveManager.look(1)["health"] == SaveManager.Health.GOOD and SaveManager.latest() == 1)
	_check("saves: nothing is finished yet", not SaveManager.any_finished())
	GameState.beat = ""
	SaveManager.slot = 3
	SaveManager.save_game()
	_check("saves: a finished chapter is noticed", SaveManager.any_finished())
	SaveManager.slot = 0
	_check("saves: no slot, no write", not _hushed(SaveManager.save_game))

## the three states a slot can be left in when the power goes during a write.
func _test_save_survives_a_crash() -> void:
	_clear_saves()
	SaveManager.slot = 1
	_a_run(1)
	SaveManager.save_game()
	var old: String = _read("slot_1.json")
	_a_run(2)
	SaveManager.save_game()
	var newer: String = _read("slot_1.json")
	_check("saves: the last good save is kept", _read("slot_1.bak") == old)

	_write("slot_1.new", newer.left(newer.length() / 2))
	_check("saves: half a new file is ignored", SaveManager.load_game(1) == SaveManager.Health.GOOD and GameState.current_day == 2)

	DirAccess.remove_absolute(SAVES.path_join("slot_1.json"))
	_write("slot_1.new", newer)
	_check("saves: a finished file that was never swapped in is used",
		SaveManager.load_game(1) == SaveManager.Health.RESTORED and GameState.current_day == 2)

	DirAccess.remove_absolute(SAVES.path_join("slot_1.new"))
	_write("slot_1.json", newer.left(newer.length() - 20))
	_check("saves: a damaged file falls back to the one before",
		SaveManager.load_game(1) == SaveManager.Health.RESTORED and GameState.current_day == 1)

	_a_run(3)
	_check("saves: saving over a damaged file works", SaveManager.save_game() and SaveManager.load_game(1) == SaveManager.Health.GOOD)
	_check("saves: the damaged file is set aside", FileAccess.file_exists(SAVES.path_join("slot_1.broken")) and _read("slot_1.bak") == old)

func _test_save_refuses_bad_files() -> void:
	_clear_saves()
	SaveManager.slot = 1
	_a_run(5)
	SaveManager.save_game()
	var good: String = _read("slot_1.json")
	SaveManager.erase(1)
	GameState.reset()
	GameState.current_day = 77
	var bad: Dictionary = {
		"an empty file": "",
		"not json": "hello",
		"a list": "[1, 2, 3]",
		"cut short": good.left(good.length() / 3),
		"a number nobody can have": good.replace("61.5", "961.5"),
		"no run": good.replace("\"run\"", "\"walk\""),
		"an old layout": "{\"save_version\": 1, \"game_state\": {}}",
		"a run that is a word": "{\"version\": 2, \"run\": \"no\"}",
		"far too big": good + " ".repeat(SaveManager.MAX_BYTES),
		"nested a thousand deep": "[".repeat(1000) + "]".repeat(1000),
	}
	for what: String in bad:
		_write("slot_1.json", bad[what])
		_check("saves: refuses %s" % what, SaveManager.load_game(1) == SaveManager.Health.DAMAGED and GameState.current_day == 77)
	var binary: FileAccess = FileAccess.open(SAVES.path_join("slot_1.json"), FileAccess.WRITE)
	binary.store_buffer(PackedByteArray([0, 255, 0, 17, 254, 0, 3]))
	binary.close()
	_check("saves: refuses binary junk", SaveManager.load_game(1) == SaveManager.Health.DAMAGED)
	_write("slot_1.json", good.replace("\"version\": 2", "\"version\": 3"))
	_check("saves: a save from a later version is left alone", SaveManager.load_game(1) == SaveManager.Health.NEWER)
	_write("slot_1.json", good.replace("61.5", "99.5").replace("\"ash\"", "\"moss\""))
	_check("saves: one changed by hand is taken as it is", SaveManager.load_game(1) == SaveManager.Health.GOOD
		and is_equal_approx(GameState.hunger, 99.5) and GameState.get_player_token("kitten_1") == "moss")
	_write("slot_1.json", good.replace("\"version\": 2,", "\"version\": 2, \"check\": \"d41d8cd9\","))
	_check("saves: so is one that still has a checksum in it", SaveManager.load_game(1) == SaveManager.Health.GOOD)
	_write("slot_1.json", "\ufeff" + good.replace("\n", "\r\n"))
	_check("saves: and one that went through notepad", SaveManager.load_game(1) == SaveManager.Health.GOOD)
	SaveManager.erase(1)

## what can be written into a file by hand, but not played.
func _test_save_checks_every_field() -> void:
	_clear_saves()
	_a_run(5)
	var good: Dictionary = GameState.to_save_dict()
	_check("saves: the untouched run is accepted", GameState.find_fault(JSON.parse_string(JSON.stringify(good))).is_empty())
	var wrong: Dictionary = {
		"beat": [5, "../../etc", "a b", null],
		"pronoun": [0, "they", null],
		"flags": [[], {"a b": true}, {"x": [1]}, {"x": "y".repeat(65)}],
		"player_tokens": [[], {"kitten_9": "ash"}, {"kitten_1": 4}, {"kitten_1": "x".repeat(17)}, {"kitten_1": "a\u0001b"}, {"kitten_1": ""}],
		"current_chapter": ["one", -1, 40],
		"current_day": ["4", -3, 1.0e12],
		"hunger": ["full", -1, 101, null],
		"hydration": [{}, 1000],
		"skills": [[], {"flying": 3}, {"repair": 100}, {"repair": "good"}],
		"letters": [{}, [4], [{"id": "nope", "arrived_day": 1}], [{"id": "tax", "arrived_day": "x"}], [{"id": "tax", "arrived_day": 1, "opened": 3}]],
		"scheduled_letters": ["soon", [{"id": "tax"}]],
		"seconds_played": [-5, "long"],
		"road": [{}, [1, 2], [[0.5]], [[0.5, 1.5]], [["x", 0]], range(99).map(func(_i: int) -> Array: return [0, 0])],
	}
	for field: String in wrong:
		for value: Variant in wrong[field]:
			var edited: Dictionary = good.duplicate(true)
			edited[field] = value
			_write("slot_1.json", SaveManager._pack(edited))
			_check("saves: refuses %s = %s" % [field, str(value).left(24)], SaveManager.load_game(1) == SaveManager.Health.DAMAGED)
		var missing: Dictionary = good.duplicate(true)
		missing.erase(field)
		_write("slot_1.json", SaveManager._pack(missing))
		_check("saves: refuses a run without %s" % field, SaveManager.load_game(1) == SaveManager.Health.DAMAGED)

func _test_upkeep_system() -> void:
	GameState.hunger = 100.0
	GameState.hydration = 100.0
	UpkeepSystem.tick_day()
	_check("upkeep: hunger decays on a day tick",
		is_equal_approx(GameState.hunger, 100.0 - UpkeepSystem.HUNGER_DECAY_PER_DAY))
	_check("upkeep: hydration decays on a day tick",
		is_equal_approx(GameState.hydration, 100.0 - UpkeepSystem.HYDRATION_DECAY_PER_DAY))
	_check("upkeep: no modifier penalty while above the low threshold",
		is_equal_approx(UpkeepSystem.get_action_speed_modifier(), 1.0))

	GameState.current_day = 9
	GameState.hunger = 0.0
	GameState.hydration = 50.0
	UpkeepSystem.tick_day()
	_check("upkeep: zero hunger triggers collapse recovery, not death",
		is_equal_approx(GameState.hunger, UpkeepSystem.COLLAPSE_RECOVERY_VALUE)
		and is_equal_approx(GameState.hydration, UpkeepSystem.COLLAPSE_RECOVERY_VALUE))
	var found_clinic_bill: bool = false
	for scheduled: Dictionary in GameState.scheduled_letters:
		if scheduled.get("id", "") == UpkeepSystem.COLLAPSE_LETTER_ID \
				and int(scheduled.get("arrival_day", -1)) == 9 + UpkeepSystem.COLLAPSE_LETTER_DELAY_DAYS:
			found_clinic_bill = true
	_check("upkeep: collapse schedules the clinic bill eleven days out", found_clinic_bill)

func _test_skill_system() -> void:
	GameState.skills = {}
	SkillSystem.increase_level("carpentry", 200)
	_check("skills: level clamps at the trade's soft cap",
		SkillSystem.get_level("carpentry") == SkillSystem.get_cap("carpentry"))
	_check("skills: display name resolves from the data file",
		SkillSystem.get_display_name("carpentry") == "carpentry")
	_hushed(SkillSystem.increase_level.bind("not_a_real_trade", 10))
	_check("skills: an unknown trade id is not recorded",
		not GameState.skills.has("not_a_real_trade"))

func _test_letter_system() -> void:
	GameState.letters = []
	GameState.scheduled_letters = []
	GameState.current_day = 0
	LetterSystem.receive_letter("tax")
	_check("letters: receiving a letter adds it unopened", LetterSystem.get_unopened_count() == 1)
	LetterSystem.open_letter("tax")
	_check("letters: opening a letter clears the unopened count", LetterSystem.get_unopened_count() == 0)

	LetterSystem.schedule_letter("water", 3)
	LetterSystem.deliver_scheduled(0)
	_check("letters: a scheduled letter does not arrive early",
		GameState.letters.size() == 1)
	LetterSystem.deliver_scheduled(3)
	_check("letters: a scheduled letter arrives on its day",
		GameState.letters.size() == 2 and GameState.scheduled_letters.is_empty())

func _test_calendar_system() -> void:
	GameState.current_day = 0
	GameState.hunger = 100.0
	GameState.hydration = 100.0
	CalendarSystem.advance_day()
	_check("calendar: advancing a day increments the day counter", GameState.current_day == 1)
	_check("calendar: advancing a day runs the upkeep tick",
		is_equal_approx(GameState.hunger, 100.0 - UpkeepSystem.HUNGER_DECAY_PER_DAY))

func _test_settings() -> void:
	DirAccess.remove_absolute(SETTINGS)
	Settings.load_file()
	_check("settings: start from the defaults", Settings.on("captions") and not Settings.on("reading_font"))
	Settings.put("master_volume", 0.5)
	_check("settings: volume reaches the sound bus",
		is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master"))), 0.5))
	Settings.put("master_volume", 0.0)
	_check("settings: volume zero mutes", AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")))
	Settings.put("large_text", true)
	Settings.save_file()
	Settings.put("large_text", false)
	Settings.load_file()
	_check("settings: come back from the file", Settings.on("large_text") and Settings.amount("master_volume") == 0.0)

	for junk: String in ["", "{", "[]", "17", "{\"master_volume\": \"loud\", \"captions\": 1, \"text_speed\": -4, \"keys\": [1]}"]:
		var file: FileAccess = FileAccess.open(SETTINGS, FileAccess.WRITE)
		file.store_string(junk)
		file.close()
		Settings.load_file()
		_check("settings: junk falls back to the defaults (%s)" % junk.left(12), Settings.amount("master_volume") == 1.0
			and Settings.on("captions") and Settings.amount("text_speed") == 1.0)
	var half: FileAccess = FileAccess.open(SETTINGS, FileAccess.WRITE)
	half.store_string("{\"captions\": \"no\", \"reduced_motion\": true, \"never_heard_of\": 3}")
	half.close()
	Settings.load_file()
	_check("settings: one bad value does not take the good ones with it", Settings.on("captions") and Settings.on("reduced_motion"))
	DirAccess.remove_absolute(SETTINGS)
	Settings.load_file()

func _test_window() -> void:
	_check("window: three times the picture on a desktop of 1080 lines", Settings.size_for(Vector2(1920, 1032)) == Vector2i(1440, 810))
	_check("window: twice on a small laptop", Settings.size_for(Vector2(1366, 720)) == Vector2i(960, 540))
	var hangs_over: Array[Vector2] = []
	for desktop: Vector2 in [Vector2(800, 560), Vector2(1024, 552), Vector2(1280, 680), Vector2(1440, 852), Vector2(2560, 1392), Vector2(3840, 2100)] as Array[Vector2]:
		var window: Vector2 = Settings.size_for(desktop)
		if window.x > desktop.x * 0.95 or window.y > desktop.y * 0.95:
			hangs_over.append(desktop)
	_check("window: it never hangs over the edge %s" % [hangs_over], hangs_over.is_empty())

func _test_rebinding() -> void:
	Settings.reset_bindings()
	_check("keys: a new key is used", Settings.bind_key("interact", KEY_F) == "" and Settings.first_key("interact") == KEY_F)
	var before: Key = Settings.first_key("pause")
	_check("keys: taking another action's key swaps the two", Settings.bind_key("interact", before) == "pause"
		and Settings.first_key("interact") == before and Settings.first_key("pause") == KEY_F)
	_check("keys: rebinding a key leaves the pad alone", Settings.first_button("interact") == JOY_BUTTON_A)
	Settings.bind_button("interact", JOY_BUTTON_X)
	Settings.save_file()
	Settings.reset_bindings()
	_check("keys: reset puts the old ones back", Settings.first_key("pause") == before and Settings.first_button("interact") == JOY_BUTTON_A)
	Settings.load_file()
	_check("keys: come back from the file", Settings.first_key("pause") == KEY_F and Settings.first_button("interact") == JOY_BUTTON_X)
	var twice: FileAccess = FileAccess.open(SETTINGS, FileAccess.WRITE)
	twice.store_string("{\"keys\": {\"move_up\": %d, \"move_down\": %d, \"interact\": \"x\", \"quit\": 5}}" % [KEY_T, KEY_T])
	twice.close()
	Settings.load_file()
	_check("keys: one key cannot be stored for two actions", Settings.first_key("move_up") == KEY_T and Settings.first_key("move_down") != KEY_T)
	Settings.reset_bindings()

	var e: InputEventKey = InputEventKey.new()
	e.physical_keycode = KEY_E
	e.pressed = true
	_check("keys: e is a spare key for doing things", e.is_action("interact"))
	Settings.bind_key("open_map", KEY_E)
	_check("keys: a spare key can be given away", e.is_action("open_map") and not e.is_action("interact"))
	Settings.save_file()
	Settings.load_file()
	_check("keys: and stays given away", e.is_action("open_map") and not e.is_action("interact"))
	Settings.reset_bindings()

func _test_what_is_printed_on_a_pad() -> void:
	for pad: Array in [["Xbox Series X Controller", "a", "start"], ["DualSense Wireless Controller", "cross", "options"],
			["Nintendo Switch Pro Controller", "b", "plus"], ["", "a", "start"]]:
		Hud.take_pad(pad[0])
		_check("pad: the prompts for '%s'" % pad[0], Hud.pad_name("interact") == pad[1] and Hud.pad_name("pause") == pad[2])

func _test_event_registry() -> void:
	GameState.reset()
	EventRegistry.dispatch("give_item", {"item": "map"})
	_check("events: a given item is there afterwards", GameState.get_flag("has_map") == true)
	EventRegistry.dispatch("trigger_letter", {"letter": "tax"})
	_check("events: a letter really arrives", LetterSystem.get_unopened_count() == 1)
	EventRegistry.dispatch("advance_day", {})
	_check("events: a day really passes", GameState.current_day == 1 and GameState.hunger < 100.0)
	EventRegistry.dispatch("increase_skill", {"trade": "repair", "amount": 2})
	_check("events: a trade gets better", SkillSystem.get_level("repair") == 2)

func _test_footpaths() -> void:
	var house: House = (load("res://src/rooms/house.tscn") as PackedScene).instantiate()
	add_child(house)
	var way: PackedVector2Array = house.ways.between(house.place("by_the_crate"), house.place("kitchen"))
	_check("way: it goes through the frame", way.size() > 1 and way[-1].distance_to(house.place("kitchen")) < 1.0)
	_check("way: not through the wall next to it", Array(way).all(func(at: Vector2) -> bool: return at.y < 141.0 or at.y > 190.0 or (at.x > 206.0 and at.x < 236.0)))
	var beside: Vector2 = house.ways.between(house.place("kitchen"), Vector2(322, 104))[-1]
	_check("way: whoever points at the table is led next to it", not Rect2(284, 94, 76, 26).has_point(beside) and beside.distance_to(Vector2(322, 104)) < 40.0)
	house.front_door(false)
	_check("way: a shut door is a wall", house.ways.between(house.place("hall"), house.place("yard"))[-1].y < 141.0)
	house.front_door(true)
	_check("way: an open one is not", house.ways.between(house.place("hall"), house.place("yard"))[-1].distance_to(house.place("yard")) < 6.0)
	_check("way: the floor is only looked over again when a door moved", house.ways == house.ways)
	house.free()

## real touches, from the window down, because the engine makes the mouse out of them there.
func _test_a_finger() -> void:
	var stage: Stage = (load("res://src/stage/stage.tscn") as PackedScene).instantiate()
	add_child(stage)
	stage.menus.close_all()
	stage.telling = Telling.new()
	var house: House = stage.enter("house", "by_the_crate", 9) as House
	stage.cover.lift()
	house.jack.pace = 110.0

	house.spot("box").open = true
	await _frames(60)
	_check("hud: nobody is told how to walk right away", not stage.hud._is_lost())
	await _frames(80)
	_check("hud: somebody who stands around is", stage.hud._is_lost())
	_tap(stage, house.place("kitchen"))
	await _frames(12)
	_check("finger: he sets out", Steering.way() != Vector2.ZERO)
	_check("finger: without a key being pressed for it", not Input.is_anything_pressed())
	var left: InputEventKey = InputEventKey.new()
	left.physical_keycode = Settings.first_key("move_left")
	left.pressed = true
	_send(left)
	await _frames(3)
	_check("finger: a key takes over from it", Steering.way() == Vector2.LEFT)
	left = left.duplicate()
	left.pressed = false
	_send(left)
	await _frames(3)
	_check("finger: and has the last word", Steering.way() == Vector2.ZERO)
	_tap(stage, house.place("kitchen"))
	await _until_he_stands()
	_check("finger: he gets there", house.jack.position.distance_to(house.place("kitchen")) < 4.0)
	await _frames(140)
	_check("hud: and not again after the first steps", not stage.hud._is_lost())

	var box: Spot = house.spot("box")
	box.optional = true
	_check("hud: what nobody has to do does not shine", stage.hud.goals().is_empty())
	var opened: Array[bool] = [false]
	box.used.connect(func() -> void: opened[0] = true)
	_tap(stage, house.on_screen(box.position))
	await _until_he_stands()
	await _frames(12)
	_check("finger: he goes there and does it all the same", opened[0])

	_finger(stage, house.place("by_the_crate"), true)
	await _frames(12)
	stage.propagate_notification(NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	_check("finger: a window that loses the focus pauses", stage.menus.is_open())
	stage.menus.close_all()
	await _frames(12)
	_check("finger: and forgets the finger", Steering.way() == Vector2.ZERO)
	_finger(stage, house.place("by_the_crate"), false)

	var act: Act = Act.new(Act.How.HOLD, "hold", 0.6)
	var held: Array[bool] = [false]
	act.done.connect(func() -> void: held[0] = true)
	house.add_child(act)
	_finger(stage, Vector2(240, 135), true)
	await _frames(6)
	_finger(stage, Vector2(60, 60), true, 1)
	await _frames(3)
	_finger(stage, Vector2(60, 60), false, 1)
	await _frames(3)
	_check("finger: a second one changes nothing for the first", act.busy)
	await _frames(40)
	_check("finger: held long enough it is done", held[0])
	_finger(stage, Vector2(240, 135), false)

	house.front_door(false)
	var behind_it: Spot = Spot.new()
	behind_it.position = house.place("doorstep")
	behind_it.open = true
	var used: Array[bool] = [false]
	behind_it.used.connect(func() -> void: used[0] = true)
	house.get_node("Spots").add_child(behind_it)
	for nowhere: Vector2 in [behind_it.position, Vector2(30, 40), Vector2(240, 2)]:
		_tap(stage, nowhere)
		await _until_he_stands()
		var stood_at: Vector2 = house.jack.position
		await _frames(30)
		_check("finger: sent to %s, where he cannot go, he stops on the way" % nowhere, Steering.way() == Vector2.ZERO and house.jack.position == stood_at)
	_check("finger: and does nothing there", not used[0])

	_tap(stage, Vector2(478, 2))
	await _frames(6)
	_check("finger: the corner with the two bars pauses", stage.menus.is_open() and get_tree().paused)
	stage.menus.close_all()
	_check("finger: and nothing stays paused after it", not get_tree().paused)

	stage.telling.free()
	stage.telling = null
	stage.free()
	Sound.silence(0.0)

func _tap(stage: Stage, at: Vector2) -> void:
	_finger(stage, at, true)
	_finger(stage, at, false)

func _finger(stage: Stage, at: Vector2, down: bool, which: int = 0) -> void:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.index = which
	event.position = stage.get_window().get_final_transform() * at
	event.pressed = down
	_send(event)

## at once. on a busy machine many steps of the physics can go by before the next event is looked at.
func _send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _frames(count: int) -> void:
	for i: int in range(count):
		await get_tree().physics_frame

func _until_he_stands() -> void:
	await _frames(3)
	for i: int in range(300):
		if Steering.way() == Vector2.ZERO:
			return
		await get_tree().physics_frame

func _test_menus_by_hand() -> void:
	var pressed: Array[int] = []
	var rows: Array[Dictionary] = [Menu.slider_row("volume", "master_volume", 0.1)]
	for i: int in range(1, 12):
		rows.append(Menu.press_row("row %d" % i, func() -> void: pressed.append(i)))
	var menu: Menu = Menu.new()
	add_child(menu)
	menu.size = Vector2(200, menu.row_height() * 5)
	menu.fill(rows)
	var row: Callable = func(i: int) -> Vector2: return Vector2(40, (i + 0.5) * menu.row_height())
	_click(menu, row.call(3), row.call(3))
	_check("menu: a tap presses the row under it, whichever was picked", pressed == [3])
	_click(menu, row.call(4), row.call(1))
	_check("menu: pulling moves the list and presses nothing", pressed == [3] and menu._top == 3)
	_click(menu, row.call(0), row.call(0))
	_check("menu: and what is under the finger then is what counts", pressed == [3, 3])
	menu.fill(rows)
	var bar: Rect2 = menu._bar(0)
	_click(menu, bar.position + Vector2(6, 2), bar.get_center())
	_check("menu: a volume follows the finger along its bar", is_equal_approx(Settings.amount("master_volume"), 0.5))
	_click(menu, row.call(0), row.call(0))
	_check("menu: a tap on the word beside it changes nothing", is_equal_approx(Settings.amount("master_volume"), 0.5))
	Settings.put("master_volume", 1.0)
	menu.free()

func _click(menu: Menu, down: Vector2, up: Vector2) -> void:
	for step: Array in [[down, true], [up, null], [up, false]]:
		var event: InputEventMouse = InputEventMouseMotion.new() if step[1] == null else InputEventMouseButton.new()
		event.position = step[0]
		if event is InputEventMouseButton:
			event.button_index = MOUSE_BUTTON_LEFT
			event.pressed = step[1]
		menu._gui_input(event)

## a click anywhere goes on, so the box has to lie over the whole screen and not only look like it.
func _test_speech_is_under_the_mouse() -> void:
	var box: Speech = Speech.new()
	add_child(box)
	_check("speech: a click anywhere reaches it", box.get_rect() == Rect2(0, 0, 480, 270))
	box.free()

func _test_letters() -> void:
	var wide: Callable = func(letter: String, face: Lettering.Face) -> float: return Lettering.measure(letter, face, 1)
	_check("letters: an i takes less room than an m", wide.call("i", Lettering.Face.SPOKEN) < wide.call("m", Lettering.Face.SPOKEN))
	_check("letters: on a form every letter takes the same", wide.call("i", Lettering.Face.PRINTED) == wide.call("m", Lettering.Face.PRINTED))

## the last page has to have room for something to press.
func _test_every_page_fits() -> void:
	var stage: Stage = (load("res://src/stage/stage.tscn") as PackedScene).instantiate()
	add_child(stage)
	var menus: Menus = stage.menus
	for sizes: Array in [[false, false], [true, false], [false, true], [true, true]]:
		Settings.put("large_text", sizes[0])
		Settings.put("reading_font", sizes[1])
		var crowded: Array[String] = []
		for open: Callable in [menus.open_new_game, menus.open_credits, menus.open_ending, menus.open_saves, menus.open_settings]:
			open.call()
			var page: MenuPage = menus.top()
			while true:
				var words_end: float = page._text.position.y + page._text.height_for(page._text.size.x) if not page._body.is_empty() else 0.0
				if words_end > page.menu.position.y or page.menu.size.y < page.menu.row_height() * mini(page.menu.rows.size(), 3):
					crowded.append("%s, page %d" % [open.get_method(), page._page])
				if page._page >= page._pages.size() - 1:
					break
				page._turn_over()
			menus.close()
		_check("pages: everything fits%s%s %s" % [", large" if sizes[0] else "", ", plain" if sizes[1] else "", crowded], crowded.is_empty())
	await get_tree().process_frame
	Settings.put("large_text", false)
	Settings.put("reading_font", false)
	stage.free()
	Sound.silence(0.0)

func _test_a_name_fits_on_its_sheet() -> void:
	var sheet: Naming = Naming.new(load("res://assets/sprites/cats/kit_ginger.tres"))
	add_child(sheet)
	var face: Lettering.Face = Lettering.Face.SPOKEN
	for sizes: Array in [[false, false], [true, false], [false, true], [true, true]]:
		Settings.put("large_text", sizes[0])
		Settings.put("reading_font", sizes[1])
		var paper: Rect2 = Naming._layout()["sheet"]
		var faults: Array[String] = []
		for i: int in range(Naming.LETTERS.length() + Naming.EXTRA.size()):
			var word: String = Naming.LETTERS[i] if i < Naming.LETTERS.length() else Naming.EXTRA[i - Naming.LETTERS.length()]
			var room: Vector2 = sheet._cell(i).size - Vector2(Lettering.measure(word, face), Lettering.line_height(face))
			if minf(room.x, room.y) < 0.0 or not paper.encloses(sheet._cell(i)):
				faults.append(word)
		sheet.typed = "w".repeat(GameState.MAX_TOKEN_LENGTH)
		if Lettering.measure(sheet.typed, face, sheet._name_scale()) > Naming._layout()["line"].size.x - 4:
			faults.append("a long name")
		if not Rect2(0, 0, 480, 270).encloses(paper):
			faults.append("the sheet itself")
		_check("names: there is room on the sheet%s%s %s" % [", large" if sizes[0] else "", ", plain" if sizes[1] else "", faults], faults.is_empty())
	Settings.put("large_text", false)
	Settings.put("reading_font", false)
	sheet.free()

## what is said in the house, with both of them in the kitchen while it is being said.
func _test_words_stand_beside_the_picture() -> void:
	var stage: Stage = (load("res://src/stage/stage.tscn") as PackedScene).instantiate()
	add_child(stage)
	stage.enter("house", "in_the_room", 9)
	for large: bool in [false, true]:
		Settings.put("large_text", large)
		var faults: Array[String] = []
		for file: String in DirAccess.get_files_at("res://data/dialogue/ch0"):
			for node: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue/ch0/" + file))["nodes"]:
				if not node["type"] in ["say", "think"]:
					continue
				var box: Speech = stage.open_box()
				box._node = node
				box._text.text = node["text"]
				var said: Rect2 = box.frame()
				var caption: Rect2 = stage.hud.caption_frame(["(two people shouting, two walls away)", "(it goes quiet)"] as Array[String])
				box.free()
				if not Rect2(0, 0, 480, 270).encloses(said.merge(caption)):
					faults.append("off the screen: " + node["text"])
				if caption.intersects(said):
					faults.append("over a caption: " + node["text"])
				if not large and said.intersects(Rect2(176, 8, 288, 130)):
					faults.append("over the kitchen: " + node["text"])
		_check("speech: it stands where nothing is lost, %s text %s" % ["large" if large else "small", faults], faults.is_empty())
	Settings.put("large_text", false)
	stage.free()
	Sound.silence(0.0)

## a picture that is only loaded while it is being drawn is gone before it reaches the screen, and a white
## sheet comes up in its place.
func _test_what_is_unfolded_stays() -> void:
	for thing: String in ["photograph", "paper"]:
		var box: Keepsakes = Keepsakes.new([thing] as Array[String])
		add_child(box)
		box.look_at_picked()
		for frame: int in range(3):
			await get_tree().process_frame
		_check("box: the %s is still there once it is drawn" % thing, ResourceLoader.has_cached(Keepsakes.ART + thing + "_big.png"))
		box.free()

func _test_sounds() -> void:
	var list: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Sound.LIST))
	var faults: Array[String] = []
	for sound: String in list:
		var entry: Dictionary = list[sound]
		if entry["files"].is_empty() or not entry["files"].all(func(file: String) -> bool: return ResourceLoader.exists(Sound.FILES + file)):
			faults.append(sound)
		if AudioServer.get_bus_index(entry.get("bus", "SFX")) < 0 or absf(entry["db"]) > 40.0:
			faults.append(sound)
	_check("sounds: every one has its files, its bus and a sane level %s" % [faults], faults.is_empty())
	faults.clear()
	for sound: String in list:
		for file: String in list[sound]["files"]:
			if not _begins_softly(file):
				faults.append(file)
	_check("sounds: none begins with a click %s" % [faults], faults.is_empty())

	for sound: String in ["voices", "mosquitoes", "greeting", "purr", "first", "snow_wind", "all_of_it", "rain", "rain_on_a_roof", "stirring", "crying", "small_purr", "door"]:
		_check("sounds: %s can be read" % sound, not list[sound].get("caption", "").is_empty())

	var read: Array[String] = []
	Sound.heard.connect(func(caption: String) -> void: read.append(caption))
	Sound.around(["warehouse", "rain_on_a_roof"], 0.0)
	Sound.around(["warehouse", "rain_on_a_roof"], 0.0)
	Sound.play("board")
	_check("sounds: a place is described once, and only what matters is", read == ["rain on the roof"])
	Sound.around(["lake_day"], 0.0)
	Sound.also("purr", 0.0)
	Sound.bed("title", 0.0)
	_check("sounds: a new place takes the old one's away", Sound._beds.keys() == ["lake_day", "purr", "title"])
	Sound.during("motor", true)
	Sound.during("motor", true)
	Sound.during("motor", false)
	Sound.during("motor", false)
	Sound.around([], 0.0)
	_check("sounds: what does not belong to a place stays", Sound._beds.keys() == ["title"])
	Sound.silence(0.0)
	_check("sounds: silence is silence", Sound._beds.is_empty())

## the first half millisecond of the file itself. loops are left out, they are always faded in.
func _begins_softly(file: String) -> bool:
	if (load(Sound.FILES + file) as AudioStreamWAV).loop_mode != AudioStreamWAV.LOOP_DISABLED:
		return true
	var wav: FileAccess = FileAccess.open(Sound.FILES + file, FileAccess.READ)
	wav.seek(44)
	for i: int in range(12):
		if absi(wrapi(wav.get_16(), -32768, 32768)) > 6500:
			return false
	return true

## asks the mixer what comes out in the end. a slider that only moves a number, or a sound on the wrong
## bus, would pass every other check here.
func _test_volumes_are_heard() -> void:
	DirAccess.remove_absolute(SETTINGS)
	Settings.load_file()
	Settings.put("music_volume", 1.0)
	Sound.bed("all_of_it", 0.0)
	await _expect_sound("music is heard", true)
	Settings.put("music_volume", 0.0)
	await _expect_sound("music at zero is silent", false)
	Sound.bed("rain", 0.0)
	await _expect_sound("and leaves the sounds alone", true)
	Settings.put("master_volume", 0.0)
	await _expect_sound("everything at zero is silent", false)
	Settings.put("master_volume", 1.0)
	Settings.put("sfx_volume", 0.0)
	await _expect_sound("sounds at zero are silent", false)
	Settings.put("music_volume", 1.0)
	await _expect_sound("and leave the music alone", true)
	Sound.silence(0.0)
	await _expect_sound("silence is really silent", false)
	Settings.put("sfx_volume", 1.0)
	get_tree().paused = true
	Sound.bed("rain", 0.0)
	Sound.hush("rain", 60.0)
	Sound.play("first")
	await _expect_sound("what nobody holds on to any more is heard", true)
	Sound.silence(0.05)
	await _expect_sound("and a cut ends it, even in a pause", false)
	get_tree().paused = false
	var tone: AudioStreamPlayer = _steady_tone()
	var full: float = await _loudest()
	Settings.put("master_volume", 0.25)
	var quarter: float = await _loudest()
	_check("volume: a quarter is 12 db less (%.1f, %.1f)" % [full, quarter], absf(full - quarter - 12.0) < 0.5)
	tone.free()
	Settings.load_file()

func _expect_sound(what: String, some: bool) -> void:
	var loud: float = await _loudest()
	var right: bool = loud > -50.0 if some else loud < -100.0
	_check("volume: %s (%.1f db%s)" % [what, loud, "" if right else ", " + _still_on()], right)

## what the mixer has right now, for a silence that is none.
func _still_on() -> String:
	var found: Array[String] = ["now %.1f" % AudioServer.get_bus_peak_volume_left_db(AudioServer.get_bus_index("Master"), 0)]
	if get_tree().paused:
		found.append("paused")
	for player: AudioStreamPlayer in get_tree().root.find_children("*", "AudioStreamPlayer", true, false):
		if player.playing:
			found.append("%s on %s, %.0f db, at %.1f s" % [player.stream.resource_path.get_file(), player.bus, player.volume_db, player.get_playback_position()])
	return ", ".join(found)

## equally loud in every buffer. rain is not, and a busy machine misses some of them.
func _steady_tone() -> AudioStreamPlayer:
	var wave: PackedByteArray = []
	for i: int in range(64):
		wave.append(64 if i < 32 else 192)
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.data = wave
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = wave.size()
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.stream = stream
	player.bus = "SFX"
	add_child(player)
	player.play()
	return player

## how loud the next second gets. the mixer goes by the real clock, so this does too: with --fixed-fps a
## second of the game is over before anything has been mixed.
func _loudest() -> float:
	var top: float = -200.0
	var started: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() < started + 1250:
		await get_tree().process_frame
		# the first moments were mixed before the question was asked
		if Time.get_ticks_msec() > started + 250:
			top = maxf(top, AudioServer.get_bus_peak_volume_left_db(AudioServer.get_bus_index("Master"), 0))
	return top
