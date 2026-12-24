extends Year
## a line, a hook, and half of whatever comes up is hers.

func play() -> void:
	var page: FloatPage = FloatPage.new()
	await turn_to(page, ["lake_day"])
	await _catch_one(page)
	await wait(1.0)
	await turn_over(page)

func settle() -> void:
	GameState.skills["fishing"] = maxi(2, SkillSystem.get_level("fishing"))
	UpkeepSystem.restore_hunger(20.0)

## too late is not lost. the float comes up again and stays under a little longer.
func _catch_one(page: FloatPage) -> void:
	var patience: float = 1.1
	await Act.hold(self, "cast", 0.9, page.below(), func(progress: float, _busy: bool) -> void: page.cast(progress))
	Sound.play("plop", -4.0)
	while true:
		page.pull_under(false)
		await wait(randf_range(1.8, 4.2))
		page.pull_under(true)
		Sound.play("plop")
		var act: Act = Act.new(Act.How.TAP, "pull", 0.0, page.below())
		var caught: Array[bool] = [false]
		act.done.connect(func() -> void: caught[0] = true)
		add_child(act)
		var left: float = patience
		while left > 0.0 and not caught[0]:
			left -= get_process_delta_time()
			await get_tree().process_frame
		if caught[0]:
			page.land_it()
			Sound.play("splash")
			return
		act.queue_free()
		patience += 0.5
