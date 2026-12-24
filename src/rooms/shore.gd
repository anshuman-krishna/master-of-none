class_name Shore
extends Room
## the bank between the house and the warehouse, with the whole lake along it.

const AIR: Dictionary = {
	"day": Color(1.32, 1.24, 1.08),
	"evening": Color(1.1, 0.78, 0.66),
	"dusk": Color(0.72, 0.46, 0.46),
	"night": Color(0.44, 0.54, 0.86),
	"rain": Color(0.66, 0.74, 0.86),
}

const SOUNDS: Dictionary = {"day": "lake_day", "evening": "lake_day", "dusk": "lake_dusk", "night": "lake_night", "rain": "rain"}

@onready var lake: Lake = $Lake

func mood(called: String) -> void:
	($Air as CanvasModulate).color = AIR[called]
	lake.mood(called)
	($Rain as Falling).visible = called == "rain"
	Sound.around(sounds(called))

func sounds(called: String) -> Array:
	return [SOUNDS[called]]

## his window, and whether anybody is behind it.
func light_his_window(lit: bool) -> void:
	($Actors/House/LitWindow as CanvasItem).visible = lit

func _process(delta: float) -> void:
	super(delta)
	lake.follow(top_left().x)
	($Rain as Falling).follow(top_left())
