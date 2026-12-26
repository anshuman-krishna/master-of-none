class_name Beat
extends Node
## one stretch of the chapter. the game is saved before each, and each sets its own room up from the
## saved state alone, so any of them can be the first thing somebody sees after a break.

var stage: Stage
var age: int = 9
## hard to sit through. the player is asked first, or can leave from the pause menu.
var hard: bool = false
## for whoever skips it: what they need to know to follow the rest, and nothing more.
var summary: String = ""

func play() -> void:
	pass

## what is true afterwards, played or skipped.
func settle() -> void:
	pass

func enter(room_name: String, at: String) -> Room:
	return stage.enter(room_name, at, age)

func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout

func say(id: String) -> void:
	stage.free_hands(false)
	await stage.say(id)
	stage.free_hands(true)

func card(text: String, seconds: float = 0.0) -> void:
	stage.cover.cut()
	await stage.cover.write(text, seconds)

## opens spots and waits until each has been used, in any order.
func use(names: Array, each: Callable = Callable()) -> void:
	var left: Array = names.duplicate()
	for spot_name: String in names:
		var spot: Spot = stage.room.spot(spot_name)
		spot.optional = false
		spot.open = true
		spot.used.connect(func() -> void:
			left.erase(spot_name)
			if each.is_valid():
				each.call(spot_name),
			CONNECT_ONE_SHOT)
	while not left.is_empty():
		await get_tree().process_frame

## opens something that can be done and does not have to be. nobody waits for it.
func allow(spot_name: String, each: Callable) -> void:
	var spot: Spot = stage.room.spot(spot_name)
	spot.optional = true
	spot.open = true
	spot.used.connect(each, CONNECT_ONE_SHOT)

## waits until jack is near enough to a place.
func reach(place_name: String, within: float = 14.0) -> void:
	stage.hud.glint(stage.room.place(place_name))
	while stage.room.jack.position.distance_to(stage.room.place(place_name)) > within:
		await get_tree().process_frame
	stage.hud.glint(Vector2.INF)
