extends RefCounted
## the years between nine and sixteen, a page for each: two small pictures, a big one the player has a
## hand in, and the same strip of shore every time.

const Canvas = preload("canvas.gd")
const Brush = preload("brush.gd")
const Cats = preload("cats.gd")
const Flowers = preload("flowers.gd")
const Hands = preload("hands.gd")
const Lookup = preload("lookup.gd")
const People = preload("people.gd")
const Shore = preload("shore.gd")
const Strip = preload("strip.gd")
const Warehouse = preload("warehouse.gd")
const C = Canvas

const OUT: String = "res://assets/sprites/pages/"
const FIRST: Vector2i = Vector2i(144, 90)
const SECOND: Vector2i = Vector2i(144, 76)
const WORK: Vector2i = Vector2i(302, 174)
const WOOD: PackedByteArray = [C.BARK, C.WALNUT, C.TIMBER, C.PINE]
const FRESH: PackedByteArray = [C.WALNUT, C.PINE, C.SAWN, C.PAPER_MID]
const SNOW: PackedByteArray = [C.ASH, C.PALE_STEEL, C.FROST, C.CLINIC_WHITE]

static func draw() -> void:
	for girl: bool in [false, true]:
		var who: String = "girl" if girl else "boy"
		after_the_winter(girl).save(OUT + "10_a_%s.png" % who)
		on_the_jetty(girl).save(OUT + "11_a_%s.png" % who)
		along_the_path(girl).save(OUT + "13_a_%s.png" % who)
		at_the_window(girl).save(OUT + "15_a_%s.png" % who)
	jar_of_nails().save(OUT + "10_b.png")
	bucket().save(OUT + "11_b.png")
	three_tins().save(OUT + "12_a.png")
	brown_one().save(OUT + "12_b.png")
	pen_on_paper().save(OUT + "13_b.png")
	snowed_in().save(OUT + "14_a.png")
	side_by_side().save(OUT + "14_b.png")
	on_the_sill().save(OUT + "15_b.png")

	two_boards().save(OUT + "10_work.png")
	nail().save(OUT + "nail.png")
	Hands.hammering().save(OUT + "hammer.png")
	open_water().save(OUT + "11_work.png")
	float_and_fish().save(OUT + "float.png")
	rings().save(OUT + "rings.png")
	one_tin(false).save(OUT + "12_work.png")
	one_tin(true).save(OUT + "12_front.png")
	Flowers.dead(140, 110).save(OUT + "dead_plant.png")
	Flowers.sprouts().save(OUT + "sprout.png")
	Hands.pouring().save(OUT + "pouring.png")
	map().save(OUT + "13_work.png")
	map_folded().save(OUT + "13_folded.png")
	Hands.reaching("pen", Hands.JUMPER).save(OUT + "hand_pen.png")
	wall_with_a_gap().save(OUT + "14_work.png")
	last_board().save(OUT + "board.png")
	his_window().save(OUT + "15_work.png")
	for year: int in range(10, 16):
		Strip.shore(year).save(OUT + "%d_shore.png" % year)

## the same picture in another light. inside is asked about each pixel, and may leave it alone.
static func in_light(c: Canvas, light: Color, inside: Callable = Callable()) -> void:
	var to: PackedByteArray = [C.NONE]
	for colour: Color in Palette.all_colors():
		to.append(1 + Lookup.nearest(colour * light))
	for y: int in range(c.h):
		for x: int in range(c.w):
			if not inside.is_valid() or inside.call(x, y):
				c.put(x, y, to[c.at(x, y)])

static func crop(from: Canvas, x: int, y: int, size: Vector2i, fill: int = C.INK) -> Canvas:
	var c: Canvas = Canvas.new(size.x, size.y, fill)
	c.blit(from, -x, -y)
	return c

static func _person(age: int, girl: bool, pose: Callable, yaw: float, zoom: float = 1.0) -> Canvas:
	var b: People.Build = People.jack(age, girl)
	return People.draw(b, pose.call(b, 0.0), yaw, Callable(), zoom)

## feet at x, y.
static func _stand(c: Canvas, figure: Canvas, x: int, y: int) -> void:
	c.disc(x, y - 1, figure.w * 0.17, 2.2, C.NIGHT)
	c.blit(figure, x - figure.w / 2, y - figure.h + 2)

static func _planks(c: Canvas, r: Rect2i, tones: PackedByteArray, wide: int, seed_value: int) -> void:
	var rng: RandomNumberGenerator = Brush.dice(seed_value)
	for x: int in range(r.position.x, r.end.x, wide):
		var tone: int = [1, 2, 2, 1][rng.randi_range(0, 3)]
		c.rect(x, r.position.y, mini(wide, r.end.x - x), r.size.y, tones[tone])
		c.rect(x, r.position.y, 1, r.size.y, tones[0])
		c.rect(x + 1, r.position.y, 1, r.size.y, tones[mini(tone + 1, 3)])
		for _grain: int in range(r.size.y / 14):
			c.rect(x + rng.randi_range(3, maxi(3, wide - 3)), r.position.y + rng.randi_range(0, r.size.y), 1, rng.randi_range(5, 20), tones[tone - 1])

