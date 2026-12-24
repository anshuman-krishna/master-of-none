extends Beat
## he brings her home and asks.

func play() -> void:
	var house: House = enter("house", "hall") as House
	house.mood("day")
	house.front_door(true)
	house.bring_parents("head_of_table", "read", "down", "sink", "busy", "up")
	house.jack.carrying = "cat"
	Sound.also("purr")
	house.jack.face(house.place("by_the_table"))
	await stage.cover.open(1.2)
	await use(["parents"])
	await say("c0_asking")
	await use(["front_door"])
	Sound.hush("purr", 0.6)
	await say("c0_asking_door")
	await stage.cover.shut(1.0)

func settle() -> void:
	GameState.set_flag("asked_once", true)
