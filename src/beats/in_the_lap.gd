extends Beat
## she chose where. all he has to do is not move.

func play() -> void:
	var lap: Lap = Lap.new()
	stage.look_closely(lap)
	await stage.cover.open(2.4)
	for i: int in range(4):
		var act: Act = Act.new(Act.How.STILL, "keep still", 5.0)
		act.spill = 0.6
		act.hint_after = 3.0 if i == 0 else 8.0
		await Act.ask(self, act)
		lap.small_ones = i + 1
		await wait(1.6)
	await wait(3.0)
	await stage.cover.shut(2.4)
