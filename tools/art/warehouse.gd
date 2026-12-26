extends RefCounted
## inside the warehouse: the walls and floor as one picture, everything that stands on the floor on its
## own, and the shelter as it was each time he built it.

const Canvas = preload("canvas.gd")
const Brush = preload("brush.gd")
const Light = preload("light.gd")
const C = Canvas

const OUT: String = "res://assets/sprites/warehouse/"
const PLANKS: PackedByteArray = [C.INK, C.BARK, C.WALNUT, C.TIMBER]
const NEW_WOOD: PackedByteArray = [C.WALNUT, C.PINE, C.SAWN, C.PAPER_MID]
const OLD_WOOD: PackedByteArray = [C.BARK, C.WALNUT, C.TIMBER, C.PINE]
const FLOOR: PackedByteArray = [C.SLATE_DARK, C.SLATE, C.STONE, C.CONCRETE]
const WALL: int = 92
const LAKE_DOOR: Rect2i = Rect2i(326, 16, 124, 76)
const ENTRANCE: Rect2i = Rect2i(90, 262, 44, 8)

static func draw() -> void:
	set_piece().save(OUT + "warehouse.png")
	crates().save(OUT + "crates.png")
	barrel().save(OUT + "barrel.png")
	pallets().save(OUT + "pallets.png")
	rope().save(OUT + "rope.png")
	for i: int in range(4):
		boards(i).save(OUT + "boards_%d.png" % i)
	for i: int in range(3):
		heap(i + 1).save(OUT + "half_built_%d.png" % (i + 1))
		fallen(i + 1).save(OUT + "fallen_%d.png" % (i + 1))
	shelter_one().save(OUT + "shelter_1.png")
	shelter_two().save(OUT + "shelter_2.png")
	shelter_three().save(OUT + "shelter_3.png")
	shelter_four().save(OUT + "shelter_4.png")
	dish(false).save(OUT + "dish.png")
	dish(true).save(OUT + "dish_full.png")
	carton().save(OUT + "carton.png")
	floor_height().save_png(ProjectSettings.globalize_path(OUT + "floor_height.png"))
	Light.opening().save_png(ProjectSettings.globalize_path(OUT + "door_light.png"))

static func set_piece() -> Canvas:
	var c: Canvas = Canvas.new(480, 270)
	var rng: RandomNumberGenerator = Brush.dice(21)
	_wall(c, rng)
	_floor(c, rng)
	_lake_door(c)
	c.rect(0, 262, 480, 8, C.NIGHT)
	c.rect(0, 261, 480, 1, PLANKS[1])
	c.rect(ENTRANCE.position.x, 258, ENTRANCE.size.x, 12, FLOOR[2])
	c.rect(ENTRANCE.position.x, 266, ENTRANCE.size.x, 4, C.TIMBER)
	c.rect(ENTRANCE.position.x - 3, 256, 3, 14, PLANKS[2])
	c.rect(ENTRANCE.end.x, 256, 3, 14, PLANKS[2])
	return c

