extends RefCounted
## what he sees when he looks down: the table and his own plate, and her in his lap. and one thing he
## sees when he looks up, which is the window.

const Canvas = preload("canvas.gd")
const Brush = preload("brush.gd")
const Clay = preload("clay.gd")
const Cats = preload("cats.gd")
const Flowers = preload("flowers.gd")
const Hands = preload("hands.gd")
const C = Canvas

const OUT: String = "res://assets/sprites/closeups/"
const TABLE: PackedByteArray = [C.WALNUT, C.TIMBER, C.PINE, C.SAWN]
const JEANS: PackedByteArray = [C.SLATE_DARK, C.SLATE, C.STONE, C.CONCRETE]
const BREATHS: int = 4
const LAP_ZOOM: float = 5.0
const LAP_CELL: Vector2i = Vector2i(224, 184)
const HER: Vector2i = Vector2i(124, 78)
const KITTENS: Array[String] = ["kit_ginger", "kit_grey", "kit_patch", "kit_calico"]

static func draw() -> void:
	table().save(OUT + "table.png")
	newspaper().save(OUT + "newspaper.png")
	pieces().save(OUT + "pieces.png")
	lap().save(OUT + "lap.png")
	asleep().save(OUT + "lap_cat.png")
	small_ones().save(OUT + "lap_kittens.png")
	window().save(OUT + "window.png")

static func table() -> Canvas:
	var c: Canvas = Canvas.new(480, 270, C.NIGHT)
	var rng: RandomNumberGenerator = Brush.dice(81)
	for i: int in range(6):
		var y: int = i * 34
		c.rect(0, y, 480, 34, TABLE[[2, 1, 2, 2, 1, 2][i]])
		c.rect(0, y, 480, 1, TABLE[0])
		for _g: int in range(26):
			c.rect(rng.randi_range(-20, 470), y + rng.randi_range(4, 31), rng.randi_range(14, 90), 1, TABLE[1] if rng.randf() < 0.65 else TABLE[3])
	# the lamp hangs over the middle
	for y: int in range(204):
		for x: int in range(480):
			var away: float = Vector2((x - 240) / 250.0, (y - 70) / 130.0).length()
			var here: int = c.at(x, y)
			if away < 0.52:
				c.put(x, y, {C.TIMBER: C.PINE, C.PINE: C.SAWN, C.SAWN: C.PAPER_MID, C.WALNUT: C.TIMBER}.get(here, here))
			elif away > 1.0:
				c.put(x, y, {C.PINE: C.TIMBER, C.SAWN: C.PINE, C.TIMBER: C.WALNUT}.get(here, here))
	c.rect(0, 204, 480, 9, TABLE[0])
	c.rect(0, 204, 480, 2, TABLE[3])
	c.rect(0, 212, 480, 2, C.INK)
	_plate(c, 240, 122, 64, 49, true)
	_plate(c, 428, 78, 44, 32, false)
	_cup(c, 330, 78)
	_knees(c)
	_napkin(c)
	return c

static func _plate(c: Canvas, x: int, y: int, rx: int, ry: int, his: bool) -> void:
	c.disc(x + 4, y + 6, rx + 2, ry + 2, TABLE[0])
	c.disc(x, y, rx + 1, ry + 1, C.INK)
	c.disc(x, y + 1, rx, ry, C.ASH)
	c.disc(x, y - 1, rx, ry - 1, C.CLINIC_WHITE if his else C.DOCUMENT)
	c.disc(x, y - 1, rx - 4, ry - 4, C.COLD_BLUE)
	c.disc(x, y - 1, rx - 6, ry - 5, C.CLINIC_WHITE if his else C.DOCUMENT)
	c.disc(x, y, rx - 16, ry - 13, C.PALE_STEEL)
	c.disc(x, y + 1, rx - 17, ry - 14, C.FROST)
	if his:
		c.poly(PackedVector2Array([Vector2(x + rx - 12, y - 28), Vector2(x + rx + 2, y - 24), Vector2(x + rx - 8, y - 18)]), TABLE[2])
		c.line(x + rx - 12, y - 27, x + rx - 8, y - 18, C.ASH)
	else:
		c.rect(x - 38, y - 3, 60, 3, C.INK)
		c.rect(x - 38, y - 2, 60, 1, C.PALE_STEEL)

