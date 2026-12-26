extends RefCounted
## the bank of the lake and what stands on it.

const Canvas = preload("canvas.gd")
const Brush = preload("brush.gd")
const C = Canvas

const OUT: String = "res://assets/sprites/shore/"
const GRASS: PackedByteArray = [C.FOREST_DEEP, C.FOREST, C.MOSS, C.LEAF]
const EARTH: PackedByteArray = [C.BARK, C.WALNUT, C.TIMBER, C.PINE]
const IRON: PackedByteArray = [C.SLATE_DARK, C.SLATE, C.STONE, C.CONCRETE]
const PLANKS: PackedByteArray = [C.INK, C.BARK, C.WALNUT, C.TIMBER]

static func draw() -> void:
	bank(1400, 41, false).save(OUT + "bank.png")
	bank(1300, 57, true).save(OUT + "bank_long.png")
	house().save(OUT + "house.png")
	lit_window().save(OUT + "lit_window.png")
	warehouse().save(OUT + "warehouse.png")
	willow().save(OUT + "willow.png")
	jetty().save(OUT + "jetty.png")
	boat().save(OUT + "boat.png")
	pole().save(OUT + "pole.png")
	for i: int in range(3):
		reeds(60 + i * 24, 80 + i).save(OUT + "reeds_%d.png" % (i + 1))
		weeds(90 + i * 30, 20 + i).save(OUT + "weeds_%d.png" % (i + 1))
	house_ground().save(OUT + "house_ground.png")
	figure().save(OUT + "figure.png")
	small_figure().save(OUT + "small_figure.png")

## noise along a strip whose right end meets its left end again.
static func _along(n: FastNoiseLite, x: float, y: float, wide: int, seamless: bool) -> float:
	var here: float = n.get_noise_2d(x, y)
	if not seamless:
		return here
	return lerpf(here, n.get_noise_2d(x - wide, y), smoothstep(wide - 220.0, wide, x))

## grass between the water and the bottom of the screen with a trodden path in it. the top edge is
## ragged and see-through, so the water shows behind it.
static func bank(wide: int, seed_value: int, seamless: bool) -> Canvas:
	var tall: int = 158
	var c: Canvas = Canvas.new(wide, tall)
	var broad: FastNoiseLite = Brush.noise(seed_value, 90.0)
	var fine: FastNoiseLite = Brush.noise(seed_value + 1, 13.0)
	var patch: FastNoiseLite = Brush.noise(seed_value + 2, 30.0)
	var rng: RandomNumberGenerator = Brush.dice(seed_value)
	for x: int in range(wide):
		var edge: float = 11.0 + _along(broad, x, 0, wide, seamless) * 9.0 + _along(fine, x, 9, wide, seamless) * 5.0
		var middle: float = 66.0 + _along(broad, x, 400, wide, seamless) * 16.0
		var half: float = 17.0 + _along(fine, x, 50, wide, seamless) * 6.0
		for y: int in range(tall):
			if y < edge:
				continue
			var v: float = _along(patch, x, y * 2.0, wide, seamless) * 0.5 + 0.5
			if y < edge + 1.0:
				c.put(x, y, C.ICE if (x * 7 + y) % 11 < 4 else C.WATER)
			elif y < edge + 5.0 + v * 4.0:
				c.put(x, y, EARTH[1] if y > edge + 2.0 else EARTH[0])
			elif absf(y - middle) < half:
				var rut: float = absf(absf(y - middle) - 7.0)
				c.put(x, y, EARTH[1] if rut < 1.6 + v or absf(y - middle) > half - 1.5 else (EARTH[3] if v > 0.66 else EARTH[2]))
			else:
				var down: float = float(y) / tall
				c.put(x, y, GRASS[1] if v < 0.3 + down * 0.24 else (GRASS[3] if v > 0.66 + down * 0.1 else GRASS[2]))
	_scatter(c, wide * tall / 210, rng, seamless)
	return c

