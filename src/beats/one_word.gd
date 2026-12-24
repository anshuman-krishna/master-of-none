extends Beat
## an afternoon with nobody else in it.

const CAT: String = "res://assets/sprites/cats/cat.tres"

func play() -> void:
	var warehouse: Warehouse = enter("warehouse", "entrance") as Warehouse
	warehouse.mood("gold")
	warehouse.water(0.1)
	warehouse.shelter(1)
	var cat: Actor = warehouse.add_actor(CAT, warehouse.place("beside") + Vector2(20, 2), "down", "loaf")
	await stage.cover.open(1.6)
	await use(["beside"])
	await warehouse.jack.walk_to(warehouse.place("beside"))
	warehouse.jack.body.facing = "down"
	warehouse.jack.act("sit")
	Sound.also("purr", 2.0)
	await wait(3.0)
	var box: Speech = stage.open_box()
	await box.fill("c0_one_word", 7.0)
	box.queue_free()
	cat.pose = "look"
	Sound.play("first")
	await wait(5.0)
	await stage.cover.shut(2.0)

func settle() -> void:
	GameState.set_flag("speaks", true)
