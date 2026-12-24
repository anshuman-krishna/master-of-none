extends Beat
## a map of everywhere he has been, in blue pen. the road is still missing, and the player draws it.

const INK_NEEDED: float = 150.0
const PEN_SPEED: float = 42.0

func play() -> void:
	var page: Page = Page.new(13)
	stage.look_closely(page)
	await stage.cover.open(0.6)
	await page.reveal(0)
	await page.reveal(1)
	await page.reveal(Page.WORK)
	var line: PackedVector2Array = [Vector2(0.44, 0.52)]
	var drawn: Array[float] = [0.0]
	var sheet: Rect2 = Page.PANELS[Page.WORK].grow(-14)
	await Act.steer(self, "draw the road", ["move_left", "move_right", "move_up", "move_down"], func(act: Act) -> void:
		var way: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		var from: Vector2 = line[-1]
		var to: Vector2 = (from + way * PEN_SPEED * get_process_delta_time() / sheet.size).clamp(Vector2.ZERO, Vector2.ONE)
		var step: float = ((to - from) * sheet.size).length()
		if step > 0.0:
			line.append(to)
			drawn[0] += step
			page.set_state("road", line)
		act.progress = minf(drawn[0] / INK_NEEDED, 1.0), page.below())
	GameState.keep_road(line)
	await wait(0.6)
	for fold: int in range(3):
		await Act.tap(self, "fold it" if fold % 2 == 0 else "unfold it", page.below())
		page.set_state("folded", fold % 2 == 0)
		page.set_state("creases", fold + 1)
		Sound.step("grass")
		await wait(0.5)
	await page.reveal(Page.SHORE, 1.4)
	await wait(1.8)
	await stage.cover.shut(0.8)

func settle() -> void:
	GameState.set_flag("has_map", true)
	if GameState.road.is_empty():
		GameState.keep_road([Vector2(0.44, 0.52), Vector2(0.6, 0.6), Vector2(0.78, 0.56), Vector2(1.0, 0.66)])
