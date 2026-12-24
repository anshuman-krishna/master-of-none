@tool
class_name Falling
extends ColorRect
## rain or snow over a whole room.

@export var snow: bool = false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	material = ShaderMaterial.new()
	(material as ShaderMaterial).shader = preload("res://src/world/falling.gdshader")
	material.set_shader_parameter("snow", 1.0 if snow else 0.0)
	material.set_shader_parameter("size", size)
	if not Engine.is_editor_hint():
		material.set_shader_parameter("motion", 0.3 if Settings.on("reduced_motion") else 1.0)
	if snow:
		material.set_shader_parameter("tint", Color(Palette.FROST, 0.9))

func follow(corner: Vector2) -> void:
	position = corner
	material.set_shader_parameter("scroll", corner)
