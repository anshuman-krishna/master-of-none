extends Beat
## a cardboard box, a bed, and a frame with no door in it.

const FIRST_NIGHT: int = 3
const SECOND_NIGHT: int = 3

var _house: House

func play() -> void:
	await _night("the first night", FIRST_NIGHT)
	await stage.cover.shut(0.9)
	await _night("the second night", SECOND_NIGHT)
	await _the_one_that_cries()

func settle() -> void:
	GameState.current_day += 2

func _night(called: String, stirs: int) -> void:
	_house = enter("house", "by_the_bed") as House
	_house.mood("night")
	_house.carton(true)
	_house.bring_parents("head_of_table", "read", "down", "stove", "idle", "right")
	await card(called, 1.2)
	await stage.cover.open(1.0)
	for i: int in range(stirs):
		await wait(randf_range(1.6, 3.2))
		await _stir(1.4 + i * 0.3)

## a small noise. father stops turning pages until it stops.
func _stir(seconds: float) -> void:
	Sound.step("grass")
	stage.hud.caption("something small moving in cardboard")
	_house.carton_stirs(true)
	_house.father.pose = "seated"
	_house.spot("hush").hold = seconds
	await use(["hush"])
	_house.carton_stirs(false)
	await wait(0.9)
	_house.father.pose = "read"

func _the_one_that_cries() -> void:
	await wait(2.6)
	Sound.step("grass")
	_house.carton_stirs(true)
	_house.father.pose = "seated"
	var act: Act = Act.new(Act.How.HOLD, "hush", 5.0, _house.on_screen(_house.spot("hush").position + _house.spot("hush").label))
	# this one cannot be finished. it ends by itself, sooner if he is trying.
	add_child(act)
	_house.jack.walk_to(_house.spot("hush").position + Vector2(-4, 0))
	var left: float = 5.0
	while left > 0.0:
		left -= get_process_delta_time() * (1.6 if act.busy else 1.0)
		act.progress = minf(act.progress, 0.7)
		if act.busy:
			_house.jack.act("tend")
		await get_tree().process_frame
	act.queue_free()
	stage.hud.caption("a kitten, crying")
	_house.father.pose = "idle"
	_house.father.go_along([_house.place("kitchen"), _house.place("kitchen") + Vector2(0, 8)], 46.0)
	await _house.father.arrived
	await wait(1.2)
	stage.cover.cut()
	await wait(1.4)