# ten

static func after_the_winter(girl: bool) -> Canvas:
	var c: Canvas = crop(Warehouse.set_piece(), 168, 56, FIRST)
	c.blit(Warehouse.fallen(3), 52, 50)
	c.rect(58, 73, 9, 2, C.PAPER_MID)
	c.line(66, 74, 72, 71, C.PAPER_LIGHT)
	in_light(c, Color(0.62, 0.68, 0.82), func(x: int, y: int) -> bool: return x + y * 0.55 < 72 or x + y * 0.55 > 158)
	in_light(c, Color(1.45, 1.4, 1.3), func(x: int, y: int) -> bool: return y > 36 and x + y * 0.55 >= 72 and x + y * 0.55 <= 158)
	_stand(c, _person(10, girl, People.idle, PI * 0.86), 34, 78)
	return c

static func jar_of_nails() -> Canvas:
	var c: Canvas = Canvas.new(SECOND.x, SECOND.y)
	_planks(c, Rect2i(0, 0, SECOND.x, 46), [C.INK, C.NIGHT, C.BARK, C.WALNUT], 17, 101)
	for y: int in range(46, SECOND.y):
		c.rect(0, y, SECOND.x, 1, C.PINE if (y - 46) % 15 else C.BARK)
	c.rect(0, 46, SECOND.x, 1, C.SAWN)
	var rng: RandomNumberGenerator = Brush.dice(102)
	for _i: int in range(26):
		c.rect(rng.randi_range(-10, 140), rng.randi_range(48, 74), rng.randi_range(8, 30), 1, C.TIMBER)
	c.disc(52, 58, 24, 5, C.WALNUT)
	c.rect(30, 14, 34, 44, C.STONE)
	c.disc(47, 57, 17, 5, C.STONE)
	c.rect(32, 16, 30, 40, C.SLATE_DARK)
	c.disc(47, 55, 15, 4, C.SLATE_DARK)
	for _i: int in range(46):
		var x: int = rng.randi_range(34, 58)
		var y: int = rng.randi_range(30, 52)
		c.line(x, y, clampi(x + rng.randi_range(-9, 9), 33, 60), mini(y + rng.randi_range(2, 9), 57), [C.ASH, C.CONCRETE, C.EMBER, C.PALE_STEEL][rng.randi_range(0, 3)])
	c.disc(47, 14, 17, 4, C.PALE_STEEL)
	c.disc(47, 14, 15, 3, C.NIGHT)
	c.rect(35, 20, 2, 30, C.FROST)
	c.rect(38, 22, 1, 20, C.ASH)
	c.rect(60, 24, 1, 26, C.CONCRETE)
	for lying: Array in [[72, 66, 86, 69], [16, 64, 24, 70], [92, 71, 101, 66]]:
		c.line(lying[0], lying[1] + 1, lying[2], lying[3] + 1, C.WALNUT)
		c.line(lying[0], lying[1], lying[2], lying[3], C.PALE_STEEL)
		c.rect(lying[2] - 1, lying[3] - 1, 3, 3, C.ASH)
	for t: int in range(5):
		c.line(88, 50 + t, 143, 58 + t, [C.INK, C.PAPER_MID, C.SAWN, C.PINE, C.INK][t])
	c.poly(PackedVector2Array([Vector2(80, 38), Vector2(92, 39), Vector2(91, 66), Vector2(79, 65)]), C.INK)
	c.poly(PackedVector2Array([Vector2(82, 40), Vector2(91, 41), Vector2(90, 64), Vector2(80, 63)]), C.CONCRETE)
	c.poly(PackedVector2Array([Vector2(82, 40), Vector2(85, 40), Vector2(83, 63), Vector2(80, 63)]), C.PALE_STEEL)
	c.rect(85, 50, 5, 5, C.STONE)
	return c

