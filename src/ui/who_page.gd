class_name WhoPage
extends Control
## the boy or the girl, at the window of the room where it begins. both are called jack.

signal chosen(pronoun: GameState.Pronoun)
signal backed_out

const WALL: Texture2D = preload("res://assets/sprites/closeups/outside.png")
const FRAME: Texture2D = preload("res://assets/sprites/closeups/outside_frame.png")
const CURTAIN: Texture2D = preload("res://assets/sprites/closeups/outside_curtain.png")
const CHILDREN: Array[Texture2D] = [
	preload("res://assets/sprites/closeups/outside_boy.png"), preload("res://assets/sprites/closeups/outside_girl.png"),
]
const HALVES: Array[Rect2] = [Rect2(142, 42, 94, 120), Rect2(244, 42, 94, 120)]
const BETWEEN_BLINKS: float = 3.4

enum Look { OPEN, SHUT, SHADOW }

var _picked: int = 0
var _curtain: float = HALVES[1].position.x
var _sliding: Tween
var _awake: float = 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(delta: float) -> void:
	_awake = fmod(_awake + delta, BETWEEN_BLINKS)
	queue_redraw()

func _pick(which: int) -> void:
	_picked = which
	if _sliding != null:
		_sliding.kill()
	_sliding = create_tween()
	_sliding.tween_property(self, "_curtain", HALVES[1 - which].position.x, 0.0 if Settings.on("reduced_motion") else 0.4) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var answer: Callable = Callable()
	if event.is_action_pressed("move_left") or event.is_action_pressed("move_right") \
			or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		answer = _pick.bind(1 - _picked)
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		answer = chosen.emit.bind(_picked)
	elif event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		answer = backed_out.emit
	if answer.is_valid():
		get_viewport().set_input_as_handled()
		Sound.tick()
		answer.call()

func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouse:
		return
	var under: int = 0 if (event as InputEventMouse).position.x < 240 else 1
	if under != _picked:
		_pick(under)
	elif event is InputEventMouseButton and event.is_pressed() and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		chosen.emit(_picked as GameState.Pronoun)
	accept_event()

func _draw() -> void:
	draw_texture(WALL, Vector2.ZERO)
	for which: int in range(2):
		_stand(which, Look.SHUT if _awake > BETWEEN_BLINKS - 0.14 else Look.OPEN)
	draw_texture(CURTAIN, Vector2(roundf(_curtain), HALVES[0].position.y))
	if is_equal_approx(_curtain, HALVES[1 - _picked].position.x):
		_stand(1 - _picked, Look.SHADOW)
	draw_texture(FRAME, Vector2.ZERO)
	_write("who is it?", 10, Palette.FROST)
	var half: float = _write(["a boy", "a girl"][_picked], 188, Palette.HEARTH) * 0.5  # about: the choice itself
	for side: int in [-1, 1]:
		var tip: Vector2 = Vector2(240 + side * (half + 14), 188 + Lettering.line_height(Lettering.Face.SPOKEN) * 0.5 - 1)
		draw_colored_polygon([tip, tip + Vector2(-side * 4, -3), tip + Vector2(-side * 4, 3)], Palette.HEARTH)
	_write("either way, everybody says jack.", 232, Palette.PALE_STEEL)

func _stand(which: int, look: Look) -> void:
	var picture: Texture2D = CHILDREN[which]
	var one: Vector2 = Vector2(picture.get_width() / float(Look.size()), picture.get_height())
	draw_texture_rect_region(picture, Rect2(HALVES[which].end - one, one), Rect2(Vector2(one.x * look, 0), one))

func _write(text: String, y: float, color: Color) -> float:
	var wide: float = Lettering.measure(text, Lettering.Face.SPOKEN)
	Lettering.draw(self, Vector2(floorf(240 - wide * 0.5), y), text, Lettering.Face.SPOKEN, color)
	return wide