static func _cup(c: Canvas, x: int, y: int) -> void:
	c.disc(x + 4, y + 5, 21, 17, TABLE[0])
	c.disc(x, y, 19, 16, C.INK)
	c.disc(x, y, 18, 15, C.PALE_STEEL)
	c.disc(x, y, 15, 12, C.ASH)
	c.disc(x, y + 1, 14, 11, C.ICE)
	c.disc(x + 1, y + 2, 12, 9, C.SKY)
	c.rect(x - 8, y - 5, 7, 2, C.CLINIC_WHITE)

static func _knees(c: Canvas) -> void:
	for y: int in range(214, 270):
		for x: int in range(96, 384):
			for middle: float in [186.0, 294.0]:
				var half: float = 38.0 + (y - 214) * 0.22
				var u: float = (x - middle) / half
				if absf(u) < 1.0:
					c.put(x, y, JEANS[0] if absf(u) > 0.94 else (JEANS[1] if u > 0.5 or u < -0.78 else (JEANS[3] if absf(u + 0.3) < 0.12 else JEANS[2])))
	c.dither(90, 214, 300, 9, C.NIGHT, 0.75)
	c.dither(90, 223, 300, 6, C.NIGHT, 0.35)

static func _napkin(c: Canvas) -> void:
	c.poly(PackedVector2Array([Vector2(172, 226), Vector2(306, 223), Vector2(318, 268), Vector2(164, 270)]), C.INK)
	c.poly(PackedVector2Array([Vector2(174, 228), Vector2(304, 225), Vector2(315, 267), Vector2(167, 269)]), C.DOCUMENT)
	c.poly(PackedVector2Array([Vector2(174, 228), Vector2(304, 225), Vector2(305, 229), Vector2(174, 232)]), C.ASH)
	for i: int in range(3):
		c.line(180, 236 + i, 306, 233 + i, C.COLD_BLUE if i != 1 else C.SKY)
	c.line(240, 226, 243, 269, C.PALE_STEEL)
	c.line(206, 227, 200, 269, C.PALE_STEEL)

## two hands, and whatever happened somewhere else.
static func newspaper() -> Canvas:
	var c: Canvas = Canvas.new(320, 84)
	var left: int = 34
	_both(c, Hands.gripping(true), -16)
	c.rect(left, 0, 252, 70, C.INK)
	c.rect(left + 1, 0, 250, 68, C.DOCUMENT)
	c.rect(left + 126, 0, 1, 68, C.ASH)
	c.rect(left + 127, 0, 2, 68, C.PALE_STEEL)
	c.dither(left + 129, 0, 10, 68, C.PALE_STEEL, 0.5)
	var rng: RandomNumberGenerator = Brush.dice(82)
	for column: int in range(6):
		var x: int = left + 6 + column * 41 + (6 if column > 2 else 0)
		if column in [1, 4]:
			c.rect(x, 2, 34, 26, C.CONCRETE)
			c.dither(x, 2, 34, 26, C.SLATE, 0.4)
			c.disc(x + 12, 15, 6, 7, C.PALE_STEEL)
			c.rect(x + 4, 21, 16, 7, C.STONE)
		for y: int in range(2 if column not in [1, 4] else 32, 62, 3):
			c.rect(x, y, 34 if rng.randf() < 0.8 else rng.randi_range(8, 26), 1, C.ASH if y % 2 else C.CONCRETE)
	c.rect(left + 1, 66, 250, 2, C.CLINIC_WHITE)
	_both(c, Hands.gripping(false), -16)
	return c

static func _both(c: Canvas, hand: Canvas, y: int) -> void:
	c.blit(hand, 16, y)
	c.blit(hand.mirrored(), c.w - 16 - hand.w, y)