## a corner that has to hold this time. three nails, not in a row.
static func two_boards() -> Canvas:
	var c: Canvas = crop(Warehouse.set_piece(), 20, 100, WORK)
	in_light(c, Color(0.78, 0.82, 0.92))
	var rng: RandomNumberGenerator = Brush.dice(103)
	for plank: Rect2i in [Rect2i(38, -4, 62, 182), Rect2i(-4, 74, 310, 58)]:
		var upright: bool = plank.size.y > plank.size.x
		c.rect(plank.position.x + 5, plank.position.y + 7, plank.size.x, plank.size.y, C.NIGHT)
		c.rect(plank.position.x, plank.position.y, plank.size.x, plank.size.y, C.TIMBER if upright else C.PINE)
		for _i: int in range(60):
			var long: int = rng.randi_range(12, 70)
			var tone: int = [C.WALNUT, C.WALNUT, C.PINE][rng.randi_range(0, 2)] if upright else [C.TIMBER, C.TIMBER, C.SAWN][rng.randi_range(0, 2)]
			if upright:
				c.rect(plank.position.x + rng.randi_range(2, 59), rng.randi_range(0, 174), 1, long, tone)
			else:
				c.rect(rng.randi_range(0, 300), plank.position.y + rng.randi_range(2, 50), long, 1, tone)
		if upright:
			c.rect(plank.position.x, 0, 1, 174, C.SAWN)
			c.rect(plank.end.x - 3, 0, 3, 174, C.WALNUT)
		else:
			c.rect(0, plank.position.y, 302, 1, C.PAPER_MID)
			c.rect(0, plank.end.y - 7, 302, 7, C.TIMBER)
			c.rect(0, plank.end.y, 302, 1, C.INK)
	for knot: Vector2i in [Vector2i(196, 92), Vector2i(72, 34)]:
		c.disc(knot.x, knot.y, 7, 5, C.WALNUT)
		c.disc(knot.x, knot.y, 4, 3, C.BARK)
	return c

static func nail() -> Canvas:
	var c: Canvas = Canvas.new(11, 34)
	c.rect(4, 3, 4, 31, C.INK)
	c.rect(5, 3, 2, 31, C.ASH)
	c.rect(5, 3, 1, 31, C.FROST)
	c.disc(5, 3, 5, 2.5, C.INK)
	c.disc(5, 2.5, 4, 1.6, C.PALE_STEEL)
	c.rect(3, 1, 3, 1, C.CLINIC_WHITE)
	return c

# eleven

static func _lake(c: Canvas, horizon: int, tones: PackedByteArray, seed_value: int) -> void:
	var rng: RandomNumberGenerator = Brush.dice(seed_value)
	c.rect(0, 0, c.w, horizon, tones[0])
	c.dither(0, horizon / 2, c.w, horizon - horizon / 2, tones[1], 0.6)
	var ridge: FastNoiseLite = Brush.noise(seed_value, 60.0)
	for x: int in range(c.w):
		var high: int = 4 + int((ridge.get_noise_1d(x) * 0.5 + 0.5) * 6.0)
		c.rect(x, horizon - high, 1, high, tones[2])
	c.rect(0, horizon, c.w, c.h - horizon, tones[3])
	for y: int in range(horizon, c.h):
		var near: float = float(y - horizon) / maxf(1.0, c.h - horizon)
		for _i: int in range(2 + int(c.w / 46.0 * (1.0 - near * 0.6))):
			if rng.randf() < 0.75:
				var long: int = int(3 + near * 26.0 * rng.randf_range(0.4, 1.2))
				c.rect(rng.randi_range(-8, c.w), y, long, 1, tones[4 if rng.randf() < 0.55 else 5])

const SUMMER: PackedByteArray = [C.SKY, C.ICE, C.GREY_GREEN, C.COLD_BLUE, C.SKY, C.WATER]

static func on_the_jetty(girl: bool) -> Canvas:
	var c: Canvas = Canvas.new(FIRST.x, FIRST.y)
	_lake(c, 26, SUMMER, 111)
	var rng: RandomNumberGenerator = Brush.dice(112)
	for _i: int in range(34):
		c.rect(rng.randi_range(84, 130), rng.randi_range(27, 66), rng.randi_range(1, 5), 1, C.CLINIC_WHITE)
	c.blit(Shore.jetty(), 46, 50)
	c.blit(_person(11, girl, People.sit, PI), 42, 6)
	c.blit(Cats.draw("cat", "sit", 0.0, PI), 62, 41)
	return c

static func bucket() -> Canvas:
	var c: Canvas = Canvas.new(SECOND.x, SECOND.y)
	_lake(c, -4, SUMMER, 113)
	for i: int in range(5):
		c.rect(0, 26 + i * 11, SECOND.x, 10, [C.PINE, C.SAWN, C.PINE, C.PINE, C.SAWN][i])
		c.rect(0, 36 + i * 11, SECOND.x, 1, C.BARK)
		c.rect(0, 26 + i * 11, SECOND.x, 1, C.PAPER_MID)
	var rng: RandomNumberGenerator = Brush.dice(114)
	for _i: int in range(30):
		c.rect(rng.randi_range(-10, 140), rng.randi_range(27, 75), rng.randi_range(8, 26), 1, C.TIMBER)
	c.disc(48, 66, 30, 6, C.TIMBER)
	c.poly(PackedVector2Array([Vector2(16, 28), Vector2(62, 28), Vector2(57, 68), Vector2(21, 68)]), C.INK)
	c.poly(PackedVector2Array([Vector2(18, 28), Vector2(60, 28), Vector2(55, 66), Vector2(23, 66)]), C.CONCRETE)
	c.poly(PackedVector2Array([Vector2(18, 28), Vector2(28, 28), Vector2(30, 66), Vector2(23, 66)]), C.PALE_STEEL)
	c.poly(PackedVector2Array([Vector2(50, 28), Vector2(60, 28), Vector2(55, 66), Vector2(48, 66)]), C.STONE)
	for y: int in [40, 56]:
		c.rect(21, y, 37, 1, C.STONE)
	c.disc(39, 28, 23, 7, C.INK)
	c.disc(39, 28, 22, 6, C.PALE_STEEL)
	c.disc(39, 28, 20, 5, C.WATER)
	c.disc(39, 30, 17, 3, C.COLD_BLUE)
	c.line(28, 30, 40, 28, C.FROST)
	c.poly(PackedVector2Array([Vector2(40, 28), Vector2(48, 25), Vector2(47, 31)]), C.FROST)
	c.blit(Cats.draw("cat", "sit", 0.0, -0.85, 3.2), 52, -14)
	return c

