class_name Year
extends Beat
## one of the years between nine and sixteen: how old he is, a page about it, and the shore again.

func turn_to(page: Page) -> void:
	stage.cover.cut()
	stage.look_closely(page)
	await card(Chapter.AGES[age], 1.1)
	await stage.cover.open(0.6)
	for panel: int in [0, 1, Page.WORK]:
		await page.reveal(panel)

func turn_over(page: Page) -> void:
	await page.reveal(Page.SHORE, 1.4)
	await wait(1.8)
	await stage.cover.shut(0.8)