static func _wall(c: Canvas, rng: RandomNumberGenerator) -> void:
	for x: int in range(0, 480, 9):
		var tone: int = PLANKS[[1, 1, 2, 2, 3][rng.randi_range(0, 4)]]
		c.rect(x, 0, 8, WALL, tone)
		c.rect(x + 8, 0, 1, WALL, PLANKS[0])
		for _i: int in range(2):
			c.rect(x + rng.randi_range(1, 6), rng.randi_range(4, 70), 1, rng.randi_range(6, 18), PLANKS[1] if tone != PLANKS[1] else PLANKS[0])
		if rng.randf() < 0.2:
			c.put(x + 3, 26, C.EMBER)
	c.dither(0, 0, 480, 10, C.INK, 0.8)
	c.dither(0, 10, 480, 12, C.INK, 0.45)
	c.dither(0, 76, 480, 16, C.FOREST_DEEP, 0.4)
	c.dither(0, 84, 480, 8, C.INK, 0.45)
	for y: int in [24, 66]:
		c.rect(0, y, 480, 5, PLANKS[2])
		c.rect(0, y, 480, 1, PLANKS[3])
		c.rect(0, y + 4, 480, 1, PLANKS[0])
	for x: int in [0, 62, 184, 300, 468]:
		c.box(x, 0, 12, WALL + 2, C.INK, PLANKS[2], PLANKS[3], PLANKS[1])
	# the net has hung there so long that it keeps its folds
	for y: int in range(30, 78):
		for x: int in range(78, 178):
			var sag: float = sin((x - 78) / 100.0 * PI) * 9.0
			var fold: float = sin((x + y * 0.4) * 0.21) * 2.0
			var u: int = int(x + fold)
			var v: int = int(y - sag)
			if v > 26 and v < 62 and ((u + v) % 7 == 0 or (u - v + 700) % 7 == 0):
				c.put(x, y, C.SAWDUST_DARK if (x / 9) % 2 else C.GREY_GREEN)
	for i: int in range(8):
		var fx: int = 82 + i * 13
		c.box(fx, 34 + int(sin((fx - 78) / 100.0 * PI) * 9.0), 5, 5, C.INK, C.EMBER, C.RUST, C.EMBER_DARK)
	c.box(202, 40, 88, 4, C.INK, PLANKS[3], C.PINE, PLANKS[1])
	for item: Array in [[206, 30, 8, C.MOSS], [216, 33, 7, C.EMBER], [225, 28, 9, C.SLATE], [246, 32, 8, C.SAWDUST_DARK], [270, 29, 10, C.WATER]]:
		c.box(item[0], item[1], item[2], 41 - item[1], C.INK, item[3], C.CONCRETE, C.BARK)
		c.rect(item[0] + 1, item[1] + 2, item[2] - 2, 1, C.ASH)
	c.disc(262, 36, 4, 4, C.SAWDUST)
	c.disc(262, 36, 1.5, 1.5, C.BARK)
	c.box(206, 6, 34, 15, C.INK, C.SLATE, C.STONE, C.SLATE)
	c.line(222, 7, 228, 20, C.NIGHT)
	c.line(228, 14, 238, 10, C.NIGHT)
	c.rect(222, 7, 1, 13, PLANKS[2])

static func _floor(c: Canvas, rng: RandomNumberGenerator) -> void:
	c.rect(0, WALL, 480, 270 - WALL, FLOOR[2])
	var patch: FastNoiseLite = Brush.noise(4, 46.0)
	for y: int in range(WALL, 262):
		for x: int in range(480):
			var v: float = patch.get_noise_2d(x, y * 1.6) * 0.5 + 0.5
			if v < 0.36:
				c.put(x, y, FLOOR[1])
			elif v > 0.7:
				c.put(x, y, FLOOR[3])
	for x: int in range(38, 480, 74):
		c.rect(x, WALL, 1, 170, FLOOR[0])
		c.rect(x + 1, WALL, 1, 170, FLOOR[1])
	for y: int in [136, 190, 240]:
		c.rect(0, y, 480, 1, FLOOR[0])
		c.rect(0, y + 1, 480, 1, FLOOR[3])
	for _i: int in range(9):
		var at: Vector2i = Vector2i(rng.randi_range(20, 440), rng.randi_range(100, 240))
		for _step: int in range(rng.randi_range(3, 7)):
			var to: Vector2i = at + Vector2i(rng.randi_range(-8, 11), rng.randi_range(2, 7))
			c.line(at.x, at.y, to.x, mini(to.y, 258), FLOOR[0])
			at = to
	c.rect(0, WALL, 480, 3, C.INK)
	c.dither(0, WALL + 3, 480, 6, C.INK, 0.5)
	c.dither(0, 246, 480, 16, FLOOR[0], 0.35)
	for _i: int in range(46):
		var x: int = rng.randi_range(10, 465)
		var y: int = rng.randi_range(WALL + 6, 256)
		c.stamp(x, y, [["a", "b"], ["ab"], ["a.", ".b"]][rng.randi_range(0, 2)], {"a": C.TIMBER, "b": C.WALNUT})

## how high every part of the floor lies, for the water. lowest at the slip, and uneven.
static func floor_height() -> Image:
	var tall: int = 270 - WALL
	var image: Image = Image.create_empty(480, tall, false, Image.FORMAT_L8)
	var broad: FastNoiseLite = Brush.noise(31, 70.0)
	var fine: FastNoiseLite = Brush.noise(32, 16.0)
	for y: int in range(tall):
		for x: int in range(480):
			var away: float = Vector2((x - LAKE_DOOR.get_center().x) * 0.86, y * 1.5).length() / 470.0
			var h: float = clampf(away + broad.get_noise_2d(x, y) * 0.1 + fine.get_noise_2d(x, y) * 0.02, 0.0, 1.0)
			image.set_pixel(x, y, Color(h, h, h))
	return image

