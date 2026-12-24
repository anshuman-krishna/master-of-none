class_name Warehouse
extends Room
## the old warehouse at the edge of the lake. every year a little more of its floor is wet.

const MOODS: Dictionary = {
	"day": Color(1.0, 1.0, 1.0),
	"gold": Color(1.0, 0.86, 0.7),
	"rain": Color(0.5, 0.56, 0.68),
}

func mood(called: String) -> void:
	($Air as CanvasModulate).color = MOODS[called]

## how far the lake has come in, 0 to 1.
func water(level: float) -> void:
	var sheet: ColorRect = $Water
	sheet.position.x = 480.0 - 480.0 * level

## 0 is nothing yet, 4 is the last and best.
func shelter(version: int) -> void:
	($Actors/Shelter as Node2D).visible = version > 0

func surface_at(at: Vector2) -> String:
	return "water" if at.x > ($Water as ColorRect).position.x else ground