static func pieces() -> Canvas:
	var c: Canvas = Canvas.new(26 * 3, 18)
	for i: int in range(3):
		var x: int = i * 26
		c.disc(x + 12, 9, 11.4 - i, 7.6, C.WALNUT)
		if i == 1:
			c.disc(x + 12, 8, 9.4, 6.4, C.LAMPLIGHT)
			c.disc(x + 10, 7, 6, 3.6, C.HEARTH)
			c.rect(x + 7, 5, 4, 1, C.PAPER_LIGHT)
		else:
			c.disc(x + 12, 8, 10.2 - i, 6.4, C.PAPER_MID)
			c.disc(x + 11, 7, 8.4 - i, 4.6, C.PAPER_LIGHT)
			for f: int in range(3):
				c.line(x + 5 + f * 5, 4, x + 8 + f * 5, 11, C.CLINIC_WHITE)
				c.line(x + 6 + f * 5, 4, x + 9 + f * 5, 11, C.PAPER_MID)
			c.rect(x + 5, 13, 14 - i, 1, C.ASH)
	return c

## the warehouse floor late in the day, his crossed legs, the hem of his jacket. she is not in it.
static func lap() -> Canvas:
	var c: Canvas = Canvas.new(480, 270, C.SLATE)
	var wear: FastNoiseLite = Brush.noise(84, 40.0)
	for y: int in range(270):
		for x: int in range(480):
			var v: float = wear.get_noise_2d(x, y * 1.3) * 0.5 + 0.5
			var sun: bool = x + y * 0.7 > 330 and x + y * 0.7 < 610
			if sun:
				c.put(x, y, C.PINE if v < 0.72 else C.SAWN)
			elif v < 0.36:
				c.put(x, y, C.SLATE_DARK)
	c.line(60, 0, 24, 270, C.SLATE_DARK)
	c.rect(0, 40, 480, 1, C.SLATE_DARK)
	var legs: Canvas = _legs()
	for y: int in range(270):
		for x: int in range(480):
			if legs.at(x, y) != C.NONE:
				for reach: int in range(3, 15, 3):
					var here: int = c.at(x - reach, y + reach / 2)
					c.put(x - reach, y + reach / 2, {C.SAWN: C.TIMBER, C.PINE: C.TIMBER, C.SLATE: C.SLATE_DARK}.get(here, here))
	c.blit(legs, 0, 0)
	return c

static func _legs() -> Canvas:
	var clay: Clay = Clay.new()
	clay.zoom = LAP_ZOOM
	var jeans: int = clay.ramp(JEANS[0], JEANS[1], JEANS[2], JEANS[3])
	var jacket: int = clay.ramp(Hands.JACKET[0], Hands.JACKET[1], Hands.JACKET[2], Hands.JACKET[3])
	var shoe: int = clay.ramp(C.INK, C.BARK, C.WALNUT, C.TIMBER)
	var sole: int = clay.ramp(C.SLATE_DARK, C.CONCRETE, C.ASH, C.PALE_STEEL)
	for side: float in [-1.0, 1.0]:
		var over: float = 0.0 if side < 0.0 else -7.0
		var part: int = 10 if side < 0.0 else 20
		var knee: Vector3 = Vector3(side * 38.0, 20.0, 2.0)
		var ankle: Vector3 = Vector3(side * -8.0, 40.0 - side * 1.5, over)
		var toe: Vector3 = Vector3(side * -20.0, 36.5 - side * 1.5, over - 1.0)
		clay.limb(ankle + Vector3(0, 0, -3), toe + Vector3(0, 0, -3), 5.0, 4.6, sole, part + 3)
		clay.limb(ankle, toe, 4.8, 4.3, shoe, part + 2)
		clay.limb(knee, ankle, 8.6, 5.6, jeans, part + 1)
		clay.limb(Vector3(side * 9.0, -4.0, 4.0), knee, 11.0, 9.4, jeans, part)
		clay.limb(Vector3(side * 1.5, -3.0, 12.0), Vector3(side * 25.0, -7.0, 8.0), 8.0, 8.0, jacket, part + 4)
	var c: Canvas = clay.shoot(480, 270, 0.0, 0.0)
	var darker: Dictionary = {JEANS[3]: JEANS[2], JEANS[2]: JEANS[1], JEANS[1]: JEANS[0]}
	# cloth pulls into folds where the leg bends, and the seam runs down the outside
	for side: int in [-1, 1]:
		for i: int in range(5):
			var from: Vector2 = Vector2(240 + side * (170 - i * 9), 132 + i * 11)
			for step: int in range(26 - i * 3):
				var p: Vector2 = from + Vector2(-side * step, -step * (0.15 + i * 0.12) + sin(step * 0.2) * 1.5)
				for thick: int in range(2):
					var here: int = c.at(int(p.x), int(p.y) + thick)
					c.put(int(p.x), int(p.y) + thick, darker.get(here, here))
	var her: Canvas = _curled(0.0, 0.0)
	var shaded: Dictionary = {}
	for y: int in range(her.h):
		for x: int in range(her.w):
			if her.at(x, y) != C.NONE:
				for reach: int in range(0, 11, 2):
					shaded[Vector2i(HER.x + x - reach, HER.y + y + reach * 2 / 3)] = true
	for at: Vector2i in shaded:
		var here: int = c.at(at.x, at.y)
		c.put(at.x, at.y, darker.get(here, here))
	c.rect(239, 246, 2, 24, C.PALE_STEEL)
	c.rect(238, 246, 1, 24, C.FOREST_DEEP)
	c.rect(241, 246, 1, 24, C.FOREST_DEEP)
	return c

