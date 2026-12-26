extends RefCounted
## the house, cut open. kitchen above, jack's room below, one wall between them with two openings:
## the front door on the right and, on the left, a frame that never got a door.

const Canvas = preload("canvas.gd")
const Brush = preload("brush.gd")
const C = Canvas

const KITCHEN: Rect2i = Rect2i(176, 58, 288, 80)
const BEDROOM: Rect2i = Rect2i(118, 188, 158, 74)
const WALL_TOP: int = 142
const FRAME: Rect2i = Rect2i(206, 144, 30, 44)
const FRONT_DOOR: Rect2i = Rect2i(352, 144, 28, 44)
const WINDOW: Rect2i = Rect2i(126, 150, 38, 27)

const FLOOR: Array = [C.INK, C.BARK, C.WALNUT, C.TIMBER]

static func set_piece() -> Canvas:
	var c: Canvas = Canvas.new(480, 270)
	_kitchen(c)
	_bedroom(c)
	_front(c)
	return c

static func _kitchen(c: Canvas) -> void:
	var k: Rect2i = KITCHEN
	var rng: RandomNumberGenerator = Brush.dice(11)
	c.rect(k.position.x - 6, 4, k.size.x + 12, k.end.y - 4, C.NIGHT)
	c.rect(k.position.x - 5, 5, k.size.x + 10, 3, C.SLATE)
	Brush.wallpaper(c, k.position.x, 8, k.size.x, 50, C.STONE, C.SLATE, C.CONCRETE)
	c.rect(k.position.x, 8, k.size.x, 2, C.SLATE_DARK)
	c.dither(k.position.x, 10, k.size.x, 4, C.SLATE, 0.5)
	Brush.tiles(c, k.position.x, k.position.y, k.size.x, k.size.y, 16, 10, [C.ASH, C.PALE_STEEL], [C.CONCRETE, C.ASH], C.STONE, rng)
	c.rect(k.position.x, 53, k.size.x, 5, C.WALNUT)
	c.rect(k.position.x, 53, k.size.x, 1, C.TIMBER)
	c.rect(k.position.x, 58, k.size.x, 2, C.SLATE)
	# worn path between the sink, the table and the frame
	Brush.stain(c, 226, 78, 46, 13, {C.ASH: C.CONCRETE, C.PALE_STEEL: C.ASH}, 3)
	Brush.stain(c, 224, 120, 20, 18, {C.ASH: C.CONCRETE, C.PALE_STEEL: C.ASH}, 5)
	_kitchen_window(c, 196, 13)
	_counter(c, 182, 40)
	_stove(c, 268, 30)
	_shelf(c, 306, 20)
	_stairs(c, 392, 14)
	_fridge(c, 432, 16)

static func _kitchen_window(c: Canvas, x: int, y: int) -> void:
	c.box(x, y, 44, 24, C.INK, C.TIMBER, C.PINE, C.WALNUT)
	c.rect(x + 3, y + 3, 38, 18, C.NONE)
	c.rect(x + 21, y + 3, 2, 18, C.TIMBER)
	c.rect(x + 3, y + 11, 38, 1, C.TIMBER)
	for i: int in range(9):
		c.rect(x + 2 + i, y + 3, 1, 15 - i, C.PALE_STEEL if i % 3 else C.ASH)
		c.rect(x + 41 - i, y + 3, 1, 15 - i, C.PALE_STEEL if i % 3 else C.ASH)

