extends RefCounted
## what a line has to keep to before a player reads it. lint_dialogue.gd walks the files with these, and
## the system tests hand them lines that break each one.

const LONGEST: int = 120
## copies, because the real lists sit behind autoloads that a script started with -s does not have.
## the system tests compare them.
const EVENTS: PackedStringArray = ["give_item", "advance_day", "start_cutscene", "trigger_letter", "increase_skill"]
const PLAYER_TOKENS: PackedStringArray = ["kitten_1", "kitten_2", "kitten_3"]
## words that fit only one of the two children. jack is whoever the player picked, so these have to be
## tokens. a line that means somebody else says so, with "note": "about the father" in a scene and with
## # about: the father after it in a script.
const GENDERED: String = "(?i)\\b(he|him|his|himself|son|boy|she|her|hers|herself|daughter|girl)\\b"

static func in_scene(scene: Variant, speakers: Dictionary) -> PackedStringArray:
	var faults: PackedStringArray = []
	if not scene is Dictionary or not scene.get("nodes") is Array or (scene["nodes"] as Array).is_empty():
		return ["has no nodes"]
	var by_id: Dictionary = {}
	for node: Variant in scene["nodes"]:
		if not node is Dictionary or not node.has("id"):
			faults.append("has a node with no id")
			continue
		if by_id.has(node["id"]):
			faults.append("has two nodes called '%s'" % node["id"])
		by_id[node["id"]] = node
	for id: String in by_id:
		for fault: String in _in_node(by_id[id], speakers):
			faults.append("node '%s' %s" % [id, fault])
		for target: String in _leads_to(by_id[id]):
			if not by_id.has(target):
				faults.append("node '%s' leads to '%s', which does not exist" % [id, target])
	var reached: Dictionary = {}
	var open: Array = [scene["nodes"][0].get("id")]
	while not open.is_empty():
		var id: Variant = open.pop_back()
		if by_id.has(id) and not reached.has(id):
			reached[id] = true
			open.append_array(_leads_to(by_id[id]))
	for id: String in by_id:
		if not reached.has(id):
			faults.append("node '%s' is never reached" % id)
	return faults

static func in_line(text: String, about_somebody_else: bool = false) -> PackedStringArray:
	var faults: PackedStringArray = []
	if text.contains("\u2014"):
		faults.append("has an em dash")
	var word: RegExMatch = RegEx.create_from_string(GENDERED).search(text)
	if word != null and not about_somebody_else:
		faults.append("says '%s' where a token belongs" % word.get_string())
	for token: RegExMatch in RegEx.create_from_string("\\{(\\w*)\\}").search_all(text):
		if not TokenResolver.PRONOUN_TABLE.has(token.get_string(1)) and not PLAYER_TOKENS.has(token.get_string(1)):
			faults.append("uses {%s}, which nothing fills in" % token.get_string(1))
	return faults

## every sentence in the code: prompts, menus, cards, the words after a skipped scene.
static func in_script(source: String) -> PackedStringArray:
	var faults: PackedStringArray = []
	var literal: RegEx = RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"")
	var lines: PackedStringArray = source.split("\n")
	for i: int in range(lines.size()):
		if lines[i].strip_edges().begins_with("#"):
			continue
		for found: RegExMatch in literal.search_all(lines[i]):
			if found.get_string(1).contains(" "):
				for fault: String in in_line(found.get_string(1), lines[i].contains("# about: ")):
					faults.append("line %d %s" % [i + 1, fault])
	return faults

## every string anywhere in a piece of data.
static func in_data(data: Variant) -> PackedStringArray:
	var faults: PackedStringArray = []
	if data is String:
		return in_line(data)
	if data is Dictionary or data is Array:
		for part: Variant in (data.values() if data is Dictionary else data):
			faults.append_array(in_data(part))
	return faults

static func _in_node(node: Dictionary, speakers: Dictionary) -> PackedStringArray:
	var faults: PackedStringArray = []
	var kind: String = node.get("type", "")
	var lines: PackedStringArray = [str(node.get("text", ""))]
	match kind:
		"say", "mute":
			faults.append_array(_of_speaker(node, speakers))
		"choice":
			lines = [str(node["prompt"]) if node.get("prompt") != null else ""]
			for option: Variant in node.get("options", []):
				lines.append(str(option.get("text", "")))
		"document":
			lines.append(str(node.get("header", "")))
		"event":
			if not EVENTS.has(node.get("event", "")):
				faults.append("uses the event '%s', which is not registered" % node.get("event", ""))
		"think", "set", "branch", "end":
			pass
		_:
			faults.append("has the unknown type '%s'" % kind)
	for line: String in lines:
		faults.append_array(in_line(line, str(node.get("note", "")).begins_with("about ")))
		if kind != "document" and line != line.to_lower():
			faults.append("has a capital letter")
		if line.length() > LONGEST:
			faults.append("is over %d characters" % LONGEST)
		if line.contains("{full_name}") and node.get("note", "") != "only full name line":
			faults.append("uses {full_name} without the note 'only full name line'")
	return faults

static func _of_speaker(node: Dictionary, speakers: Dictionary) -> PackedStringArray:
	var speaker: String = node.get("speaker", "")
	if not speakers.has(speaker):
		return ["has the unknown speaker '%s'" % speaker]
	if node.has("portrait") and not (speakers[speaker] as Array).has(node["portrait"]):
		return ["has the unknown portrait '%s'" % node["portrait"]]
	return []

static func _leads_to(node: Dictionary) -> PackedStringArray:
	var targets: PackedStringArray = []
	for key: String in ["next", "if_true", "if_false"]:
		if node.get(key) != null:
			targets.append(node[key])
	for option: Variant in node.get("options", []):
		targets.append(str(option.get("next", "")))
	return targets
