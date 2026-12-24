extends RefCounted
## the same bit of shore every year, drawn very small: his house, the tree, the jetty, the warehouse.

const Canvas = preload("canvas.gd")
const Brush = preload("brush.gd")
const C = Canvas

const SIZE: Vector2i = Vector2i(454, 66)
const HORIZON: int = 17
const JETTY: int = 236
const HALL: Vector2i = Vector2i(318, 58)

class Season:
	var sky: PackedByteArray
	var hills: int
	var lake: PackedByteArray
	var ground: PackedByteArray
	var tree: PackedByteArray
	var snow: bool = false

	func _init(new_sky: Array, new_hills: int, new_lake: Array, new_ground: Array, new_tree: Array) -> void:
		sky = PackedByteArray(new_sky)
		hills = new_hills
		lake = PackedByteArray(new_lake)
		ground = PackedByteArray(new_ground)
		tree = PackedByteArray(new_tree)

static func _season(year: int) -> Season:
	match year:
		10:
			return Season.new([C.ICE, C.FROST], C.GREY_GREEN, [C.SKY, C.ICE, C.COLD_BLUE], [C.MOSS, C.LEAF, C.GRASS], [C.MOSS, C.LEAF, C.GRASS])
		11:
			return Season.new([C.SKY, C.ICE], C.GREY_GREEN, [C.COLD_BLUE, C.SKY, C.WATER], [C.FOREST, C.MOSS, C.LEAF], [C.FOREST, C.MOSS, C.LEAF])
		12:
			return Season.new([C.PAPER_LIGHT, C.FROST], C.GREY_GREEN, [C.PALE_STEEL, C.FROST, C.ASH], [C.SAWDUST_DARK, C.PINE, C.SAWN], [C.MOSS, C.LEAF, C.SAWDUST])
		13:
			return Season.new([C.PALE_STEEL, C.FROST], C.TIMBER, [C.CONCRETE, C.ASH, C.STONE], [C.FOREST, C.MOSS, C.TIMBER], [C.EMBER, C.RUST, C.DUSK])
		14:
			var winter: Season = Season.new([C.ASH, C.PALE_STEEL], C.CONCRETE, [C.STONE, C.CONCRETE, C.SLATE], [C.PALE_STEEL, C.FROST, C.CLINIC_WHITE], [C.WALNUT, C.BARK, C.WALNUT])
			winter.snow = true
			return winter
	return Season.new([C.DUSK, C.LAMPLIGHT], C.EMBER_DARK, [C.EMBER, C.DUSK, C.EMBER_DARK], [C.FOREST_DEEP, C.FOREST, C.MOSS], [C.FOREST_DEEP, C.FOREST, C.MOSS])

static func shore(year: int) -> Canvas:
	var c: Canvas = Canvas.new(SIZE.x, SIZE.y)
	var season: Season = _season(year)
	var late: float = (year - 10) / 5.0
	_far(c, season, year)
	_near(c, season, late)
	_tree(c, season, 176, 55)
	_house(c, season, 62, 56)
	_jetty(c, late)
	_hall(c, season, late)
	if season.snow:
		var rng: RandomNumberGenerator = Brush.dice(9)
		for _i: int in range(150):
			c.rect(rng.randi_range(0, SIZE.x), rng.randi_range(0, SIZE.y), 1, 1, C.CLINIC_WHITE)
	return c

static func _far(c: Canvas, season: Season, year: int) -> void:
	c.rect(0, 0, SIZE.x, HORIZON, season.sky[0])
	c.dither(0, 6, SIZE.x, 5, season.sky[1], 0.5)
	c.rect(0, 11, SIZE.x, 6, season.sky[1])
	var ridge: FastNoiseLite = Brush.noise(31, 70.0)
	for x: int in range(SIZE.x):
		var high: int = 3 + int((ridge.get_noise_1d(x) * 0.5 + 0.5) * 5.0)
		c.rect(x, HORIZON - high, 1, high, season.hills)
	c.rect(0, HORIZON, SIZE.x, SIZE.y - HORIZON, season.lake[0])
	var rng: RandomNumberGenerator = Brush.dice(170 + year)
	for y: int in range(HORIZON + 1, SIZE.y):
		for _i: int in range(9):
			c.rect(rng.randi_range(-10, SIZE.x), y, rng.randi_range(3, 6 + (y - HORIZON) / 2), 1, season.lake[1 if rng.randf() < 0.55 else 2])
	if year == 15:
		c.disc(276, 9, 5, 5, C.HEARTH)
		for y: int in range(HORIZON + 1, 46):
			c.rect(274 - (y * 7) % 5, y, 3 + (y * 5) % 8, 1, C.HEARTH if y % 3 else C.LAMPLIGHT)

## how far down the water reaches at x. later is 0 the first year and 1 the last.
static func _edge(x: float, late: float, rough: FastNoiseLite) -> float:
	var low_side: float = smoothstep(150.0, 330.0, x)
	return 31.0 + rough.get_noise_1d(x) * 3.0 + late * lerpf(3.0, 24.0, low_side)

static func _near(c: Canvas, season: Season, late: float) -> void:
	var rough: FastNoiseLite = Brush.noise(32, 26.0)
	var patch: FastNoiseLite = Brush.noise(33, 20.0)
	for x: int in range(SIZE.x):
		var edge: int = int(_edge(x, late, rough))
		for y: int in range(edge, SIZE.y):
			var tone: int = season.ground[1]
			var v: float = patch.get_noise_2d(x, y * 2.4)
			if y < edge + 2:
				tone = season.lake[1] if y == edge else (C.PALE_STEEL if season.snow else C.WALNUT)
			elif absf(y - 58.0 - sin(x * 0.02) * 2.0) < 2.4:
				tone = season.ground[2] if season.snow else (C.PINE if v > -0.1 else C.TIMBER)
			elif v < -0.16:
				tone = season.ground[0]
			elif v > 0.18:
				tone = season.ground[2]
			c.put(x, y, tone)