static func _counter(c: Canvas, x: int, y: int) -> void:
	c.rect(x, y + 28, 82, 2, C.SLATE_DARK)
	c.box(x, y + 6, 82, 23, C.INK, C.WALNUT, C.TIMBER, C.BARK)
	for d: int in range(4):
		c.box(x + 3 + d * 20, y + 11, 17, 16, C.BARK, C.WALNUT, C.TIMBER, C.BARK)
		c.put(x + (17 if d % 2 == 0 else 6) + d * 20, y + 18, C.BRASS)
	c.box(x - 1, y, 84, 8, C.INK, C.SAWN, C.PAPER_MID, C.PINE)
	c.box(x + 22, y + 1, 30, 6, C.STONE, C.CONCRETE, C.ASH, C.STONE)
	c.rect(x + 25, y + 3, 24, 3, C.SLATE)
	c.rect(x + 36, y - 8, 2, 9, C.ASH)
	c.rect(x + 36, y - 8, 6, 2, C.PALE_STEEL)
	c.put(x + 41, y - 6, C.ASH)
	# plates drying, and one cup that is always there
	for i: int in range(4):
		c.rect(x + 57 + i * 3, y - 5, 2, 7, C.FROST)
		c.put(x + 57 + i * 3, y - 6, C.PALE_STEEL)
	c.box(x + 7, y - 3, 7, 6, C.STONE, C.DOCUMENT, C.CLINIC_WHITE, C.PALE_STEEL)
	c.put(x + 14, y - 1, C.STONE)

static func _stove(c: Canvas, x: int, y: int) -> void:
	c.rect(x, y + 38, 32, 2, C.SLATE_DARK)
	c.box(x, y + 12, 32, 27, C.INK, C.SLATE, C.STONE, C.SLATE_DARK)
	c.box(x + 5, y + 21, 22, 13, C.INK, C.NIGHT, C.SLATE_DARK, C.NIGHT)
	c.rect(x + 7, y + 19, 18, 1, C.ASH)
	c.box(x, y + 8, 32, 7, C.INK, C.SLATE_DARK, C.SLATE, C.NIGHT)
	c.rect(x + 4, y + 10, 9, 3, C.INK)
	c.rect(x + 19, y + 10, 9, 3, C.INK)
	for i: int in range(4):
		c.put(x + 5 + i * 7, y + 17, C.PALE_STEEL)
	# kettle
	c.box(x + 3, y, 11, 10, C.INK, C.EMBER, C.RUST, C.EMBER_DARK)
	c.line(x + 14, y + 3, x + 16, y + 1, C.INK)
	c.line(x + 5, y - 2, x + 11, y - 2, C.INK)
	c.put(x + 4, y - 1, C.INK)
	c.put(x + 12, y - 1, C.INK)
	c.rect(x + 13, 8, 6, 12, C.SLATE_DARK)
	c.rect(x + 14, 8, 1, 12, C.STONE)

static func _shelf(c: Canvas, x: int, y: int) -> void:
	for row: int in range(2):
		var sy: int = y + row * 14
		c.rect(x, sy + 9, 50, 2, C.TIMBER)
		c.rect(x, sy + 9, 50, 1, C.PINE)
		c.rect(x, sy + 11, 50, 1, C.SLATE)
	for i: int in range(4):
		c.disc(x + 6 + i * 9, y + 4, 4, 4, C.PALE_STEEL)
		c.disc(x + 6 + i * 9, y + 4, 2, 2, C.FROST)
	c.box(x + 41, y, 6, 9, C.WALNUT, C.SAWN, C.PAPER_MID, C.PINE)
	for jar: Array in [[3, C.MOSS], [11, C.SAWDUST], [19, C.EMBER], [28, C.PALE_STEEL], [37, C.TIMBER]]:
		c.box(x + jar[0], y + 16, 6, 7, C.SLATE_DARK, jar[1], C.ASH, jar[1])
		c.rect(x + jar[0] + 1, y + 15, 4, 1, C.TIMBER)

## the way up to where his parents sleep. their room has a door.
static func _stairs(c: Canvas, x: int, y: int) -> void:
	c.box(x - 3, y - 3, 34, 47, C.INK, C.TIMBER, C.PINE, C.WALNUT)
	c.rect(x, y, 28, 44, C.NIGHT)
	for i: int in range(7):
		var sy: int = y + 40 - i * 6
		c.rect(x + i, sy, 28 - i * 2, 2, [C.TIMBER, C.TIMBER, C.WALNUT, C.WALNUT, C.BARK, C.BARK, C.INK][i])
		c.rect(x + i, sy + 2, 28 - i * 2, 4, [C.WALNUT, C.BARK, C.BARK, C.BARK, C.INK, C.INK, C.NIGHT][i])

