class_name House
extends Room
## the whole house on one screen: kitchen above, his room below, a frame between them with no door in it.

const TINS: int = 5
const TIN: String = "res://assets/sprites/house/tin_%s.png"
## air is the light everywhere, window is what falls in from outside, lamp hangs over the table.
const MOODS: Dictionary = {
	"day": {"air": Color(0.88, 0.92, 1.0), "lamp": 0.0, "window": 0.5, "from_outside": Color(1.0, 0.94, 0.8), "lake": "day", "sounds": ["clock", "lake_outside"]},
	"evening": {"air": Color(0.66, 0.54, 0.56), "lamp": 0.45, "window": 0.9, "from_outside": Color(1.0, 0.6, 0.3), "lake": "evening", "sounds": ["clock", "lake_outside"]},
	"night": {"air": Color(0.36, 0.43, 0.7), "lamp": 1.5, "window": 0.35, "from_outside": Color(0.55, 0.72, 1.0), "lake": "night", "sounds": ["clock", "night_outside"]},
	"rain": {"air": Color(0.46, 0.53, 0.68), "lamp": 1.2, "window": 0.2, "from_outside": Color(0.72, 0.82, 0.95), "lake": "rain", "sounds": ["clock"]},
	"dark": {"air": Color(0.24, 0.3, 0.54), "lamp": 0.0, "window": 0.6, "from_outside": Color(0.6, 0.76, 1.0), "lake": "night", "sounds": ["clock", "night_outside"]},
}

const BRIGHT_ENOUGH: float = 0.7

var father: Actor
var mother: Actor
## no clock, no steps, not even a page turning.
var hushed: bool = false:
	set(value):
		hushed = value
		if hushed:
			Sound.around([], 0.5)

var _next_page: float = 5.0
var _swarms: Dictionary = {}

@onready var _air: CanvasModulate = $Air
@onready var _lamp: PointLight2D = $Lights/Lamp
@onready var _carton: Sprite2D = $Actors/Carton
@onready var _panes: Array[PointLight2D] = [$Lights/HisWindow, $Lights/KitchenWindow]
@onready var _lakes: Array[Lake] = [$Lake, $Outlook, $KitchenOutlook]

func mood(called: String, seconds: float = 0.0) -> void:
	var to: Dictionary = MOODS[called]
	for lake: Lake in _lakes:
		lake.mood(to["lake"], seconds)
	($Rain as Falling).visible = called == "rain"
	if not hushed:
		Sound.around(to["sounds"])
	if seconds <= 0.0:
		between(called, called, 0.0)
		return
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(_air, "color", to["air"], seconds)
	tween.tween_property(_lamp, "energy", to["lamp"], seconds)
	for pane: PointLight2D in _panes:
		tween.tween_property(pane, "energy", to["window"], seconds)
		tween.tween_property(pane, "color", to["from_outside"], seconds)

## partway from one mood to another, for light that moves with something else.
func between(from: String, to: String, share: float) -> void:
	var a: Dictionary = MOODS[from]
	var b: Dictionary = MOODS[to]
	_air.color = (a["air"] as Color).lerp(b["air"], share)
	_lamp.energy = lerpf(a["lamp"], b["lamp"], share)
	for pane: PointLight2D in _panes:
		pane.energy = lerpf(a["window"], b["window"], share)
		pane.color = (a["from_outside"] as Color).lerp(b["from_outside"], share)
	if from != to:
		for lake: Lake in _lakes:
			lake.between(a["lake"], b["lake"], share)

## the thirsty ones keep nothing away.
func tin(which: int, stage: String) -> void:
	var pot: Sprite2D = get_node("Actors/Tin%d" % which)
	pot.texture = load(TIN % stage)
	if stage == "thirsty":
		_swarms[which] = Mosquitoes.new()
		pot.add_child(_swarms[which])
	elif _swarms.has(which):
		(_swarms[which] as Mosquitoes).leave()
		_swarms.erase(which)
	else:
		return
	if _swarms.is_empty():
		Sound.hush("mosquitoes", 1.0)
	else:
		Sound.also("mosquitoes", 1.0, linear_to_db(_swarms.size() / float(TINS)))

func bring_parents(father_at: String, father_pose: String, father_facing: String, mother_at: String, mother_pose: String, mother_facing: String) -> void:
	father = add_actor("res://assets/sprites/people/father.tres", place(father_at), father_facing, father_pose)
	mother = add_actor("res://assets/sprites/people/mother.tres", place(mother_at), mother_facing, mother_pose)
	father.weight = 0.74
	for parent: Actor in [father, mother]:
		parent.floor_under = surface_at
		_give_shadow(parent)
	if mother_pose == "busy":
		Sound.also("dishes")

## when they walk between the lamp and the frame, their shadows cross his floor.
func _give_shadow(who: Actor) -> void:
	var shade: LightOccluder2D = LightOccluder2D.new()
	shade.occluder = OccluderPolygon2D.new()
	shade.occluder.polygon = PackedVector2Array([Vector2(-6, 0), Vector2(0, -3), Vector2(6, 0), Vector2(0, 2)])
	who.add_child(shade)

func surface_at(at: Vector2) -> String:
	if hushed:
		return ""
	if at.y < 188.0:
		return "stone"
	return "wood" if at.x < 244.0 else "grass"

## he turns the page when nothing else has his attention. it is how one can tell.
func _process(delta: float) -> void:
	super(delta)
	if jack != null:
		# his room is the darkest place on the screen, and nobody should lose sight of themselves in it
		jack.glimmer.energy = maxf(0.0, BRIGHT_ENOUGH - _air.color.get_luminance())
	if father == null or father.pose != "read" or hushed:
		return
	_next_page -= delta
	if _next_page <= 0.0:
		turn_page()

func turn_page() -> void:
	_next_page = randf_range(7.0, 15.0)
	Sound.play("page")

func front_door(is_open: bool) -> void:
	($Actors/FrontDoor as Sprite2D).visible = not is_open
	($Shut as StaticBody2D).process_mode = Node.PROCESS_MODE_DISABLED if is_open else Node.PROCESS_MODE_INHERIT
	($Lights/DoorShade as LightOccluder2D).visible = not is_open
	ways = null

func carton(there: bool) -> void:
	_carton.visible = there

## one of two, or 0 for nobody.
func looks_out(who: int) -> void:
	_carton.frame = who

func take_blanket() -> void:
	($Actors/Bed as Sprite2D).texture = preload("res://assets/sprites/house/bed_bare.png")

func bundle(there: bool) -> void:
	($Actors/Bundle as Sprite2D).visible = there
