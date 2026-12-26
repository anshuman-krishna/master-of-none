class_name Spot
extends Marker2D
## a place in a room where something can be done. closed until a beat opens it.

signal used

@export var verb: String = "look"
## 0 is a press, anything else is how many seconds it takes.
@export var hold: float = 0.0
@export var reach: float = 16.0
## what jack does with his hands meanwhile.
@export var pose: String = "tend"
## heard while it is being done, and once when it is done. see data/audio/sounds.json.
@export var sound: String = ""
@export var after: String = ""
## where the prompt goes, seen from here.
@export var label: Vector2 = Vector2(0, -22)

var open: bool = false
## nobody has to. it does not shine, and the scene gets on without it.
var optional: bool = false
var act: Act

func offer(where: Vector2) -> void:
	act = Act.new(Act.How.HOLD if hold > 0.0 else Act.How.TAP, verb, hold, where)
	act.done.connect(_on_done)
	add_child(act)

## from anywhere between where he stands for it and where the words are. the thing itself is in there.
func distance_from(point: Vector2) -> float:
	return Geometry2D.get_closest_point_to_segment(point, position, position + label).distance_to(point)

func withdraw() -> void:
	if act != null:
		act.queue_free()
		act = null

func _on_done() -> void:
	open = false
	withdraw()
	if not after.is_empty():
		Sound.play(after)
	used.emit()
