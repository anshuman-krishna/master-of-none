extends Beat
## past the two of them, who do not look up. there is one door in this house he can close.

func play() -> void:
	var house: House = enter("house", "in_the_room") as House
	house.mood("night")
	house.bring_parents("head_of_table", "read", "down", "sink", "busy", "up")
	house.jack.dress(16, true)
	house.take_blanket()
	house.bundle(true)
	house.hushed = true
	await stage.cover.open(1.6)
	await use(["front_door"])
	house.front_door(true)
	await reach("doorstep", 8.0)
	await use(["shut_it"])
	house.front_door(false)
	house.mood("dark")
	Sound.play("door")
	await wait(3.0)
	await reach("by_the_step", 10.0)
	stage.free_hands(false)
	house.jack.face(house.jack.position + Vector2.DOWN)
	house.jack.act("tend")
	await wait(1.4)
	house.bundle(false)
	house.jack.carrying = "blanket"
	house.jack.act("idle")
	await wait(0.8)
	stage.free_hands(true)
	await reach("yard", 20.0)
	await stage.cover.shut(0.8)

func settle() -> void:
	GameState.set_flag("corner_folded", true)
