extends Year
## a map of everywhere he has been, in blue pen. the road is still missing, and the player draws it.

const INK_NEEDED: float = 150.0
const PEN_SPEED: float = 42.0
## a finger draws the road itself, so the pen only has to keep up with it.
const FINGER_SPEED: float = 420.0

func play() -> void:
	var page: MapPage = MapPage.new()
	await turn_to(page, ["clock", "lake_outside"])
	var line: PackedVector2Array = [Vector2(0.44, 0.52)]
	var drawn: Array[float] = [0.0]
	await Act.steer(self, "draw the road", ["move_left", "move_right", "move_up", "move_down"], func(act: Act) -> void:
		var from: Vector2 = line[-1] * MapPage.SHEET.size
		var to: Vector2 = from + Steering.way() * PEN_SPEED * get_process_delta_time()
		if act.finger != Vector2.INF:
			to = from.move_toward(MapPage.on_sheet(act.finger) * MapPage.SHEET.size, FINGER_SPEED * get_process_delta_time())
		to = to.clamp(Vector2.ZERO, MapPage.SHEET.size)
		var step: float = from.distance_to(to)
		if step > 0.0:
			line.append(to / MapPage.SHEET.size)
			drawn[0] += step
			page.road = line
		Sound.during("pen", step > 0.0)
		act.progress = minf(drawn[0] / INK_NEEDED, 1.0), page.below())
	Sound.during("pen", false)
	GameState.keep_road(line)
	await wait(0.6)
	for fold: int in range(3):
		await Act.tap(self, "fold it" if fold % 2 == 0 else "unfold it", page.below())
		page.folded = fold % 2 == 0
		page.creases = fold + 1
		Sound.play("paper")
		await wait(0.5)
	await turn_over(page)

func settle() -> void:
	GameState.set_flag("has_map", true)
	if GameState.road.is_empty():
		GameState.keep_road([Vector2(0.44, 0.52), Vector2(0.6, 0.6), Vector2(0.78, 0.56), Vector2(1.0, 0.66)])
