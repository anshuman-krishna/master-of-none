extends Year
## the shelter again, with nails this time.

const NAILS: int = 3
const BLOWS: int = 3

func play() -> void:
	var page: NailsPage = NailsPage.new()
	await turn_to(page, ["warehouse", "lake_outside"])
	for nail: int in range(NAILS):
		for blow: int in range(BLOWS):
			await Act.tap(self, "hit", page.below())
			page.drive(nail + (blow + 1.0) / BLOWS)
			Sound.play("hammer_%d" % (blow + 1))
	await wait(0.8)
	await turn_over(page)

func settle() -> void:
	GameState.skills["carpentry"] = maxi(3, SkillSystem.get_level("carpentry"))