static func open_water() -> Canvas:
	var c: Canvas = Canvas.new(WORK.x, WORK.y)
	_lake(c, 24, SUMMER, 115)
	var rng: RandomNumberGenerator = Brush.dice(116)
	for _i: int in range(60):
		var y: int = rng.randi_range(26, 90)
		c.rect(26 + rng.randi_range(-20, 20) - y / 8, y, rng.randi_range(2, 9), 1, C.CLINIC_WHITE)
	for t: int in range(4):
		c.line(302, 128 + t, 214, 14 + t / 2, [C.INK, C.PINE, C.TIMBER, C.INK][t])
	return c

## up, pulled under, and what was on the end of it.
static func float_and_fish() -> Canvas:
	var c: Canvas = Canvas.new(44 * 3, 34)
	for i: int in range(2):
		var x: int = i * 44 + 22
		var y: int = 16 + i * 7
		c.rect(x - 1, y - 11, 2, 6, C.INK)
		c.disc(x, y, 6, 6.5, C.INK)
		c.disc(x, y, 5, 5.5, C.CLINIC_WHITE)
		c.rect(x - 5, y - 5, 11, 5, C.RUST)
		c.rect(x - 3, y - 4, 2, 2, C.LAMPLIGHT)
		c.rect(x - 12, 23, 24, 11, C.NONE)
		c.rect(x - 9, 22, 18, 1, C.FROST)
	var f: Vector2 = Vector2(110, 17)
	c.disc(f.x, f.y, 14, 6.5, C.INK)
	c.poly(PackedVector2Array([f + Vector2(-11, 0), f + Vector2(-21, -8), f + Vector2(-19, 8)]), C.INK)
	c.disc(f.x, f.y, 13, 5.5, C.ASH)
	c.disc(f.x, f.y + 1.5, 12, 3.6, C.FROST)
	c.disc(f.x, f.y - 3, 9, 1.8, C.CONCRETE)
	c.poly(PackedVector2Array([f + Vector2(-12, 0), f + Vector2(-19, -6), f + Vector2(-18, 6)]), C.ASH)
	c.poly(PackedVector2Array([f + Vector2(-3, -5), f + Vector2(4, -10), f + Vector2(5, -5)]), C.STONE)
	c.rect(int(f.x) + 8, int(f.y) - 2, 2, 2, C.INK)
	c.line(int(f.x) + 5, int(f.y) - 3, int(f.x) + 4, int(f.y) + 3, C.STONE)
	return c

static func rings() -> Canvas:
	var c: Canvas = Canvas.new(80 * 4, 26)
	for i: int in range(4):
		var middle: Vector2 = Vector2(i * 80 + 40, 13)
		for ring: int in range(2):
			var r: float = 9.0 + i * 8.0 - ring * 7.0
			if r < 5.0:
				continue
			for a: int in range(160):
				if i < 2 or (a / 9 + ring) % 3 != 0:
					var p: Vector2 = middle + Vector2.from_angle(a * TAU / 160.0) * Vector2(r, r * 0.3)
					c.put(int(p.x), int(p.y), C.FROST if p.y < middle.y else C.ICE)
	return c

# twelve

static func _daylight(c: Canvas, r: Rect2i) -> void:
	var view: Canvas = Canvas.new(r.size.x, r.size.y)
	_lake(view, int(r.size.y * 0.42), [C.PAPER_LIGHT, C.FROST, C.GREY_GREEN, C.PALE_STEEL, C.FROST, C.ASH], 121)
	c.blit(view, r.position.x, r.position.y)

static func _sash(c: Canvas, r: Rect2i, bar: int) -> void:
	c.box(r.position.x - bar, r.position.y - bar, r.size.x + bar * 2, r.size.y + bar * 2, C.INK, C.TIMBER, C.PINE, C.WALNUT)
	_daylight(c, r)
	c.box(r.position.x + r.size.x / 2 - bar / 2, r.position.y, bar, r.size.y, C.INK, C.TIMBER, C.PINE, C.WALNUT)

