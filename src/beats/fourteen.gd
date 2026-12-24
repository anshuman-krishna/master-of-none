extends Beat
## snow, and one board that has to sit flush.

const GAP: float = 0.62
const CLOSE: float = 0.035

func play() -> void:
	var page: Page = Page.new(14)
	stage.look_closely(page)
	await stage.cover.open(0.6)
	await page.reveal(0)
	await page.reveal(1)
	await page.reveal(Page.WORK)
	var at: Array[float] = [0.1]
	await Act.steer(self, "slide it across", ["move_left", "move_right"], func(act: Act) -> void:
		var side: float = Input.get_axis("move_left", "move_right")
		at[0] = clampf(at[0] + side * 0.32 * get_process_delta_time(), 0.0, 1.0)
		page.set_state("board", at[0])
		if absf(at[0] - GAP) < CLOSE:
			at[0] = GAP
			page.set_state("board", GAP)
			act.progress = 1.0, page.below())
	Sound.step("wood")
	await Act.hold(self, "press it home", 1.4, page.below(), func(progress: float, _busy: bool) -> void: page.set_state("pressed", progress))
	Sound.step("wood")
	await wait(1.6)
	await page.reveal(Page.SHORE, 1.4)
	await wait(1.8)
	await stage.cover.shut(0.8)

func settle() -> void:
	GameState.skills["carpentry"] = maxi(7, SkillSystem.get_level("carpentry"))
