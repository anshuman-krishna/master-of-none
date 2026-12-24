extends Year
## the year nothing comes up.

func play() -> void:
	var page: TinPage = TinPage.new()
	await turn_to(page)
	await _water(page)
	await Act.hold(self, "pull it out", 1.4, page.below(), func(progress: float, _busy: bool) -> void: page.pulled = progress)
	page.now(TinPage.Growing.NOTHING)
	await wait(0.8)
	await Act.tap(self, "push a seed in", page.below())
	page.now(TinPage.Growing.SEED)
	await wait(1.0)
	await _water(page)
	page.now(TinPage.Growing.SPROUT)
	await wait(2.0)
	await turn_over(page)

func _water(page: TinPage) -> void:
	await Act.hold(self, "water", 1.8, page.below(), func(progress: float, busy: bool) -> void:
		page.wet = progress
		page.pouring = busy)
	page.pouring = false
	await wait(1.6)
	page.wet = 0.0
