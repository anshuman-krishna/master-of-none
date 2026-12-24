class_name UpkeepSystem
extends RefCounted
## food and water. running low makes somebody slow, never dead: at zero they collapse, wake up in a
## clinic, and the bill comes eleven days later.

const HUNGER_DECAY_PER_DAY: float = 18.0
const HYDRATION_DECAY_PER_DAY: float = 24.0
const LOW_THRESHOLD: float = 30.0
const SLOWEST: float = 0.5
const COLLAPSE_RECOVERY_VALUE: float = 45.0
const COLLAPSE_LETTER_DELAY_DAYS: int = 11
const COLLAPSE_LETTER_ID: String = "clinic_bill"

static func tick_day() -> void:
	restore_hunger(-HUNGER_DECAY_PER_DAY)
	restore_hydration(-HYDRATION_DECAY_PER_DAY)
	if GameState.hunger <= 0.0 or GameState.hydration <= 0.0:
		_collapse()

static func restore_hunger(amount: float) -> void:
	GameState.hunger = clampf(GameState.hunger + amount, 0.0, 100.0)

static func restore_hydration(amount: float) -> void:
	GameState.hydration = clampf(GameState.hydration + amount, 0.0, 100.0)

## what walking and working speed are multiplied with.
static func get_action_speed_modifier() -> float:
	return lerpf(SLOWEST, 1.0, minf(minf(GameState.hunger, GameState.hydration) / LOW_THRESHOLD, 1.0))

static func _collapse() -> void:
	GameState.hunger = COLLAPSE_RECOVERY_VALUE
	GameState.hydration = COLLAPSE_RECOVERY_VALUE
	LetterSystem.schedule_letter(COLLAPSE_LETTER_ID, GameState.current_day + COLLAPSE_LETTER_DELAY_DAYS)