## round them, with her back to the cold. the second row of frames is her washing one of them.
static func asleep() -> Canvas:
	var frames: Array[Canvas] = []
	for bent: float in [0.0, 1.0]:
		for i: int in range(BREATHS):
			var swell: float = sin(i * TAU / BREATHS)
			frames.append(_curled(swell, bent * (1.0 + swell * 0.14)))
	return _side_by_side(frames)

static func _curled(breath: float, bent: float) -> Canvas:
	var clay: Clay = Clay.new()
	clay.zoom = LAP_ZOOM
	var white: int = _ramp(clay, Cats.WHITE)
	var ginger: int = _ramp(clay, Cats.GINGER)
	var dark: int = _ramp(clay, Cats.DARK)
	var middle: Vector3 = Vector3(0, 18, 0)
	for i: int in range(56):
		var t: float = i / 55.0
		var turn: float = deg_to_rad(lerpf(208.0, -8.0, t))
		var thick: float = lerpf(6.6, 5.2, smoothstep(0.55, 1.0, t)) + sin(t * PI) * (0.9 + breath * 0.22)
		var here: Vector3 = middle + Vector3(cos(turn) * 13.0, sin(turn) * 8.4, 0)
		clay.ball(here, thick, white, 1)
		var out: Vector3 = Vector3(cos(turn), sin(turn), 0)
		if t > 0.36 and t < 0.66:
			clay.ball(here + out * (1.6 + sin(t * 40.0) * 0.5) + Vector3(0, 0, 0.8), thick - 1.0, ginger, 1)
		if t > 0.08 and t < 0.27:
			clay.ball(here + out * (1.2 + sin(t * 50.0) * 0.6) + Vector3(0, 0, 0.7), thick - 0.8, dark, 1)
	clay.ball(Vector3(-9.6, 13.4, 3.6), 5.4, white, 2)
	clay.limb(Vector3(-8.0, 9.6, 3.6), Vector3(0.6, 6.0, 2.2), 2.4, 1.8, white, 3)
	clay.limb(Vector3(9.6, 17.0, 2.4), Vector3(3.4, 11.0, 2.4), 2.6, 1.9, white, 4)
	for i: int in range(40):
		var t: float = i / 39.0
		var turn: float = deg_to_rad(lerpf(212.0, 282.0, t))
		clay.ball(middle + Vector3(cos(turn) * 17.5, sin(turn) * 15.6, 1.0), lerpf(2.1, 1.5, t), dark if t > 0.7 else ginger, 5)
	var head: Transform3D = Transform3D(
		Basis(Vector3.BACK, -0.5 - bent * 0.35) * Basis(Vector3.RIGHT, 0.3 + bent * 0.35),
		Vector3(13.2 - bent * 2.0, 12.4 + bent * 0.6, 7.0))
	clay.ball(head * Vector3.ZERO, 5.6, white, 6)
	clay.ball(head * Vector3(2.3, 2.0, 0.4), 4.3, ginger, 6)
	clay.ball(head * Vector3(-2.5, 2.2, 0.2), 4.0, dark, 6)
	clay.limb(head * Vector3(0, 3.4, 1.4), head * Vector3(0, -0.6, 3.9), 1.7, 2.1, white, 6)
	for side: float in [-1.0, 1.0]:
		clay.ball(head * Vector3(side * 1.3, -2.3, 3.9), 2.1, white, 6)
		var fur: int = ginger if side > 0.0 else dark
		clay.limb(head * Vector3(side * 3.6, 4.2, 0.2), head * Vector3(side * 4.9, 8.4, -0.4), 2.5, 0.5, fur, 7 if side > 0.0 else 8)
	var c: Canvas = clay.shoot(LAP_CELL.x, LAP_CELL.y, 0.0, 0.0)
	_comb(c, Vector2(LAP_CELL.x * 0.5, LAP_CELL.y - 2.0 - middle.y * LAP_ZOOM))
	for side: float in [-1.0, 1.0]:
		var lid: Array[Vector2] = []
		for along: float in [-1.5, -0.5, 0.5, 1.5]:
			lid.append(_seen(head * Vector3(side * 2.5 + along * 0.95, 0.1 - (0.7 if absf(along) < 1.0 else 0.0), 5.0)))
		for i: int in range(3):
			c.line(int(lid[i].x), int(lid[i].y), int(lid[i + 1].x), int(lid[i + 1].y), C.INK if side > 0.0 else C.PALE_STEEL)
	var nose: Vector2 = _seen(head * Vector3(0, -1.2, 5.6))
	c.rect(int(nose.x) - 2, int(nose.y) - 1, 5, 2, C.RUST)
	c.rect(int(nose.x) - 1, int(nose.y) + 1, 3, 1, C.EMBER)
	return c

