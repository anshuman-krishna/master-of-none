extends Node
## three slots of readable json. a save is written beside the old one, read back, and only then swapped
## in, so losing power at any step leaves one whole file. the checksum catches damage and hand edits;
## what gets past it still has to satisfy GameState.find_fault().

enum Health { EMPTY, GOOD, RESTORED, DAMAGED, NEWER }

const VERSION: int = 2
const SLOTS: int = 3
const MAX_BYTES: int = 256 * 1024

var folder: String = "user://saves"
var slot: int = 0

func save_game() -> bool:
	if slot < 1 or slot > SLOTS:
		push_error("save_manager: no slot chosen")
		return false
	DirAccess.make_dir_recursive_absolute(folder)
	var text: String = _pack(GameState.to_save_dict())
	var fresh: String = _path("new")
	var file: FileAccess = FileAccess.open(fresh, FileAccess.WRITE)
	if file == null:
		push_error("save_manager: cannot write %s: %s" % [fresh, error_string(FileAccess.get_open_error())])
		return false
	file.store_string(text)
	file.close()
	if _read(fresh)["health"] != Health.GOOD:
		push_error("save_manager: %s did not read back, keeping the old save" % fresh)
		return false
	return _swap_in(fresh)

## puts the slot's newest whole save into GameState. on anything but GOOD or RESTORED nothing changes.
func load_game(from_slot: int) -> Health:
	var found: Dictionary = look(from_slot)
	if found["health"] in [Health.GOOD, Health.RESTORED]:
		GameState.restore(found["run"])
		slot = from_slot
	return found["health"]

## {"health", "run"} for a slot, without touching the current run.
func look(at_slot: int) -> Dictionary:
	var worst: Health = Health.EMPTY
	for kind: String in ["json", "new", "bak"]:
		var found: Dictionary = _read(_path(kind, at_slot))
		if found["health"] == Health.GOOD:
			if kind != "json":
				found["health"] = Health.RESTORED
			return found
		if kind == "json" and found["health"] == Health.NEWER:
			return found
		if found["health"] != Health.EMPTY:
			worst = Health.DAMAGED
	return {"health": worst, "run": {}}

## the slot played last, or 0.
func latest() -> int:
	var best: int = 0
	var newest: int = -1
	for i: int in range(1, SLOTS + 1):
		if look(i)["health"] in [Health.GOOD, Health.RESTORED]:
			for kind: String in ["json", "new", "bak"]:
				var written: int = FileAccess.get_modified_time(_path(kind, i)) if FileAccess.file_exists(_path(kind, i)) else -1
				if written > newest:
					newest = written
					best = i
	return best

## whether any of the saves has come to the end of the chapter.
func any_finished() -> bool:
	return range(1, SLOTS + 1).any(func(at_slot: int) -> bool:
		var found: Dictionary = look(at_slot)
		return found["health"] in [Health.GOOD, Health.RESTORED] and found["run"]["beat"].is_empty())

func erase(at_slot: int) -> void:
	for kind: String in ["json", "new", "bak"]:
		if FileAccess.file_exists(_path(kind, at_slot)):
			DirAccess.remove_absolute(_path(kind, at_slot))

func _path(kind: String, at_slot: int = slot) -> String:
	return "%s/slot_%d.%s" % [folder, at_slot, kind]

func _swap_in(fresh: String) -> bool:
	var current: String = _path("json")
	if FileAccess.file_exists(current):
		# a file we cannot read is set aside, never overwritten. it may be all somebody has.
		var aside: String = _path("bak") if _read(current)["health"] == Health.GOOD else _path("broken")
		if FileAccess.file_exists(aside):
			DirAccess.remove_absolute(aside)
		if DirAccess.rename_absolute(current, aside) != OK:
			push_error("save_manager: cannot move %s aside" % current)
			return false
	var error: Error = DirAccess.rename_absolute(fresh, current)
	if error != OK:
		push_error("save_manager: cannot put the new save in place: %s" % error_string(error))
	return error == OK

func _pack(run: Dictionary) -> String:
	# json has one kind of number, so the checksum is taken from what a reader will see
	var as_read: Dictionary = JSON.parse_string(JSON.stringify(run, "", true, true))
	return JSON.stringify({"version": VERSION, "check": _checksum(as_read), "run": as_read}, "\t", false, true)

func _checksum(run: Dictionary) -> String:
	return JSON.stringify(run, "", true, true).sha256_text()

func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"health": Health.EMPTY, "run": {}}
	var damaged: Dictionary = {"health": Health.DAMAGED, "run": {}}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_BYTES:
		return damaged
	var bytes: PackedByteArray = file.get_buffer(file.get_length())
	file.close()
	if bytes.has(0):
		return damaged
	# a parser object reports a bad file through its return value. parse_string() would log an engine error.
	var json: JSON = JSON.new()
	if json.parse(bytes.get_string_from_utf8()) != OK or not json.data is Dictionary:
		return damaged
	var parsed: Dictionary = json.data
	var version: Variant = parsed.get("version")
	if version is float and version > VERSION:
		return {"health": Health.NEWER, "run": {}}
	if version != float(VERSION) or not parsed.get("run") is Dictionary:
		return damaged
	if parsed.get("check") != _checksum(parsed["run"]) or not GameState.find_fault(parsed["run"]).is_empty():
		return damaged
	return {"health": Health.GOOD, "run": parsed["run"]}