static func _fridge(c: Canvas, x: int, y: int) -> void:
	c.rect(x, y + 48, 28, 2, C.SLATE_DARK)
	c.box(x, y, 28, 49, C.SLATE_DARK, C.PALE_STEEL, C.FROST, C.ASH)
	c.rect(x + 1, y + 16, 26, 1, C.STONE)
	c.rect(x + 23, y + 5, 2, 8, C.CONCRETE)
	c.rect(x + 23, y + 20, 2, 12, C.CONCRETE)
	c.rect(x + 5, y + 21, 9, 11, C.DOCUMENT)
	c.rect(x + 7, y + 24, 5, 1, C.ASH)
	c.rect(x + 7, y + 26, 4, 1, C.ASH)
	c.put(x + 9, y + 20, C.EMBER)

static func _bedroom(c: Canvas) -> void:
	var b: Rect2i = BEDROOM
	var rng: RandomNumberGenerator = Brush.dice(29)
	c.rect(b.position.x - 6, WALL_TOP - 4, b.size.x + 12, b.end.y - WALL_TOP + 10, C.NIGHT)
	c.rect(b.position.x - 5, WALL_TOP - 3, b.size.x + 10, 2, C.SLATE)
	Brush.wallpaper(c, b.position.x, WALL_TOP, b.size.x, 46, C.SLATE, C.SLATE_DARK, C.STONE)
	c.rect(b.position.x, WALL_TOP, b.size.x, 2, C.NIGHT)
	c.dither(b.position.x, WALL_TOP + 2, b.size.x, 3, C.SLATE_DARK, 0.5)
	Brush.boards(c, b.position.x, b.position.y, b.size.x, b.size.y, FLOOR, 11, rng)
	c.rect(b.position.x, b.position.y - 4, b.size.x, 4, C.WALNUT)
	c.rect(b.position.x, b.position.y - 4, b.size.x, 1, C.TIMBER)
	c.rect(b.position.x, b.position.y, b.size.x, 2, C.INK)
	_bedroom_window(c)
	_frame(c)
	# the photograph, by the bed
	c.box(248, 153, 14, 11, C.INK, C.TIMBER, C.PINE, C.WALNUT)
	c.rect(250, 155, 10, 7, C.DOCUMENT)
	c.rect(251, 158, 2, 4, C.STONE)
	c.rect(254, 159, 2, 3, C.EMBER)
	c.rect(257, 158, 2, 4, C.SAWN)

static func _bedroom_window(c: Canvas) -> void:
	var w: Rect2i = WINDOW
	c.box(w.position.x - 3, w.position.y - 3, w.size.x + 6, w.size.y + 6, C.INK, C.TIMBER, C.PINE, C.WALNUT)
	c.rect(w.position.x, w.position.y, w.size.x, w.size.y, C.NONE)
	c.rect(w.position.x + w.size.x / 2 - 1, w.position.y, 2, w.size.y, C.TIMBER)
	c.rect(w.position.x, w.position.y + 12, w.size.x, 1, C.TIMBER)
	c.box(w.position.x - 5, w.end.y + 2, w.size.x + 10, 5, C.INK, C.PINE, C.SAWN, C.TIMBER)