static func _seen(at: Vector3) -> Vector2:
	return Vector2(LAP_CELL.x * 0.5 + at.x * LAP_ZOOM, LAP_CELL.y - 2.0 - at.y * LAP_ZOOM)

## fur lies along her. every hair takes the colour it grows from a little way on.
static func _comb(c: Canvas, middle: Vector2) -> void:
	var rng: RandomNumberGenerator = Brush.dice(87)
	for _hair: int in range(5200):
		var from: Vector2 = Vector2(rng.randf_range(0, c.w), rng.randf_range(0, c.h))
		var out: Vector2 = (from - middle) * Vector2(0.65, 1.0)
		var way: Vector2 = Vector2(-out.y, out.x).normalized().rotated(rng.randf_range(-0.35, 0.35))
		var long: int = rng.randi_range(2, 6)
		var colour: int = c.at(int(from.x), int(from.y))
		if colour == C.NONE or c.at(int(from.x + way.x * long), int(from.y + way.y * long)) == C.NONE:
			continue
		for i: int in range(long + 1):
			c.put(int(from.x + way.x * i), int(from.y + way.y * i), colour)

static func _ramp(clay: Clay, colours: PackedByteArray) -> int:
	return clay.ramp(colours[0], colours[1], colours[2], colours[3])

## a day old, eyes shut, on their sides in a heap. two frames each: they push a little, even asleep.
static func small_ones() -> Canvas:
	var frames: Array[Canvas] = []
	for i: int in range(KITTENS.size()):
		for push: float in [0.0, 1.0]:
			var one: Canvas = _new_one(Cats.coat(KITTENS[i]), [0.3, -0.12, -0.2, 0.16][i], push)
			frames.append(one.mirrored() if i % 2 else one)
	return _side_by_side(frames)

