class_name House
extends Room
## the whole house on one screen: kitchen above, his room below, a frame between them with no door in it.

const TINS: int = 5
const TIN: String = "res://assets/sprites/house/tin_%s.png"
## air is the light everywhere, window is what falls in from outside, lamp hangs over the table.
const MOODS: Dictionary = {
	"day": {"air": Color(0.88, 0.92, 1.0), "lamp": 0.0, "window": 0.5, "from_outside": Color(1.0, 0.94, 0.8), "lake": "day"},
	"evening": {"air": Color(0.66, 0.54, 0.56), "lamp": 0.45, "window": 0.9, "from_outside": Color(1.0, 0.6, 0.3), "lake": "evening"},
	"night": {"air": Color(0.36, 0.43, 0.7), "lamp": 1.5, "window": 0.35, "from_outside": Color(0.55, 0.72, 1.0), "lake": "night"},
	"dark": {"air": Color(0.24, 0.3, 0.54), "lamp": 0.0, "window": 0.6, "from_outside": Color(0.6, 0.76, 1.0), "lake": "night"},
	"rain": {"air": Color(0.5, 0.56, 0.68), "lamp": 0.0, "window": 0.2, "from_outside": Color(0.8, 0.88, 1.0), "lake": "rain"},
	"dusk": {"air": Color(0.42, 0.34, 0.44), "lamp": 0.0, "window": 1.1, "from_outside": Color(1.0, 0.42, 0.2), "lake": "dusk"},
}

var father: Actor
var mother: Actor

@onready var _air: CanvasModulate = $Air
@onready var _lamp: PointLight2D = $Lights/Lamp
@onready var _panes: Array[PointLight2D] = [$Lights/HisWindow, $Lights/KitchenWindow]
@onready var _lakes: Array[Lake] = [$Lake, $Outlook, $KitchenOutlook]

func mood(called: String, seconds: float = 0.0) -> void:
	var to: Dictionary = MOODS[called]
	for lake: Lake in _lakes:
		lake.mood(to["lake"], seconds)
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

func tin(which: int, stage: String) -> void:
	(get_node("Actors/Tin%d" % which) as Sprite2D).texture = load(TIN % stage)

func bring_parents(father_at: String, father_pose: String, father_facing: String, mother_at: String, mother_pose: String, mother_facing: String) -> void:
	father = add_actor("res://assets/sprites/people/father.tres", place(father_at), father_facing, father_pose)
	mother = add_actor("res://assets/sprites/people/mother.tres", place(mother_at), mother_facing, mother_pose)
	for parent: Actor in [father, mother]:
		_give_shadow(parent)

## when they walk between the lamp and the frame, their shadows cross his floor.
func _give_shadow(who: Actor) -> void:
	var shade: LightOccluder2D = LightOccluder2D.new()
	shade.occluder = OccluderPolygon2D.new()
	shade.occluder.polygon = PackedVector2Array([Vector2(-6, 0), Vector2(0, -3), Vector2(6, 0), Vector2(0, 2)])
	who.add_child(shade)

func front_door(is_open: bool) -> void:
	($Actors/FrontDoor as Sprite2D).visible = not is_open
	($Shut as StaticBody2D).process_mode = Node.PROCESS_MODE_DISABLED if is_open else Node.PROCESS_MODE_INHERIT
	($Lights/DoorShade as LightOccluder2D).visible = not is_open

func carton(there: bool) -> void:
	($Actors/Bed/Carton as CanvasItem).visible = there

func carton_stirs(stirring: bool) -> void:
	($Actors/Bed/Carton as CanvasItem).modulate = Color(1.3, 1.2, 1.0) if stirring else Color.WHITE