static func _frame(c: Canvas) -> void:
	var f: Rect2i = FRAME
	c.rect(f.position.x - 5, f.position.y - 2, f.size.x + 10, f.size.y + 2, C.INK)
	c.rect(f.position.x - 4, f.position.y - 1, f.size.x + 8, f.size.y + 1, C.PINE)
	c.rect(f.position.x - 4, f.position.y - 1, f.size.x + 8, 1, C.SAWN)
	c.rect(f.position.x - 4, f.position.y, 1, f.size.y, C.SAWN)
	c.rect(f.position.x - 1, f.position.y + 3, 1, f.size.y - 3, C.WALNUT)
	c.rect(f.end.x, f.position.y + 3, 1, f.size.y - 3, C.WALNUT)
	# through it, the kitchen floor carries on. there is nothing to stop it.
	c.rect(f.position.x, f.position.y + 3, f.size.x, f.size.y - 3, C.STONE)
	Brush.tiles(c, f.position.x, WALL_TOP - 4, f.size.x, 30, 16, 10, [C.ASH, C.PALE_STEEL], [C.CONCRETE, C.ASH], C.STONE, Brush.dice(7))
	Brush.boards(c, f.position.x, WALL_TOP + 26, f.size.x, 20, FLOOR, 11, Brush.dice(31))
	c.rect(f.position.x, WALL_TOP + 25, f.size.x, 2, C.WALNUT)

static func _front(c: Canvas) -> void:
	var rng: RandomNumberGenerator = Brush.dice(41)
	var x: int = 282
	c.rect(x, WALL_TOP - 4, 188, 50, C.NIGHT)
	c.rect(x, WALL_TOP - 3, 187, 2, C.SLATE)
	Brush.cladding(c, x + 1, WALL_TOP, 187, 46, [C.SLATE_DARK, C.SLATE, C.STONE, C.CONCRETE], 6, rng)
	c.rect(x + 1, 186, 187, 2, C.SLATE_DARK)
	door_frame(c, FRONT_DOOR.position.x, FRONT_DOOR.position.y)
	# step
	c.box(FRONT_DOOR.position.x - 7, 187, 42, 7, C.SLATE_DARK, C.CONCRETE, C.ASH, C.STONE)

static func door_frame(c: Canvas, x: int, y: int) -> void:
	c.rect(x - 4, y - 2, 36, 46, C.INK)
	c.rect(x - 3, y - 1, 34, 45, C.WALNUT)
	c.rect(x - 3, y - 1, 34, 1, C.TIMBER)
	c.rect(x - 3, y, 1, 44, C.TIMBER)
	c.rect(x, y + 2, 28, 42, C.STONE)
	Brush.tiles(c, x, WALL_TOP - 4, 28, 50, 16, 10, [C.ASH, C.PALE_STEEL], [C.CONCRETE, C.ASH], C.STONE, Brush.dice(13))
	c.rect(x, y, 28, 2, C.BARK)

## the front door, shut, from outside.
static func front_door() -> Canvas:
	var c: Canvas = Canvas.new(28, 42)
	c.box(0, 0, 28, 42, C.INK, C.EMBER_DARK, C.EMBER, C.BARK)
	c.box(4, 4, 9, 14, C.INK, C.EMBER_DARK, C.BARK, C.EMBER)
	c.box(15, 4, 9, 14, C.INK, C.EMBER_DARK, C.BARK, C.EMBER)
	c.box(4, 22, 9, 16, C.INK, C.EMBER_DARK, C.BARK, C.EMBER)
	c.box(15, 22, 9, 16, C.INK, C.EMBER_DARK, C.BARK, C.EMBER)
	c.rect(23, 20, 2, 2, C.BRASS)
	c.put(23, 20, C.SHAVING)
	return c

## the same door standing open against the kitchen wall, seen from its edge.
static func door_ajar() -> Canvas:
	var c: Canvas = Canvas.new(6, 40)
	c.box(0, 0, 6, 40, C.INK, C.EMBER_DARK, C.EMBER, C.BARK)
	c.rect(4, 20, 1, 2, C.BRASS)
	return c

static func table() -> Canvas:
	var c: Canvas = Canvas.new(76, 42)
	for lx: int in [5, 66]:
		c.box(lx, 24, 5, 17, C.INK, C.TIMBER, C.PINE, C.WALNUT)
	c.box(0, 24, 76, 7, C.INK, C.TIMBER, C.PINE, C.WALNUT)
	c.box(0, 0, 76, 26, C.INK, C.SAWN, C.PAPER_MID, C.PINE)
	for gy: int in [6, 12, 18]:
		c.rect(2, gy, 72, 1, C.PINE)
	for mark: Array in [[12, 4, 9], [40, 9, 12], [22, 15, 14], [55, 20, 10]]:
		c.rect(mark[0], mark[1], mark[2], 1, C.PAPER_MID)
	return c

