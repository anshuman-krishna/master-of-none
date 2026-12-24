class_name Mosquitoes
extends Node2D
## a few specks that never settle, over whatever they are a child of.

const HOW_MANY: int = 4
const REACH: Vector2 = Vector2(17, 11)
const HOVER: float = 24.0
const LEAVING: float = 1.6

var _time: float = randf() * 100.0
var _gone: float = -1.0

func _ready() -> void:
	z_index = 3
	material = CanvasItemMaterial.new()
	(material as CanvasItemMaterial).light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED

func leave() -> void:
	_gone = 0.0

func _process(delta: float) -> void:
	_time += delta * (0.35 if Settings.on("reduced_motion") else 1.0)
	if _gone >= 0.0:
		_gone += delta
		if _gone > LEAVING:
			queue_free()
	queue_redraw()

func _draw() -> void:
	var away: float = maxf(_gone, 0.0) / LEAVING
	for i: int in range(HOW_MANY):
		var t: float = _time * (1.0 + i * 0.13) + i * 7.0
		var at: Vector2 = Vector2(sin(t * 2.3) + 0.5 * sin(t * 7.1), cos(t * 3.1) + 0.5 * sin(t * 5.3 + i)) / 1.5 * REACH
		at.y -= HOVER + away * away * 70.0
		draw_rect(Rect2(at.round(), Vector2.ONE), Color(Palette.PALE_STEEL, 1.0 - away))
