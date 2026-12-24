class_name NailsPage
extends Page
## one hammer, three nails.

const NAILS: Array[Vector2] = [Vector2(56, 94), Vector2(80, 122), Vector2(88, 92)]
const LONG: float = 28.0
const STRIKE: Vector2 = Vector2(24, 118)

var _driven: float = 0.0
var _hammer: Vector2 = Vector2(150, 40)
var _down_for: float = 0.0

func _init() -> void:
	super(10)

## how many are in, the last one maybe only part of the way.
func drive(nails: float) -> void:
	_driven = nails
	_down_for = 0.13

func _sticking_out(nail: int) -> float:
	return LONG * (1.0 - clampf(_driven - nail, 0.0, 1.0))

func _process(delta: float) -> void:
	_down_for = maxf(0.0, _down_for - delta)
	if _down_for <= 0.0:
		var nail: int = mini(int(_driven + 0.01), NAILS.size() - 1)
		var over: Vector2 = NAILS[nail] - Vector2(0, _sticking_out(nail)) if _driven < NAILS.size() - 0.01 else Vector2(210, 70)
		_hammer = _hammer.lerp(over, 1.0 - exp(-delta * 14.0))
	super(delta)

func paint(on: Control) -> void:
	var nail: Texture2D = preload(ART + "nail.png")
	for i: int in range(NAILS.size()):
		var out: float = roundf(_sticking_out(i)) + 4.0
		on.draw_texture_rect_region(nail, Rect2(NAILS[i] - Vector2(5, out), Vector2(11, out)), Rect2(0, 0, 11, out))
	strip(on, preload(ART + "hammer.png"), 2, 1 if _down_for > 0.0 else 0, _hammer - STRIKE)
