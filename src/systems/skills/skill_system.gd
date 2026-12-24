class_name SkillSystem
extends RefCounted
## how good he is at each of the ten trades. every one of them stops somewhere between 70 and 85, because
## the rest takes a certificate he cannot get.

static var _definitions: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/trades/trades.json"))

static func get_trade_ids() -> Array:
	return _definitions.keys()

static func get_display_name(trade_id: String) -> String:
	return _definitions[trade_id]["display_name"]

static func get_cap(trade_id: String) -> int:
	return int(_definitions[trade_id]["cap"])

static func get_level(trade_id: String) -> int:
	return int(GameState.skills.get(trade_id, 0))

static func increase_level(trade_id: String, amount: int) -> void:
	if not _definitions.has(trade_id):
		push_error("skill_system: unknown trade '%s'" % trade_id)
		return
	GameState.skills[trade_id] = clampi(get_level(trade_id) + amount, 0, get_cap(trade_id))
