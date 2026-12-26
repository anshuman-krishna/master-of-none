class_name Hud
extends Control
## which button does what, how far along a held button is, captions, and the small shine on the place
## to go next.

enum Hands { KEYS, PAD, MOUSE, FINGER }

## time to notice a caption, and then to read it without hurry.
const CAPTION_SECONDS: float = 2.0
const CAPTION_LETTERS_PER_SECOND: float = 12.0
const CAPTIONS_AT_ONCE: int = 2
const IDLE_BEFORE_GLINT: float = 4.0
## somebody who has never moved by then may not know how, or which of them they are.
const IDLE_BEFORE_WALK: float = 2.0
const OVERHEAD: Vector2 = Vector2(0, -36)
const PAD_NAMES: Dictionary = {
	JOY_BUTTON_A: "a", JOY_BUTTON_B: "b", JOY_BUTTON_X: "x", JOY_BUTTON_Y: "y", JOY_BUTTON_START: "start", JOY_BUTTON_BACK: "back",
	JOY_BUTTON_LEFT_SHOULDER: "lb", JOY_BUTTON_RIGHT_SHOULDER: "rb", JOY_BUTTON_DPAD_UP: "up", JOY_BUTTON_DPAD_DOWN: "down",
	JOY_BUTTON_DPAD_LEFT: "left", JOY_BUTTON_DPAD_RIGHT: "right",
}
## the same buttons with something else printed on them, by a word in the name that the pad gives itself.
const PLAYSTATION: Dictionary = {
	JOY_BUTTON_A: "cross", JOY_BUTTON_B: "circle", JOY_BUTTON_X: "square", JOY_BUTTON_Y: "triangle", JOY_BUTTON_START: "options",
	JOY_BUTTON_BACK: "share", JOY_BUTTON_LEFT_SHOULDER: "l1", JOY_BUTTON_RIGHT_SHOULDER: "r1",
}
const NINTENDO: Dictionary = {
	JOY_BUTTON_A: "b", JOY_BUTTON_B: "a", JOY_BUTTON_X: "y", JOY_BUTTON_Y: "x", JOY_BUTTON_START: "plus",
	JOY_BUTTON_BACK: "minus", JOY_BUTTON_LEFT_SHOULDER: "l", JOY_BUTTON_RIGHT_SHOULDER: "r",
}
const MAKERS: Dictionary = {
	"playstation": PLAYSTATION, "ps3": PLAYSTATION, "ps4": PLAYSTATION, "ps5": PLAYSTATION, "dualshock": PLAYSTATION, "dualsense": PLAYSTATION,
	"nintendo": NINTENDO, "switch": NINTENDO, "joy-con": NINTENDO,
}

## what was used last. a phone has nothing else.
static var hands: Hands = Hands.FINGER if OS.has_feature("web_android") or OS.has_feature("web_ios") else Hands.KEYS
static var _printed_on_pad: Dictionary = {}

var stage: Stage

## each with the seconds it still has, the oldest first.
var _captions: Dictionary = {}
var _glint: Vector2 = Vector2.INF
var _idle: float = 0.0
var _time: float = 0.0
var _has_walked: bool = false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Sound.heard.connect(caption)

func caption(text: String) -> void:
	if Settings.on("captions"):
		_captions[text] = CAPTION_SECONDS + text.length() / CAPTION_LETTERS_PER_SECOND
		if _captions.size() > CAPTIONS_AT_ONCE:
			_captions.erase(_captions.keys()[0])

## a place in the room, or Vector2.INF for none.
func glint(at: Vector2) -> void:
	_glint = at

func clear() -> void:
	_glint = Vector2.INF
	_captions.clear()

## what has to be done here. the rest is for whoever comes across it.
func goals() -> Array[Vector2]:
	var found: Array[Vector2] = []
	if _glint != Vector2.INF:
		found.append(_glint)
	if stage.room != null:
		for spot: Spot in stage.room.open_spots():
			if not spot.optional:
				found.append(spot.position)
	return found

## where a goal shines. one that is out of sight does so at the edge it lies behind.
func shown_at(goal: Vector2) -> Vector2:
	return stage.room.on_screen(goal).clamp(Vector2(8, 8), Vector2(472, 262))

static func is_pointing() -> bool:
	return hands == Hands.MOUSE or hands == Hands.FINGER

