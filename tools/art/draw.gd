extends SceneTree
## draws every picture in the game that is made by code. nothing here runs in the game itself.
## godot --headless --path . -s res://tools/art/draw.gd             everything
## godot --headless --path . -s res://tools/art/draw.gd -- house    one part

const Bench = preload("bench.gd")
const Box = preload("box.gd")
const Cast = preload("cast.gd")
const HouseProps = preload("house_props.gd")
const Icon = preload("icon.gd")
const Lookup = preload("lookup.gd")
const Outside = preload("outside.gd")
const Pages = preload("pages.gd")
const Portraits = preload("portraits.gd")
const Road = preload("road.gd")
const Shore = preload("shore.gd")
const Views = preload("views.gd")
const Warehouse = preload("warehouse.gd")

func _init() -> void:
	var parts: Dictionary = {
		"palette": _palette,
		"bench": Bench.draw,
		"box": Box.draw,
		"cast": Cast.draw,
		"house": HouseProps.draw,
		"icon": Icon.draw,
		"outside": Outside.draw,
		"pages": Pages.draw,
		"portraits": Portraits.draw,
		"road": Road.draw,
		"shore": Shore.draw,
		"views": Views.draw,
		"warehouse": Warehouse.draw,
	}
	var wanted: PackedStringArray = OS.get_cmdline_user_args()
	for part: String in parts:
		if wanted.is_empty() or wanted.has(part):
			var started: int = Time.get_ticks_msec()
			parts[part].call()
			print("%s: %d ms" % [part, Time.get_ticks_msec() - started])
	quit()

func _palette() -> void:
	Lookup.build().save_png(ProjectSettings.globalize_path("res://assets/palette_lookup.png"))
