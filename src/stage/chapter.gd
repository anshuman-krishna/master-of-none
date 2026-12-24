class_name Chapter
extends RefCounted
## the order things happen in.

const BEATS: Array[Dictionary] = [
	{"id": "night", "age": 9, "script": preload("res://src/beats/night.gd")},
	{"id": "under_the_bed", "age": 9, "script": preload("res://src/beats/under_the_bed.gd")},
	{"id": "an_hour", "age": 9, "script": preload("res://src/beats/an_hour.gd")},
	{"id": "the_path", "age": 9, "script": preload("res://src/beats/the_path.gd")},
	{"id": "asking", "age": 9, "script": preload("res://src/beats/asking.gd")},
	{"id": "supper", "age": 9, "script": preload("res://src/beats/supper.gd")},
	{"id": "pallets", "age": 9, "script": preload("res://src/beats/pallets.gd")},
	{"id": "one_word", "age": 9, "script": preload("res://src/beats/one_word.gd")},
	{"id": "that_evening", "age": 9, "script": preload("res://src/beats/that_evening.gd")},
	{"id": "ten", "age": 10, "script": preload("res://src/beats/ten.gd")},
	{"id": "eleven", "age": 11, "script": preload("res://src/beats/eleven.gd")},
	{"id": "twelve", "age": 12, "script": preload("res://src/beats/twelve.gd")},
	{"id": "thirteen", "age": 13, "script": preload("res://src/beats/thirteen.gd")},
	{"id": "fourteen", "age": 14, "script": preload("res://src/beats/fourteen.gd")},
	{"id": "fifteen", "age": 15, "script": preload("res://src/beats/fifteen.gd")},
	{"id": "in_the_lap", "age": 16, "script": preload("res://src/beats/in_the_lap.gd")},
	{"id": "eight_weeks", "age": 16, "script": preload("res://src/beats/eight_weeks.gd")},
	{"id": "rain", "age": 16, "script": preload("res://src/beats/rain.gd")},
	{"id": "two_days", "age": 16, "script": preload("res://src/beats/two_days.gd")},
	{"id": "in_the_frame", "age": 16, "script": preload("res://src/beats/in_the_frame.gd")},
	{"id": "dusk", "age": 16, "script": preload("res://src/beats/dusk.gd")},
	{"id": "afterwards", "age": 16, "script": preload("res://src/beats/afterwards.gd")},
	{"id": "three_things", "age": 16, "script": preload("res://src/beats/three_things.gd")},
	{"id": "the_door", "age": 16, "script": preload("res://src/beats/the_door.gd")},
	{"id": "the_road", "age": 16, "script": preload("res://src/beats/the_road.gd")},
]

const AGES: Dictionary = {9: "nine", 10: "ten", 11: "eleven", 12: "twelve", 13: "thirteen", 14: "fourteen", 15: "fifteen", 16: "sixteen"}

static func index_of(id: String) -> int:
	for i: int in range(BEATS.size()):
		if BEATS[i]["id"] == id:
			return i
	return -1

static func age_at(id: String) -> String:
	return AGES[BEATS[maxi(0, index_of(id))]["age"]]