## what the player has to press, in the words of whatever they are holding.
static func button_name(action: String) -> String:
	return pad_name(action) if hands == Hands.PAD else key_name(action)

static func pad_name(action: String) -> String:
	var button: JoyButton = Settings.first_button(action)
	return _printed_on_pad.get(button, PAD_NAMES.get(button, "button %d" % button))

static func take_pad(called: String) -> void:
	_printed_on_pad = {}
	for word: String in MAKERS:
		if called.to_lower().contains(word):
			_printed_on_pad = MAKERS[word]

static func key_name(action: String) -> String:
	var key: Key = Settings.first_key(action)
	# keys are stored by where they sit. what is printed on them depends on the keyboard, and a browser
	# does not say.
	if not DisplayServer.get_name() in ["headless", "web"]:
		var printed: Key = DisplayServer.keyboard_get_keycode_from_physical(key)
		if printed != KEY_NONE:
			key = printed
	return OS.get_keycode_string(key).to_lower()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		# the engine makes a mouse press out of every touch
		hands = Hands.FINGER if event.device == InputEvent.DEVICE_ID_EMULATION else Hands.MOUSE
	elif event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.5):
		if hands != Hands.PAD:
			take_pad(Input.get_joy_name(event.device))
		hands = Hands.PAD
		_show_cursor(false)
	elif event is InputEventKey:
		hands = Hands.KEYS
		_show_cursor(false)
	elif event is InputEventMouseMotion:
		_show_cursor(true)

## it would lie in the middle of the picture for as long as somebody plays with the keys.
func _show_cursor(value: bool) -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_MOUSE):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_HIDDEN

func _process(delta: float) -> void:
	_time += delta
	for text: String in _captions.keys():
		_captions[text] -= delta
		if _captions[text] <= 0.0:
			_captions.erase(text)
	_idle = 0.0 if Input.is_anything_pressed() or Steering.way() != Vector2.ZERO else _idle + delta
	if stage.on_foot() and stage.room.jack.is_moving():
		_has_walked = true
	queue_redraw()

func _draw() -> void:
	_draw_glints()
	var act: Act = Act.newest()
	if act != null and act.lasted >= act.hint_after:
		if not act.other.is_empty():
			_draw_prompt(act.other_at, names(act.other_by), act.other, 0.0, Palette.ASH)
		_draw_prompt(act.at, _how_to(act), act.verb, act.progress)
	elif act == null and _is_lost():
		var verb: String = "where to go" if is_pointing() else "walk"
		_draw_prompt(stage.room.on_screen(stage.room.jack.position) + OVERHEAD, names(["move_left", "move_right", "move_up", "move_down"]), verb)
	if not _captions.is_empty():
		_draw_captions()

func _is_lost() -> bool:
	return not _has_walked and stage.on_foot() and _idle > IDLE_BEFORE_WALK and not goals().is_empty()

func _draw_glints() -> void:
	if not stage.on_foot() or (_idle < IDLE_BEFORE_GLINT and _glint == Vector2.INF):
		return
	for goal: Vector2 in goals():
		var at: Vector2 = shown_at(goal)
		var wide: float = 2.0 + (0.0 if Settings.on("reduced_motion") else 1.5 * absf(sin(_time * 2.6)))
		draw_rect(Rect2(at - Vector2(wide, 0.5), Vector2(wide * 2, 1)), Palette.HEARTH)
		draw_rect(Rect2(at - Vector2(0.5, wide), Vector2(1, wide * 2)), Palette.HEARTH)

func _draw_captions() -> void:
	var lines: Array[String] = []
	for text: String in _captions:
		lines.append("(%s)" % text)
	var block: Rect2 = caption_frame(lines)
	var row: Vector2 = Vector2(0, block.size.y + 1) / lines.size()
	for i: int in range(lines.size()):
		var wide: float = Lettering.measure(lines[i], Lettering.Face.SPOKEN) + 6
		var r: Rect2 = Rect2(block.position + row * i + Vector2(floorf((block.size.x - wide) * 0.5), 0), Vector2(wide, row.y - 1))
		draw_rect(r, Color(Palette.NIGHT, 0.85))
		Lettering.draw(self, r.position + Vector2(3, 1), lines[i], Lettering.Face.SPOKEN, Palette.PALE_STEEL)