static func three_tins() -> Canvas:
	var c: Canvas = Canvas.new(FIRST.x, FIRST.y)
	Brush.wallpaper(c, 0, 0, FIRST.x, FIRST.y, C.STONE, C.SLATE, C.CONCRETE)
	_sash(c, Rect2i(20, 6, 104, 62), 5)
	c.box(8, 72, 128, 8, C.INK, C.PINE, C.SAWN, C.TIMBER)
	c.rect(0, 80, FIRST.x, 10, C.SLATE)
	Flowers.tin(c, 40, 73, 18, 19, C.EMBER)
	Flowers.bloom(c, Vector2(40, 54), 26, 0.62, 122)
	Flowers.tin(c, 72, 73, 18, 19, C.COLD_BLUE)
	c.blit(Flowers.dead(48, 34), 48, 24)
	Flowers.tin(c, 104, 73, 18, 19, C.EMBER)
	Flowers.bloom(c, Vector2(104, 54), 24, 0.62, 124)
	return c

static func brown_one() -> Canvas:
	var c: Canvas = Canvas.new(SECOND.x, SECOND.y)
	_daylight(c, Rect2i(0, 0, SECOND.x, SECOND.y))
	c.blit(Flowers.dead(130, 84), 6, -8)
	Flowers.tin(c, 71, 100, 52, 38, C.COLD_BLUE)
	return c

## the front half on its own, so that what grows in it can stand inside.
static func one_tin(front: bool) -> Canvas:
	var c: Canvas = Canvas.new(WORK.x, WORK.y)
	if not front:
		_daylight(c, Rect2i(0, 0, WORK.x, 146))
		c.box(-4, -4, 20, 152, C.INK, C.TIMBER, C.PINE, C.WALNUT)
		c.box(286, -4, 20, 152, C.INK, C.TIMBER, C.PINE, C.WALNUT)
		c.rect(0, 142, WORK.x, 32, C.SAWN)
		c.rect(0, 142, WORK.x, 2, C.PAPER_MID)
		c.rect(0, 166, WORK.x, 8, C.TIMBER)
		c.rect(0, 165, WORK.x, 1, C.INK)
		var rng: RandomNumberGenerator = Brush.dice(126)
		for _i: int in range(40):
			c.rect(rng.randi_range(-10, 300), rng.randi_range(146, 163), rng.randi_range(12, 50), 1, C.PINE)
		c.disc(168, 158, 56, 6, C.PINE)
	Flowers.tin(c, 151, 160, 92, 74, C.EMBER)
	if front:
		for y: int in range(c.h):
			for x: int in range(c.w):
				if Vector2((x - 151) / 43.0, (y - 87) / 8.0).length() < 1.0 or y < 87:
					c.put(x, y, C.NONE)
	return c

# thirteen

static func along_the_path(girl: bool) -> Canvas:
	var c: Canvas = Canvas.new(FIRST.x, FIRST.y)
	_lake(c, 20, [C.PALE_STEEL, C.FROST, C.TIMBER, C.CONCRETE, C.ASH, C.STONE], 131)
	var ground: Canvas = Shore.bank(300, 132, false)
	c.blit(ground, -70, 26)
	var willow: Canvas = Shore.willow()
	willow.swap(C.FOREST_DEEP, C.EMBER)
	willow.swap(C.FOREST, C.RUST)
	willow.swap(C.MOSS, C.DUSK)
	willow.swap(C.LEAF, C.LAMPLIGHT)
	c.blit(willow, 40, -78)
	var rng: RandomNumberGenerator = Brush.dice(133)
	for _i: int in range(60):
		c.rect(rng.randi_range(20, 143), rng.randi_range(50, 88), 2, 1, [C.RUST, C.DUSK, C.LAMPLIGHT][rng.randi_range(0, 2)])
	in_light(c, Color(0.96, 0.9, 0.86))
	_stand(c, _person(13, girl, func(b: People.Build, _t: float) -> People.Pose: return People.walk(b, 0.18), PI * 0.5), 62, 84)
	c.blit(Cats.draw("cat", "walk", 0.2, PI * 0.5), 12, 58)
	return c

static func pen_on_paper() -> Canvas:
	var c: Canvas = Canvas.new(SECOND.x, SECOND.y, C.DOCUMENT)
	c.dither(0, 0, 60, 30, C.CLINIC_WHITE, 0.4)
	_scribble(c, [Vector2(-4, 22), Vector2(20, 16), Vector2(44, 24), Vector2(70, 14), Vector2(98, 22), Vector2(148, 10)], 2)
	_scribble(c, [Vector2(-4, 32), Vector2(28, 28), Vector2(52, 35), Vector2(75, 30)], 2)
	for wave: Vector2 in [Vector2(20, 4), Vector2(62, 3), Vector2(104, 5)]:
		_scribble(c, [wave, wave + Vector2(4, -3), wave + Vector2(8, 0), wave + Vector2(12, -3), wave + Vector2(16, 0)], 1)
	c.blit(Hands.reaching("pen", Hands.JUMPER), 67, 12)
	return c

