extends Beat
## whatever she eats comes off his own plate.

const CAT: String = "res://assets/sprites/cats/cat.tres"
const HUNGER_PER_PIECE: float = 5.0

func play() -> void:
	var house: House = enter("house", "in_the_frame") as House
	house.mood("evening")
	house.bring_parents("head_of_table", "read", "down", "stove", "idle", "left")
	await stage.cover.open(1.2)
	await use(["table"])
	await stage.cover.shut(0.4)
	var plate: Plate = Plate.new()
	stage.look_closely(plate)
	await stage.cover.open(0.5)
	await plate.finish()
	GameState.set_flag("kept_back", plate.kept)
	await wait(0.6)
	await stage.cover.shut(0.6)
	await _bring_it(plate.kept)

func settle() -> void:
	UpkeepSystem.restore_hunger(-HUNGER_PER_PIECE * float(GameState.get_flag("kept_back", 3)))
	GameState.set_flag("kept_back", GameState.get_flag("kept_back", 3))

func _bring_it(pieces: int) -> void:
	var warehouse: Warehouse = enter("warehouse", "entrance") as Warehouse
	warehouse.mood("gold")
	warehouse.water(0.1)
	warehouse.shelter(0)
	var cat: Actor = warehouse.add_actor(CAT, warehouse.place("beside"), "down", "look")
	await stage.cover.open(0.8)
	await use(["dish"])
	warehouse.dish(true, pieces > 0)
	cat.go(warehouse.place("beside") + Vector2(-14, 6), 40.0, "walk", "look")
	await cat.arrived
	if pieces > 0:
		Sound.bed("eating", 0.1)
	await wait(0.8 + pieces * 0.8)
	Sound.hush("eating", 0.3)
	warehouse.dish(true)
	cat.pose = "loaf"
	Sound.also("purr", 1.0)
	await wait(2.6)
	await stage.cover.shut(1.0)
