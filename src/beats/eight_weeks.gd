extends Beat
## the best two months of his life so far.

const CATS: Array[String] = ["kit_ginger", "kit_grey", "kit_patch", "kit_calico"]
## as long as the tune, and a little.
const SITTING: float = 38.0
const BEFORE_ASKING: float = 12.0
## what the jeep drives until one of them has a better idea, and how long it tries after that.
const FAR_ENOUGH: float = 1300.0
const TRYING: float = 2.6

var _warehouse: Warehouse
var _cat: Actor
var _kittens: Array[Kitten] = []

func play() -> void:
	await _two()
	await _four()
	await _six()
	await _eight()

func _set_up(at: String, weeks: String) -> void:
	_warehouse = enter("warehouse", at) as Warehouse
	_warehouse.mood("gold")
	_warehouse.water(0.17)
	_warehouse.shelter(4)
	_cat = _warehouse.add_actor("res://assets/sprites/cats/cat.tres", _warehouse.place("beside") + Vector2(26, 8), "down", "loaf")
	_kittens.clear()
	for i: int in range(CATS.size()):
		var kitten: Kitten = Kitten.born(CATS[i], _cat.position + Vector2(-26 + i * 9, 10 + (i % 2) * 5))
		_warehouse.actors.add_child(kitten)
		_kittens.append(kitten)
	await card(weeks, 1.4)

## their eyes open.
func _two() -> void:
	await _set_up("entrance", "two weeks")
	for kitten: Kitten in _kittens:
		kitten.sleep()
	await stage.cover.open(1.2)
	await use(["beside"])
	await _sit()
	for i: int in range(_kittens.size()):
		await wait(1.1)
		_kittens[i].halt("look")
		_kittens[i].facing = "left"
		_kittens[i].mew(-4.0)
	await wait(2.2)
	await stage.cover.shut(0.9)

## three of them get a name. the fourth will not hold still for one.
func _four() -> void:
	await _set_up("beside", "four weeks")
	await _sit()
	await stage.cover.open(1.0)
	var at: Vector2 = _warehouse.jack.position + Vector2(2, 16)
	for i: int in range(3):
		var kitten: Kitten = _kittens[i]
		kitten.mind = Kitten.Mind.HELD
		kitten.go(at, 30.0, "walk", "sit")
		await kitten.arrived
		kitten.facing = "up"
		var form: Naming = Naming.new(kitten.sprite_frames)
		stage.speech.add_child(form)
		GameState.set_player_token(GameState.KITTEN_TOKEN_KEYS[i], await form.named)
		form.queue_free()
		kitten.pose = "look"
		Sound.play("note_%d" % (i + 1))
		await wait(0.6)
		kitten.home = _cat.position + Vector2(-30 + i * 16, 14)
		kitten.mind = Kitten.Mind.IDLE
	var last: Kitten = _kittens[3]
	last.mind = Kitten.Mind.HELD
	last.go(at, 40.0, "walk", "sit")
	await last.arrived
	last.facing = "up"
	var lost: Naming = Naming.new(last.sprite_frames)
	stage.speech.add_child(lost)
	await lost.lose()
	lost.queue_free()
	last.mew()
	last.go(_warehouse.place("on_top") + Vector2(0, 34), 110.0, "run", "look")
	await wait(1.2)
	await stage.say("c0_four_weeks")
	await wait(0.6)
	await stage.cover.shut(0.9)

## up onto what he built, one level at a time.
func _six() -> void:
	await _set_up("entrance", "six weeks")
	for kitten: Kitten in _kittens:
		kitten.mind = Kitten.Mind.FOLLOW
		kitten.after = _warehouse.jack
	await stage.cover.open(1.0)
	for i: int in range(CATS.size()):
		await use(["top"])
		var climber: Kitten = _kittens[i]
		climber.mind = Kitten.Mind.HELD
		climber.go_along([_warehouse.place("in_the_shelter") + Vector2(0, 4), _warehouse.place("on_top") + Vector2(-18 + i * 12, 2)], 52.0, "run", "sit")
		climber.z_index = 2
		await climber.arrived
		Sound.play("note_%d" % (i + 1))
		await wait(0.4)
	await wait(1.6)
	await stage.cover.shut(0.9)

## nothing to do but be chased, for as long as the player likes. he has brought the jeep.
func _eight() -> void:
	await _set_up("middle", "eight weeks")
	_send_after(_warehouse.jack)
	var jeep: ToyJeep = ToyJeep.new()
	jeep.driving = false
	jeep.collision_layer = 0
	jeep.dry = func(at: Vector2) -> bool: return _warehouse.surface_at(at) != "water"
	jeep.position = _warehouse.spot("jeep").position
	_warehouse.actors.add_child(jeep)
	allow("jeep", _drive.bind(jeep))
	await stage.cover.open(1.0)
	await wait(6.0)
	await use(["beside"])
	await _sit()
	for i: int in range(_kittens.size()):
		_kittens[i].mind = Kitten.Mind.HELD
		_kittens[i].z_index = 0
		_kittens[i].go(_warehouse.jack.position + Vector2(-9 + i * 7, 5 - (i % 2) * 3), 40.0, "walk", "sleep")
	_cat.go(_warehouse.jack.position + Vector2(17, 1), 30.0, "walk", "loaf")
	Sound.also("purr", 3.0)
	Sound.bed("all_of_it", 0.0)
	await _stay()
	Sound.silence(2.6)
	await stage.cover.shut(2.6)

## the same toy, and this time everybody looks.
func _drive(jeep: ToyJeep) -> void:
	var jack: Jack = _warehouse.jack
	jack.free = false
	jack.face(jeep.position)
	jack.act("sit")
	_send_after(jeep)
	jeep.driving = true
	await _steer(jeep, func(_act: Act) -> float: return jeep.driven / FAR_ENOUGH)
	jeep.loaded = true
	var rider: Kitten = _kittens[3]
	rider.mind = Kitten.Mind.HELD
	rider.z_index = 1
	rider.go(jeep.position + Vector2(0, -7), 110.0, "run", "loaf")
	await rider.arrived
	rider.mew()
	await _steer(jeep, func(act: Act) -> float: return act.progress + get_process_delta_time() / TRYING)
	jeep.driving = false
	jack.act("idle")
	jack.free = true
	_send_after(jack)

func _steer(jeep: ToyJeep, how_far: Callable) -> void:
	await Act.steer(self, "drive", ["move_left", "move_right", "move_up", "move_down"], func(act: Act) -> void:
		act.here = _warehouse.on_screen(jeep.position)
		act.progress = minf(how_far.call(act), 1.0)
		_cat.face(jeep.position))

func _send_after(whom: Node2D) -> void:
	for kitten: Kitten in _kittens:
		if kitten.mind != Kitten.Mind.HELD:
			kitten.mind = Kitten.Mind.CHASE
			kitten.after = whom

## until the tune is over or the player has had enough, whichever is first.
func _stay() -> void:
	var up: Act = Act.new(Act.How.TAP, "get up")
	up.hint_after = BEFORE_ASKING
	var left: Array[float] = [SITTING]
	up.done.connect(func() -> void: left[0] = 0.0)
	add_child(up)
	while left[0] > 0.0:
		left[0] -= get_process_delta_time()
		await get_tree().process_frame
	if is_instance_valid(up):
		up.queue_free()

func _sit() -> void:
	await _warehouse.jack.walk_to(_warehouse.place("beside"))
	_warehouse.jack.body.facing = "down"
	_warehouse.jack.act("sit")
