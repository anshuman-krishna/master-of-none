class_name Warehouse
extends Room
## the old warehouse at the edge of the lake. every year a little more of its floor is wet.

const ART: String = "res://assets/sprites/warehouse/"
## floor is what the daylight turns the floor into, sun and strong are what it adds to everything else.
const MOODS: Dictionary = {
	"day": {"air": Color(0.72, 0.78, 0.9), "floor": Color(1.62, 1.66, 1.68), "sun": Color(1.0, 0.95, 0.84), "strong": 0.9, "shafts": 0.13, "lake": "day", "sounds": ["warehouse", "lake_outside"],
		"shallow": Color("7fa9c4"), "deep": Color("28517d")},
	"gold": {"air": Color(0.74, 0.64, 0.66), "floor": Color(2.8, 1.72, 0.96), "sun": Color(1.0, 0.72, 0.4), "strong": 1.1, "shafts": 0.2, "lake": "evening", "sounds": ["warehouse", "lake_outside"],
		"shallow": Color("c98a4c"), "deep": Color("3a3654")},
	"rain": {"air": Color(0.5, 0.58, 0.72), "floor": Color(0.76, 0.88, 1.08), "sun": Color(0.7, 0.82, 1.0), "strong": 0.35, "shafts": 0.0, "lake": "rain", "sounds": ["warehouse", "rain_on_a_roof"],
		"shallow": Color("647486"), "deep": Color("1c222e")},
}

var _wading: Array[Array] = []

@onready var _flood: Flood = $Flood
@onready var _shelter: Sprite2D = $Actors/Shelter
@onready var _boards: Sprite2D = $Actors/Boards
@onready var _fallen: Sprite2D = $Actors/Fallen

func put_jack(at: String, age: int) -> Jack:
	super(at, age)
	_let_wade(jack)
	return jack

func add_actor(sheet: String, at: Vector2, facing: String = "down", pose: String = "idle") -> Actor:
	var actor: Actor = super(sheet, at, facing, pose)
	_let_wade(actor)
	return actor

func mood(called: String) -> void:
	var to: Dictionary = MOODS[called]
	($Air as CanvasModulate).color = to["air"]
	($Lake as Lake).mood(to["lake"])
	($OnTheFloor as PointLight2D).color = to["floor"]
	($OnThings as PointLight2D).color = to["sun"]
	($OnThings as PointLight2D).energy = to["strong"]
	for shaft: Polygon2D in $Shafts.get_children():
		# a polygon with its own corner colours ignores color, so the strength goes through modulate
		shaft.modulate = Color(to["sun"], to["shafts"])
	($Dust as CPUParticles2D).visible = to["shafts"] > 0.0 and not Settings.on("reduced_motion")
	($Drips as Falling).visible = called == "rain"
	_flood.tint(to["shallow"], to["deep"], Palette.FROST)
	Sound.around(to["sounds"])

## how far the lake has come in, 0 to 1.
func water(level: float) -> void:
	_flood.level = level

func depth_at(at: Vector2) -> float:
	return _flood.depth_at(at)

## 0 is an empty corner, 1 what he built at nine, 4 the last and best.
func shelter(version: int) -> void:
	_stand("shelter_%d" % version if version > 0 else "")

## one, two or three boards of the first one.
func half_built(pieces: int) -> void:
	_stand("half_built_%d" % pieces if pieces > 0 else "")

## the same boards on the floor in front of it.
func fallen(many: int) -> void:
	_fallen.visible = many > 0
	if many > 0:
		_fallen.texture = load(ART + "fallen_%d.png" % many)

func loose_boards(many: int) -> void:
	_boards.texture = load(ART + "boards_%d.png" % many)

func dish(shown: bool, full: bool = false) -> void:
	($Actors/Dish as Sprite2D).visible = shown
	($Actors/Dish as Sprite2D).texture = load(ART + ("dish_full.png" if full else "dish.png"))

func carton(shown: bool) -> void:
	($Actors/Carton as Sprite2D).visible = shown

func surface_at(at: Vector2) -> String:
	return "water" if depth_at(at) > 0.0 else ground

func _process(delta: float) -> void:
	super(delta)
	for pair: Array in _wading:
		if is_instance_valid(pair[0]):
			(pair[1] as Waterline).deep = depth_at((pair[0] as Node2D).position)

func _let_wade(who: Node2D) -> void:
	var line: Waterline = Waterline.new()
	who.add_child(line)
	_wading.append([who, line])

func _stand(called: String) -> void:
	_shelter.visible = not called.is_empty()
	if called.is_empty():
		return
	_shelter.texture = load("%s%s.png" % [ART, called])
	_shelter.offset = Vector2(-floorf(_shelter.texture.get_width() * 0.5), -_shelter.texture.get_height())
