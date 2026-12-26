class_name Stage
extends Node
## the root of the game: a small screen the world is drawn on, black over that, then prompts, speech
## and menus.

const ROOMS: String = "res://src/rooms/%s.tscn"

var room: Room
var telling: Telling

var _close_up: Node2D

@onready var world: SubViewportContainer = $World
@onready var view: SubViewport = $World/View
@onready var cover: Cover = $Cover/Black
@onready var hud: Hud = $Hud/Hud
@onready var speech: CanvasLayer = $Speech
@onready var menus: Menus = $Menus

func _ready() -> void:
	hud.stage = self
	menus.stage = self
	($Pointer as Pointer).stage = self
	($Hud/Pause as PauseButton).stage = self
	get_tree().auto_accept_quit = false
	to_title()

func _process(_delta: float) -> void:
	if room != null:
		(world.material as ShaderMaterial).set_shader_parameter("pattern_offset", room.top_left())

func _unhandled_input(event: InputEvent) -> void:
	if telling == null:
		return
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		menus.open_pause()
	elif event.is_action_pressed("open_map") and GameState.get_flag("has_map"):
		get_viewport().set_input_as_handled()
		menus.open_map()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		leave()
	elif what == NOTIFICATION_WM_WINDOW_FOCUS_OUT and telling != null and not menus.is_open():
		menus.open_pause()

func to_title() -> void:
	_leave_chapter()
	var shore: Shore = enter("shore", "by_the_window", 9) as Shore
	shore.jack.free = false
	shore.jack.hide()
	shore.mood("night")
	# dark once somebody has seen the chapter to its end
	shore.light_his_window(not SaveManager.any_finished())
	Sound.also("title", 3.0)
	cover.lift()
	menus.open_title()

func leave() -> void:
	_leave_chapter()
	menus.close_all()
	cover.cut()
	await Sound.fall_silent()
	get_tree().quit()

func begin(pronoun: GameState.Pronoun, slot: int) -> void:
	GameState.reset()
	GameState.set_pronoun(pronoun)
	SaveManager.slot = slot
	SaveManager.erase(slot)
	go_on()

## from wherever GameState says the player is.
func go_on() -> void:
	_leave_chapter()
	menus.close_all()
	cover.cut()
	telling = Telling.new()
	telling.stage = self
	telling.finished.connect(_on_finished)
	add_child(telling)
	telling.tell(GameState.beat)

func enter(room_name: String, at: String, age: int) -> Room:
	leave_room()
	room = (load(ROOMS % room_name) as PackedScene).instantiate()
	view.add_child(room)
	room.put_jack(at, age)
	return room

func leave_room() -> void:
	put_away()
	if room != null:
		view.remove_child(room)
		room.queue_free()
		room = null

## something looked at so closely that the room is gone while it lasts.
func look_closely(what: Node2D) -> void:
	put_away()
	_close_up = what
	if room != null:
		room.hide()
		room.process_mode = Node.PROCESS_MODE_DISABLED
	view.add_child(what)

func put_away() -> void:
	if _close_up != null:
		view.remove_child(_close_up)
		_close_up.queue_free()
		_close_up = null
	if room != null:
		room.show()
		room.process_mode = Node.PROCESS_MODE_INHERIT

func say(id: String, flows: bool = false) -> void:
	var box: Speech = open_box(flows)
	await box.play(id)
	box.queue_free()

func open_box(flows: bool = false) -> Speech:
	var box: Speech = Speech.new()
	box.flows = flows
	if _close_up == null and room != null:
		box.place = room.words
		# while his legs are free the floor has to stay in sight
		box.on_top = room.jack != null and (flows or room.on_screen(room.jack.position).y > 150.0)
	speech.add_child(box)
	return box

## how much of the screen speech is covering.
func covered() -> Rect2:
	for box: Node in speech.get_children():
		if box is Speech:
			return (box as Speech).frame()
	return Rect2()

## the list of trades, with one of them pointed out.
func show_trades(trade: String) -> void:
	var sheet: TradesSheet = TradesSheet.new(trade)
	speech.add_child(sheet)
	await Act.tap(sheet, "")
	sheet.queue_free()

## in a room, in sight, and his legs are the player's.
func on_foot() -> bool:
	return room != null and _close_up == null and room.jack != null and room.jack.free and not cover.is_shut()

func free_hands(value: bool) -> void:
	if room != null and room.jack != null:
		room.jack.free = value

func clear() -> void:
	for box: Node in speech.get_children():
		speech.remove_child(box)
		box.queue_free()
	hud.clear()
	leave_room()

func _leave_chapter() -> void:
	if telling != null:
		telling.queue_free()
		remove_child(telling)
		telling = null
	clear()
	cover.clear()
	Sound.silence(0.4)
	get_tree().paused = false

func _on_finished() -> void:
	GameState.beat = ""
	SaveManager.save_game()
	_leave_chapter()
	cover.cut()
	Sound.bed("the_end", 0.0)
	menus.open_ending()