## the place for all of them together: at the bottom, and out of the way of what is being said or asked.
func caption_frame(lines: Array[String]) -> Rect2:
	var wide: float = 0.0
	for line: String in lines:
		wide = maxf(wide, Lettering.measure(line, Lettering.Face.SPOKEN) + 6)
	var tall: float = lines.size() * (Lettering.line_height(Lettering.Face.SPOKEN) + 2) - 1
	var r: Rect2 = Rect2(roundf(240 - wide * 0.5), 252 - tall, wide, tall)
	var said: Rect2 = stage.covered()
	if r.intersects(said):
		if said.position.x > r.size.x + 8:
			r.position.x = said.position.x - r.size.x - 4
		else:
			r.position.y = said.position.y - r.size.y - 4
	var act: Act = Act.newest()
	if act != null and r.intersects(frame_of(act).grow(4)):
		r.position.y = frame_of(act).position.y - r.size.y - 5
	return r

static func names(actions: Array[String]) -> String:
	if is_pointing():
		return "tap" if hands == Hands.FINGER else "click"
	var all: String = "/".join(actions.map(button_name))
	if all == "left/right/up/down":
		return "stick" if hands == Hands.PAD else "arrows"
	return all

static func _how_to(act: Act) -> String:
	var held: bool = act.how == Act.How.HOLD and not Settings.on("tap_instead_of_hold")
	if act.how == Act.How.STILL:
		return ""
	if is_pointing() and (held or act.how == Act.How.STEER):
		return "hold" if held else "drag"
	return "hold " + names(act.actions) if held else names(act.actions)

## where the prompt for this one is on the screen.
func frame_of(act: Act) -> Rect2:
	return _frame(act.at, _how_to(act), act.verb)

static func _cap(keys: String) -> float:
	return 0.0 if keys.is_empty() else key_size(keys).x

func _frame(at: Vector2, keys: String, verb: String) -> Rect2:
	var tall: int = Lettering.line_height(Lettering.Face.SPOKEN)
	var words: float = Lettering.measure(verb, Lettering.Face.SPOKEN)
	var wide: float = _cap(keys) + words + (4.0 if not keys.is_empty() and words > 0.0 else 0.0)
	# larger text grows upwards, away from the thing it belongs to
	var foot: Vector2 = at + Vector2(0, 5) if at != Act.CORNER else Vector2(240, 245)
	return Rect2(Vector2(clampf(foot.x - wide * 0.5, 6, 474 - wide), clampf(foot.y - tall, 4, 258 - tall)).round(), Vector2(wide, tall))

## the cap of a key with its name on it, filling up from the left while it is held.
static func draw_key(on: CanvasItem, at: Vector2, keys: String, color: Color = Palette.PALE_STEEL, progress: float = 0.0) -> void:
	var key: Rect2 = Rect2(at, key_size(keys))
	on.draw_rect(key, color)
	on.draw_rect(Rect2(key.position + Vector2(0, key.size.y - 1), Vector2(key.size.x, 1)), Palette.CONCRETE)
	if progress > 0.0:
		on.draw_rect(Rect2(key.position, Vector2(key.size.x * progress, key.size.y)), Palette.LAMPLIGHT)
	Lettering.draw(on, at + Vector2(3, 1), keys, Lettering.Face.SPOKEN, Palette.INK)

static func key_size(keys: String) -> Vector2:
	return Vector2(Lettering.measure(keys, Lettering.Face.SPOKEN) + 6.0, Lettering.line_height(Lettering.Face.SPOKEN))

func _draw_prompt(at: Vector2, keys: String, verb: String, progress: float = 0.0, ink: Color = Palette.FROST) -> void:
	var face: Lettering.Face = Lettering.Face.SPOKEN
	var r: Rect2 = _frame(at, keys, verb)
	var cap: float = _cap(keys)
	draw_rect(r.grow_individual(3, 2, 3, 2), Color(Palette.NIGHT, 0.88))
	if cap > 0.0:
		draw_key(self, r.position, keys, Palette.PALE_STEEL if ink == Palette.FROST else ink, progress)
	elif progress > 0.0:
		draw_rect(Rect2(r.position + Vector2(0, r.size.y), Vector2(r.size.x * progress, 1)), Palette.LAMPLIGHT)
	Lettering.draw(self, Vector2(r.end.x - Lettering.measure(verb, face), r.position.y + 1), verb, face, ink)
