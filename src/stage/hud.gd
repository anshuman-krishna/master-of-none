class_name Hud
extends Control
## which button does what, how far along a held button is, captions, and the small shine on the place
## to go next.

const CAPTION_SECONDS: float = 3.0
const IDLE_BEFORE_GLINT: float = 4.0
const PAD_NAMES: Dictionary = {
	JOY_BUTTON_A: "a", JOY_BUTTON_B: "b", JOY_BUTTON_X: "x", JOY_BUTTON_Y: "y", JOY_BUTTON_START: "start", JOY_BUTTON_BACK: "back",
	JOY_BUTTON_LEFT_SHOULDER: "lb", JOY_BUTTON_RIGHT_SHOULDER: "rb", JOY_BUTTON_DPAD_UP: "up", JOY_BUTTON_DPAD_DOWN: "down",
	JOY_BUTTON_DPAD_LEFT: "left", JOY_BUTTON_DPAD_RIGHT: "right",
}

static var on_pad: bool = false

var stage: Stage

var _caption: String = ""
var _caption_left: float = 0.0
var _glint: Vector2 = Vector2.INF
var _idle: float = 0.0
var _time: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Sound.heard.connect(caption)

func caption(text: String) -> void:
	if Settings.on("captions"):
		_caption = text
		_caption_left = CAPTION_SECONDS

## a place in the room, or Vector2.INF for none.
func glint(at: Vector2) -> void:
	_glint = at

func clear() -> void:
	_glint = Vector2.INF
	_caption_left = 0.0

func goals() -> Array[Vector2]:
	var found: Array[Vector2] = []
	if _glint != Vector2.INF:
		found.append(_glint)
	if stage.room != null:
		for spot: Spot in stage.room.open_spots():
			found.append(spot.position)
	return found

## what the player has to press, in the words of whatever they are holding.
static func button_name(action: String) -> String:
	return pad_name(action) if on_pad else key_name(action)

static func pad_name(action: String) -> String:
	var button: JoyButton = Settings.first_button(action)
	return PAD_NAMES.get(button, "button %d" % button)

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
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.5):
		on_pad = true
	elif event is InputEventKey:
		on_pad = false

func _process(delta: float) -> void:
	_time += delta
	_caption_left = maxf(0.0, _caption_left - delta)
	_idle = 0.0 if Input.is_anything_pressed() else _idle + delta
	queue_redraw()

func _draw() -> void:
	_draw_glints()
	var act: Act = Act.newest()
	if act != null and act.lasted >= act.hint_after:
		_draw_act(act)
	if _caption_left > 0.0:
		_draw_label(Vector2(240, 252 - Lettering.line_height(Lettering.Face.SPOKEN)), "(%s)" % _caption, Palette.PALE_STEEL)

func _draw_glints() -> void:
	if stage.cover.is_shut() or stage.room == null or stage.room.jack == null or not stage.room.jack.free:
		return
	if _idle < IDLE_BEFORE_GLINT and _glint == Vector2.INF:
		return
	for goal: Vector2 in goals():
		var at: Vector2 = stage.room.on_screen(goal).clamp(Vector2(8, 8), Vector2(472, 262))
		var wide: float = 2.0 + (0.0 if Settings.on("reduced_motion") else 1.5 * absf(sin(_time * 2.6)))
		draw_rect(Rect2(at - Vector2(wide, 0.5), Vector2(wide * 2, 1)), Palette.HEARTH)
		draw_rect(Rect2(at - Vector2(0.5, wide), Vector2(1, wide * 2)), Palette.HEARTH)

func _draw_label(middle: Vector2, text: String, color: Color) -> Rect2:
	var face: Lettering.Face = Lettering.Face.SPOKEN
	var size_of: Vector2 = Vector2(Lettering.measure(text, face), Lettering.line_height(face))
	var r: Rect2 = Rect2((middle - Vector2(size_of.x * 0.5, 0)).round(), size_of)
	draw_rect(r.grow_individual(3, 1, 3, 0), Color(Palette.NIGHT, 0.75))
	Lettering.draw(self, r.position, text, face, color)
	return r

func _draw_act(act: Act) -> void:
	if not act.instead.is_empty():
		_draw_label(act.instead_at, act.instead, Palette.CONCRETE)
	var face: Lettering.Face = Lettering.Face.SPOKEN
	var keys: PackedStringArray = []
	if act.how != Act.How.STILL:
		for action: String in act.actions:
			keys.append(button_name(action))
	var label: String = "/".join(keys)
	if act.how == Act.How.HOLD and not Settings.on("tap_instead_of_hold"):
		label = "hold " + label
	var tall: int = Lettering.line_height(face)
	var cap: float = Lettering.measure(label, face) + 6 if not label.is_empty() else 0.0
	var words: float = Lettering.measure(act.verb, face)
	var wide: float = cap + (4.0 if cap > 0.0 and words > 0.0 else 0.0) + words
	var middle: Vector2 = act.at if act.at != Act.CORNER else Vector2(240, 250 - tall)
	var left: Vector2 = Vector2(clampf(middle.x - wide * 0.5, 6, 474 - wide), clampf(middle.y - tall * 0.5, 4, 258 - tall)).round()
	draw_rect(Rect2(left - Vector2(3, 2), Vector2(wide + 6, tall + 4)), Color(Palette.NIGHT, 0.8))
	if cap > 0.0:
		var key: Rect2 = Rect2(left, Vector2(cap, tall))
		draw_rect(key, Palette.PALE_STEEL)
		draw_rect(Rect2(key.position + Vector2(0, tall - 1), Vector2(cap, 1)), Palette.CONCRETE)
		if act.progress > 0.0:
			draw_rect(Rect2(key.position, Vector2(cap * act.progress, tall)), Palette.LAMPLIGHT)
		Lettering.draw(self, left + Vector2(3, 1), label, face, Palette.INK)
	elif act.progress > 0.0:
		draw_rect(Rect2(left + Vector2(0, tall), Vector2(wide * act.progress, 1)), Palette.LAMPLIGHT)
	Lettering.draw(self, left + Vector2(wide - words, 1), act.verb, face, Palette.FROST)
