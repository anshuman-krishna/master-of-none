extends Year
## snow, and one board that has to sit flush.

const GAP: float = 0.62
const CLOSE: float = 0.035

func play() -> void:
	var page: BoardPage = BoardPage.new()
	await turn_to(page, ["snow_wind"])
	await Act.steer(self, "slide it across", ["move_left", "move_right"], func(act: Act) -> void:
		var side: float = Steering.way().x
		page.at = clampf(page.at + side * 0.32 * get_process_delta_time(), 0.0, 1.0)
		act.here = page.board()
		if absf(side) > 0.2:
			Sound.bed("sliding", 0.05)
		if absf(page.at - GAP) < CLOSE:
			page.at = GAP
			act.progress = 1.0, page.below())
	Sound.play("board", -4.0)
	await Act.hold(self, "press it home", 1.4, page.below(), func(progress: float, _busy: bool) -> void: page.pressed = progress)
	page.home = true
	Sound.play("board")
	# and with that the wind stays outside
	Sound.around([], 0.4)
	await wait(1.6)
	await turn_over(page)

func settle() -> void:
	GameState.skills["carpentry"] = maxi(7, SkillSystem.get_level("carpentry"))