## in pen, by hand, so nothing is quite straight.
static func _scribble(c: Canvas, points: Array, thick: int = 1, tone: int = C.WATER) -> void:
	for i: int in range(points.size() - 1):
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var steps: int = int(a.distance_to(b)) + 1
		for step: int in range(steps + 1):
			var p: Vector2 = a.lerp(b, float(step) / steps)
			var off: float = sin(p.x * 0.31 + p.y * 0.23) * 0.8
			c.rect(int(p.x + off), int(p.y + off), thick, thick, tone)

const SHEET: Rect2i = Rect2i(13, 13, 276, 148)

static func _table(c: Canvas) -> void:
	for y: int in range(c.h):
		c.rect(0, y, c.w, 1, C.TIMBER if y % 29 else C.BARK)
	var rng: RandomNumberGenerator = Brush.dice(135)
	for _i: int in range(80):
		c.rect(rng.randi_range(-20, 300), rng.randi_range(0, 174), rng.randi_range(12, 70), 1, C.WALNUT if rng.randf() < 0.7 else C.PINE)

static func _sheet(c: Canvas, r: Rect2i) -> void:
	c.rect(r.position.x + 3, r.position.y + 4, r.size.x, r.size.y, C.BARK)
	c.box(r.position.x, r.position.y, r.size.x, r.size.y, C.INK, C.DOCUMENT, C.CLINIC_WHITE, C.ASH)

static func map() -> Canvas:
	var c: Canvas = Canvas.new(WORK.x, WORK.y)
	_table(c)
	_sheet(c, SHEET)
	var o: Vector2 = Vector2(SHEET.position)
	var at: Callable = func(points: Array) -> Array: return points.map(func(p: Vector2) -> Vector2: return o + p)
	_scribble(c, at.call([Vector2(4, 58), Vector2(30, 52), Vector2(62, 60), Vector2(96, 55), Vector2(128, 62), Vector2(170, 54), Vector2(214, 61), Vector2(270, 50)]), 2)
	for wave: Vector2 in [Vector2(22, 18), Vector2(74, 32), Vector2(120, 14), Vector2(166, 34), Vector2(212, 20), Vector2(240, 38), Vector2(44, 40)]:
		_scribble(c, at.call([wave, wave + Vector2(4, -3), wave + Vector2(8, 0), wave + Vector2(12, -3), wave + Vector2(16, 0)]))
	# home, the big one by the water, the tree, the jetty, and paws all the way between
	_scribble(c, at.call([Vector2(96, 92), Vector2(96, 74), Vector2(122, 74), Vector2(122, 92), Vector2(96, 92)]))
	_scribble(c, at.call([Vector2(92, 75), Vector2(109, 62), Vector2(126, 75)]), 2)
	_scribble(c, at.call([Vector2(101, 88), Vector2(101, 80), Vector2(108, 80), Vector2(108, 88), Vector2(101, 88)]))
	_scribble(c, at.call([Vector2(18, 96), Vector2(18, 72), Vector2(60, 72), Vector2(60, 96), Vector2(18, 96)]), 2)
	_scribble(c, at.call([Vector2(14, 73), Vector2(39, 58), Vector2(64, 73)]), 2)
	for x: int in range(24, 58, 6):
		_scribble(c, at.call([Vector2(x, 76), Vector2(x, 94)]))
	_scribble(c, at.call([Vector2(76, 98), Vector2(77, 84)]), 2)
	for i: int in range(5):
		_scribble(c, at.call([Vector2(77, 80), Vector2(66 + i * 5, 90 - absi(i - 2) * 2)]))
	_scribble(c, at.call([Vector2(146, 60), Vector2(146, 30)]))
	_scribble(c, at.call([Vector2(154, 60), Vector2(154, 30)]))
	for y: int in range(32, 60, 5):
		_scribble(c, at.call([Vector2(146, y), Vector2(154, y)]))
	for i: int in range(6):
		var paw: Vector2 = o + Vector2(30 + i * 13, 106 + (i % 2) * 5)
		c.rect(int(paw.x), int(paw.y), 3, 2, C.WATER)
		for toe: int in range(3):
			c.put(int(paw.x) + toe, int(paw.y) - 2, C.WATER)
	c.disc(o.x + 122, o.y + 77, 3, 3, C.WATER)
	# a cup stood here once
	for a: int in range(120):
		if a % 17 < 13:
			var p: Vector2 = o + Vector2(228, 118) + Vector2.from_angle(a * TAU / 120.0) * 17.0
			c.put(int(p.x), int(p.y), C.PAPER_MID)
	return c

static func map_folded() -> Canvas:
	var c: Canvas = Canvas.new(WORK.x, WORK.y)
	_table(c)
	var r: Rect2i = Rect2i(104, 50, 94, 76)
	_sheet(c, r)
	c.rect(r.position.x + 1, r.end.y - 4, r.size.x - 2, 1, C.PALE_STEEL)
	c.rect(r.end.x - 4, r.position.y + 1, 1, r.size.y - 2, C.PALE_STEEL)
	var o: Vector2 = Vector2(r.position)
	_scribble(c, [o + Vector2(38, 44), o + Vector2(46, 40), o + Vector2(54, 44), o + Vector2(50, 50), o + Vector2(42, 50), o + Vector2(38, 44)], 2)
	for toe: int in range(4):
		c.disc(o.x + 34 + toe * 8, o.y + 34 - (3 if toe in [1, 2] else 0), 2.4, 3, C.WATER)
	return c

