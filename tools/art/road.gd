extends RefCounted
## the road out of town. the town looks after its own half of it, up to the line.

const Canvas = preload("canvas.gd")
const Brush = preload("brush.gd")
const Light = preload("light.gd")
const Shore = preload("shore.gd")
const C = Canvas

const OUT: String = "res://assets/sprites/road/"
const GRASS: PackedByteArray = [C.FOREST_DEEP, C.FOREST, C.MOSS, C.LEAF]
const LONG: int = 1500
const LINE: int = 1350

static func draw() -> void:
	strip().save(OUT + "road.png")
	for i: int in range(3):
		pine(48 + i * 9, 84 + i * 17, 40 + i).save(OUT + "pine_%d.png" % (i + 1))
	lamp().save(OUT + "lamp.png")
	sign_from_behind().save(OUT + "sign.png")
	Light.pool(170, 96).save_png(ProjectSettings.globalize_path(OUT + "pool.png"))

static func strip() -> Canvas:
	var c: Canvas = Canvas.new(LONG, 158)
	var edge: FastNoiseLite = Brush.noise(50, 30.0)
	var wear: FastNoiseLite = Brush.noise(51, 40.0)
	var rng: RandomNumberGenerator = Brush.dice(52)
	Brush.ground(c, 0, 0, LONG, 158, GRASS, 53, 150)
	for x: int in range(LONG):
		for y: int in range(int(9.0 + edge.get_noise_2d(x, 0) * 7.0)):
			c.put(x, y, C.NONE)
		var ragged: float = edge.get_noise_2d(x, 90) * 4.0
		for y: int in range(20, 102):
			var in_from_edge: float = minf(y - 23.0 - ragged, 98.0 + ragged - y)
			var v: float = wear.get_noise_2d(x, y * 2.0) * 0.5 + 0.5
			if in_from_edge < 0.0:
				continue
			if in_from_edge < 6.0:
				c.put(x, y, C.TIMBER if v > 0.5 else C.WALNUT)
			elif x < LINE:
				c.put(x, y, C.SLATE_DARK if v < 0.34 else (C.STONE if v > 0.68 else C.SLATE))
			else:
				c.put(x, y, C.CONCRETE if v > 0.6 else C.STONE)
	for _i: int in range(LONG / 6):
		c.put(rng.randi_range(0, LONG - 1), rng.randi_range(22, 28) if rng.randf() < 0.5 else rng.randi_range(92, 99), C.CONCRETE)
	_markings(c, rng)
	_cracks(c, rng)
	for y: int in range(29, 93):
		c.rect(LINE - 1 + (1 if y % 9 > 5 else 0), y, 3, 1, C.INK)
	return c

static func _markings(c: Canvas, rng: RandomNumberGenerator) -> void:
	for x: int in range(LONG):
		var worn: float = 0.45 if x < LINE else 0.04
		if x % 46 < 24:
			for y: int in [59, 60]:
				if rng.randf() > worn:
					c.put(x, y, C.DOCUMENT)
		for y: int in [34, 87]:
			if rng.randf() > worn + 0.15:
				c.put(x, y, C.ASH if x < LINE else C.DOCUMENT)

static func _cracks(c: Canvas, rng: RandomNumberGenerator) -> void:
	for _i: int in range(34):
		var at: Vector2i = Vector2i(rng.randi_range(10, LINE - 30), rng.randi_range(36, 80))
		for _step: int in range(rng.randi_range(4, 9)):
			var to: Vector2i = at + Vector2i(rng.randi_range(-3, 10), rng.randi_range(-4, 5))
			c.line(at.x, clampi(at.y, 34, 88), to.x, clampi(to.y, 34, 88), C.INK)
			at = to
	for patch: Array in [[210, 66, 40, 15], [640, 38, 52, 14], [980, 68, 34, 16]]:
		c.box(patch[0], patch[1], patch[2], patch[3], C.INK, C.SLATE_DARK, C.SLATE, C.SLATE_DARK)

static func pine(wide: int, tall: int, seed_value: int) -> Canvas:
	var c: Canvas = Canvas.new(wide, tall)
	var rng: RandomNumberGenerator = Brush.dice(seed_value)
	var middle: int = wide / 2
	c.box(middle - 2, tall - 14, 5, 14, C.INK, C.BARK, C.WALNUT, C.INK)
	var y: float = 2.0
	while y < tall - 9:
		var down: float = y / (tall - 9)
		var reach: float = (3.0 + down * wide * 0.46) * rng.randf_range(0.78, 1.0)
		for side: int in [-1, 1]:
			for step: int in range(int(reach)):
				var out: float = step / reach
				var droop: int = int(out * out * 6.0)
				var x: int = middle + side * step
				var thick: int = maxi(1, int(5.0 * (1.0 - out)))
				c.rect(x, int(y) + droop, 1, thick + 1, C.FOREST_DEEP)
				if side < 0 and step % 3 != 0:
					c.put(x, int(y) + droop, C.MOSS if out > 0.4 else C.FOREST)
				elif step % 4 == 1:
					c.put(x, int(y) + droop, C.FOREST)
		y += 4.0 + down * 2.5
	c.rect(middle, 0, 1, 5, C.FOREST_DEEP)
	return c

## a power pole that somebody put a lamp on.
static func lamp() -> Canvas:
	var c: Canvas = Canvas.new(46, 128)
	c.blit(Shore.pole(), 0, 0)
	for t: int in range(2):
		c.line(14, 44 + t, 30, 34 + t, C.CONCRETE if t == 0 else C.SLATE_DARK)
		c.line(30, 34 + t, 38, 34 + t, C.CONCRETE if t == 0 else C.SLATE_DARK)
	c.box(33, 35, 12, 4, C.INK, C.STONE, C.CONCRETE, C.SLATE)
	c.rect(35, 39, 8, 2, C.HEARTH)
	c.rect(36, 41, 6, 1, C.LAMPLIGHT)
	return c

## whatever it says, it says to the people coming in.
static func sign_from_behind() -> Canvas:
	var c: Canvas = Canvas.new(64, 66)
	for x: int in [12, 46]:
		c.box(x, 6, 5, 60, C.INK, C.TIMBER, C.PINE, C.WALNUT)
	c.box(1, 2, 62, 30, C.INK, C.STONE, C.CONCRETE, C.SLATE)
	for y: int in [9, 23]:
		c.box(4, y, 56, 4, C.SLATE_DARK, C.CONCRETE, C.ASH, C.STONE)
	for x: int in [12, 46]:
		c.rect(x + 1, 10, 3, 2, C.PALE_STEEL)
		c.rect(x + 1, 24, 3, 2, C.PALE_STEEL)
	c.dither(2, 26, 60, 5, C.EMBER_DARK, 0.25)
	return c
