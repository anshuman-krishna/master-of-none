extends Beat
## from the window, and then along the bank. nothing here answers to the player, and it is not shorter
## for that.

const RUN: float = 46.0

func _init() -> void:
	hard = true
	summary = "{they} saw {their} father on the far side of the lake, with the box. {they} ran the whole way round. {they} was too late for all of them but one."

func play() -> void:
	var house: House = enter("house", "corner") as House
	house.mood("evening")
	await stage.cover.open(1.0)
	await use(["window"])
	stage.cover.cut()
	var bank: FarBank = FarBank.new()
	stage.look_closely(bank)
	Sound.around(["lake_dusk"], 0.6)
	await stage.cover.open(0.3)
	await wait(2.6)
	bank.somebody()
	await wait(4.2)
	stage.cover.cut()
	var along: Bank = enter("bank", "start") as Bank
	along.mood("dusk")
	along.jack.surface = func(_at: Vector2) -> String: return ""
	along.jack.free = false
	along.jack.runs = true
	along.jack.walk_to(along.place("end"))
	stage.cover.lift()
	var left: float = RUN
	while left > 0.0:
		left -= get_process_delta_time()
		along.across(1.0 - left / RUN)
		await get_tree().process_frame
	stage.cover.cut()
	Sound.silence(0.05)
	await wait(4.0)

func settle() -> void:
	GameState.set_flag("one_left", true)
