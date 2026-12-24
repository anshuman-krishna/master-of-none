extends Beat
## the box under the bed again. there is room in his pockets for three things.

const ROOM_FOR: int = 3
const INSIDE: Array[String] = ["pen", "photograph", "jeep", "line", "tin"]

func play() -> void:
	var house: House = enter("house", "by_the_bed") as House
	house.mood("dark")
	house.jack.dress(16, true)
	await stage.cover.open(1.6)
	await use(["box"])
	var box: Keepsakes = Keepsakes.new(INSIDE)
	stage.look_closely(box)
	while box.taken.size() < ROOM_FOR:
		var thing: String = await box.touch("take it")
		if not box.taken.has(thing):
			box.taken.append(thing)
			box.queue_redraw()
	for thing: String in INSIDE:
		GameState.set_flag("took_" + thing, box.taken.has(thing))
	await wait(1.4)
	await stage.cover.shut(1.0)
