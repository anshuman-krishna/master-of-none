extends Beat
## the window, the lake, and nothing to do.

func play() -> void:
	var page: Page = Page.new(15)
	stage.look_closely(page)
	await stage.cover.open(0.6)
	await page.reveal(0)
	await page.reveal(1)
	await page.reveal(Page.WORK)
	var act: Act = Act.new(Act.How.STILL, "just look", 14.0, page.below())
	act.spill = 0.0
	act.hint_after = 5.0
	await Act.ask(self, act, func(progress: float, _busy: bool) -> void: page.set_state("sun", progress))
	await wait(1.2)
	await page.reveal(Page.SHORE, 1.4)
	await wait(2.4)
	await stage.cover.shut(1.2)