static func _scatter(c: Canvas, many: int, rng: RandomNumberGenerator, seamless: bool) -> void:
	for _i: int in range(many):
		var x: int = rng.randi_range(0, c.w - 6) if seamless else rng.randi_range(-2, c.w)
		var y: int = rng.randi_range(6, c.h - 5)
		var here: int = c.at(x + 2, y + 3)
		if GRASS.has(here):
			var bright: int = GRASS[mini(GRASS.find(here) + 1, 3)]
			c.stamp(x, y, Brush.TUFTS[rng.randi_range(0, 3)], {"a": bright, "b": GRASS[0]})
		elif here == EARTH[2] and rng.randf() < 0.4:
			c.stamp(x, y, [".aa.", "abbb", ".cc."], {"a": C.ASH, "b": C.CONCRETE, "c": EARTH[1]})

## tall stems at the water's edge, bent a little by the same wind.
static func reeds(wide: int, seed_value: int) -> Canvas:
	var c: Canvas = Canvas.new(wide, 44)
	var rng: RandomNumberGenerator = Brush.dice(seed_value)
	for layer: int in range(3):
		var tone: int = [C.FOREST, C.MOSS, C.LEAF][layer]
		for _i: int in range(wide / 3):
			var x: float = rng.randf_range(5, wide - 8)
			var tall: float = rng.randf_range(12, 34 - layer * 4) * (1.0 - absf(x / wide - 0.5))
			var lean: float = rng.randf_range(0.5, 5.0)
			for step: int in range(int(tall)):
				var up: float = step / tall
				c.put(int(x + lean * up * up), 43 - step, tone)
			if layer > 0 and tall > 14.0 and rng.randf() < 0.3:
				var head: Vector2i = Vector2i(int(x + lean), 43 - int(tall))
				c.rect(head.x, head.y - 3, 2, 5, C.WALNUT)
				c.put(head.x, head.y - 3, C.TIMBER)
	return c

## the same for the bottom of the screen, dark and close.
static func weeds(wide: int, seed_value: int) -> Canvas:
	var c: Canvas = Canvas.new(wide, 30)
	var rng: RandomNumberGenerator = Brush.dice(seed_value)
	for _i: int in range(wide):
		var x: float = rng.randf_range(4, wide - 8)
		var tall: float = rng.randf_range(8, 28) * (1.0 - absf(x / wide - 0.5) * 1.3)
		var lean: float = rng.randf_range(-3.0, 5.0)
		for step: int in range(int(tall)):
			var up: float = step / tall
			c.rect(int(x + lean * up * up), 29 - step, 2 if up < 0.4 else 1, 1, C.INK if _i % 3 else C.FOREST_DEEP)
	return c

static func _iron_roof(c: Canvas, x: int, y: int, w: int, h: int, rng: RandomNumberGenerator) -> void:
	c.rect(x, y, w, h, IRON[2])
	for i: int in range(0, w, 5):
		c.rect(x + i, y, 1, h, IRON[1])
		c.rect(x + i + 2, y, 1, h, IRON[3])
	for _i: int in range(w / 14):
		var rx: int = x + rng.randi_range(2, w - 12)
		var ry: int = y + rng.randi_range(0, h - 6)
		c.dither(rx, ry, rng.randi_range(6, 14), rng.randi_range(4, h - (ry - y)), C.EMBER if rng.randf() < 0.6 else C.EMBER_DARK, rng.randf_range(0.3, 0.6))
	c.rect(x, y, w, 1, IRON[3])
	c.rect(x, y + h - 1, w, 1, IRON[0])

