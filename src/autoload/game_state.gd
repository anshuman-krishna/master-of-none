extends Node
## one run of the game as plain values. everything read back from a file goes through restore(),
## which takes all of it or none of it.

enum Pronoun { BOY, GIRL }

const MAX_TOKEN_LENGTH: int = 16
const KITTEN_TOKEN_KEYS: Array[String] = ["kitten_1", "kitten_2", "kitten_3"]
const MAX_FLAGS: int = 256
const MAX_LETTERS: int = 64
const MAX_DAYS: int = 100000
const MAX_ROAD: int = 48

var beat: String = ""
var pronoun: Pronoun = Pronoun.BOY
var flags: Dictionary = {}
var player_tokens: Dictionary = {}
var current_chapter: int = 0
var current_day: int = 0
var hunger: float = 100.0
var hydration: float = 100.0
var skills: Dictionary = {}
var letters: Array = []
var scheduled_letters: Array = []
var map_stage: int = 0
var seconds_played: float = 0.0
## the line the player drew on the map, as [x, y] pairs from 0 to 1.
var road: Array = []

func reset() -> void:
	beat = ""
	pronoun = Pronoun.BOY
	flags = {}
	player_tokens = {}
	current_chapter = 0
	current_day = 0
	hunger = 100.0
	hydration = 100.0
	skills = {}
	letters = []
	scheduled_letters = []
	map_stage = 0
	seconds_played = 0.0
	road = []

func set_pronoun(value: Pronoun) -> void:
	pronoun = value

## the two of them have their own pictures, and this is how the files are told apart.
func who() -> String:
	return "girl" if pronoun == Pronoun.GIRL else "boy"

func set_flag(flag_name: String, value: Variant) -> void:
	flags[flag_name] = value
	EventBus.flag_changed.emit(flag_name, value)

func get_flag(flag_name: String, default_value: Variant = false) -> Variant:
	return flags.get(flag_name, default_value)

func set_chapter(chapter: int) -> void:
	current_chapter = chapter
	EventBus.chapter_changed.emit(chapter)

## stores a name the player typed. returns false when nothing printable is left of it.
func set_player_token(token_key: String, raw_value: String) -> bool:
	var cleaned: String = clean_name(raw_value)
	if cleaned.is_empty():
		return false
	player_tokens[token_key] = cleaned
	return true

func get_player_token(token_key: String) -> String:
	return player_tokens.get(token_key, "")

func clean_name(raw_value: String) -> String:
	var result: String = ""
	for character: String in raw_value:
		var code: int = character.unicode_at(0)
		if code >= 0x20 and code != 0x7f:
			result += character
	return result.strip_edges().left(MAX_TOKEN_LENGTH).strip_edges()

## keeps the shape of a drawn line without keeping every point of it.
func keep_road(line: PackedVector2Array) -> void:
	road = []
	for i: int in range(MAX_ROAD):
		var point: Vector2 = line[roundi(float(i) / (MAX_ROAD - 1) * (line.size() - 1))]
		road.append([snappedf(point.x, 0.001), snappedf(point.y, 0.001)])

func to_save_dict() -> Dictionary:
	return {
		"beat": beat,
		"pronoun": who(),
		"flags": flags,
		"player_tokens": player_tokens,
		"current_chapter": current_chapter,
		"current_day": current_day,
		"hunger": hunger,
		"hydration": hydration,
		"skills": skills,
		"letters": letters,
		"scheduled_letters": scheduled_letters,
		"map_stage": map_stage,
		"seconds_played": seconds_played,
		"road": road,
	}

## what is wrong with a saved run, or an empty string if it can be used.
func find_fault(data: Dictionary) -> String:
	for field: String in to_save_dict():
		if not data.has(field):
			return "%s is missing" % field
	if not (data["beat"] is String and _is_id(data["beat"], true)):
		return "beat is not an id"
	if not data["pronoun"] in ["boy", "girl"]:
		return "pronoun is not one of the two"
	for field: Array in [["current_chapter", 9], ["current_day", MAX_DAYS], ["map_stage", 99], ["hunger", 100], ["hydration", 100], ["seconds_played", 1.0e9]]:
		if not _is_number(data[field[0]], 0.0, field[1]):
			return "%s is out of range" % field[0]
	if not (data["flags"] is Dictionary and data["flags"].size() <= MAX_FLAGS):
		return "flags are not a small dictionary"
	for key: String in data["flags"]:
		var value: Variant = data["flags"][key]
		if not _is_id(key) or not (value is bool or _is_number(value, -1.0e9, 1.0e9) or (value is String and value.length() <= 64)):
			return "flag %s is not a plain value" % key.left(32)
	if not data["player_tokens"] is Dictionary:
		return "names are not a dictionary"
	for key: String in data["player_tokens"]:
		var typed: Variant = data["player_tokens"][key]
		if not key in KITTEN_TOKEN_KEYS or not typed is String or typed.is_empty() or clean_name(typed) != typed:
			return "a stored name could not have been typed"
	if not data["skills"] is Dictionary:
		return "skills are not a dictionary"
	for trade: String in data["skills"]:
		if not SkillSystem.get_trade_ids().has(trade) or not _is_number(data["skills"][trade], 0, SkillSystem.get_cap(trade)):
			return "skill %s is unknown or too high" % trade.left(32)
	for field: Array in [["letters", "arrived_day"], ["scheduled_letters", "arrival_day"]]:
		var stack: Variant = data[field[0]]
		if not (stack is Array and stack.size() <= MAX_LETTERS):
			return "%s is not a short list" % field[0]
		for letter: Variant in stack:
			if not (letter is Dictionary and letter.get("id") is String and _is_number(letter.get(field[1]), 0, MAX_DAYS)):
				return "a letter is malformed"
			if LetterSystem.get_definition(letter["id"]).is_empty() or not letter.get("opened", false) is bool:
				return "a letter is unknown"
	if not (data["road"] is Array and data["road"].size() <= MAX_ROAD):
		return "the road is not a short line"
	for point: Variant in data["road"]:
		if not (point is Array and point.size() == 2 and _is_number(point[0], 0.0, 1.0) and _is_number(point[1], 0.0, 1.0)):
			return "the road leaves the map"
	return ""

func restore(data: Dictionary) -> bool:
	if not find_fault(data).is_empty():
		return false
	beat = data["beat"]
	pronoun = Pronoun.GIRL if data["pronoun"] == "girl" else Pronoun.BOY
	flags = data["flags"].duplicate(true)
	player_tokens = data["player_tokens"].duplicate(true)
	current_chapter = int(data["current_chapter"])
	current_day = int(data["current_day"])
	hunger = data["hunger"]
	hydration = data["hydration"]
	skills = {}
	for trade: String in data["skills"]:
		skills[trade] = int(data["skills"][trade])
	letters = data["letters"].duplicate(true)
	scheduled_letters = data["scheduled_letters"].duplicate(true)
	map_stage = int(data["map_stage"])
	seconds_played = data["seconds_played"]
	road = data["road"].duplicate(true)
	return true

func _is_number(value: Variant, lowest: float, highest: float) -> bool:
	return (value is float or value is int) and is_finite(value) and value >= lowest and value <= highest

func _is_id(value: String, allow_empty: bool = false) -> bool:
	if value.is_empty():
		return allow_empty
	return value.length() <= 48 and value.is_valid_ascii_identifier()
