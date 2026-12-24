class_name Year
extends Beat
## one of the years between nine and sixteen: how old he is, a page about it, and the shore again.

## the tune has the name of the year and is a little longer every time.
func turn_to(page: Page, around: Array) -> void:
	stage.cover.cut()
	stage.look_closely(page)
	Sound.around(around)
	await card(Chapter.AGES[age], 1.1)
	Sound.bed(Chapter.AGES[age], 0.0)
	await stage.cover.open(0.6)
	for panel: int in [0, 1, Page.WORK]:
		await page.reveal(panel)

func turn_over(page: Page) -> void:
	await page.reveal(Page.SHORE, 1.4)
	await wait(1.8)
	Sound.hush(Chapter.AGES[age], 1.6)
	await stage.cover.shut(0.8)
