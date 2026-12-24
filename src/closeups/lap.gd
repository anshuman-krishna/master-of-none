class_name Lap
extends Node2D
## her, on his knees, round however many there are by now. nothing here is ever described.

const ART: String = "res://assets/sprites/closeups/"
const HER: Vector2 = Vector2(124, 78)
const HER_CELL: Vector2 = Vector2(224, 184)
const BREATHS: int = 4
const THEM: Array[Vector2] = [Vector2(184, 160), Vector2(214, 166), Vector2(186, 184), Vector2(216, 190)]
const THEIR_CELL: Vector2 = Vector2(62, 38)
const LEFT_HAND: Vector2 = Vector2(-6, 84)
const RIGHT_HAND: Vector2 = Vector2(356, 84)
const WASHING: float = 3.4

var _here: Array[float] = []
var _breath: float = 0.0
var _washing: float = 0.0

## she bends down, and when she looks up again there is one more.
func another() -> void:
	_here.append(0.0)
	_washing = WASHING
	Sound.play("washing")

func _process(delta: float) -> void:
	_washing = maxf(0.0, _washing - delta)
	if not Settings.on("reduced_motion"):
		_breath = fmod(_breath + delta * (1.5 if _washing > 0.0 else 0.4), 1.0)
	if not _here.is_empty():
		_here[-1] = minf(_here[-1] + delta / WASHING * 1.6, 1.0)
	queue_redraw()

func _draw() -> void:
	draw_texture(preload(ART + "lap.png"), Vector2.ZERO)
	var frame: int = int(_breath * BREATHS) + (BREATHS if _washing > 0.0 else 0)
	draw_texture_rect_region(preload(ART + "lap_cat.png"), Rect2(HER, HER_CELL), Rect2(Vector2(HER_CELL.x * frame, 0), HER_CELL))
	for i: int in range(_here.size()):
		var pushing: int = int(fmod(_breath * 2.0 + i * 0.37, 1.0) * 2.0)
		var from: Rect2 = Rect2(Vector2(THEIR_CELL.x * (i * 2 + pushing), 0), THEIR_CELL)
		draw_texture_rect_region(preload(ART + "lap_kittens.png"), Rect2(THEM[i], THEIR_CELL), from, Color(1, 1, 1, _here[i]))
	var hand: Texture2D = preload(ART + "hand_resting.png")
	draw_texture(hand, RIGHT_HAND)
	draw_texture_rect(hand, Rect2(LEFT_HAND, Vector2(-hand.get_width(), hand.get_height())), false)
