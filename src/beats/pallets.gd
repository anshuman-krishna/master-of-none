extends Beat
## three boards and some string. it falls down. then it does not.

const CAT: String = "res://assets/sprites/cats/cat.tres"
const BOARDS: int = 3

func play() -> void:
	var warehouse: Warehouse = enter("warehouse", "entrance") as Warehouse
	warehouse.mood("day")
	warehouse.water(0.1)
	warehouse.shelter(0)
	var cat: Actor = warehouse.add_actor(CAT, warehouse.place("beside"), "right", "sit")
	await stage.cover.open(1.0)
	await _build(warehouse)
	await wait(0.7)
	warehouse.fall_down()
	Sound.play("boards_falling")
	cat.go(warehouse.place("hiding"), 130.0, "run", "look")
	await wait(2.2)
	warehouse.loose_boards(3)
	await _build(warehouse)
	warehouse.shelter(1)
	await wait(1.2)
	cat.go(warehouse.place("in_the_shelter"), 34.0, "walk", "loaf")
	await cat.arrived
	Sound.also("purr", 1.0)
	await wait(2.4)
	await stage.show_trades("carpentry")
	await stage.cover.shut(1.0)

func settle() -> void:
	GameState.skills["carpentry"] = maxi(1, SkillSystem.get_level("carpentry"))

func _build(warehouse: Warehouse) -> void:
	for i: int in range(BOARDS):
		await use(["boards"])
		warehouse.jack.carrying = "board"
		warehouse.loose_boards(BOARDS - 1 - i)
		await use(["shelter"])
		warehouse.jack.carrying = ""
		warehouse.half_built(i + 1)
