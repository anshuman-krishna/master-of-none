class_name FarBank
extends Node2D
## the lake from his window. somebody very small on the other side.

var figure: bool = false
var sink: float = 0.0

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Palette.NIGHT)
	draw_rect(Rect2(60, 30, 360, 200), Palette.DUSK)
	draw_circle(Vector2(300, 110 + sink * 40), 18, Palette.HEARTH)
	draw_rect(Rect2(60, 118, 360, 14), Palette.INK)
	draw_rect(Rect2(60, 132, 360, 98), Palette.POND)
	if figure:
		draw_rect(Rect2(206, 108, 3, 10), Palette.INK)
	draw_rect(Rect2(236, 30, 8, 200), Palette.INK)
