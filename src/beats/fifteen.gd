extends Year
## the window, the lake, and nothing to do.

func play() -> void:
	var page: WindowPage = WindowPage.new()
	await turn_to(page, ["lake_outside"])
	var act: Act = Act.new(Act.How.STILL, "just look", 14.0, page.below())
	act.spill = 0.0
	act.hint_after = 5.0
	await Act.ask(self, act, func(progress: float, _busy: bool) -> void: page.down(progress))
	await wait(1.2)
	await turn_over(page)
