class_name EventRegistry
extends RefCounted
## what an "event" node in a scene can make happen. a new name goes in here and in tests/text_rules.gd.

const REGISTERED_EVENTS: PackedStringArray = [
	"give_item",
	"advance_day",
	"start_cutscene",
	"trigger_letter",
	"increase_skill",
]

static func dispatch(event_name: String, args: Dictionary) -> void:
	match event_name:
		"give_item":
			GameState.set_flag("has_%s" % args["item"], true)
		"advance_day":
			CalendarSystem.advance_day()
		"trigger_letter":
			LetterSystem.receive_letter(args["letter"])
		"increase_skill":
			SkillSystem.increase_level(args["trade"], int(args.get("amount", 1)))
		"start_cutscene":
			# reserved in docs/DIALOGUE_FORMAT.md. in chapter zero the beats do this job.
			push_error("event_registry: nothing answers start_cutscene yet")
		_:
			push_error("event_registry: unregistered event '%s'" % event_name)
