class_name Menus
extends CanvasLayer
## every page that is not the game itself. only the page on top listens to the player.

signal answered(yes: bool)

const CREDITS: String = "master of none\nchapter zero, still water\n\nmade with godot engine, which is free and open source. its licence and those of the parts it is built from are at godotengine.org/license."

var stage: Stage

var _open: Array[Control] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func is_open() -> bool:
	return not _open.is_empty()

func top() -> Control:
	return null if _open.is_empty() else _open.back()

func close_all() -> void:
	while is_open():
		close()

func close() -> void:
	var page: Control = _open.pop_back()
	remove_child(page)
	page.queue_free()
	if is_open():
		top().show()
	elif stage.telling != null:
		get_tree().paused = false

func _show(page: Control) -> void:
	if is_open():
		top().hide()
	_open.append(page)
	add_child(page)

func open_title() -> void:
	close_all()
	_show(TitlePage.new(self))

func open_pause() -> void:
	if is_open():
		return
	get_tree().paused = true
	var rows: Array[Dictionary] = [Menu.press_row("go on", close)]
	if GameState.get_flag("has_map"):
		rows.append(Menu.press_row("look at the map", open_map))
	rows.append(Menu.press_row("settings", open_settings))
	if stage.telling.beat != null and stage.telling.beat.hard:
		rows.append(Menu.press_row("skip this scene", func() -> void:
			close()
			stage.telling.skip()))
	rows.append(Menu.press_row("back to the title", stage.to_title))
	_show(MenuPage.new("paused", "", rows, close))

func open_map() -> void:
	get_tree().paused = true
	_show(MapSheet.new(close))

func open_settings() -> void:
	var shut: Callable = func() -> void:
		Settings.save_file()
		close()
	var rows: Array[Dictionary] = [
		Menu.slider_row("volume", "master_volume", 0.1),
		Menu.slider_row("music", "music_volume", 0.1),
		Menu.slider_row("sounds", "sfx_volume", 0.1),
		Menu.switch_row("captions for sounds", "captions"),
		Menu.slider_row("text speed", "text_speed", 0.25),
		Menu.switch_row("larger text", "large_text"),
		Menu.switch_row("plain reading font", "reading_font"),
		Menu.switch_row("less movement on screen", "reduced_motion"),
		Menu.switch_row("press once instead of holding", "tap_instead_of_hold"),
		Menu.switch_row("ask before hard scenes", "ask_before_hard_scenes"),
		Menu.switch_row("full screen", "fullscreen"),
	]
	if Hud.hands != Hud.Hands.FINGER:
		rows.append(Menu.press_row("keys and buttons", open_keys))
		rows.append(Menu.switch_row("only whole pixels", "whole_pixels"))
	rows.append(Menu.press_row("done", shut))
	_show(MenuPage.new("settings", "", rows, shut, 250.0))

func open_keys() -> void:
	var page: KeysPage = KeysPage.new()
	page.closed.connect(close)
	_show(page)

func open_new_game() -> void:
	_show(MenuPage.new("before you start",
		"this is a quiet story about a child in a house where nobody listens. it holds parents who shout, neglect, and the death of animals. none of it is shown: it is a voice through a wall, or something far away.\n"
		+ "the hardest scenes ask first. you can skip them, there or from the pause menu, and still follow the rest.",
		[
			Menu.press_row("go on", open_who),
			Menu.switch_row("ask before hard scenes", "ask_before_hard_scenes"),
			Menu.press_row("not now", close),
		] as Array[Dictionary], close, 250.0))

func open_who() -> void:
	var page: WhoPage = WhoPage.new()
	page.backed_out.connect(close)
	page.chosen.connect(_on_who_chosen)
	_show(page)

func open_saves() -> void:
	var rows: Array[Dictionary] = []
	for slot: int in range(1, SaveManager.SLOTS + 1):
		rows.append({"text": describe(slot), "press": _open_slot.bind(slot)})
	rows.append(Menu.press_row("back", close))
	_show(MenuPage.new("saves", "", rows, close))

