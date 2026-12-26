class_name Speech
extends Control
## plays one file from data/dialogue on screen: who speaks, what is thought, and the box that stays
## empty. see docs/DIALOGUE_FORMAT.md.

const FOLDER: String = "res://data/dialogue/ch0/%s.json"
const PORTRAITS: String = "res://assets/sprites/portraits/%s.png"
const LETTERS_PER_SECOND: float = 30.0
const PAUSES: Dictionary = {",": 0.15, ".": 0.35}
const ELLIPSIS_PAUSE: float = 0.6
const MARGIN: float = 8.0
const ANYWHERE: Rect2 = Rect2(36, 6, 408, 258)
## somebody who has not gone on by then may not know how. once they have, they do.
const IDLE_BEFORE_KEY: float = 5.0

static var _has_gone_on: bool = false

## speech that goes on by itself while the player is busy with something else.
var flows: bool = false
## a part of the picture that can be covered. whatever fits in there is said in there.
var place: Rect2
## without such a place, at the top of the screen when the bottom is where things are happening.
var on_top: bool = false
## waiting for the player to press on.
var waiting: bool = false

var _node: Dictionary = {}
var _text: TextBlock = TextBlock.new()
var _portrait: Texture2D
var _asked_on: bool = false
var _blink: float = 0.0
var _waited: float = 0.0
var _options: Array = []
var _picked: int = 0
var _word_left: float = -1.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP if not flows else Control.MOUSE_FILTER_IGNORE
	add_child(_text)
	Settings.changed.connect(_lay_out)

func play(id: String) -> void:
	var list: Array = _read(id)
	var nodes: Dictionary = {}
	for node: Dictionary in list:
		nodes[node["id"]] = node
	var at: String = list[0]["id"]
	while not at.is_empty():
		at = await _show(nodes[at])

## the box with nothing in it, until the player says the word. half said, it slips away again.
func fill(id: String, seconds: float) -> void:
	var act: Act = await _start_saying(id, seconds)
	await act.done
	_text.shown = -1
	await _pause(1.6)

## the same, but somebody talks over him after a few letters.
func cut_off(id: String, after: int, seconds: float) -> void:
	var act: Act = await _start_saying(id, seconds)
	while _text.shown < after:
		await act.going
	act.queue_free()

func _start_saying(id: String, seconds: float) -> Act:
	var line: Dictionary = _read(id)[0]
	_node = line.merged({"type": "mute"}, true)
	_text.text = line["text"]
	_text.shown = 0
	_lay_out()
	await _pause(1.2)
	# from here on a finger is for saying it, not for going on
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var act: Act = Act.new(Act.How.HOLD, "", seconds, frame().end - Vector2(40, 13))
	act.going.connect(func(progress: float, _busy: bool) -> void: _text.shown = int(progress * _text.text.length() + 0.001))
	add_child(act)
	return act

func _read(id: String) -> Array:
	var file: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FOLDER % id))
	return file["nodes"]

func _show(node: Dictionary) -> String:
	_node = node
	var next: String = node.get("next", "")
	match node["type"]:
		"say", "think":
			_text.text = TokenResolver.resolve(node["text"], GameState.pronoun, GameState.player_tokens, false)
			await _read_out()
		"document":
			_text.text = TokenResolver.resolve(node["text"], GameState.pronoun, GameState.player_tokens, true)
			_text.shown = -1
			_lay_out()
			await _wait_for_player()
		"mute":
			_text.text = ""
			_lay_out()
			await _pause(node["hold_ms"] / 1000.0)
		"choice":
			next = await _choose(node["options"])
		"set":
			GameState.set_flag(node["flag"], node["value"])
		"branch":
			next = node["if_true"] if GameState.get_flag(node["flag"]) else node["if_false"]
		"event":
			EventRegistry.dispatch(node["event"], node.get("args", {}))
	return next

func _read_out() -> void:
	_text.shown = 0
	_lay_out()
	_asked_on = false
	var speed: float = Settings.amount("text_speed")
	while _text.shown < _text.text.length():
		var last: String = _text.text[_text.shown]
		_text.shown += 1
		var rest: float = PAUSES.get(last, 0.0)
		if _text.text.substr(maxi(0, _text.shown - 3), 3) == "...":
			rest = ELLIPSIS_PAUSE
		await _pause((1.0 / LETTERS_PER_SECOND + rest) / speed)
		if _asked_on:
			_text.shown = _text.text.length()
	if flows:
		await _pause(1.2 + _text.text.length() * 0.06)
	else:
		await _wait_for_player()

func _wait_for_player() -> void:
	_asked_on = false
	waiting = true
	_waited = 0.0
	queue_redraw()
	while not _asked_on:
		await get_tree().process_frame
	waiting = false
	_has_gone_on = true

func _choose(options: Array) -> String:
	_options = options
	_picked = 0
	_text.text = ""
	_lay_out()
	await _wait_for_player()
	_options = []
	return options[_picked]["next"]

