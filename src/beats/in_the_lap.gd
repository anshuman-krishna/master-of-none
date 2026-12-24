extends Beat
## she chose where. all he has to do is not move.

func play() -> void:
	await card(Chapter.AGES[age], 1.6)
	var lap: Lap = Lap.new()
	stage.look_closely(lap)
	Sound.around(["warehouse", "purr"], 2.0)
	await stage.cover.open(2.4)
	for i: int in range(4):
		var act: Act = Act.new(Act.How.STILL, "keep still", 5.0)
		act.spill = 0.6
		act.hint_after = 3.0 if i == 0 else 8.0
		await Act.ask(self, act)
		lap.another()
		await wait(Lap.WASHING * 0.7)
		# newborn, so higher and quieter than they will be
		Sound.play("mew_%d" % (i + 1), -6.0, 1.35)
		await wait(Lap.WASHING * 0.3)
	await wait(3.0)
	await stage.cover.shut(2.4)