static func _new_one(coat: Cats.Coat, lean: float, push: float) -> Canvas:
	var clay: Clay = Clay.new()
	clay.zoom = 2.9
	var body: int = _ramp(clay, coat.body)
	var belly: int = _ramp(clay, coat.belly)
	var dark: int = _ramp(clay, coat.saddle)
	var rump: int = _ramp(clay, coat.rump)
	var lying: Transform3D = Transform3D(Basis(Vector3.BACK, lean), Vector3(0.6, 4.0, 0))
	clay.limb(lying * Vector3(-2.4, 0.2, 0), lying * Vector3(3.0, 0, 0), 2.4, 2.7 + push * 0.12, body, 1)
	clay.limb(lying * Vector3(-1.6, -1.2, 1.0), lying * Vector3(2.4, -1.4, 1.0), 1.6, 1.8, belly, 1)
	clay.limb(lying * Vector3(-0.4, 1.5, 0.6), lying * Vector3(1.4, 1.7, 0.6), 1.5, 1.4, dark, 1)
	clay.ball(lying * Vector3(4.2, 0.9, 0.5), 1.9, rump, 1)
	clay.limb(lying * Vector3(5.4, -0.6, 0), lying * Vector3(8.0, -2.0 - push * 0.4, 0.4), 0.75, 0.5, _ramp(clay, coat.tail), 2)
	for leg: Array in [[-2.2, -3.4 - push * 0.7, 3], [-0.4, -1.2 + push * 0.5, 4], [3.4, 2.2 + push * 0.4, 5]]:
		clay.limb(lying * Vector3(leg[0], -1.6, 1.6), lying * Vector3(leg[1], -3.3, 2.2), 1.0, 0.75, belly, leg[2])
	var head: Vector3 = lying * Vector3(-5.6, 0.9 + push * 0.2, 1.6)
	clay.ball(head, 2.9, body, 6)
	clay.ball(head + Vector3(1.0, 1.0, 0.1), 2.15, _ramp(clay, coat.ear_l), 6)
	clay.ball(head + Vector3(-1.2, 1.1, 0.0), 2.0, _ramp(clay, coat.ear_r), 6)
	clay.limb(head + Vector3(-0.2, 1.6, 1.0), head + Vector3(-0.2, -0.4, 2.0), 0.9, 1.1, body, 6)
	clay.limb(head + Vector3(-0.9, -1.1, 2.0), head + Vector3(0.5, -1.1, 2.0), 1.1, 1.1, belly, 6)
	for side: float in [-1.0, 1.0]:
		clay.limb(head + Vector3(side * 1.9, 1.7, 0.2), head + Vector3(side * 2.7, 3.5, 0.0), 1.05, 0.4, _ramp(clay, coat.ear_l if side > 0.0 else coat.ear_r), 7 if side < 0.0 else 8)
	var c: Canvas = clay.shoot(62, 38, 0.0, 0.0)
	var face: Vector2i = Vector2i(int(31 + head.x * clay.zoom), int(36 - head.y * clay.zoom))
	var lid: int = C.ASH if coat.body == Cats.GREY else C.INK
	for side: int in [-1, 1]:
		c.rect(face.x + side * 4 - 1, face.y + 1, 3, 1, lid)
		c.put(face.x + side * 4 - side * 2, face.y, lid)
	c.rect(face.x - 1, face.y + 3, 2, 1, C.RUST)
	return c

static func _side_by_side(frames: Array[Canvas]) -> Canvas:
	var out: Canvas = Canvas.new(frames[0].w * frames.size(), frames[0].h)
	for i: int in range(frames.size()):
		out.blit(frames[i], frames[0].w * i, 0)
	return out

## his window from inside, with the light behind it.
static func window() -> Canvas:
	var c: Canvas = Canvas.new(480, 270, C.INK)
	Brush.wallpaper(c, 0, 0, 480, 270, C.NIGHT, C.SLATE_DARK, C.SLATE_DARK)
	c.rect(64, 20, 352, 204, C.NONE)
	for r: Rect2i in [Rect2i(46, 8, 388, 12), Rect2i(46, 8, 18, 220), Rect2i(416, 8, 18, 220), Rect2i(233, 20, 14, 204), Rect2i(64, 112, 352, 8)]:
		c.box(r.position.x, r.position.y, r.size.x, r.size.y, C.INK, C.BARK, C.WALNUT, C.INK)
	for edge: Rect2i in [Rect2i(63, 20, 1, 204), Rect2i(247, 20, 1, 204), Rect2i(64, 119, 352, 1)]:
		c.rect(edge.position.x, edge.position.y, edge.size.x, edge.size.y, C.EMBER)
	c.box(30, 224, 420, 14, C.INK, C.WALNUT, C.EMBER, C.BARK)
	c.rect(0, 238, 480, 32, C.NIGHT)
	Flowers.against_the_light(c, 112, 226, 0)
	Flowers.against_the_light(c, 352, 226, 1)
	return c
