extends Beat
## he is losing an argument in a room he cannot close.

var _still_at_it: bool = true

func _init() -> void:
	hard = true
	summary = "they were found. {they} was told no again. {their} father carried the box out of the house. the cat went after it."

func play() -> void:
	var house: House = enter("house", "by_the_table") as House
	house.mood("day")
	house.bring_parents("stove", "idle", "right", "hall", "idle", "left")
	house.father.position = house.place("kitchen") + Vector2(24, -24)
	house.father.pose = "idle"
	house.carton(true)
	var cat: Actor = house.add_actor("res://assets/sprites/cats/cat.tres", house.place("beside_the_carton"), "up", "sit")
	house.jack.free = false
	house.jack.face(house.father.position)
	await stage.cover.open(0.8)
	await say("c0_in_the_frame")
	_after_him()
	await reach("light", 22.0)
	house.father.go_along([house.place("kitchen"), house.place("in_the_frame") + Vector2(-6, -14)], 40.0)
	house.mother.go_along([house.place("kitchen") + Vector2(30, 0), house.place("kitchen") + Vector2(16, 6)], 36.0)
	while _still_at_it:
		await get_tree().process_frame
	await use(["frame"])
	stage.free_hands(false)
	var box: Speech = stage.open_box()
	await box.cut_off("c0_in_the_frame_cut", 15, 3.2)
	box.queue_free()
	await say("c0_in_the_frame_end")
	stage.free_hands(false)
	house.father.go_along([house.place("in_the_frame") + Vector2(0, 26), house.place("by_the_bed")], 46.0)
	await house.father.arrived
	Sound.play("sliding")
	house.carton(false)
	house.father.go_along([house.place("light") + Vector2(20, 0), house.place("in_the_frame"), house.place("kitchen"), house.place("hall")], 44.0, "carry", "carry")
	house.mother.facing = "up"
	cat.face(house.father.position)
	await wait(1.0)
	cat.go_along([house.place("light") + Vector2(16, 6), house.place("in_the_frame"), house.place("kitchen"), house.place("hall")], 46.0, "walk", "look")
	await house.father.arrived
	stage.cover.cut()
	Sound.silence(0.05)
	await wait(1.6)

## it does not stop because he has left the kitchen.
func _after_him() -> void:
	await stage.say("c0_in_the_frame_after", true)
	_still_at_it = false
