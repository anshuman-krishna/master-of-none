@tool
class_name Lake
extends ColorRect
## the lake, in whatever light the scene needs. see lake.gdshader.

const SHADER: Shader = preload("res://src/world/lake.gdshader")
## sky top, sky low, far bank, far water, near water, shine, then the sun or moon
const MOODS: Dictionary = {
	"day": {
		"sky_top": Color("6ba6cc"), "sky_low": Color("dce3e8"), "bank": Color("54655a"), "far_water": Color("8db8d0"),
		"near_water": Color("28517d"), "shine": Color("dce3e8"), "sun_color": Color("f0ece0"), "sun": Vector3(360, -30, 6), "glow": 0.15, "clouds": 0.55,
	},
	"evening": {
		"sky_top": Color("54486e"), "sky_low": Color("f2a34a"), "bank": Color("2e1f1c"), "far_water": Color("d07a3c"),
		"near_water": Color("352c4c"), "shine": Color("f9c877"), "sun_color": Color("f9c877"), "sun": Vector3(96, 22, 7), "glow": 0.8, "clouds": 0.6,
	},
	"dusk": {
		"sky_top": Color("2c1f3c"), "sky_low": Color("bf4f1c"), "bank": Color("1a1114"), "far_water": Color("8a3218"),
		"near_water": Color("17182c"), "shine": Color("e07a2c"), "sun_color": Color("f2a34a"), "sun": Vector3(330, 30, 10), "glow": 0.9, "clouds": 0.5,
	},
	"night": {
		"sky_top": Color("0b0e1a"), "sky_low": Color("1b3557"), "bank": Color("0d0f16"), "far_water": Color("1f3d63"),
		"near_water": Color("0f1a2e"), "shine": Color("5fa0cc"), "sun_color": Color("dce3e8"), "sun": Vector3(60, 11, 4), "glow": 0.3, "clouds": 0.12, "stars": 1.0,
	},
	"rain": {
		"sky_top": Color("38444f"), "sky_low": Color("76848f"), "bank": Color("2a3330"), "far_water": Color("647486"),
		"near_water": Color("263140"), "shine": Color("b0bcc7"), "sun_color": Color("8996a5"), "sun": Vector3(0, -60, 1), "glow": 0.0, "clouds": 0.4, "rain": 1.0,
	},
	"winter": {
		"sky_top": Color("8996a5"), "sky_low": Color("dce3e8"), "bank": Color("647486"), "far_water": Color("b0bcc7"),
		"near_water": Color("465666"), "shine": Color("f0ece0"), "sun_color": Color("f0ece0"), "sun": Vector3(200, 6, 4), "glow": 0.2, "clouds": 0.3,
	},
}

const PARTS: Array[String] = ["sky_top", "sky_low", "bank", "far_water", "near_water", "shine", "sun_color", "sun", "glow", "clouds", "stars", "rain"]
const FAR: float = 0.12

@export var horizon: float = 34.0
@export_enum("day", "evening", "dusk", "night", "rain", "winter") var light: String = "day":
	set(value):
		light = value
		mood(value)

func _ready() -> void:
	material = ShaderMaterial.new()
	(material as ShaderMaterial).shader = SHADER
	resized.connect(_measure)
	_measure()
	mood(light)

func mood(called: String, seconds: float = 0.0) -> void:
	if material == null:
		return
	var tween: Tween = create_tween().set_parallel() if seconds > 0.0 else null
	for part: String in PARTS:
		var to: Variant = MOODS[called].get(part, 0.0)
		if tween == null:
			material.set_shader_parameter(part, to)
		else:
			tween.tween_property(material, "shader_parameter/" + part, to, seconds)

func between(from: String, to: String, share: float) -> void:
	for part: String in PARTS:
		material.set_shader_parameter(part, lerp(MOODS[from].get(part, 0.0), MOODS[to].get(part, 0.0), share))

## across, down and how wide, for a sun that has to be somewhere else than its mood puts it.
func put_sun(at: Vector3) -> void:
	material.set_shader_parameter("sun", at)

## keeps itself across the screen while the camera moves along the bank.
func follow(left: float) -> void:
	position.x = left
	material.set_shader_parameter("scroll", left)

func _measure() -> void:
	material.set_shader_parameter("size", size)
	material.set_shader_parameter("horizon", horizon)
	if not Engine.is_editor_hint():
		material.set_shader_parameter("motion", 0.25 if Settings.on("reduced_motion") else 1.0)