## the lake side of the house. two tins in his window, the only bright thing on it.
static func house() -> Canvas:
	var c: Canvas = Canvas.new(118, 150)
	var rng: RandomNumberGenerator = Brush.dice(5)
	c.box(18, 0, 13, 24, C.INK, C.EMBER_DARK, C.EMBER, C.BARK)
	for i: int in range(5):
		c.rect(19, 4 + i * 4, 11, 1, C.BARK)
	c.poly(PackedVector2Array([Vector2(0, 14), Vector2(96, 14), Vector2(117, 46), Vector2(0, 46)]), C.SLATE_DARK)
	for row: int in range(5):
		for i: int in range(-1, 15):
			var x: int = i * 9 + (row % 2) * 4
			if x < 98 + row * 5:
				c.rect(x, 18 + row * 6, 8, 5, [C.SLATE, C.SLATE, C.STONE][rng.randi_range(0, 2)])
				c.rect(x, 22 + row * 6, 8, 1, C.NIGHT)
	c.rect(0, 46, 118, 3, C.INK)
	Brush.cladding(c, 0, 49, 108, 92, [C.NIGHT, C.SLATE_DARK, C.SLATE, C.STONE], 9, rng)
	c.rect(105, 49, 4, 92, C.STONE)
	c.rect(108, 49, 1, 92, C.INK)
	c.rect(0, 141, 109, 7, C.CONCRETE)
	c.rect(0, 141, 109, 1, C.ASH)
	c.rect(0, 147, 109, 2, C.INK)
	c.box(44, 70, 44, 34, C.INK, C.TIMBER, C.PINE, C.WALNUT)
	c.rect(47, 73, 38, 27, C.POND_DEEP)
	c.rect(65, 73, 2, 27, C.TIMBER)
	c.rect(47, 85, 38, 1, C.TIMBER)
	c.dither(48, 74, 16, 10, C.SLATE, 0.5)
	_tins(c, 48, 103, true)
	c.box(41, 103, 50, 5, C.INK, C.PINE, C.SAWN, C.WALNUT)
	return c

## the same four panes with somebody still awake behind them.
static func lit_window() -> Canvas:
	var c: Canvas = Canvas.new(38, 27)
	c.rect(0, 0, 38, 27, C.HEARTH)
	c.rect(0, 0, 38, 12, C.LAMPLIGHT)
	c.dither(0, 12, 38, 4, C.LAMPLIGHT, 0.5)
	c.rect(0, 0, 5, 27, C.EMBER)
	c.rect(33, 0, 5, 27, C.EMBER)
	c.dither(5, 0, 2, 27, C.EMBER, 0.5)
	c.dither(31, 0, 2, 27, C.EMBER, 0.5)
	_tins(c, 1, 30, false)
	c.rect(18, 0, 2, 27, C.WALNUT)
	c.rect(0, 12, 38, 1, C.WALNUT)
	return c

## what grows on his sill, by daylight or against the lamp.
static func _tins(c: Canvas, x: int, sill: int, by_day: bool) -> void:
	for tin: Array in [[0, 0], [9, 1], [25, 2]]:
		var left: int = x + tin[0]
		c.rect(left, sill - 8, 7, 8, C.CONCRETE if by_day else C.INK)
		if by_day:
			c.rect(left, sill - 6, 7, 3, C.EMBER_DARK)
			c.rect(left, sill - 8, 1, 8, C.PALE_STEEL)
		for bloom: Vector2i in [Vector2i(-1, -12), Vector2i(3, -14), Vector2i(5, -11)]:
			c.rect(left + bloom.x + 1, sill + bloom.y + 1, 1, 4, C.FOREST if by_day else C.INK)
			c.rect(left + bloom.x, sill + bloom.y + tin[1] % 2, 3, 2, C.RUST if by_day else C.BARK)
			if by_day:
				c.put(left + bloom.x + 1, sill + bloom.y + tin[1] % 2, C.LAMPLIGHT)