static func _tree(c: Canvas, season: Season, x: int, base: int) -> void:
	c.rect(x, base - 22, 3, 22, C.BARK)
	c.rect(x + 2, base - 22, 1, 22, C.WALNUT)
	for limb: Array in [[x - 9, base - 30], [x + 12, base - 31], [x + 2, base - 35]]:
		c.line(x + 1, base - 20, limb[0], limb[1], C.BARK)
	var rng: RandomNumberGenerator = Brush.dice(34)
	for _i: int in range(34 if season.snow else 170):
		var out: float = rng.randf_range(-1.0, 1.0)
		var top: float = base - 38 + out * out * 9 + rng.randf_range(0, 7)
		c.rect(int(x + 1 + out * 17), int(top), 1, rng.randi_range(4, 14), season.tree[rng.randi_range(0, 2)])

static func _roof_line(c: Canvas, season: Season, left: Vector2, top: Vector2, right: Vector2, tone: int) -> void:
	for t: int in range(3):
		c.line(int(left.x), int(left.y) + t, int(top.x), int(top.y) + t, C.CLINIC_WHITE if season.snow and t < 2 else tone)
		c.line(int(top.x), int(top.y) + t, int(right.x), int(right.y) + t, C.FROST if season.snow and t < 2 else C.SLATE_DARK)

static func _house(c: Canvas, season: Season, x: int, base: int) -> void:
	c.rect(x + 5, base - 37, 4, 8, C.EMBER_DARK)
	c.poly(PackedVector2Array([Vector2(x - 2, base - 19), Vector2(x + 15, base - 32), Vector2(x + 32, base - 19)]), C.SLATE)
	c.rect(x, base - 20, 31, 20, C.SLATE)
	for y: int in range(base - 18, base, 3):
		c.rect(x, y, 31, 1, C.STONE)
	c.rect(x + 27, base - 20, 4, 20, C.SLATE_DARK)
	_roof_line(c, season, Vector2(x - 3, base - 20), Vector2(x + 15, base - 33), Vector2(x + 33, base - 20), C.STONE)
	c.rect(x + 5, base - 14, 8, 7, C.INK)
	c.rect(x + 6, base - 13, 6, 5, C.LAMPLIGHT)
	c.rect(x + 8, base - 13, 1, 5, C.INK)
	c.rect(x + 19, base - 11, 6, 11, C.EMBER_DARK)
	c.rect(x + 23, base - 6, 1, 1, C.BRASS)

## it goes under one plank at a time.
static func _jetty(c: Canvas, late: float) -> void:
	for post: int in range(4):
		for side: int in [0, 13]:
			c.rect(JETTY + side, 26 + post * 7, 2, 9, C.BARK)
	for i: int in range(11):
		if i * 3.0 > late * 26.0 - 2.0:
			c.rect(JETTY, 25 + i * 3, 15, 2, C.PINE if i % 3 else C.SAWN)
			c.rect(JETTY, 27 + i * 3, 15, 1, C.BARK)

static func _hall(c: Canvas, season: Season, late: float) -> void:
	var x: int = HALL.x
	var base: int = HALL.y
	c.poly(PackedVector2Array([Vector2(x - 2, base - 26), Vector2(x + 33, base - 44), Vector2(x + 68, base - 26)]), C.BARK)
	c.rect(x, base - 27, 66, 27, C.WALNUT)
	for i: int in range(0, 66, 4):
		c.rect(x + i, base - 27, 1, 27, C.BARK)
		if i % 12 == 8:
			c.rect(x + i + 1, base - 26, 3, 26, C.TIMBER)
	_roof_line(c, season, Vector2(x - 4, base - 27), Vector2(x + 33, base - 46), Vector2(x + 70, base - 27), C.CONCRETE)
	c.rect(x + 28, base - 36, 9, 6, C.NIGHT)
	c.rect(x + 22, base - 17, 13, 17, C.INK)
	c.rect(x + 35, base - 18, 13, 18, C.TIMBER)
	c.line(x + 35, base - 18, x + 47, base - 1, C.PINE)
	c.rect(x + 6, base - 18, 6, 7, C.NIGHT)
	c.rect(x + 54, base - 18, 6, 7, C.NIGHT)
	if late > 0.5:
		_round_the_door(c, season, late, x, base)

## the lake comes along the side of it and then in under the door.
static func _round_the_door(c: Canvas, season: Season, late: float, x: int, base: int) -> void:
	var rough: FastNoiseLite = Brush.noise(35, 11.0)
	var rng: RandomNumberGenerator = Brush.dice(36)
	var reach: int = int(lerpf(-30.0, 26.0, late))
	for wx: int in range(x + 40 - reach, SIZE.x):
		var shore: float = clampf((wx - (x + 40 - reach)) / 26.0, 0.0, 1.0)
		var top: int = base - 1 - int(shore * late * 3.0)
		var bottom: int = base + int((3.0 + rough.get_noise_1d(wx) * 2.0) * shore * late * 1.5)
		for y: int in range(top, bottom):
			c.put(wx, y, season.lake[0])
		if bottom > top:
			c.put(wx, bottom, season.lake[1])
	for _i: int in range(int(60 * late)):
		var wx: int = rng.randi_range(x + 44 - reach, SIZE.x - 6)
		var y: int = rng.randi_range(base - 2, base + 4)
		if c.at(wx, y) == season.lake[0] and c.at(wx + 4, y) == season.lake[0]:
			c.rect(wx, y, 4, 1, season.lake[1 + _i % 2])
