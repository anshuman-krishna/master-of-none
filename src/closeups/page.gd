class_name Page
extends Node2D
## a year on one page: a few framed pictures that come up one after another. one of them wants a hand.
## the last is always the same strip of shore.

const PANELS: Array[Rect2] = [Rect2(12, 10, 146, 92), Rect2(12, 108, 146, 78), Rect2(164, 10, 304, 176), Rect2(12, 192, 456, 68)]
const WORK: int = 2
const SHORE: int = 3

var year: int
var shown: Array[float] = [0.0, 0.0, 0.0, 0.0]
## what the hand is doing in the big picture, for the page's own drawing.
var state: Dictionary = {}

func _init(which: int) -> void:
	year = which

func reveal(panel: int, seconds: float = 0.9) -> void:
	var tween: Tween = create_tween()
	tween.tween_method(func(value: float) -> void:
		shown[panel] = value
		queue_redraw(), 0.0, 1.0, seconds)
	await tween.finished

func set_state(key: String, value: Variant) -> void:
	state[key] = value
	queue_redraw()

func middle() -> Vector2:
	return PANELS[WORK].get_center()

func below() -> Vector2:
	return Vector2(PANELS[WORK].get_center().x, PANELS[WORK].end.y - 14)

## 0 in the first year, 1 in the last.
func water() -> float:
	return (year - 10) / 5.0

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Palette.DOCUMENT)
	for i: int in range(PANELS.size()):
		if shown[i] <= 0.0:
			continue
		var r: Rect2 = PANELS[i]
		draw_rect(r, Color(Palette.INK, shown[i]))
		draw_rect(r.grow(-1), Color(Palette.SLATE, shown[i]))
	if shown[SHORE] > 0.0:
		var shore: Rect2 = PANELS[SHORE].grow(-1)
		draw_rect(Rect2(shore.position, Vector2(180 + water() * 130, shore.size.y)), Color(Palette.WATER, shown[SHORE]))
		draw_rect(Rect2(shore.position + Vector2(330, 10), Vector2(90, 48)), Color(Palette.BARK, shown[SHORE]))
	Lettering.draw(self, PANELS[WORK].position + Vector2(6, 6), str(state), Lettering.Face.SPOKEN, Palette.FROST, 1)
