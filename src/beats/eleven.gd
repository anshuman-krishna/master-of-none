extends Beat
## a line, a hook, and half of whatever comes up is hers.

func play() -> void:
	var page: Page = Page.new(11)
	stage.look_closely(page)
	await stage.cover.open(0.6)
	await page.reveal(0)
	await page.reveal(1)
	await page.reveal(Page.WORK)
	await _catch_one(page)
	await wait(1.0)
	await page.reveal(Page.SHORE, 1.4)
	await wait(1.8)
	await stage.cover.shut(0.8)

func settle() -> void:
	GameState.skills["fishing"] = maxi(2, SkillSystem.get_level("fishing"))
	UpkeepSystem.restore_hunger(20.0)

## too late is not lost. the float comes up again and stays under a little longer.
func _catch_one(page: Page) -> void:
	var patience: float = 1.1
	await Act.hold(self, "cast", 0.9, page.below(), func(progress: float, _busy: bool) -> void: page.set_state("cast", progress))
	while true:
		page.set_state("dip", 0.0)
		await wait(randf_range(1.8, 4.2))
		page.set_state("dip", 1.0)
		Sound.step("water")
		var act: Act = Act.new(Act.How.TAP, "pull", 0.0, page.below())
		var caught: Array[bool] = [false]
		act.done.connect(func() -> void: caught[0] = true)
		add_child(act)
		var left: float = patience
		while left > 0.0 and not caught[0]:
			left -= get_process_delta_time()
			await get_tree().process_frame
		if caught[0]:
			page.set_state("fish", 1.0)
			return
		act.queue_free()
		patience += 0.5
