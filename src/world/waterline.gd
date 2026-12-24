class_name Waterline
extends Node2D
## hides somebody's feet when they stand in water, with a small ring where the surface breaks.

var deep: float = 0.0:
	set(value):
		deep = value
		visible = value > 0.0
var color: Color = Palette.POND
var _time: float = 0.0

func _process(delta: float) -> void:
	if visible:
		_time += delta
		queue_redraw()

func _draw() -> void:
	var up: float = roundf(clampf(deep * 40.0, 2.0, 9.0))
	draw_rect(Rect2(-9, -up, 18, up + 3), color)
	var ring: float = 1.0 if fmod(_time, 1.0) < 0.5 else 0.0
	draw_rect(Rect2(-9 - ring, -up, 5, 1), Palette.ICE)
	draw_rect(Rect2(3 + ring, -up, 7, 1), Palette.ICE)
	draw_rect(Rect2(-6, 2 + ring, 11, 1), Palette.COLD_BLUE)
