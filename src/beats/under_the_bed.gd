extends Beat
## the box, and the thing in it that stopped working when he was five.

func play() -> void:
	var house: House = enter("house", "in_the_room") as House
	house.mood("day")
	house.bring_parents("head_of_table", "read", "down", "sink", "busy", "up")
	await stage.cover.open(1.4)
	await use(["box"])
	var box: Keepsakes = Keepsakes.new(["pen", "photograph", "paper", "coin", "jeep"])
	stage.look_closely(box)
	while await box.touch() != "jeep":
		await box.look_at_picked()
	await stage.cover.shut(0.4)
	var bench: Bench = Bench.new()
	stage.look_closely(bench)
	await stage.cover.open(0.5)
	await say("c0_jeep_repair_intro")
	await bench.scrape(0)
	await bench.scrape(1)
	await bench.twist()
	await wait(0.6)
	await bench.run_wheels(1.8)
	await say("c0_jeep_repair_outro")
	await stage.show_trades("repair")
	await stage.cover.shut(0.6)

func settle() -> void:
	GameState.set_flag("jeep_repaired", true)
	GameState.skills["repair"] = 1
