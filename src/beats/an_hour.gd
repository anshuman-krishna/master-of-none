extends Beat
## he drives it across the kitchen for the better part of an hour, in the same room as both of them.

const FAR_ENOUGH: float = 2300.0

func play() -> void:
	var house: House = enter("house", "in_the_frame") as House
	house.mood("day")
	house.bring_parents("head_of_table", "read", "down", "sink", "busy", "up")
	house.jack.free = false
	house.jack.face(house.place("kitchen"))
	house.jack.act("sit")
	var jeep: ToyJeep = ToyJeep.new()
	jeep.position = house.place("kitchen")
	house.actors.add_child(jeep)
	await stage.cover.open(1.0)
	var spoke: Array[bool] = [false]
	await Act.steer(self, "drive", ["move_left", "move_right", "move_up", "move_down"], func(act: Act) -> void:
		act.here = house.on_screen(jeep.position)
		act.progress = minf(jeep.driven / FAR_ENOUGH, 1.0)
		house.between("day", "evening", act.progress)
		if act.progress > 0.2 and not spoke[0]:
			spoke[0] = true
			stage.say("c0_jeep_kitchen", true))
	jeep.driving = false
	await wait(2.0)
	await stage.cover.shut(1.6)

func settle() -> void:
	GameState.set_flag("c0_jeep_kitchen_seen", true)
