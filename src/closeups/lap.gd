class_name Lap
extends Node2D
## her, asleep or not, on his knees. nothing here is ever described.

var small_ones: int = 0
var breath: float = 0.0

func _process(delta: float) -> void:
	breath = fmod(breath + delta * 0.45, 1.0)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Palette.SLATE_DARK)
	draw_rect(Rect2(110, 150, 260, 90), Palette.SLATE)
	var swell: float = 0.0 if Settings.on("reduced_motion") else sin(breath * TAU) * 2.0
	draw_circle(Vector2(240, 140), 46 + swell, Palette.FROST)
	for i: int in range(small_ones):
		draw_circle(Vector2(196 + i * 28, 186), 9, [Palette.LAMPLIGHT, Palette.RUST_ORANGE, Palette.ASH, Palette.BARK][i])
