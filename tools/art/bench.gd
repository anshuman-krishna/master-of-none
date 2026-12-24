extends RefCounted
## the jeep on its back on his floor with the cover off, his hand, and the coin.

const Canvas = preload("canvas.gd")
const Brush = preload("brush.gd")
const Box = preload("box.gd")
const Hands = preload("hands.gd")
const C = Canvas

const OUT: String = "res://assets/sprites/closeups/"
## how much of the green is still there, from all of it to none.
const ROT: int = 6

static func draw() -> void:
	bench().save(OUT + "bench.png")
	wheel().save(OUT + "bench_wheel.png")
	clip().save(OUT + "bench_clip.png")
	Hands.reaching("coin").save(OUT + "hand_coin.png")
	Hands.reaching().save(OUT + "hand_open.png")
	Hands.reaching("fork").save(OUT + "hand_fork.png")
	Hands.resting().save(OUT + "hand_resting.png")

static func bench() -> Canvas:
	var c: Canvas = Box.floor_boards(71)
	for y: int in range(270):
		for x: int in range(480):
			var u: float = x - y * 0.3
			if u > 30 and u < 330:
				c.put(x, y, {C.BARK: C.WALNUT, C.WALNUT: C.TIMBER, C.TIMBER: C.PINE}.get(c.at(x, y), c.at(x, y)))
	c.rect(118, 74, 254, 140, C.INK)
	c.dither(112, 206, 268, 14, C.INK, 0.6)
	# underside. the body is one moulding, the plate on it is another
	c.rect(110, 62, 254, 142, C.INK)
	c.rect(112, 64, 250, 138, C.EMBER)
	c.rect(112, 64, 250, 3, C.RUST)
	c.rect(112, 198, 250, 4, C.EMBER_DARK)
	c.box(122, 72, 230, 122, C.INK, C.SLATE, C.STONE, C.SLATE_DARK)
	for x: int in range(128, 346, 8):
		c.rect(x, 76, 4, 1, C.SLATE_DARK)
		c.rect(x, 189, 4, 1, C.SLATE_DARK)
	for screw: Vector2i in [Vector2i(129, 80), Vector2i(344, 80), Vector2i(129, 185), Vector2i(344, 185)]:
		c.disc(screw.x, screw.y, 3.4, 3.4, C.INK)
		c.disc(screw.x, screw.y, 2.4, 2.4, C.ASH)
		c.line(screw.x - 1, screw.y - 1, screw.x + 1, screw.y + 1, C.SLATE_DARK)
	_battery_well(c)
	_motor(c)
	_batteries(c)
	return c

static func _battery_well(c: Canvas) -> void:
	c.rect(146, 88, 112, 90, C.INK)
	c.rect(149, 93, 106, 83, C.NIGHT)
	c.rect(149, 93, 106, 5, C.INK)
	for row: int in range(2):
		var y: int = 112 + row * 40
		c.disc(202, y, 50, 15, C.INK)
		c.rect(154, y - 13, 98, 26, C.INK)
		for i: int in range(5):
			c.rect(166 + i * 17, y - 11, 2, 22, C.SLATE_DARK)
	c.rect(149, 131, 106, 3, C.SLATE_DARK)
	c.rect(149, 131, 106, 1, C.SLATE)
	# what has leaked over the years
	Brush.stain(c, 176, 148, 26, 20, {C.INK: C.FOREST_DEEP, C.NIGHT: C.FOREST_DEEP, C.SLATE_DARK: C.FOREST}, 72)
	Brush.stain(c, 170, 110, 16, 14, {C.INK: C.FOREST_DEEP, C.NIGHT: C.FOREST_DEEP}, 73)
	for y: int in [112, 152]:
		c.rect(249, y - 4, 5, 8, C.STONE)
		c.rect(250, y - 3, 2, 6, C.ASH)

