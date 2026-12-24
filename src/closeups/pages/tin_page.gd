class_name TinPage
extends Page
## one tin on the sill, and what is in it.

const SOIL: Vector2 = Vector2(151, 87)
const SOIL_SIZE: Vector2 = Vector2(39, 6)
const ROOTS: Vector2 = Vector2(70, 90)
const CUP: Vector2 = Vector2(136, 2)
const LIP: Vector2 = Vector2(156, 52)
const FINGERTIP: Vector2 = Vector2(28, 14)

enum Growing { BROWN, NOTHING, SEED, SPROUT }

var growing: Growing = Growing.BROWN
var wet: float = 0.0
var pouring: bool = false
var pulled: float = 0.0

var _since: float = 0.0

func _init() -> void:
	super(12)

func now(what: Growing) -> void:
	growing = what
	_since = 0.0

func _process(delta: float) -> void:
	_since += delta
	super(delta)

func paint(on: Control) -> void:
	var ground: PackedVector2Array = []
	for i: int in range(24):
		ground.append(SOIL + Vector2.from_angle(i * TAU / 24.0) * SOIL_SIZE)
	on.draw_colored_polygon(ground, Color(Palette.BARK, wet))
	match growing:
		Growing.BROWN:
			on.draw_texture(preload(ART + "dead_plant.png"), (SOIL - ROOTS - Vector2(0, pulled * pulled * 130.0)).round())
		Growing.SEED:
			on.draw_rect(Rect2(SOIL + Vector2(-1, -1), Vector2(3, 2)), Palette.INK)
		Growing.SPROUT:
			strip(on, preload(ART + "sprout.png"), 2, 0 if _since < 1.0 else 1, SOIL - Vector2(20, 29))
	on.draw_texture(preload(ART + "12_front.png"), Vector2.ZERO)
	if growing == Growing.SEED and _since < 0.7:
		on.draw_texture(preload("res://assets/sprites/closeups/hand_open.png"), (SOIL - FINGERTIP + Vector2(0, sin(_since * 6.0) * 5.0 - 4.0)).round())
	if pouring:
		for i: int in range(7):
			var fallen: float = fmod(time * 2.4 + i / 7.0, 1.0)
			on.draw_rect(Rect2((LIP + Vector2(i % 3 - 1, fallen * 34.0)).round(), Vector2(1 + i % 2, 4)), Palette.ICE if i % 2 else Palette.FROST)
		on.draw_texture(preload(ART + "pouring.png"), CUP)
