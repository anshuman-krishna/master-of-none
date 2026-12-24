class_name Flood
extends ColorRect
## the lake where it should not be.

@export var floor_height: Texture2D

var level: float = 0.0:
	set(value):
		level = value
		material.set_shader_parameter("level", value)

var _heights: Image

func _ready() -> void:
	material = ShaderMaterial.new()
	(material as ShaderMaterial).shader = preload("res://src/world/flood.gdshader")
	material.set_shader_parameter("floor_height", floor_height)
	material.set_shader_parameter("size", size)
	material.set_shader_parameter("motion", 0.3 if Settings.on("reduced_motion") else 1.0)
	_heights = floor_height.get_image()

func tint(shallow: Color, deep: Color, shine: Color) -> void:
	material.set_shader_parameter("shallow", shallow)
	material.set_shader_parameter("deep", deep)
	material.set_shader_parameter("shine", shine)

## how deep it is there. nothing or less is dry.
func depth_at(at: Vector2) -> float:
	var on_floor: Vector2 = (at - position).clamp(Vector2.ZERO, size - Vector2.ONE)
	return level - _heights.get_pixelv(Vector2i(on_floor)).r
