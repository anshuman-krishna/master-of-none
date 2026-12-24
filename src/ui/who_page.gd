class_name WhoPage
extends Control
## the boy or the girl. both are called jack.

signal chosen(pronoun: GameState.Pronoun)
signal backed_out

var _picked: int = 0
var _figures: Array[Actor] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for i: int in range(2):
		var figure: Actor = Actor.new()
		figure.sprite_frames = load(Jack.SHEET % ["09", ["boy", "girl"][i]])
		figure.position = Vector2(200 + i * 80, 170)
		figure.scale = Vector2(2, 2)
		add_child(figure)
		_figures.append(figure)
	_pick(0)

func _pick(which: int) -> void:
	_picked = which
	for i: int in range(2):
		_figures[i].modulate = Color.WHITE if i == which else Color(0.3, 0.33, 0.42)
		_figures[i].pose = "walk" if i == which and not Settings.on("reduced_motion") else "idle"
	queue_redraw()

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
	draw_rect(Rect2(Vector2.ZERO, size), Palette.NIGHT)
	draw_rect(Rect2(168 + _picked * 80, 166, 64, 8), Palette.SLATE_DARK)
	_write("who is it?", 40, Palette.FROST)
	_write(["a boy", "a girl"][_picked], 184, Palette.HEARTH)  # about: the choice itself
	_write("either way, everybody says jack.", 226, Palette.CONCRETE)

func _write(text: String, y: float, color: Color) -> void:
	Lettering.draw(self, Vector2(floorf(240 - Lettering.measure(text, Lettering.Face.SPOKEN) * 0.5), y), text, Lettering.Face.SPOKEN, color)
