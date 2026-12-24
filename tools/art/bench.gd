extends RefCounted
## the jeep on its back on his floor with the cover off, his hand, and the coin.

const Canvas = preload("canvas.gd")
const Brush = preload("brush.gd")
const Clay = preload("clay.gd")
const Box = preload("box.gd")
const C = Canvas

const OUT: String = "res://assets/sprites/closeups/"
const SKIN: PackedByteArray = [C.WALNUT, C.TIMBER, C.PINE, C.SAWN]
const JUMPER: PackedByteArray = [C.BARK, C.WALNUT, C.TIMBER, C.PINE]
## how much of the green is still there, from all of it to none.
const ROT: int = 6

static func draw() -> void:
	bench().save(OUT + "bench.png")
	wheel().save(OUT + "bench_wheel.png")
	clip().save(OUT + "bench_clip.png")
	hand(true).save(OUT + "hand_coin.png")
	hand(false).save(OUT + "hand_open.png")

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

## his right hand from above, coming in from the lower right.
static func hand(with_coin: bool) -> Canvas:
	var clay: Clay = Clay.new()
	clay.zoom = 3.4
	var skin: int = clay.ramp(SKIN[0], SKIN[1], SKIN[2], SKIN[3])
	var wool: int = clay.ramp(JUMPER[0], JUMPER[1], JUMPER[2], JUMPER[3])
	var brass: int = clay.ramp(C.INK, C.SAWDUST, C.BRASS, C.HEARTH)
	# x is right and y is up the picture here, because it is photographed from straight above
	var palm: Vector3 = Vector3(3, 11, 0)
	clay.limb(Vector3(40, -30, -3), Vector3(8, 5, -0.5), 6.4, 4.2, wool, 1)
	clay.limb(Vector3(8, 5, -0.4), Vector3(6, 7.5, 0), 2.9, 2.9, skin, 2)
	clay.limb(palm + Vector3(-1.4, 0.6, 0), palm + Vector3(2.2, -1.8, 0), 3.3, 3.2, skin, 2)
	if with_coin:
		for i: int in range(3):
			clay.ball(Vector3(-8.2, 20.4, -0.6 + i * 0.3), 3.3, brass, 9)
	var fingers: Array = [
		[Vector3(-0.8, 13.6, 1.4), Vector3(-4.6, 17.8, 3.0), Vector3(-7.4, 19.8, 2.0), 1.35, 3],
		[Vector3(1.8, 14.2, 0.8), Vector3(-0.4, 18.2, 1.4), Vector3(-3.6, 17.0, 0.4), 1.35, 4],
		[Vector3(4.2, 13.6, 0.2), Vector3(3.2, 17.2, 0.6), Vector3(0.6, 16.2, -0.4), 1.3, 5],
		[Vector3(6.0, 12.2, -0.4), Vector3(6.0, 15.2, -0.2), Vector3(4.0, 15.0, -1.0), 1.15, 6],
		[Vector3(-0.2, 9.6, 0.8), Vector3(-4.8, 13.4, 2.0), Vector3(-7.6, 17.6, 1.0), 1.45, 7],
	]
	if not with_coin:
		fingers[0][2] = Vector3(-6.2, 20.8, 1.6)
		fingers[4][2] = Vector3(-6.0, 17.4, 1.0)
	for finger: Array in fingers:
		clay.limb(finger[0], finger[1], finger[3] * 1.05, finger[3], skin, finger[4])
		clay.limb(finger[1], finger[2], finger[3], finger[3] * 0.86, skin, finger[4])
	clay.shift(Vector3(-16, 32, 0))
	return clay.shoot(210, 196, 0.0, 0.0)
