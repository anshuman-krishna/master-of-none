class_name LetterSystem
extends RefCounted
## the post: what has come, what is still sealed, and what is on its way. nobody gets any in chapter zero.

static var _definitions: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/letters/letters.json"))

static func get_definition(letter_id: String) -> Dictionary:
	return _definitions.get(letter_id, {})

static func receive_letter(letter_id: String) -> void:
	if not _definitions.has(letter_id):
		push_error("letter_system: unknown letter '%s'" % letter_id)
		return
	GameState.letters.append({"id": letter_id, "arrived_day": GameState.current_day, "opened": false})

static func open_letter(letter_id: String) -> void:
	for letter: Dictionary in GameState.letters:
		if letter["id"] == letter_id and not letter.get("opened", false):
			letter["opened"] = true
			return

static func schedule_letter(letter_id: String, arrival_day: int) -> void:
	GameState.scheduled_letters.append({"id": letter_id, "arrival_day": arrival_day})

static func deliver_scheduled(today: int) -> void:
	var still_to_come: Array = []
	for letter: Dictionary in GameState.scheduled_letters:
		if letter["arrival_day"] <= today:
			receive_letter(letter["id"])
		else:
			still_to_come.append(letter)
	GameState.scheduled_letters = still_to_come

static func get_unopened_count() -> int:
	return GameState.letters.filter(func(letter: Dictionary) -> bool: return not letter.get("opened", false)).size()
