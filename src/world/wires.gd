@tool
class_name Wires
extends Node2D
## what hangs between the poles. each point is the foot of one.

const HOOKS: Array[Vector2] = [Vector2(2, -121), Vector2(23, -121)]
const SAG: float = 13.0

@export var poles: PackedVector2Array:
	set(value):
		poles = value
		queue_redraw()

func _draw() -> void:
	for i: int in range(poles.size() - 1):
		for hook: Vector2 in HOOKS:
			_hang(poles[i] + hook, poles[i + 1] + hook)

func _hang(from: Vector2, to: Vector2) -> void:
	var before: float = from.y
	for x: int in range(int(from.x), int(to.x)):
		var along: float = (x - from.x) / (to.x - from.x)
		var y: float = roundf(lerpf(from.y, to.y, along) + SAG * 4.0 * along * (1.0 - along))
		draw_rect(Rect2(x, minf(y, before), 1, 1.0 + absf(y - before)), Palette.INK)
		before = y