static func _lake_door(c: Canvas) -> void:
	var d: Rect2i = LAKE_DOOR
	c.rect(d.position.x - 8, d.position.y - 7, d.size.x + 16, 7, PLANKS[3])
	c.rect(d.position.x - 8, d.position.y - 7, d.size.x + 16, 1, C.PINE)
	c.rect(d.position.x - 8, d.position.y - 1, d.size.x + 16, 1, C.INK)
	for x: int in [d.position.x - 6, d.end.x]:
		c.box(x, d.position.y, 6, d.size.y + 4, C.INK, PLANKS[3], C.PINE, PLANKS[2])
	c.rect(d.position.x, d.position.y, d.size.x, d.size.y, C.NONE)
	# the slip the boats went down. the lower half of it is under water most of the year
	for i: int in range(7):
		var y: int = d.end.y - 14 + i * 5
		var spread: int = i * 3
		c.box(d.position.x + 14 - spread, y, d.size.x - 28 + spread * 2, 5, C.INK, OLD_WOOD[2] if i % 2 else OLD_WOOD[1], OLD_WOOD[3], OLD_WOOD[0])
		c.dither(d.position.x + 14 - spread, y + 1, d.size.x - 28 + spread * 2, 3, C.FOREST_DEEP, 0.5 - i * 0.06)

static func crates() -> Canvas:
	var c: Canvas = Canvas.new(64, 58)
	for crate: Array in [[2, 26, 30, 30], [30, 30, 30, 26], [9, 2, 28, 26]]:
		c.box(crate[0], crate[1], crate[2], crate[3], C.INK, OLD_WOOD[2], OLD_WOOD[3], OLD_WOOD[1])
		c.rect(crate[0] + 1, crate[1] + 1, crate[2] - 2, 6, OLD_WOOD[3])
		c.rect(crate[0], crate[1] + 7, crate[2], 1, C.INK)
		for y: int in range(crate[1] + 13, crate[1] + crate[3] - 2, 6):
			c.rect(crate[0] + 1, y, crate[2] - 2, 1, OLD_WOOD[0])
		c.rect(crate[0] + 3, crate[1] + 8, 3, crate[3] - 9, OLD_WOOD[1])
		c.rect(crate[0] + crate[2] - 6, crate[1] + 8, 3, crate[3] - 9, OLD_WOOD[1])
	return c

static func barrel() -> Canvas:
	var c: Canvas = Canvas.new(24, 34)
	c.rect(1, 6, 22, 24, C.INK)
	c.rect(2, 6, 20, 24, C.SLATE)
	c.rect(4, 6, 4, 24, C.STONE)
	c.rect(18, 6, 4, 24, C.SLATE_DARK)
	for y: int in [13, 22]:
		c.rect(2, y, 20, 2, C.CONCRETE)
		c.rect(2, y + 2, 20, 1, C.SLATE_DARK)
	c.dither(3, 14, 18, 16, C.EMBER_DARK, 0.4)
	c.disc(12, 30, 11, 3.5, C.INK)
	c.disc(12, 29, 10, 3, C.SLATE_DARK)
	c.disc(12, 5, 11, 4, C.INK)
	c.disc(12, 5, 10, 3, C.STONE)
	c.disc(12, 5, 8, 2, C.POND)
	return c

static func rope() -> Canvas:
	var c: Canvas = Canvas.new(26, 14)
	for i: int in range(3):
		c.disc(13, 8 - i * 2, 12 - i, 5 - i * 0.5, C.BARK)
		c.disc(13, 7 - i * 2, 11 - i, 4 - i * 0.5, C.SAWDUST_DARK if i % 2 else C.SAWDUST)
	c.disc(13, 3, 5, 1.6, C.BARK)
	return c

## one pallet seen from the front and a little above.
static func _pallet(c: Canvas, x: int, y: int, w: int, tones: PackedByteArray) -> void:
	c.rect(x, y, w, 9, C.INK)
	for i: int in range(3):
		c.rect(x + 1, y + 1 + i * 2, w - 2, 1, tones[3] if i != 1 else tones[2])
	c.rect(x + 1, y + 7, w - 2, 1, tones[1])
	for foot: int in [0, (w - 6) / 2, w - 6]:
		c.rect(x + foot, y + 9, 6, 4, C.INK)
		c.rect(x + foot + 1, y + 9, 4, 3, tones[1])

static func pallets() -> Canvas:
	var c: Canvas = Canvas.new(62, 60)
	for i: int in range(5):
		_pallet(c, 3 + (i * 7) % 5, 46 - i * 11, 54, OLD_WOOD if i != 2 else [C.INK, C.BARK, C.WALNUT, C.TIMBER] as PackedByteArray)
	return c