static func chair(back: bool) -> Canvas:
	var c: Canvas = Canvas.new(18, 32)
	for lx: int in [1, 14]:
		c.box(lx, 18, 3, 13, C.INK, C.TIMBER, C.PINE, C.WALNUT)
	c.box(0, 14, 18, 7, C.INK, C.PINE, C.SAWN, C.TIMBER)
	if back:
		c.box(1, 0, 16, 4, C.INK, C.PINE, C.SAWN, C.TIMBER)
		c.box(1, 6, 16, 4, C.INK, C.PINE, C.SAWN, C.TIMBER)
		c.rect(1, 1, 2, 14, C.TIMBER)
		c.rect(15, 1, 2, 14, C.TIMBER)
	return c

## the bed against the wall. blanket_down shows the sheet he has climbed out of, bare has no blanket.
static func bed(blanket_down: bool, bare: bool = false) -> Canvas:
	var c: Canvas = Canvas.new(38, 64)
	c.box(0, 0, 38, 14, C.INK, C.TIMBER, C.PINE, C.WALNUT)
	c.rect(4, 4, 30, 1, C.WALNUT)
	c.rect(4, 8, 30, 1, C.WALNUT)
	c.box(1, 10, 36, 46, C.INK, C.DOCUMENT, C.CLINIC_WHITE, C.PALE_STEEL)
	c.box(5, 11, 28, 11, C.ASH, C.FROST, C.CLINIC_WHITE, C.PALE_STEEL)
	if bare:
		for crease: Array in [[6, 30, 15, 27], [20, 33, 31, 38], [8, 44, 24, 41], [27, 47, 32, 44]]:
			c.line(crease[0], crease[1], crease[2], crease[3], C.PALE_STEEL)
	else:
		var top: int = 36 if blanket_down else 23
		c.box(1, top, 36, 56 - top, C.INK, C.POND, C.WATER, C.POND_DEEP)
		for i: int in range(top + 4, 55, 6):
			c.rect(3, i, 32, 1, C.WATER)
		for i: int in range(5, 36, 8):
			c.rect(i, top + 2, 1, 53 - top, C.POND_DEEP)
		c.rect(2, top + 1, 34, 3, C.FROST if not blanket_down else C.PALE_STEEL)
	c.box(0, 52, 38, 8, C.INK, C.TIMBER, C.PINE, C.WALNUT)
	c.rect(1, 60, 3, 4, C.WALNUT)
	c.rect(34, 60, 3, 4, C.WALNUT)
	c.rect(4, 60, 30, 3, C.INK)
	return c

## the wooden box, pushed under the foot of the bed.
static func wooden_box() -> Canvas:
	var c: Canvas = Canvas.new(24, 13)
	c.box(0, 0, 24, 13, C.INK, C.PINE, C.SAWN, C.TIMBER)
	c.rect(1, 4, 22, 1, C.TIMBER)
	c.rect(10, 6, 4, 3, C.WALNUT)
	c.rect(2, 2, 1, 9, C.TIMBER)
	c.rect(21, 2, 1, 9, C.TIMBER)
	return c

## his blanket with something in it and its corners tied.
static func bundle() -> Canvas:
	var c: Canvas = Canvas.new(26, 18)
	c.disc(12.5, 12, 12, 5.4, C.POND_DEEP)
	c.disc(12.5, 11.4, 11, 4.8, C.POND)
	c.disc(11.5, 10, 8, 3.2, C.WATER)
	for fold: Array in [[12, 5, 4, 12], [13, 5, 13, 15], [14, 5, 21, 12]]:
		c.line(fold[0], fold[1], fold[2], fold[3], C.POND_DEEP)
	c.line(4, 9, 10, 13, C.COLD_BLUE)
	c.line(16, 13, 22, 10, C.WATER)
	c.poly(PackedVector2Array([Vector2(12, 6), Vector2(5, 0), Vector2(9, 0), Vector2(14, 5)]), C.WATER)
	c.poly(PackedVector2Array([Vector2(12, 6), Vector2(18, 0), Vector2(22, 2), Vector2(14, 7)]), C.WATER)
	c.line(5, 0, 9, 0, C.FROST)
	c.line(18, 0, 22, 2, C.FROST)
	c.rect(11, 4, 4, 3, C.COLD_BLUE)
	c.rect(11, 6, 4, 1, C.POND_DEEP)
	return c

