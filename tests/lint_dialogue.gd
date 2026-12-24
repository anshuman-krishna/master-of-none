extends SceneTree
## checks everything a player reads, in data/ and in the code, against text_rules.gd.
## godot --headless --path . -s res://tests/lint_dialogue.gd

const Rules = preload("text_rules.gd")

var _faults: int = 0
var _files: int = 0

func _init() -> void:
	var speakers: Dictionary = {}
	for path: String in _files_in("res://data/npcs", "json"):
		var npc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
		speakers[npc["id"]] = npc["portraits"]
		_report(path, _missing_pictures(npc))
	for path: String in _files_in("res://data", "json"):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if data == null:
			_report(path, ["is not json"])
		elif path.begins_with("res://data/dialogue"):
			_report(path, Rules.in_scene(data, speakers))
		else:
			_report(path, Rules.in_data(data))
	for path: String in _files_in("res://src", "gd"):
		_report(path, Rules.in_script(FileAccess.get_file_as_string(path)))
	if _faults > 0:
		printerr("lint_dialogue: %d fault(s) in %d file(s)" % [_faults, _files])
		quit(1)
	elif _files == 0:
		printerr("lint_dialogue: found nothing to check")
		quit(1)
	else:
		print("lint_dialogue: all clear (%d files)" % _files)
		quit()

func _report(path: String, faults: PackedStringArray) -> void:
	_files += 1
	_faults += faults.size()
	for fault: String in faults:
		printerr("%s: %s" % [path, fault])

## the boy and the girl need one each.
func _missing_pictures(npc: Dictionary) -> PackedStringArray:
	var faults: PackedStringArray = []
	for portrait: String in npc["portraits"]:
		for who: String in ["_boy", "_girl"] if npc["id"] == "jack" else [""]:
			if not FileAccess.file_exists("res://assets/sprites/portraits/%s%s.png" % [portrait, who]):
				faults.append("has no picture for '%s%s'" % [portrait, who])
	return faults

func _files_in(folder: String, extension: String) -> PackedStringArray:
	var found: PackedStringArray = []
	for file_name: String in DirAccess.get_files_at(folder):
		if file_name.get_extension() == extension:
			found.append(folder.path_join(file_name))
	for inner: String in DirAccess.get_directories_at(folder):
		found.append_array(_files_in(folder.path_join(inner), extension))
	return found
