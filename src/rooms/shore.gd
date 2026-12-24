class_name Shore
extends Room
## the bank between the house and the warehouse, with the whole lake along it.

const MOODS: Dictionary = {
	"day": Color(1.0, 1.0, 1.0),
	"rain": Color(0.5, 0.56, 0.66),
	"dusk": Color(0.7, 0.45, 0.45),
	"night": Color(0.25, 0.3, 0.48),
}

func mood(called: String) -> void:
	($Air as CanvasModulate).color = MOODS[called]
