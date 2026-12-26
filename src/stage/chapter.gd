class_name Chapter
extends RefCounted
## the order things happen in, and how old he is by then. each of these is a script in src/beats.

const BEATS: Array[Dictionary] = [
	{"id": "night", "age": 9},
	{"id": "under_the_bed", "age": 9},
	{"id": "an_hour", "age": 9},
	{"id": "the_path", "age": 9},
	{"id": "asking", "age": 9},
	{"id": "supper", "age": 9},
	{"id": "pallets", "age": 9},
	{"id": "one_word", "age": 9},
	{"id": "that_evening", "age": 9},
	{"id": "ten", "age": 10},
	{"id": "eleven", "age": 11},
	{"id": "twelve", "age": 12},
	{"id": "thirteen", "age": 13},
	{"id": "fourteen", "age": 14},
	{"id": "fifteen", "age": 15},
	{"id": "in_the_lap", "age": 16},
	{"id": "eight_weeks", "age": 16},
	{"id": "rain", "age": 16},
	{"id": "two_days", "age": 16},
	{"id": "in_the_frame", "age": 16},
	{"id": "dusk", "age": 16},
	{"id": "afterwards", "age": 16},
	{"id": "three_things", "age": 16},
	{"id": "the_door", "age": 16},
	{"id": "the_road", "age": 16},
]

const AGES: Dictionary = {9: "nine", 10: "ten", 11: "eleven", 12: "twelve", 13: "thirteen", 14: "fourteen", 15: "fifteen", 16: "sixteen"}

## one at a time, when its turn comes. every beat knows the stage and the stage knows this list, and if the
## list held the beats themselves that would be a circle.
static func script_of(id: String) -> GDScript:
	return load("res://src/beats/%s.gd" % id)

static func index_of(id: String) -> int:
	for i: int in range(BEATS.size()):
		if BEATS[i]["id"] == id:
			return i
	return -1

static func age_at(id: String) -> String:
	return AGES[BEATS[maxi(0, index_of(id))]["age"]]