# fourteen

## a gable under a foot of it, and icicles all along the eaves.
static func snowed_in() -> Canvas:
	var house: Canvas = Shore.warehouse()
	in_light(house, Color(0.84, 0.92, 1.06))
	var c: Canvas = Canvas.new(FIRST.x, FIRST.y, C.ASH)
	c.dither(0, 0, FIRST.x, FIRST.y, C.CONCRETE, 0.3)
	c.blit(house, -44, 14)
	var rng: RandomNumberGenerator = Brush.dice(142)
	for x: int in range(FIRST.x):
		var roof: int = 14 + 1 + int(absf(x + 44 - 115) * 0.456)
		var deep: int = 9 + (1 if (x / 9) % 2 else 0) - (3 if absi(x + 44 - 115) < 3 else 0)
		c.rect(x, roof - deep + 4, 1, deep, SNOW[2])
		c.rect(x, roof - deep + 4, 1, 3, SNOW[3])
		c.rect(x, roof + 3, 1, 2, SNOW[1])
		if x % 5 == 2:
			c.rect(x, 74, 1, rng.randi_range(2, 9), SNOW[2])
	for y: int in [72, 73]:
		c.rect(0, y, FIRST.x, 1, SNOW[3 if y == 72 else 1])
	c.rect(53, 57, 36, 3, SNOW[3])
	for _i: int in range(110):
		c.rect(rng.randi_range(0, 143), rng.randi_range(0, 89), rng.randi_range(1, 2), rng.randi_range(1, 2), SNOW[3])
	return c

static func side_by_side() -> Canvas:
	var c: Canvas = Canvas.new(SECOND.x, SECOND.y, SNOW[2])
	var drift: FastNoiseLite = Brush.noise(143, 34.0)
	for y: int in range(SECOND.y):
		for x: int in range(SECOND.x):
			var v: float = drift.get_noise_2d(x, y * 2.0)
			if v > 0.12:
				c.put(x, y, SNOW[3])
			elif v < -0.2:
				c.put(x, y, SNOW[1])
	for i: int in range(6):
		var at: Vector2 = Vector2(4 + i * 25, 62 - i * 9 + (i % 2) * 11)
		c.disc(at.x, at.y, 9, 4.4, C.ASH)
		c.disc(at.x - 1, at.y + 0.6, 7.6, 3.2, C.CONCRETE)
		c.rect(int(at.x) - 5, int(at.y) + 3, 9, 1, SNOW[3])
	for i: int in range(11):
		var at: Vector2 = Vector2(24 + i * 12, 73 - i * 4.6 + (i % 2) * 5)
		c.disc(at.x, at.y, 2.6, 1.9, C.CONCRETE)
		for toe: int in range(3):
			c.rect(int(at.x) + toe * 2 - 1, int(at.y) - 4 + absi(toe - 1), 1, 1, C.STONE)
	return c

const GAP: Rect2i = Rect2i(168, 0, 30, 146)

static func wall_with_a_gap() -> Canvas:
	var c: Canvas = Canvas.new(WORK.x, WORK.y)
	_planks(c, Rect2i(0, 0, WORK.x, 146), [C.INK, C.BARK, C.WALNUT, C.TIMBER], 30, 145)
	for y: int in [22, 118]:
		c.box(-4, y, 310, 12, C.INK, C.TIMBER, C.PINE, C.WALNUT)
	c.rect(GAP.position.x, 0, GAP.size.x, 146, SNOW[2])
	var rng: RandomNumberGenerator = Brush.dice(146)
	c.rect(GAP.position.x, 62, GAP.size.x, 8, C.CONCRETE)
	c.rect(GAP.position.x, 70, GAP.size.x, 76, SNOW[1])
	for _i: int in range(70):
		c.rect(GAP.position.x + rng.randi_range(1, 27), rng.randi_range(0, 140), 2, rng.randi_range(1, 2), SNOW[3])
	c.rect(GAP.position.x, 0, 2, 146, C.INK)
	c.rect(GAP.end.x - 2, 0, 2, 146, C.INK)
	c.rect(0, 146, WORK.x, 28, C.SLATE)
	c.rect(0, 146, WORK.x, 1, C.INK)
	c.poly(PackedVector2Array([Vector2(168, 147), Vector2(198, 147), Vector2(168, 174), Vector2(116, 174)]), C.ASH)
	for _i: int in range(60):
		var y: int = rng.randi_range(147, 158)
		c.rect(GAP.position.x + rng.randi_range(-14, 32), y, rng.randi_range(2, 9), 1, SNOW[3 if rng.randf() < 0.6 else 2])
	c.blit(Cats.draw("cat", "loaf", 0.0, -0.7, 2.6), 222, 106)
	return c

