extends RefCounted
## writes the house and everything in it that has to be its own picture, because somebody walks
## behind it or because it changes.

const House = preload("house.gd")
const Light = preload("light.gd")
const Canvas = preload("canvas.gd")
const Warehouse = preload("warehouse.gd")

const OUT: String = "res://assets/sprites/house/"

static func draw() -> void:
	House.set_piece().save(OUT + "house.png")
	House.front_door().save(OUT + "front_door.png")
	House.door_ajar().save(OUT + "front_door_open.png")
	House.table().save(OUT + "table.png")
	House.chair(true).save(OUT + "chair.png")
	House.chair(false).save(OUT + "stool.png")
	House.bed(false).save(OUT + "bed.png")
	House.bed(true).save(OUT + "bed_open.png")
	House.bed(true, true).save(OUT + "bed_bare.png")
	var carton: Canvas = Canvas.new(90, 22)
	for who: int in range(3):
		carton.blit(Warehouse.carton(who), who * 30, 0)
	carton.save(OUT + "carton.png")
	House.bundle().save(OUT + "bundle.png")
	House.wooden_box().save(OUT + "wooden_box.png")
	House.crate().save(OUT + "crate.png")
	House.cup().save(OUT + "cup.png")
	House.lamp().save(OUT + "lamp.png")
	Light.window(1.0).save_png(ProjectSettings.globalize_path(OUT + "window_light.png"))
	for stage: String in House.PLANTS:
		House.flower_tin(stage).save(OUT + "tin_%s.png" % stage)
