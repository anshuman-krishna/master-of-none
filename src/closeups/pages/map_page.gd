class_name MapPage
extends Page
## everywhere he has been, in blue pen.

const SHEET: Rect2 = Rect2(13, 13, 276, 148)
const NIB: Vector2 = Vector2(9, 31)

## from the door of the house outwards, 0 to 1 across the sheet.
var road: PackedVector2Array = []
var folded: bool = false
var creases: int = 0

func _init() -> void:
	super(13)

static func draw_road(on: CanvasItem, points: PackedVector2Array, sheet: Rect2) -> void:
	for i: int in range(1, points.size()):
		var from: Vector2 = sheet.position + points[i - 1] * sheet.size
		var to: Vector2 = sheet.position + points[i] * sheet.size
		for step: int in range(int(from.distance_to(to)) + 1):
			var at: Vector2 = from.move_toward(to, step)
			var hand: float = sin(at.x * 0.31 + at.y * 0.23) * 0.8
			on.draw_rect(Rect2((at + Vector2(hand, hand)).floor(), Vector2(2, 2)), Palette.WATER)

func paint(on: Control) -> void:
	if folded:
		on.draw_texture(preload(ART + "13_folded.png"), Vector2.ZERO)
		return
	draw_road(on, road, SHEET)
	for i: int in range(creases):
		var across: bool = i % 2 == 1
		var at: Vector2 = SHEET.position + (Vector2(0, SHEET.size.y * 0.5) if across else Vector2(SHEET.size.x * (0.33 if i < 2 else 0.67), 0))
		var long: Vector2 = Vector2(SHEET.size.x, 1) if across else Vector2(1, SHEET.size.y)
		on.draw_rect(Rect2(at.floor(), long), Palette.PALE_STEEL)
		on.draw_rect(Rect2(at.floor() + (Vector2.DOWN if across else Vector2.RIGHT), long), Palette.CLINIC_WHITE)
	if creases == 0 and not road.is_empty():
		on.draw_texture(preload(ART + "hand_pen.png"), (SHEET.position + road[-1] * SHEET.size - NIB).round())
