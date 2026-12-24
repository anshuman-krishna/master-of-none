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
	_test_map_system()
	_test_settings()
	_test_rebinding()
	_test_event_registry()
	_test_sounds()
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
			var beat: Beat = (entry["script"] as GDScript).new()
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
	_check("saves: no slot, no write", not SaveManager.save_game())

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
		"an edited number": good.replace("61.5", "99.5"),
		"no checksum": good.replace("\"check\"", "\"chock\""),
		"an old layout": "{\"save_version\": 1, \"game_state\": {}}",
		"a run that is a word": "{\"version\": 2, \"check\": \"\", \"run\": \"no\"}",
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
	SaveManager.erase(1)

## a correct checksum is not enough: these are files somebody signed again after editing them.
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
		"map_stage": [-1, "two"],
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

	var collapsed: Array = [false]
	EventBus.player_collapsed.connect(func() -> void: collapsed[0] = true)
	GameState.current_day = 9
	GameState.hunger = 0.0
	GameState.hydration = 50.0
	UpkeepSystem.tick_day()
	_check("upkeep: zero hunger triggers collapse recovery, not death",
		is_equal_approx(GameState.hunger, UpkeepSystem.COLLAPSE_RECOVERY_VALUE)
		and is_equal_approx(GameState.hydration, UpkeepSystem.COLLAPSE_RECOVERY_VALUE))
	_check("upkeep: collapse fires player_collapsed", collapsed[0])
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
	_check("skills: is_at_cap reports true at the cap", SkillSystem.is_at_cap("carpentry"))
	_check("skills: display name resolves from the data file",
		SkillSystem.get_display_name("carpentry") == "carpentry")
	SkillSystem.increase_level("not_a_real_trade", 10)
	_check("skills: an unknown trade id is not silently recorded",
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
		LetterSystem.get_stack().size() == 1)
	LetterSystem.deliver_scheduled(3)
	_check("letters: a scheduled letter arrives on its day",
		LetterSystem.get_stack().size() == 2 and GameState.scheduled_letters.is_empty())

func _test_calendar_system() -> void:
	GameState.current_day = 0
	GameState.hunger = 100.0
	GameState.hydration = 100.0
	CalendarSystem.advance_day()
	_check("calendar: advancing a day increments the day counter", GameState.current_day == 1)
	_check("calendar: advancing a day runs the upkeep tick",
		is_equal_approx(GameState.hunger, 100.0 - UpkeepSystem.HUNGER_DECAY_PER_DAY))

	CalendarSystem.schedule_event(7, "some_future_beat")
	_check("calendar: a scheduled event is returned on its day",
		CalendarSystem.get_events_for_day(7).has("some_future_beat"))
	_check("calendar: no events on a day nothing was scheduled for",
		CalendarSystem.get_events_for_day(3).is_empty())

func _test_map_system() -> void:
	GameState.current_chapter = 0
	_check("map: home corner refuses before chapter 5", not MapSystem.try_open_home_corner())
	GameState.current_chapter = 5
	_check("map: home corner opens at chapter 5", MapSystem.try_open_home_corner())

	GameState.map_stage = 0
	for _i in range(5):
		MapSystem.advance_stage()
	_check("map: stage clamps at MAX_STAGE", GameState.map_stage == MapSystem.MAX_STAGE)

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

func _test_event_registry() -> void:
	GameState.flags = {}
	EventRegistry.dispatch("give_item", {"item": "map"})
	_check("event registry: give_item sets the expected flag", GameState.get_flag("has_item_map") == true)

	var received_letter: Array = [""]
	EventBus.letter_received.connect(func(letter_id: String) -> void: received_letter[0] = letter_id)
	EventRegistry.dispatch("trigger_letter", {"letter": "tax"})
	_check("event registry: trigger_letter fires letter_received", received_letter[0] == "tax")

	var advanced_to: Array = [-1]
	EventBus.day_advanced.connect(func(day: int) -> void: advanced_to[0] = day)
	EventRegistry.dispatch("advance_day", {"day": 5})
	_check("event registry: advance_day fires day_advanced with its argument", advanced_to[0] == 5)

	EventRegistry.dispatch("not_a_registered_event", {})
	_check("event registry: an unregistered event does not crash the dispatcher", true)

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
	_check("volume: music is heard", await _loudest() > -50.0)
	Settings.put("music_volume", 0.0)
	_check("volume: music at zero is silent", await _loudest() < -100.0)
	Sound.bed("rain", 0.0)
	var full: float = await _loudest()
	_check("volume: and leaves the sounds alone", full > -50.0)
	Settings.put("master_volume", 0.25)
	var quarter: float = await _loudest()
	_check("volume: a quarter is about 12 db less (%.1f)" % (full - quarter), absf(full - quarter - 12.0) < 4.0)
	Settings.put("master_volume", 0.0)
	_check("volume: everything at zero is silent", await _loudest() < -100.0)
	Settings.put("master_volume", 1.0)
	Settings.put("sfx_volume", 0.0)
	_check("volume: sounds at zero are silent", await _loudest() < -100.0)
	Settings.put("music_volume", 1.0)
	_check("volume: and leave the music alone", await _loudest() > -50.0)
	Sound.silence(0.0)
	Settings.load_file()

func _loudest() -> float:
	# the mixer is a little ahead, and what it had already mixed is not what is being asked about
	await get_tree().create_timer(0.25).timeout
	var top: float = -200.0
	for i: int in range(20):
		await get_tree().create_timer(0.05).timeout
		top = maxf(top, AudioServer.get_bus_peak_volume_left_db(AudioServer.get_bus_index("Master"), 0))
	return top
