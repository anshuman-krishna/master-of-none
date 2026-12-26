extends Beat
## the tins by the frame need water, and there are two people shouting in the light.

const TINS: Array[String] = ["tin_1", "tin_2", "tin_3", "tin_4", "tin_5"]
## the kitchen floor begins there, and he has left it again when he is this far down.
const IN_THE_KITCHEN: float = 146.0
const OUT_OF_IT: float = 162.0

var _house: House
var _busy: bool = false
var _arguing: bool = false
var _overheard: bool = false

func play() -> void:
	_house = enter("house", "by_the_bed") as House
	_house.mood("night")
	_house.bring_parents("stove", "idle", "left", "sink", "idle", "right")
	for i: int in range(House.TINS):
		_house.tin(i + 1, "thirsty")
	await card("still water", 2.2)
	await card(Chapter.AGES[age], 1.1)
	Sound.bed("voices", 2.0)
	_argue()
	await stage.cover.open(2.5)
	await use(TINS, func(spot: String) -> void: _house.tin(int(spot), "bloom"))
	await reach("light")
	_arguing = false
	Sound.hush("voices", 0.05)
	_house.father.halt()
	_house.mother.halt()
	await wait(0.8)
	await say("c0_night")
	_house.father.go(_house.place("hall"), 40.0)
	_house.mother.go(_house.place("stove"), 34.0)
	await wait(2.4)
	Sound.play("switch")
	_house.mood("dark", 0.2)
	_house.father.hide()
	_house.mother.hide()
	await use(["bed"])
	await stage.cover.shut(1.6)

## his hands in the soil make the rest of the house further away.
func _process(_delta: float) -> void:
	var act: Act = Act.newest()
	var tending: bool = act != null and act.busy
	if tending != _busy and _arguing:
		Sound.bed("voices", 0.5, -16.0 if tending else 0.0)
	_busy = tending
	var there: bool = _arguing and _house.jack.position.y < (OUT_OF_IT if _overheard else IN_THE_KITCHEN)
	if _arguing and there != _overheard:
		_overheard = there
		if _overheard:
			_wait_until_he_is_gone()
		else:
			Sound.bed("voices", 0.8)

func _argue() -> void:
	_arguing = true
	while _arguing:
		if not _overheard:
			_house.father.go(_house.place("stove") + Vector2(randf_range(-36, 6), randf_range(-6, 26)), 44.0)
			_house.mother.face(_house.father.global_position)
		await wait(randf_range(1.6, 3.0))

## nobody sends him away. nobody turns round, either.
func _wait_until_he_is_gone() -> void:
	Sound.hush("voices", 0.1)
	stage.hud.caption("it goes quiet")
	_house.father.halt()
	_house.father.facing = "up"
	_house.mother.facing = "up"