static func _board(c: Canvas, x: int, y: int, w: int, tones: PackedByteArray) -> void:
	c.box(x, y, w, 5, C.INK, tones[2], tones[3], tones[1])
	c.put(x + 3, y + 2, tones[0])
	c.put(x + w - 4, y + 2, tones[0])

## the loose boards by the wall, fewer each time he takes one.
static func boards(left: int) -> Canvas:
	var c: Canvas = Canvas.new(52, 24)
	_board(c, 2, 18, 46, OLD_WOOD)
	for i: int in range(left):
		_board(c, 1 + (i * 5) % 7, 13 - i * 5, 44, NEW_WOOD)
	return c

## the shelter while it goes up: one side, both sides, and the roof he is not sure about.
static func heap(pieces: int) -> Canvas:
	var c: Canvas = Canvas.new(60, 40)
	if pieces >= 1:
		c.poly(PackedVector2Array([Vector2(6, 12), Vector2(12, 10), Vector2(14, 39), Vector2(7, 39)]), C.INK)
		c.poly(PackedVector2Array([Vector2(7, 13), Vector2(11, 12), Vector2(13, 38), Vector2(8, 38)]), OLD_WOOD[2])
		c.rect(8, 20, 4, 1, OLD_WOOD[0])
		c.rect(9, 29, 4, 1, OLD_WOOD[0])
	if pieces >= 2:
		c.poly(PackedVector2Array([Vector2(46, 9), Vector2(52, 11), Vector2(51, 39), Vector2(44, 39)]), C.INK)
		c.poly(PackedVector2Array([Vector2(47, 11), Vector2(51, 12), Vector2(50, 38), Vector2(45, 38)]), OLD_WOOD[2])
		c.rect(46, 19, 5, 1, OLD_WOOD[0])
		c.rect(45, 30, 5, 1, OLD_WOOD[0])
	if pieces >= 3:
		c.poly(PackedVector2Array([Vector2(1, 9), Vector2(57, 4), Vector2(58, 11), Vector2(2, 16)]), C.INK)
		c.poly(PackedVector2Array([Vector2(2, 10), Vector2(56, 5), Vector2(57, 9), Vector2(3, 14)]), NEW_WOOD[2])
	return c

static func fallen(many: int) -> Canvas:
	var c: Canvas = Canvas.new(76, 24)
	for piece: Array in [[4, 16, 48, 8], [20, 20, 66, 12], [30, 6, 72, 20]].slice(0, many):
		for t: int in range(5):
			c.line(piece[0], piece[1] + t, piece[2], piece[3] + t, [C.INK, OLD_WOOD[3], OLD_WOOD[2], OLD_WOOD[1], C.INK][t])
	return c

## nine years old. string, and it leans.
static func shelter_one() -> Canvas:
	var c: Canvas = Canvas.new(60, 40)
	c.rect(12, 14, 34, 25, C.NIGHT)
	c.dither(12, 30, 34, 9, C.BARK, 0.5)
	c.blit(heap(3), 0, 0)
	c.rect(10, 8, 1, 10, C.PAPER_LIGHT)
	c.rect(12, 8, 1, 9, C.PAPER_MID)
	c.rect(48, 5, 1, 9, C.PAPER_LIGHT)
	c.line(12, 17, 17, 22, C.PAPER_MID)
	c.disc(29, 36, 12, 2.5, C.TIMBER)
	c.disc(29, 35, 10, 1.8, C.SAWDUST)
	return c

static func _boarded(c: Canvas, r: Rect2i, tones: PackedByteArray, seed_value: int) -> void:
	var rng: RandomNumberGenerator = Brush.dice(seed_value)
	c.rect(r.position.x, r.position.y, r.size.x, r.size.y, C.INK)
	for x: int in range(r.position.x + 1, r.end.x - 1, 6):
		var wide: int = mini(5, r.end.x - 1 - x)
		c.rect(x, r.position.y + 1, wide, r.size.y - 2, tones[rng.randi_range(1, 2)])
		c.rect(x, r.position.y + 1, 1, r.size.y - 2, tones[3])
		c.put(x + 2, r.position.y + 3, C.CONCRETE)

static func _hole(c: Canvas, x: int, y: int, w: int, h: int) -> void:
	c.rect(x, y, w, h, C.INK)
	c.rect(x + 1, y + 1, w - 2, h - 1, C.NIGHT)
	c.dither(x + 1, y + h - 5, w - 2, 5, C.SAWDUST_DARK, 0.6)