static func _motor(c: Canvas) -> void:
	c.rect(272, 98, 70, 66, C.INK)
	c.rect(274, 100, 66, 62, C.NIGHT)
	c.rect(278, 106, 58, 48, C.INK)
	for y: int in range(107, 153):
		var round_off: float = absf(y - 128.0) / 24.0
		c.rect(279, y, 56, 1, C.PALE_STEEL if round_off < 0.22 and y < 128 else (C.ASH if round_off < 0.5 else (C.CONCRETE if round_off < 0.78 else C.STONE)))
	c.rect(292, 107, 2, 46, C.STONE)
	c.rect(294, 107, 1, 46, C.FROST)
	c.disc(316, 130, 11, 11, C.INK)
	c.disc(316, 130, 10, 10, C.SLATE)
	c.disc(316, 130, 4.6, 4.6, C.INK)
	c.disc(316, 130, 3.6, 3.6, C.BRASS)
	c.rect(314, 127, 2, 2, C.HEARTH)
	# the other wire never came off
	for i: int in range(3):
		c.line(258, 156 + i, 286, 168 + i, [C.INK, C.SLATE, C.NIGHT][i])

static func _batteries(c: Canvas) -> void:
	for at: Vector2i in [Vector2i(394, 96), Vector2i(410, 146)]:
		c.rect(at.x + 3, at.y + 5, 58, 21, C.INK)
		c.rect(at.x, at.y, 58, 22, C.INK)
		c.rect(at.x - 3, at.y + 7, 4, 8, C.INK)
		c.rect(at.x - 2, at.y + 8, 3, 6, C.ASH)
		c.rect(at.x + 1, at.y + 1, 18, 20, C.SAWDUST)
		c.rect(at.x + 1, at.y + 4, 18, 4, C.SHAVING)
		c.rect(at.x + 1, at.y + 17, 18, 4, C.SAWDUST_DARK)
		c.rect(at.x + 19, at.y + 1, 38, 20, C.SLATE)
		c.rect(at.x + 19, at.y + 4, 38, 4, C.CONCRETE)
		c.rect(at.x + 19, at.y + 17, 38, 4, C.SLATE_DARK)
	Brush.stain(c, 398, 160, 12, 10, {C.SAWDUST: C.MOSS, C.SHAVING: C.LEAF, C.SAWDUST_DARK: C.FOREST}, 74)

## a tyre from below, in four steps of its tread.
static func wheel() -> Canvas:
	var c: Canvas = Canvas.new(58 * 4, 26)
	for i: int in range(4):
		var x: int = i * 58
		c.rect(x, 1, 58, 24, C.INK)
		c.rect(x + 1, 2, 56, 22, C.NIGHT)
		for t: int in range(-1, 9):
			var tx: int = t * 8 + i * 2
			for y: int in range(3, 23):
				var lean: int = absi(y - 13) / 3
				for w: int in range(4):
					var px: int = tx + w + lean
					if px > 0 and px < 57:
						c.put(x + px, y, C.SLATE if y < 9 else C.SLATE_DARK)
		c.rect(x + 1, 12, 56, 2, C.INK)
	return c

## a contact plate with its spring, and what four years did to it.
static func clip() -> Canvas:
	var c: Canvas = Canvas.new(30 * ROT, 34)
	var grain: FastNoiseLite = Brush.noise(75, 5.0)
	for i: int in range(ROT):
		var x: int = i * 30
		c.box(x, 0, 30, 34, C.INK, C.ASH, C.FROST, C.CONCRETE)
		c.rect(x + 3, 3, 5, 28, C.PALE_STEEL)
		for ring: int in range(4):
			c.disc(x + 15, 17, 11 - ring * 3, 11 - ring * 3, C.STONE)
			c.disc(x + 15, 16.4, 9.6 - ring * 3, 9.6 - ring * 3, C.PALE_STEEL if ring % 2 else C.FROST)
		var left: float = 1.0 - float(i) / (ROT - 1)
		for y: int in range(1, 33):
			for px: int in range(1, 29):
				var v: float = grain.get_noise_2d(px * 1.6, y * 1.6) * 0.5 + 0.5
				if left > 0.0 and v < left * 1.05:
					c.put(x + px, y, C.FOREST if v < 0.3 else (C.MOSS if v < 0.45 else (C.LEAF if v < 0.62 else C.GRASS)))
	return c