## with his hands on it, and once it is in without.
static func last_board() -> Canvas:
	var c: Canvas = Canvas.new(140, 160)
	c.rect(20, 0, 30, 150, C.INK)
	c.rect(21, 0, 28, 149, FRESH[2])
	c.rect(21, 0, 2, 149, FRESH[3])
	c.rect(46, 0, 3, 149, FRESH[1])
	var rng: RandomNumberGenerator = Brush.dice(147)
	for _i: int in range(26):
		var from: int = rng.randi_range(-10, 138)
		c.rect(rng.randi_range(24, 45), from, 1, mini(rng.randi_range(8, 40), 148 - from), FRESH[1])
	c.disc(36, 40, 3, 5, FRESH[1])
	c.blit(c, 70, 0)
	var left: Canvas = Hands.holding()
	c.blit(left, 2, 62)
	c.blit(left.mirrored(), 70 - 2 - left.w, 78)
	return c

# fifteen

static func at_the_window(girl: bool) -> Canvas:
	var c: Canvas = Canvas.new(FIRST.x, FIRST.y)
	Brush.wallpaper(c, 0, 0, FIRST.x, FIRST.y, C.SLATE_DARK, C.NIGHT, C.SLATE)
	c.rect(0, 80, FIRST.x, 10, C.BARK)
	c.rect(0, 80, FIRST.x, 1, C.WALNUT)
	c.box(33, 5, 78, 60, C.INK, C.WALNUT, C.TIMBER, C.BARK)
	var view: Canvas = Canvas.new(68, 50)
	_lake(view, 26, [C.LAMPLIGHT, C.HEARTH, C.EMBER_DARK, C.RUST, C.LAMPLIGHT, C.EMBER], 151)
	view.disc(46, 14, 7, 7, C.PAPER_LIGHT)
	for y: int in range(27, 50):
		view.rect(46 - 3 - (y * 7) % 5, y, 4 + (y * 5) % 7, 1, C.PAPER_LIGHT if y % 2 else C.HEARTH)
	c.blit(view, 38, 10)
	c.rect(71, 10, 3, 50, C.BARK)
	c.box(28, 63, 88, 5, C.INK, C.TIMBER, C.DUSK, C.WALNUT)
	for x: int in [44, 96, 106]:
		Flowers.tin(c, x, 64, 9, 9, C.EMBER)
		for i: int in range(3):
			c.line(x, 55, x - 5 + i * 5, 47 + absi(i - 1) * 2, C.BARK)
			c.disc(x - 5 + i * 5, 46 + absi(i - 1) * 2, 3, 2.4, C.EMBER)
	c.poly(PackedVector2Array([Vector2(44, 80), Vector2(100, 80), Vector2(118, 90), Vector2(30, 90)]), C.EMBER_DARK)
	_stand(c, _person(15, girl, People.idle, PI, 1.4), 72, 92)
	return c

static func on_the_sill() -> Canvas:
	var c: Canvas = Canvas.new(SECOND.x, SECOND.y)
	_lake(c, -4, [C.LAMPLIGHT, C.HEARTH, C.EMBER_DARK, C.DUSK, C.LAMPLIGHT, C.RUST], 153)
	c.rect(0, 18, SECOND.x, 40, C.PINE)
	c.rect(0, 18, SECOND.x, 2, C.HEARTH)
	c.rect(0, 57, SECOND.x, 19, C.WALNUT)
	c.rect(0, 57, SECOND.x, 1, C.INK)
	var rng: RandomNumberGenerator = Brush.dice(154)
	for _i: int in range(34):
		c.rect(rng.randi_range(-10, 140), rng.randi_range(21, 55), rng.randi_range(10, 40), 1, C.TIMBER if rng.randf() < 0.7 else C.SAWN)
	Flowers.tin(c, 14, 40, 30, 34, C.EMBER)
	Flowers.tin(c, 130, 40, 30, 34, C.EMBER)
	var hand: Canvas = Hands.resting(3.0, Hands.JUMPER)
	c.blit(hand, 62, 16)
	c.blit(hand.mirrored(), -4, 18)
	return c

static func his_window() -> Canvas:
	var c: Canvas = Canvas.new(WORK.x, WORK.y)
	for r: Rect2i in [Rect2i(-2, -6, 306, 10), Rect2i(-6, -2, 12, 170), Rect2i(296, -2, 12, 170), Rect2i(146, 0, 10, 160)]:
		c.box(r.position.x, r.position.y, r.size.x, r.size.y, C.INK, C.BARK, C.WALNUT, C.INK)
	c.box(-2, 158, 306, 20, C.INK, C.WALNUT, C.EMBER, C.BARK)
	Flowers.against_the_light(c, 52, 160, 0)
	Flowers.against_the_light(c, 224, 160, 1)
	Flowers.against_the_light(c, 266, 160, 2)
	return c
