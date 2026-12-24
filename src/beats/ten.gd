extends Beat
## the shelter again, with nails this time.

const NAILS: int = 3
const BLOWS: int = 3

func play() -> void:
	var page: Page = Page.new(10)
	stage.look_closely(page)
	await stage.cover.open(0.6)
	await page.reveal(0)
	await page.reveal(1)
	await page.reveal(Page.WORK)
	for nail: int in range(NAILS):
		for blow: int in range(BLOWS):
			await Act.tap(self, "hit", page.below())
			page.set_state("driven", nail + (blow + 1.0) / BLOWS)
			Sound.step("wood")
	await wait(0.8)
	await page.reveal(Page.SHORE, 1.4)
	await wait(1.8)
	await stage.cover.shut(0.8)

func settle() -> void:
	GameState.skills["carpentry"] = maxi(3, SkillSystem.get_level("carpentry"))
