extends RefCounted
## the picture on the window and the taskbar: one flower in a tin, in front of the lake at night. it has
## to hold up at sixteen pixels, so the flower is set by hand.

const Canvas = preload("canvas.gd")
const Flowers = preload("flowers.gd")
const C = Canvas

const SIDE: int = 32
const LARGE: int = 256
const TONES: Dictionary = {"r": C.RUST, "d": C.DUSK, "l": C.LAMPLIGHT, "h": C.HEARTH}
const FLOWER: PackedStringArray = [
	"....rdd.ddr....",
	"..rddldrldddr..",
	".rdlrdlldrlldr.",
	".dldllhllhldld.",
	"rrdllhrhhrhldrr",
	"dlldlhhlhhldlld",
	"rdlrhlrhrlhrldr",
	".rdldllhlldldr.",
	".rrddldrdlddrr.",
	"..rrdrdddrdrr..",
	"....rrr.rrr....",
]

static func draw() -> void:
	var c: Canvas = Canvas.new(SIDE, SIDE, C.NIGHT)
	c.rect(0, 13, SIDE, 19, C.POND_DEEP)
	c.rect(0, 13, SIDE, 1, C.SLATE)
	for glint: Vector2i in [Vector2i(2, 17), Vector2i(25, 16), Vector2i(5, 22), Vector2i(26, 22)]:
		c.rect(glint.x, glint.y, 3, 1, C.COLD_BLUE)
	for star: Vector2i in [Vector2i(3, 4), Vector2i(28, 8), Vector2i(27, 2)]:
		c.put(star.x, star.y, C.FROST)
	c.rect(0, 28, SIDE, 4, C.WALNUT)
	c.rect(0, 28, SIDE, 1, C.PINE)
	Flowers.tin(c, 16, 30, 11, 9, C.COLD_BLUE)
	c.rect(15, 12, 2, 10, C.LEAF)
	for leaf: int in range(5):
		c.rect(10 + leaf, 16 + leaf / 2, 1, 2, C.LEAF)
		c.rect(21 - leaf, 15 + leaf / 2, 1, 2, C.GRASS)
	for y: int in range(FLOWER.size()):
		for x: int in range(FLOWER[y].length()):
			if TONES.has(FLOWER[y][x]):
				c.put(8 + x, 2 + y, TONES[FLOWER[y][x]])
	var image: Image = c.to_image()
	image.resize(LARGE, LARGE, Image.INTERPOLATE_NEAREST)
	image.save_png(ProjectSettings.globalize_path("res://assets/icon.png"))
