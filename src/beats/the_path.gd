extends Beat
## along the water to the place nobody uses. something in there is watching him.

const CAT: String = "res://assets/sprites/cats/cat.tres"

func play() -> void:
	var shore: Shore = enter("shore", "from_house") as Shore
	shore.mood("day")
	await stage.cover.open(1.4)
	await use(["warehouse"])
	await stage.cover.shut(0.6)
	var warehouse: Warehouse = enter("warehouse", "entrance") as Warehouse
	warehouse.mood("day")
	warehouse.water(0.1)
	warehouse.shelter(0)
	var cat: Actor = warehouse.add_actor(CAT, warehouse.place("hiding"), "left", "look")
	await stage.cover.open(1.0)
	await _be_trusted(warehouse, cat)
	warehouse.jack.free = false
	warehouse.jack.face(cat.position)
	warehouse.jack.act("tend")
	await Act.hold(self, "hold out a hand", 1.8, cat.position + Vector2(0, -34))
	cat.pose = "sit"
	Sound.play("greeting")
	await wait(1.0)
	cat.queue_free()
	warehouse.jack.carrying = "cat"
	Sound.also("purr")
	warehouse.jack.free = true
	await use(["door"])
	await stage.cover.shut(0.8)

func settle() -> void:
	GameState.set_flag("met_the_cat", true)

## she comes closer while he does nothing and is gone when he moves.
func _be_trusted(warehouse: Warehouse, cat: Actor) -> void:
	var act: Act = Act.new(Act.How.STILL, "keep still", 9.0)
	act.spill = 3.0
	act.hint_after = 6.0
	var hidden: Vector2 = warehouse.place("hiding")
	await Act.ask(self, act, func(progress: float, busy: bool) -> void:
		var beside_him: Vector2 = warehouse.jack.position + (hidden - warehouse.jack.position).normalized() * 20.0
		if busy and not cat.is_going():
			# in stops and starts, as they do
			var next: Vector2 = hidden.lerp(beside_him, snappedf(progress, 0.2))
			if cat.position.distance_to(next) > 3.0:
				cat.go(next, 30.0, "stalk", "look")
		elif not busy and warehouse.jack.is_moving() and cat.position.distance_to(hidden) > 4.0 and cat.pose != "run":
			cat.go(hidden, 130.0, "run", "look"))
	if cat.is_going():
		await cat.arrived
