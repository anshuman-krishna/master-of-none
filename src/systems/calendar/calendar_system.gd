class_name CalendarSystem
extends RefCounted
## one day passing. what somebody needs and what the post brings both go by days, and this is the only
## thing that moves one on, so they cannot drift apart.

static func advance_day() -> void:
	GameState.current_day += 1
	UpkeepSystem.tick_day()
	LetterSystem.deliver_scheduled(GameState.current_day)