## ten. nails, a roof that sheds water, one corner short.
static func shelter_two() -> Canvas:
	var c: Canvas = Canvas.new(60, 42)
	_boarded(c, Rect2i(6, 12, 47, 29), OLD_WOOD, 3)
	_hole(c, 19, 20, 22, 21)
	c.poly(PackedVector2Array([Vector2(1, 12), Vector2(55, 3), Vector2(58, 9), Vector2(2, 18)]), C.INK)
	c.poly(PackedVector2Array([Vector2(2, 13), Vector2(54, 5), Vector2(57, 8), Vector2(3, 16)]), OLD_WOOD[3])
	c.rect(50, 34, 4, 7, C.NONE)
	return c

## fourteen. off the ground, felt on the roof, and a gap closed from inside.
static func shelter_three() -> Canvas:
	var c: Canvas = Canvas.new(64, 50)
	for x: int in [8, 48]:
		c.box(x, 42, 9, 7, C.INK, C.EMBER, C.RUST, C.EMBER_DARK)
	_boarded(c, Rect2i(5, 15, 54, 29), NEW_WOOD, 8)
	_hole(c, 20, 22, 21, 21)
	c.rect(21, 37, 19, 6, C.DEEP_RED)
	c.rect(21, 37, 19, 1, C.CALICO_RED)
	c.poly(PackedVector2Array([Vector2(0, 16), Vector2(8, 4), Vector2(56, 4), Vector2(63, 16)]), C.INK)
	c.poly(PackedVector2Array([Vector2(2, 15), Vector2(9, 5), Vector2(55, 5), Vector2(61, 15)]), C.SLATE)
	c.rect(9, 5, 46, 1, C.STONE)
	c.rect(1, 15, 62, 2, C.PINE)
	return c

## sixteen. two floors and a ramp, square at every corner.
static func shelter_four() -> Canvas:
	var c: Canvas = Canvas.new(86, 64)
	for x: int in [10, 60]:
		c.box(x, 57, 10, 6, C.INK, C.EMBER, C.RUST, C.EMBER_DARK)
	_boarded(c, Rect2i(6, 28, 68, 30), NEW_WOOD, 12)
	_hole(c, 14, 35, 22, 22)
	c.rect(15, 51, 20, 6, C.DEEP_RED)
	c.rect(15, 51, 20, 1, C.CALICO_RED)
	c.box(44, 36, 22, 15, C.INK, C.NIGHT, C.SLATE_DARK, C.NIGHT)
	c.rect(54, 37, 1, 13, NEW_WOOD[2])
	c.box(2, 19, 76, 11, C.INK, NEW_WOOD[2], NEW_WOOD[3], NEW_WOOD[1])
	for x: int in range(9, 76, 7):
		c.rect(x, 20, 1, 9, NEW_WOOD[1])
	for x: int in [4, 72]:
		c.box(x, 4, 4, 17, C.INK, NEW_WOOD[2], NEW_WOOD[3], NEW_WOOD[1])
	c.rect(5, 9, 70, 2, C.INK)
	c.rect(5, 9, 70, 1, NEW_WOOD[3])
	for t: int in range(4):
		c.line(74, 24 + t, 84, 60 + t, [C.INK, NEW_WOOD[3], NEW_WOOD[2], C.INK][t])
	return c

static func dish(full: bool) -> Canvas:
	var c: Canvas = Canvas.new(16, 9)
	c.disc(8, 5, 7.5, 3.5, C.INK)
	c.disc(8, 4, 6.5, 2.8, C.PALE_STEEL)
	c.disc(8, 4, 5, 2, C.CONCRETE)
	if full:
		c.disc(8, 3, 4, 1.8, C.PINE)
		c.rect(6, 2, 2, 1, C.PAPER_MID)
	return c

## who is 1 or 2 for one of two that look out of it.
static func carton(who: int = 0) -> Canvas:
	var c: Canvas = Canvas.new(30, 22)
	c.poly(PackedVector2Array([Vector2(1, 7), Vector2(5, 2), Vector2(25, 2), Vector2(28, 7)]), C.INK)
	c.poly(PackedVector2Array([Vector2(4, 7), Vector2(7, 4), Vector2(23, 4), Vector2(26, 7)]), C.WALNUT)
	if who > 0:
		var x: int = 7 if who == 1 else 16
		var fur: int = C.DUSK if who == 1 else C.STONE
		c.stamp(x, 0, ["f.....f", "ff...ff", "fffffff", "ffeffef", "fffffff", "ffffff.", ".fffff."], {"f": fur, "e": C.INK})
	c.box(1, 7, 28, 14, C.INK, C.PINE, C.SAWN, C.TIMBER)
	c.rect(13, 8, 4, 12, C.PAPER_MID)
	c.rect(4, 15, 6, 1, C.TIMBER)
	return c
