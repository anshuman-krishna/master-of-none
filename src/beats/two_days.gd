extends Beat
## a cardboard box, a bed, and a frame with no door in it.

const FIRST_NIGHT: int = 3
const SECOND_NIGHT: int = 3

var _house: House
var _cat: Actor
var _restless: bool = false
var _next_stir: float = 0.0
## which of them looks out, one of the first two on the naming sheet.
var _who: int = 1

func play() -> void:
	await _night("the first night", FIRST_NIGHT)
	await stage.cover.shut(0.9)
	await _night("the second night", SECOND_NIGHT)
	await _the_one_that_cries()

func settle() -> void:
	CalendarSystem.advance_day()
	CalendarSystem.advance_day()

func _process(delta: float) -> void:
	_next_stir -= delta
	if _restless and _next_stir <= 0.0:
		_next_stir = randf_range(1.5, 2.6)
		Sound.play("stirring")
		_house.looks_out(_who)
	elif _house != null and _next_stir < 0.9:
		_house.looks_out(0)

func _night(called: String, stirs: int) -> void:
	_house = enter("house", "by_the_bed") as House
	_house.mood("night")
	_house.carton(true)
	_house.bring_parents("head_of_table", "read", "down", "stove", "idle", "right")
	_cat = _house.add_actor("res://assets/sprites/cats/cat.tres", _house.place("beside_the_carton"), "right", "loaf")
	await card(called, 1.2)
	await stage.cover.open(1.0)
	for i: int in range(stirs):
		await wait(randf_range(1.6, 3.2))
		await _stir(1.4 + i * 0.3)

## a small noise. father stops turning pages until it stops.
func _stir(seconds: float) -> void:
	_who = randi_range(1, 2)
	_wake(true)
	var hush: Spot = _house.spot("hush")
	hush.hold = seconds
	hush.verb = ("hush " + GameState.get_player_token(GameState.KITTEN_TOKEN_KEYS[_who - 1])).strip_edges()
	await use(["hush"])
	_wake(false)
	await wait(0.9)
	_house.father.pose = "read"
	_house.turn_page()
	stage.hud.caption("a page turns")

func _wake(value: bool) -> void:
	_restless = value
	_next_stir = 0.0
	_cat.pose = "look" if value else "loaf"
	if value:
		_house.father.pose = "seated"

func _the_one_that_cries() -> void:
	await wait(2.6)
	_wake(true)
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
	_restless = false
	Sound.play("crying")
	await wait(1.1)
	Sound.play("crying", 2.0)
	await wait(0.8)
	Sound.play("sliding")
	stage.hud.caption("heavy steps, coming closer")
	_house.father.pose = "idle"
	_house.father.go_along([_house.place("kitchen"), _house.place("kitchen") + Vector2(0, 8)], 46.0)
	await _house.father.arrived
	await wait(1.2)
	stage.cover.cut()
	Sound.silence(0.05)
	await wait(1.4)
