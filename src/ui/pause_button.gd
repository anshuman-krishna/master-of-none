class_name PauseButton
extends Control
## for whoever has no escape key in reach. only there while a mouse or a finger is playing.

const BAR: Vector2 = Vector2(3, 9)

var stage: Stage

func _process(_delta: float) -> void:
	visible = Hud.is_pointing() and stage.telling != null and not stage.menus.is_open() and not stage.cover.is_shut()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		stage.menus.open_pause()

func _draw() -> void:
	var at: Vector2 = Vector2(size.x - 16, 7)
	draw_rect(Rect2(at - Vector2(4, 3), Vector2(17, BAR.y + 6)), Color(Palette.NIGHT, 0.6))
	for i: int in range(2):
		draw_rect(Rect2(at + Vector2(i * 6, 0), BAR), Palette.PALE_STEEL)