## a crate for a bedside table, with the cup he waters from.
static func crate() -> Canvas:
	var c: Canvas = Canvas.new(20, 24)
	c.box(0, 4, 20, 9, C.INK, C.PINE, C.SAWN, C.TIMBER)
	c.box(0, 12, 20, 12, C.INK, C.TIMBER, C.PINE, C.WALNUT)
	c.rect(1, 16, 18, 1, C.WALNUT)
	c.rect(1, 20, 18, 1, C.WALNUT)
	return c

static func cup() -> Canvas:
	var c: Canvas = Canvas.new(8, 8)
	c.box(0, 0, 6, 8, C.STONE, C.PALE_STEEL, C.FROST, C.ASH)
	c.rect(1, 1, 4, 1, C.WATER)
	c.rect(6, 2, 1, 4, C.STONE)
	return c

## the lamp over the table.
static func lamp() -> Canvas:
	var c: Canvas = Canvas.new(26, 34)
	c.rect(12, 0, 1, 22, C.INK)
	c.poly(PackedVector2Array([Vector2(8, 20), Vector2(18, 20), Vector2(26, 31), Vector2(0, 31)]), C.MOSS)
	c.line(8, 20, 0, 30, C.INK)
	c.line(17, 20, 25, 30, C.INK)
	c.line(8, 20, 17, 20, C.INK)
	c.line(10, 21, 4, 29, C.LEAF)
	c.rect(1, 30, 24, 1, C.INK)
	c.rect(9, 31, 8, 2, C.HEARTH)
	return c

const FLOWER: Dictionary = {"o": C.DUSK, "l": C.LAMPLIGHT, "h": C.HEARTH, "r": C.RUST, "g": C.LEAF, "m": C.MOSS, "f": C.FOREST, "b": C.TIMBER, "w": C.WALNUT, "p": C.PINE}
const PLANTS: Dictionary = {
	"bloom": ["...oho.....", "..olhlo.oo.", "..rolor.olo", "oo.roo.orlr", "lho.g..mro.", "olr.gmm.g..", ".r.mgfmmg..", "..mmgfgm...", "...mgfm...."],
	"thirsty": ["...........", "...........", "...........", "...........", "..oo...oo..", ".olrm.mrlo.", ".oo.mgm.oo.", "...mgfgm...", "...mgfm...."],
	"bud": ["...........", "...........", "...........", "....l......", "...gog..l..", "....m..gm..", "..m.gm.m...", "..mmgfgm...", "...mgfm...."],
	"sprout": ["...........", "...........", "...........", "...........", "...........", "...........", "...m..m....", "....gm.....", "....gf....."],
	"brown": ["...........", "...........", "...........", "....b......", "..bwb...b..", "...w...bwb.", "...ww.w.w..", "....wpw....", "....wp....."],
	"soil": ["...........", "...........", "...........", "...........", "...........", "...........", "...........", "...........", "..........."],
}

## a food tin with something growing in it. stage is a key of PLANTS.
static func flower_tin(stage: String, label: int = C.EMBER) -> Canvas:
	var c: Canvas = Canvas.new(11, 18)
	c.stamp(0, 0, PLANTS[stage], FLOWER)
	c.box(1, 9, 9, 9, C.SLATE_DARK, C.ASH, C.FROST, C.CONCRETE)
	c.rect(2, 12, 7, 3, label)
	c.rect(2, 9, 7, 1, C.BARK)
	return c
