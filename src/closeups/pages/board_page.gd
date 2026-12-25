class_name BoardPage
extends Page
## the last board in the wall, and the snow coming in where it goes.

const GAP: Rect2 = Rect2(170, 0, 26, 146)
const TRAVEL: float = 220.0
const LEFTMOST: float = 11.6
const DRAUGHT: PackedVector2Array = [Vector2(156, 147), Vector2(202, 147), Vector2(172, 174), Vector2(112, 174)]

## 0 at the left end of the wall, 1 at the right.
var at: float = 0.1
var pressed: float = 0.0
var home: bool = false

func _init() -> void:
	super(14)

## the middle of it, on the screen.
func board() -> Vector2:
	return PANELS[WORK].position + Vector2(LEFTMOST + at * TRAVEL + 35.0, 73.0)

func paint(on: Control) -> void:
	if not home:
		for i: int in range(9):
			var fallen: float = fmod(time * 0.5 + i * 0.37, 1.0)
			on.draw_rect(Rect2(GAP.position + Vector2(fmod(i * 7.3 + fallen * 9.0, GAP.size.x), fallen * GAP.size.y).round(), Vector2(2, 2)), Palette.CLINIC_WHITE)
	on.draw_colored_polygon(DRAUGHT, Color(Palette.SLATE, pressed))
	var out: Vector2 = Vector2(-3, 3) * (1.0 - pressed)
	var corner: Vector2 = Vector2(LEFTMOST + at * TRAVEL, -4)
	if pressed < 1.0:
		on.draw_rect(Rect2(corner + Vector2(20, 4) + out * 2.0, Vector2(30, 146)), Color(Palette.INK, 0.6))
	strip(on, preload(ART + "board.png"), 2, 1 if home else 0, corner + Vector2(0, -out.y))
