extends Beat
## the box under the bed again. there is room in his pockets for three things.

const ROOM_FOR: int = 3
const INSIDE: Array[String] = ["pen", "photograph", "jeep", "line", "tin"]
## nobody puts the light on.
const MOONLIGHT: Color = Color(0.46, 0.58, 0.9)

func play() -> void:
	var house: House = enter("house", "by_the_bed") as House
	house.mood("dark")
	house.take_blanket()
	house.jack.dress(16, true)
	await stage.cover.open(1.6)
	await use(["box"])
	var box: Keepsakes = Keepsakes.new(INSIDE)
	box.modulate = MOONLIGHT
	stage.look_closely(box)
	while box.taken.size() < ROOM_FOR:
		box.take(await box.touch("take it"))
	for thing: String in INSIDE:
		GameState.set_flag("took_" + thing, box.taken.has(thing))
	await wait(1.4)
	await stage.cover.shut(1.0)