static func warehouse() -> Canvas:
	var c: Canvas = Canvas.new(230, 168)
	var rng: RandomNumberGenerator = Brush.dice(9)
	c.poly(PackedVector2Array([Vector2(8, 52), Vector2(112, 4), Vector2(118, 4), Vector2(222, 52)]), PLANKS[1])
	for i: int in range(8, 222, 9):
		var top: int = int(52 - 48 * (1.0 - absf(i - 115) / 107.0))
		c.rect(i, top, 1, 54 - top, PLANKS[0])
		if rng.randf() < 0.5:
			c.rect(i + 2, top + 5, 1, maxi(2, 40 - top), PLANKS[2])
	for side: int in [-1, 1]:
		c.line(115, 1, 115 + side * 114, 53, C.INK)
		for t: int in range(4):
			c.line(115, 2 + t, 115 + side * 114, 54 + t, IRON[3 - mini(t, 3)] if t < 3 else IRON[0])
	c.box(98, 22, 34, 22, C.INK, C.NIGHT, C.SLATE_DARK, C.NIGHT)
	c.rect(114, 23, 2, 20, PLANKS[2])
	c.rect(8, 53, 214, 109, PLANKS[2])
	for i: int in range(8, 222, 8):
		var tone: int = PLANKS[[1, 2, 2, 2, 3][rng.randi_range(0, 4)]]
		c.rect(i, 57, 7, 105, tone)
		c.rect(i + 7, 57, 1, 105, PLANKS[0])
		for _g: int in range(3):
			c.rect(i + rng.randi_range(1, 5), rng.randi_range(60, 150), 1, rng.randi_range(5, 18), PLANKS[1])
		if rng.randf() < 0.18:
			c.rect(i + 1, 162 - rng.randi_range(4, 12), 6, 12, C.NIGHT)
	c.rect(8, 53, 214, 7, C.INK)
	c.dither(8, 60, 214, 6, C.INK, 0.5)
	c.dither(8, 142, 214, 20, C.FOREST, 0.3)
	c.dither(8, 152, 214, 10, C.FOREST_DEEP, 0.45)
	# the sliding door, stuck half open since before he was born
	c.rect(74, 78, 100, 5, IRON[1])
	c.rect(74, 78, 100, 1, IRON[3])
	c.box(88, 83, 42, 79, C.INK, C.NIGHT, C.NIGHT, C.NIGHT)
	c.dither(90, 120, 38, 42, C.SLATE_DARK, 0.35)
	c.box(127, 82, 44, 80, C.INK, PLANKS[2], PLANKS[3], PLANKS[1])
	for i: int in range(133, 168, 7):
		c.rect(i, 84, 1, 76, PLANKS[0])
	c.line(129, 84, 168, 159, PLANKS[3])
	c.line(129, 85, 168, 160, PLANKS[0])
	c.rect(129, 118, 40, 4, PLANKS[3])
	c.rect(131, 122, 3, 9, IRON[3])
	for spot: Array in [[22, 84], [44, 84], [192, 84]]:
		c.box(spot[0], spot[1], 16, 20, C.INK, C.NIGHT, C.SLATE_DARK, C.NIGHT)
		c.rect(spot[0] + 7, spot[1] + 1, 1, 18, PLANKS[3])
		c.rect(spot[0] + 1, spot[1] + 9, 14, 1, PLANKS[3])
		if rng.randf() < 0.7:
			c.line(spot[0] + 2, spot[1] + 3, spot[0] + 6, spot[1] + 8, C.SLATE)
	c.rect(190, 86, 20, 3, PLANKS[3])
	c.rect(188, 95, 22, 3, PLANKS[2])
	c.rect(8, 162, 214, 2, C.INK)
	return c

static func willow() -> Canvas:
	var c: Canvas = Canvas.new(132, 150)
	var rng: RandomNumberGenerator = Brush.dice(14)
	for i: int in range(5):
		c.line(62 + i, 149, 58 + i, 60, [C.INK, C.BARK, C.WALNUT, C.TIMBER, C.BARK][i])
		c.line(64 + i, 149, 62 + i, 60, [C.BARK, C.WALNUT, C.WALNUT, C.BARK, C.INK][i])
	c.rect(56, 144, 18, 5, C.BARK)
	for limb: Array in [[60, 80, 24, 40], [62, 74, 100, 34], [62, 66, 62, 20]]:
		for t: int in range(3):
			c.line(limb[0] + t, limb[1], limb[2] + t, limb[3], [C.BARK, C.WALNUT, C.INK][t])
	for layer: int in range(3):
		var tone: int = [C.FOREST_DEEP, C.FOREST, C.MOSS][layer]
		for _i: int in range([150, 130, 80][layer]):
			var out: float = rng.randf_range(-1.0, 1.0)
			var x: float = 64 + out * 58.0
			var top: float = 8 + out * out * 34 + rng.randf_range(0, 22)
			var tall: float = rng.randf_range(16, 58) * (1.0 - layer * 0.2)
			var sway: float = rng.randf_range(-3, 7)
			for step: int in range(int(tall)):
				var down: float = step / tall
				c.put(int(x + sway * down * down), int(top + step), tone)
				if step % 5 == 2:
					c.put(int(x + sway * down * down) + 1, int(top + step), tone)
	for _i: int in range(70):
		var x: int = rng.randi_range(14, 114)
		var y: int = rng.randi_range(10, 60)
		if c.at(x, y) == C.MOSS:
			c.rect(x, y, 1, 3, C.LEAF)
	return c

