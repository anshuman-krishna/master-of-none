extends Beat
## the same kitchen, the same sentence, and this time an answer.

func play() -> void:
	var house: House = enter("house", "hall") as House
	house.mood("evening")
	house.bring_parents("head_of_table", "read", "down", "sink", "busy", "up")
	house.jack.free = false
	house.jack.face(house.place("by_the_table"))
	await stage.cover.open(1.4)
	house.jack.free = true
	await reach("by_the_table", 20.0)
	await say("c0_evening_door")
	stage.free_hands(false)
	var box: Speech = stage.open_box()
	await box.fill("c0_evening_answer", 4.0)
	box.queue_free()
	house.mother.pose = "idle"
	Sound.hush("dishes", 0.2)
	await wait(2.4)
	await say("c0_evening")
	await wait(0.6)
	house.mother.facing = "up"
	await wait(1.6)
	await stage.cover.shut(2.0)
	await wait(0.8)