func open_ending() -> void:
	close_all()
	_show(MenuPage.new("still water", "chapter zero ends here.", [
		Menu.press_row("who made this", open_credits),
		Menu.press_row("back to the title", stage.to_title),
	] as Array[Dictionary], stage.to_title))

func open_credits() -> void:
	_show(MenuPage.new("", CREDITS, [Menu.press_row("back", close)] as Array[Dictionary], close))

## asks whether to play a hard scene. true is play.
func ask_about_next() -> bool:
	var answer: Callable = func(yes: bool) -> void:
		close()
		answered.emit(yes)
	_show(MenuPage.new("", "the next part is hard to sit through. nothing is shown.\nif you skip it, you will read in one or two lines what happened.", [
		Menu.press_row("play it", answer.bind(true)),
		Menu.press_row("skip it", answer.bind(false)),
	] as Array[Dictionary]))
	return await answered

func describe(slot: int) -> String:
	var found: Dictionary = SaveManager.look(slot)
	match found["health"]:
		SaveManager.Health.EMPTY:
			return "%d  nothing yet" % slot
		SaveManager.Health.DAMAGED:
			return "%d  damaged" % slot
		SaveManager.Health.NEWER:
			return "%d  from a later version" % slot
	var run: Dictionary = found["run"]
	var minutes: int = int(run["seconds_played"]) / 60
	var where: String = "finished" if run["beat"].is_empty() else "age %s" % Chapter.age_at(run["beat"])
	return "%d  %s, %d:%02d" % [slot, where, minutes / 60, minutes % 60]

func resume(slot: int) -> void:
	if SaveManager.load_game(slot) in [SaveManager.Health.GOOD, SaveManager.Health.RESTORED]:
		stage.go_on()

func _open_slot(slot: int) -> void:
	var found: Dictionary = SaveManager.look(slot)
	var body: String = ""
	var rows: Array[Dictionary] = []
	match found["health"]:
		SaveManager.Health.EMPTY:
			return
		SaveManager.Health.GOOD, SaveManager.Health.RESTORED:
			if found["health"] == SaveManager.Health.RESTORED:
				body = "the newest file of this save was damaged. the one from just before it is whole.\n"
			if found["run"]["beat"].is_empty():
				body += "this one has reached the end of chapter zero."
			else:
				rows.append(Menu.press_row("go on from here", resume.bind(slot)))
		SaveManager.Health.DAMAGED:
			body = "this file is damaged, or was changed into something that cannot be played. it is left where it is, in the saves folder."
		SaveManager.Health.NEWER:
			body = "a later version of the game wrote this. update the game to go on from it."
	rows.append(Menu.press_row("forget this save", _confirm_forget.bind(slot)))
	rows.append(Menu.press_row("back", close))
	_show(MenuPage.new(describe(slot), body, rows, close))

func _confirm_forget(slot: int) -> void:
	_show(MenuPage.new("", "forget it for good?", [
		Menu.press_row("no", close),
		Menu.press_row("yes", func() -> void:
			SaveManager.erase(slot)
			open_title()
			open_saves()),
	] as Array[Dictionary], close))

func _on_who_chosen(pronoun: GameState.Pronoun) -> void:
	for slot: int in range(1, SaveManager.SLOTS + 1):
		if SaveManager.look(slot)["health"] == SaveManager.Health.EMPTY:
			stage.begin(pronoun, slot)
			return
	var rows: Array[Dictionary] = []
	for slot: int in range(1, SaveManager.SLOTS + 1):
		rows.append(Menu.press_row(describe(slot), stage.begin.bind(pronoun, slot)))
	rows.append(Menu.press_row("back", close))
	_show(MenuPage.new("", "all three saves are used. which one should make room?", rows, close))