func _pause(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout

func _unhandled_input(event: InputEvent) -> void:
	if flows:
		return
	var step: int = Step.of(event).y if not _options.is_empty() else 0
	if step != 0:
		_picked = wrapi(_picked + step, 0, _options.size())
		queue_redraw()
	elif event.is_action_pressed("interact") and Act.newest() == null:
		_asked_on = true
	else:
		return
	get_viewport().set_input_as_handled()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if not _options.is_empty():
			var under: int = floori(((event as InputEventMouseButton).position.y - _text.position.y) / Lettering.line_height(Lettering.Face.SPOKEN))
			if under < 0 or under >= _options.size():
				return
			_picked = under
		_asked_on = true

func _process(delta: float) -> void:
	_blink = fmod(_blink + delta, 1.0)
	_waited += delta
	queue_redraw()

## what is covered on the screen right now.
func frame() -> Rect2:
	if _node.is_empty() or _node["type"] in ["set", "branch", "event", "end"]:
		return Rect2()
	var within: Rect2 = place if _fits_in_place() else ANYWHERE
	var tall: float = _height(within.size.x)
	return Rect2(within.position.x, within.position.y if _hangs() else within.end.y - tall, within.size.x, tall)

func _fits_in_place() -> bool:
	return _options.is_empty() and _height(place.size.x) + Frames.PORTRAIT <= place.size.y

func _hangs() -> bool:
	return place.position.y < 135.0 if _fits_in_place() else on_top

func _height(width: float) -> float:
	var line: int = Lettering.line_height(_text.face)
	var lines: int = maxi(_text.height_for(width - 2 * MARGIN) / line, 2) if _options.is_empty() else _options.size()
	return lines * line + 2 * MARGIN + (Lettering.line_height(Lettering.Face.SPOKEN) + 1 if _named() else 0)

func _named() -> bool:
	return _node.get("type", "") in ["say", "mute"] or _node.get("header", "") != ""

## the two jacks do not look the same. nobody else changes.
func _portrait_id() -> String:
	return _node["portrait"] + ("_" + GameState.who() if _node["speaker"] == "jack" else "")

func _lay_out() -> void:
	match _node.get("type", ""):
		"think":
			_text.color = Palette.FROST
			_text.italic = not Settings.on("reading_font")
			_text.face = Lettering.Face.SPOKEN
		"document":
			_text.color = Palette.INK
			_text.italic = false
			_text.face = Lettering.Face.PRINTED
		_:
			_text.color = Palette.INK
			_text.italic = false
			_text.face = Lettering.Face.SPOKEN
	_portrait = load(PORTRAITS % _portrait_id()) if _node.has("portrait") else null
	var box: Rect2 = frame()
	var down: float = MARGIN + (Lettering.line_height(Lettering.Face.SPOKEN) + 1 if _named() else 0)
	_text.position = box.position + Vector2(MARGIN, down)
	_text.size = Vector2(box.size.x - 2 * MARGIN, box.size.y - down - 2)
	queue_redraw()

func _draw() -> void:
	var box: Rect2 = frame()
	if not box.has_area():
		return
	match _node["type"]:
		"think":
			Frames.thought(self, box)
		"document":
			Frames.sheet(self, box)
			Lettering.draw(self, box.position + Vector2(MARGIN, MARGIN - 2), _node.get("header", ""), Lettering.Face.PRINTED, Palette.STONE)
		_:
			if _portrait != null:
				Frames.portrait(self, Vector2(box.position.x + MARGIN - 2, box.end.y - 1 if _hangs() else box.position.y + 1 - Frames.PORTRAIT), _portrait)
			Frames.paper(self, box)
			if _node.has("speaker"):
				Frames.tag(self, box.position + Vector2(MARGIN - 2, 4), _node["speaker"])
	for i: int in range(_options.size()):
		Lettering.draw(self, _text.position + Vector2(8, i * Lettering.line_height(Lettering.Face.SPOKEN)), _options[i]["text"],
			Lettering.Face.SPOKEN, Palette.EMBER if i == _picked else Palette.INK)
	if waiting and not _has_gone_on and _waited > IDLE_BEFORE_KEY:
		_draw_which_key(box)
	if waiting and _blink < 0.6:
		var tip: Vector2 = box.end - Vector2(9, 6)
		draw_colored_polygon([tip + Vector2(-3, -3), tip + Vector2(3, -3), tip], Palette.PALE_STEEL if _node["type"] == "think" else Palette.INK)
	elif _node["type"] == "mute" and _text.shown <= 0 and _blink < 0.5:
		draw_rect(Rect2(_text.position + Vector2(1, 6 * Lettering.scale()), Vector2(4, 1) * Lettering.scale()), Palette.CONCRETE)

## on the edge that has the picture behind it.
func _draw_which_key(box: Rect2) -> void:
	var keys: String = Hud.names(["interact"])
	var cap: Vector2 = Hud.key_size(keys)
	var at: Vector2 = Vector2(box.end.x - cap.x - 4, box.end.y + 3 if _hangs() else box.position.y - cap.y - 3)
	draw_rect(Rect2(at, cap).grow(2), Palette.NIGHT)
	Hud.draw_key(self, at, keys)