static func jetty() -> Canvas:
	var c: Canvas = Canvas.new(40, 66)
	for post: Vector2i in [Vector2i(3, 4), Vector2i(33, 4), Vector2i(3, 34), Vector2i(33, 34)]:
		c.box(post.x, post.y, 4, 30, C.INK, C.WALNUT, C.TIMBER, C.BARK)
		c.rect(post.x, post.y + 22, 4, 8, C.FOREST_DEEP)
	for i: int in range(13):
		var y: int = 8 + i * 4
		if i == 3:
			continue
		c.rect(4 + (i * 5) % 3, y, 32, 3, C.PINE if i % 4 else C.SAWN)
		c.rect(4 + (i * 5) % 3, y + 3, 32, 1, C.BARK)
		c.put(8, y + 1, C.BARK)
		c.put(31, y + 1, C.BARK)
	return c

static func boat() -> Canvas:
	var c: Canvas = Canvas.new(62, 26)
	c.disc(31, 12, 29, 10, C.INK)
	c.disc(31, 11, 28, 9, C.EMBER_DARK)
	c.disc(31, 10, 27, 8, C.EMBER)
	c.disc(31, 10, 24, 6, C.BARK)
	c.disc(31, 12, 22, 5, C.WALNUT)
	for x: int in [18, 32, 44]:
		c.box(x, 5, 5, 11, C.INK, C.PINE, C.SAWN, C.TIMBER)
	c.dither(8, 17, 46, 4, C.EMBER_DARK, 0.5)
	return c

static func pole() -> Canvas:
	var c: Canvas = Canvas.new(26, 128)
	c.box(11, 0, 4, 128, C.INK, C.WALNUT, C.TIMBER, C.BARK)
	c.box(1, 9, 24, 4, C.INK, C.WALNUT, C.TIMBER, C.BARK)
	c.box(4, 19, 18, 3, C.INK, C.WALNUT, C.TIMBER, C.BARK)
	for x: int in [2, 8, 17, 22]:
		c.rect(x, 6, 2, 3, C.PALE_STEEL)
	return c

## somebody a very long way off, first with something in his arms and then without.
static func figure() -> Canvas:
	var c: Canvas = Canvas.new(20, 12)
	for i: int in range(2):
		var x: int = i * 10
		c.rect(x + 4, 1, 2, 2, C.INK)
		c.rect(x + 3, 3, 4, 5, C.INK)
		c.rect(x + 3, 8, 1, 4, C.INK)
		c.rect(x + 6, 8, 1, 4, C.INK)
	c.rect(1, 4, 5, 3, C.INK)
	return c

## what goes after him, on four legs.
static func small_figure() -> Canvas:
	var c: Canvas = Canvas.new(8, 5)
	c.stamp(0, 0, [".......x", "x.x....x", "xxx...x.", ".xxxxxx.", "..x..x.."], {"x": C.INK})
	return c

## the ground around the cut-open house: grass down from the water, and the yard with its stepping stones.
static func house_ground() -> Canvas:
	var c: Canvas = Canvas.new(480, 270)
	var strip: Canvas = bank(480, 73, false)
	Brush.ground(c, 0, 150, 284, 120, GRASS, 8, 120)
	# only the water's edge of it. there is no path on this side, nobody walks here
	for y: int in range(28):
		for x: int in range(480):
			if strip.at(x, y) != C.NONE:
				c.put(x, y + 126, strip.at(x, y))
	Brush.ground(c, 284, 186, 196, 84, GRASS, 6, 90)
	for i: int in range(7):
		var x: int = 356 + i * 19
		var y: int = 200 + int(sin(i * 1.1) * 3.0) + i * 2
		c.disc(x, y, 8, 4, C.STONE)
		c.disc(x, y - 1, 7, 3, C.CONCRETE)
		c.rect(x - 4, y - 3, 6, 1, C.ASH)
	c.dither(284, 186, 196, 4, C.FOREST_DEEP, 0.6)
	c.rect(168, 0, 312, 10, C.NIGHT)
	c.rect(466, 0, 14, 187, C.NIGHT)
	return c
