extends Beat
## three days of it. the lake has come up through the floor.

const CATS: Array[String] = ["kit_ginger", "kit_grey", "kit_patch", "kit_calico"]
const SPOTS: Array[String] = ["one", "two", "three", "four"]
const PERCHES: Array[String] = ["on_top", "on_crates", "on_pallets", "on_barrel"]
const WADING: float = 0.62

var _warehouse: Warehouse
var _level: float = 0.4
var _dry_pace: float = 0.0
var _waiting: Array[Kitten] = []
var _next_call: float = 2.0

func play() -> void:
	await _out_of_the_water()
	await _home()
	await _under_the_bed()

func _process(delta: float) -> void:
	if _warehouse == null:
		return
	_level = minf(_level + delta * 0.004, 0.86)
	_warehouse.water(_level)
	var wading: bool = _warehouse.surface_at(_warehouse.jack.position) == "water"
	_warehouse.jack.pace = _dry_pace * (WADING if wading else 1.0)
	_next_call -= delta
	if _next_call <= 0.0 and not _waiting.is_empty():
		_next_call = randf_range(1.4, 3.2)
		(_waiting.pick_random() as Kitten).mew()

func _out_of_the_water() -> void:
	var warehouse: Warehouse = enter("warehouse", "entrance") as Warehouse
	_dry_pace = warehouse.jack.pace
	_warehouse = warehouse
	warehouse.mood("rain")
	warehouse.shelter(4)
	warehouse.carton(true)
	for i: int in range(CATS.size()):
		var kitten: Kitten = Kitten.born(CATS[i], warehouse.place(PERCHES[i]))
		kitten.z_index = 1
		kitten.mind = Kitten.Mind.HELD
		kitten.pose = "look"
		warehouse.actors.add_child(kitten)
		_waiting.append(kitten)
	var cat: Actor = warehouse.add_actor("res://assets/sprites/cats/cat.tres", warehouse.place("in_the_shelter"), "down", "look")
	await stage.cover.open(1.2)
	stage.hud.caption("kittens, calling")
	await use(["carton"])
	warehouse.carton(false)
	warehouse.jack.carrying = "box"
	var perched: Array[Kitten] = _waiting.duplicate()
	for i: int in range(SPOTS.size()):
		warehouse.spot(SPOTS[i]).verb = "lift %s in" % _called(i)
	await use(SPOTS, func(spot: String) -> void: _lift_in(perched[SPOTS.find(spot)]))
	cat.go(warehouse.place("entrance") + Vector2(20, -6), 60.0, "walk", "look")
	await use(["door"])
	_warehouse = null
	await stage.cover.shut(0.5)

func _called(which: int) -> String:
	var given: String = GameState.get_player_token(GameState.KITTEN_TOKEN_KEYS[which]) if which < 3 else ""
	return "her" if given.is_empty() else given

func _lift_in(kitten: Kitten) -> void:
	kitten.mew(-3.0)
	_waiting.erase(kitten)
	kitten.queue_free()

func _home() -> void:
	var shore: Shore = enter("shore", "from_warehouse") as Shore
	shore.mood("rain")
	shore.jack.carrying = "box"
	var cat: Kitten = Kitten.born("cat", shore.place("from_warehouse") + Vector2(18, 4))
	cat.mind = Kitten.Mind.FOLLOW
	cat.after = shore.jack
	cat.pace = 40.0
	shore.actors.add_child(cat)
	await stage.cover.open(0.6)
	await use(["window"])
	await stage.cover.shut(0.5)

func _under_the_bed() -> void:
	var house: House = enter("house", "window") as House
	house.mood("rain")
	house.bring_parents("head_of_table", "read", "down", "sink", "busy", "up")
	Sound.also("rain_on_a_roof", 1.5, -7.0)
	house.jack.carrying = "box"
	await stage.cover.open(0.8)
	await use(["under_bed"])
	house.jack.carrying = ""
	house.carton(true)
	await wait(0.8)
	var cat: Actor = house.add_actor("res://assets/sprites/cats/cat.tres", house.place("window"), "down", "look")
	await wait(0.9)
	cat.go(house.place("beside_the_carton"), 46.0, "walk", "look")
	await cat.arrived
	cat.facing = "right"
	await wait(0.9)
	cat.pose = "loaf"
	await wait(1.2)
	await stage.cover.shut(1.4)
