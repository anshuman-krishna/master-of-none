class_name House
extends Room
## the whole house on one screen: kitchen above, his room below, a frame between them with no door in it.

const TINS: int = 5
const TIN: String = "res://assets/sprites/house/tin_%s.png"
const MOODS: Dictionary = {
	"day": {"air": Color(0.92, 0.94, 1.0), "lamp": 0.0},
	"evening": {"air": Color(0.74, 0.56, 0.52), "lamp": 0.5},
	"night": {"air": Color(0.24, 0.28, 0.46), "lamp": 1.25},
	"dark": {"air": Color(0.15, 0.18, 0.33), "lamp": 0.0},
}

var father: Actor
var mother: Actor

@onready var _air: CanvasModulate = $Air
@onready var _lamp: PointLight2D = $Lights/Lamp

func mood(called: String, seconds: float = 0.0) -> void:
	var to: Dictionary = MOODS[called]
	if seconds <= 0.0:
		_air.color = to["air"]
		_lamp.energy = to["lamp"]
		return
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(_air, "color", to["air"], seconds)
	tween.tween_property(_lamp, "energy", to["lamp"], seconds)

## partway from one mood to another, for light that moves with something else.
func between(from: String, to: String, share: float) -> void:
	_air.color = (MOODS[from]["air"] as Color).lerp(MOODS[to]["air"], share)
	_lamp.energy = lerpf(MOODS[from]["lamp"], MOODS[to]["lamp"], share)

func tin(which: int, stage: String) -> void:
	(get_node("Actors/Tin%d" % which) as Sprite2D).texture = load(TIN % stage)

func bring_parents(father_at: String, father_pose: String, father_facing: String, mother_at: String, mother_pose: String, mother_facing: String) -> void:
	father = add_actor("res://assets/sprites/people/father.tres", place(father_at), father_facing, father_pose)
	mother = add_actor("res://assets/sprites/people/mother.tres", place(mother_at), mother_facing, mother_pose)

func front_door(is_open: bool) -> void:
	($Actors/FrontDoor as Sprite2D).visible = not is_open
	($Shut as StaticBody2D).process_mode = Node.PROCESS_MODE_DISABLED if is_open else Node.PROCESS_MODE_INHERIT
	($Lights/DoorShade as LightOccluder2D).visible = not is_open

func carton(there: bool) -> void:
	($Actors/Bed/Carton as CanvasItem).visible = there

func carton_stirs(stirring: bool) -> void:
	($Actors/Bed/Carton as CanvasItem).modulate = Color(1.3, 1.2, 1.0) if stirring else Color.WHITE
