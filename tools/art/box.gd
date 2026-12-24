extends RefCounted
## the wooden box from under the bed, from above, and what he keeps in it. every thing is a strip of
## three: as it lies, under the hand, and the mark it leaves in the cloth once it is gone.

const Canvas = preload("canvas.gd")
const Brush = preload("brush.gd")
const People = preload("people.gd")
const Toy = preload("toy.gd")
const C = Canvas

const OUT: String = "res://assets/sprites/closeups/"
const WOOD: PackedByteArray = [C.WALNUT, C.TIMBER, C.PINE, C.SAWN]

static func draw() -> void:
	box().save(OUT + "box.png")
	var things: Dictionary = {
		"pen": pen(), "photograph": photograph_small(), "paper": leaflet_small(), "coin": coin(),
		"jeep": Toy.large(118, 112, 0.72, 0.86, 6.0), "line": winder(), "tin": seedling(),
	}
	for called: String in things:
		_strip(things[called]).save(OUT + called + ".png")
	fan().save(OUT + "fan.png")
	photograph().save(OUT + "photograph_big.png")
	leaflet().save(OUT + "paper_big.png")
	Toy.sheet().save("res://assets/sprites/house/jeep.png")

static func _strip(c: Canvas) -> Canvas:
	var wide: int = c.w + 4
	var out: Canvas = Canvas.new(wide * 3, c.h + 4)
	for y: int in range(-1, c.h + 1):
		for x: int in range(-1, c.w + 1):
			if c.at(x, y) != C.NONE:
				out.put(x + 2, y + 2, c.at(x, y))
				out.put(wide + x + 2, y + 2, c.at(x, y))
				if (x * 3 + y) % 7 < 5:
					out.put(wide * 2 + x + 2, y + 2, C.NIGHT if (x + y) % 2 else C.SLATE_DARK)
			elif _touches(c, x, y):
				out.put(wide + x + 2, y + 2, C.HEARTH)
	return out

static func _touches(c: Canvas, x: int, y: int) -> bool:
	return c.at(x - 1, y) != C.NONE or c.at(x + 1, y) != C.NONE or c.at(x, y - 1) != C.NONE or c.at(x, y + 1) != C.NONE

static func floor_boards(seed_value: int) -> Canvas:
	var c: Canvas = Canvas.new(480, 270)
	Brush.boards(c, 0, 0, 480, 270, [C.INK, C.BARK, C.WALNUT, C.TIMBER], 40, Brush.dice(seed_value))
	return c

static func box() -> Canvas:
	var c: Canvas = floor_boards(61)
	# the window lies across the floor, the box stands in it
	for y: int in range(270):
		for x: int in range(480):
			var u: float = x - y * 0.42
			if (u > 18 and u < 70) or (u > 82 and u < 134):
				c.put(x, y, {C.BARK: C.WALNUT, C.WALNUT: C.TIMBER, C.TIMBER: C.PINE, C.INK: C.BARK}.get(c.at(x, y), c.at(x, y)))
	c.rect(82, 40, 336, 210, C.INK)
	c.dither(76, 236, 348, 20, C.INK, 0.6)
	c.rect(74, 28, 332, 210, C.INK)
	var rng: RandomNumberGenerator = Brush.dice(62)
	for side: Rect2i in [Rect2i(75, 29, 330, 13), Rect2i(75, 224, 330, 13), Rect2i(75, 42, 13, 182), Rect2i(392, 42, 13, 182)]:
		c.rect(side.position.x, side.position.y, side.size.x, side.size.y, WOOD[2])
		var along: bool = side.size.x > side.size.y
		for _i: int in range(26):
			var a: int = rng.randi_range(0, (side.size.x if along else side.size.y) - 20)
			var b: int = rng.randi_range(2, 11)
			var long: int = rng.randi_range(8, 40)
			var tone: int = WOOD[1] if rng.randf() < 0.7 else WOOD[3]
			if along:
				c.rect(side.position.x + a, side.position.y + b, mini(long, side.size.x - a), 1, tone)
			else:
				c.rect(side.position.x + b, side.position.y + a, 1, mini(long, side.size.y - a), tone)
	c.rect(75, 29, 330, 1, WOOD[3])
	c.rect(75, 29, 1, 208, WOOD[3])
	c.rect(75, 236, 330, 1, WOOD[0])
	c.rect(404, 29, 1, 208, WOOD[0])
	for corner: Vector2i in [Vector2i(75, 29), Vector2i(392, 29), Vector2i(75, 224), Vector2i(392, 224)]:
		c.line(corner.x, corner.y, corner.x + 12, corner.y + 12, WOOD[0]) if (corner.x < 200) == (corner.y < 100) else c.line(corner.x + 12, corner.y, corner.x, corner.y + 12, WOOD[0])
		c.disc(corner.x + 6, corner.y + 6, 1.4, 1.4, C.ASH)
	c.rect(88, 42, 304, 182, C.INK)
	_cloth(c, Rect2i(90, 52, 301, 171))
	c.rect(89, 43, 302, 9, WOOD[0])
	c.rect(89, 43, 302, 1, WOOD[1])
	c.dither(90, 52, 301, 9, C.INK, 0.55)
	c.dither(90, 52, 10, 171, C.INK, 0.5)
	c.box(224, 226, 32, 9, C.INK, C.SAWDUST, C.BRASS, C.SAWDUST_DARK)
	return c

## a kitchen towel nobody missed.
static func _cloth(c: Canvas, r: Rect2i) -> void:
	var fold: FastNoiseLite = Brush.noise(63, 80.0)
	for y: int in range(r.position.y, r.end.y):
		for x: int in range(r.position.x, r.end.x):
			var bend: int = int(fold.get_noise_2d(x, y) * 14.0)
			var u: int = posmod(x + bend, 34)
			var v: int = posmod(y - bend, 34)
			var tone: int = C.SLATE
			if u < 5 or v < 5:
				tone = C.STONE if (u < 5 and v < 5) or (x + y) % 2 else C.SLATE
			var slope: float = fold.get_noise_2d(x + 3, y + 3) - fold.get_noise_2d(x, y)
			if slope < -0.03 and (x + y) % 2:
				tone = C.SLATE_DARK
			c.put(x, y, tone)

static func pen() -> Canvas:
	var c: Canvas = Canvas.new(100, 20)
	c.poly(PackedVector2Array([Vector2(0, 10), Vector2(9, 5), Vector2(9, 15)]), C.INK)
	c.poly(PackedVector2Array([Vector2(3, 10), Vector2(9, 7), Vector2(9, 13)]), C.PALE_STEEL)
	c.rect(9, 4, 52, 12, C.INK)
	c.rect(10, 5, 50, 10, C.COLD_BLUE)
	c.rect(10, 6, 50, 2, C.ICE)
	c.rect(10, 12, 50, 3, C.WATER)
	c.rect(60, 2, 32, 16, C.INK)
	c.rect(61, 3, 30, 14, C.WATER)
	c.rect(61, 4, 30, 3, C.SKY)
	c.rect(61, 13, 30, 4, C.POND)
	c.rect(56, 7, 30, 3, C.INK)
	c.rect(57, 7, 28, 1, C.FROST)
	c.disc(94, 10, 4, 4, C.INK)
	c.disc(94, 10, 2.6, 2.6, C.ASH)
	return c

## the little fan on the cap, a third of a turn in six steps.
static func fan() -> Canvas:
	var c: Canvas = Canvas.new(34 * 6, 34)
	for i: int in range(6):
		for blade: int in range(3):
			var a: float = TAU * (blade / 3.0 + i / 18.0)
			var points: PackedVector2Array = PackedVector2Array()
			for p: Vector2 in [Vector2(1, -2), Vector2(9, -7), Vector2(15, -4), Vector2(14, 3), Vector2(3, 3)]:
				points.append(Vector2(17 + i * 34, 17) + p.rotated(a))
			c.poly(points, C.ICE)
			var edge: Vector2 = Vector2(17 + i * 34, 17)
			for p: int in range(points.size()):
				var to: Vector2 = points[(p + 1) % points.size()]
				c.line(int(points[p].x), int(points[p].y), int(to.x), int(to.y), C.COLD_BLUE)
			c.line(int(edge.x), int(edge.y), int((points[1] + points[2]).x * 0.5), int((points[1] + points[2]).y * 0.5), C.FROST)
		c.disc(17 + i * 34, 17, 3, 3, C.INK)
		c.disc(17 + i * 34, 17, 1.8, 1.8, C.PALE_STEEL)
	return c

static func coin() -> Canvas:
	var c: Canvas = Canvas.new(24, 24)
	c.disc(11.5, 11.5, 11.4, 11.4, C.INK)
	c.disc(11.5, 11.5, 10.4, 10.4, C.SAWDUST)
	c.disc(11, 11, 9, 9, C.BRASS)
	c.disc(12, 12, 8, 8, C.SAWDUST)
	c.disc(11.5, 11.5, 7, 7, C.BRASS)
	c.disc(12, 9, 3, 3, C.SAWDUST)
	c.disc(12, 16, 5, 3, C.SAWDUST)
	c.rect(5, 4, 4, 1, C.HEARTH)
	c.rect(4, 5, 2, 3, C.HEARTH)
	return c

## fishing line on a piece of wood, with a hook pushed into the end so nobody gets hurt.
static func winder() -> Canvas:
	var c: Canvas = Canvas.new(72, 34)
	c.box(2, 4, 58, 26, C.INK, WOOD[2], WOOD[3], WOOD[1])
	c.rect(22, 2, 22, 5, C.NONE)
	c.rect(22, 27, 22, 5, C.NONE)
	c.rect(22, 6, 22, 1, C.INK)
	c.rect(22, 27, 22, 1, C.INK)
	for i: int in range(20):
		c.line(23 + i, 6, 23 + (i * 7) % 20, 27, C.FROST if i % 3 else C.ASH)
	c.disc(51, 16, 5, 5, C.INK)
	c.disc(51, 16, 4, 4, C.CLINIC_WHITE)
	c.rect(47, 12, 9, 4, C.CALICO_RED)
	c.rect(48, 12, 7, 1, C.INK)
	c.line(58, 24, 66, 24, C.PALE_STEEL)
	c.line(66, 24, 69, 21, C.PALE_STEEL)
	c.line(69, 21, 67, 18, C.PALE_STEEL)
	return c

static func seedling() -> Canvas:
	var c: Canvas = Canvas.new(48, 62)
	c.box(9, 30, 30, 30, C.INK, C.CONCRETE, C.PALE_STEEL, C.STONE)
	c.rect(10, 36, 28, 17, C.DOCUMENT)
	c.rect(10, 36, 28, 3, C.EMBER)
	c.rect(32, 36, 6, 17, C.PAPER_MID)
	c.rect(15, 43, 12, 1, C.ASH)
	c.rect(15, 46, 8, 1, C.ASH)
	for y: int in [33, 56]:
		c.rect(10, y, 28, 1, C.STONE)
	c.disc(24, 30, 14.5, 4.5, C.INK)
	c.disc(24, 30, 13, 3.5, C.BARK)
	c.disc(21, 29, 6, 1.6, C.WALNUT)
	c.line(24, 29, 23, 15, C.MOSS)
	c.line(25, 29, 24, 15, C.LEAF)
	for leaf: Array in [[23, 21, 10, 17], [24, 21, 37, 16], [23, 16, 15, 6], [24, 16, 33, 5]]:
		var from: Vector2 = Vector2(leaf[0], leaf[1])
		var to: Vector2 = Vector2(leaf[2], leaf[3])
		var side: Vector2 = (to - from).orthogonal().normalized() * 3.4
		c.poly(PackedVector2Array([from, from.lerp(to, 0.5) + side, to, from.lerp(to, 0.5) - side]), C.LEAF)
		c.line(int(from.x), int(from.y), int(to.x), int(to.y), C.GRASS)
	return c

static func _tilted(c: Canvas, turn: float) -> Canvas:
	var reach: int = ceili(Vector2(c.w, c.h).length())
	var out: Canvas = Canvas.new(reach, reach)
	for y: int in range(reach):
		for x: int in range(reach):
			var p: Vector2 = Vector2(x + 0.5 - reach * 0.5, y + 0.5 - reach * 0.5).rotated(-turn) + Vector2(c.w, c.h) * 0.5
			out.put(x, y, c.at(floori(p.x), floori(p.y)))
	return out

static func photograph_small() -> Canvas:
	var c: Canvas = Canvas.new(64, 48)
	c.box(0, 0, 64, 48, C.INK, C.DOCUMENT, C.CLINIC_WHITE, C.ASH)
	c.rect(5, 5, 54, 34, C.ICE)
	c.rect(5, 17, 54, 12, C.COLD_BLUE)
	c.rect(5, 29, 54, 10, C.SAWN)
	c.rect(19, 12, 8, 24, C.STONE)
	c.disc(23, 11, 3, 3, C.PINE)
	c.rect(36, 14, 6, 22, C.PAPER_MID)
	c.disc(39, 13, 3, 3, C.PINE)
	c.rect(29, 25, 5, 11, C.TIMBER)
	c.disc(31, 23, 2.4, 2.4, C.BARK)
	return _tilted(c, -0.16)

static func leaflet_small() -> Canvas:
	var c: Canvas = Canvas.new(58, 44)
	c.box(0, 0, 58, 44, C.INK, C.DOCUMENT, C.CLINIC_WHITE, C.ASH)
	c.rect(29, 1, 1, 42, C.PALE_STEEL)
	c.rect(5, 5, 20, 18, C.RUST)
	c.rect(9, 12, 12, 5, C.INK)
	for y: int in range(6, 38, 4):
		c.rect(34, y, 18 if y % 12 else 11, 1, C.ASH)
	for y: int in [28, 32, 36]:
		c.rect(5, y, 19, 1, C.ASH)
	return _tilted(c, 0.1)

## all three of them on the jetty, and the jeep, new. it is the only place they look at anybody.
static func photograph() -> Canvas:
	var c: Canvas = Canvas.new(250, 186)
	c.box(0, 0, 250, 186, C.INK, C.DOCUMENT, C.CLINIC_WHITE, C.ASH)
	var view: Rect2i = Rect2i(12, 12, 226, 148)
	var haze: FastNoiseLite = Brush.noise(66, 50.0)
	for y: int in range(view.position.y, view.end.y):
		for x: int in range(view.position.x, view.end.x):
			var tone: int = C.FROST if y < 34 or haze.get_noise_2d(x, y * 3) > 0.1 else C.ICE
			if y >= 52:
				tone = C.GREY_GREEN if y < 58 else (C.SKY if haze.get_noise_2d(x * 0.6, y * 7) > 0.12 else C.COLD_BLUE)
			if y > 116:
				tone = C.SAWN if (y - 117) % 9 else C.TIMBER
				if haze.get_noise_2d(x * 0.5, y * 9) > 0.2 and tone == C.SAWN:
					tone = C.PINE
			c.put(x, y, tone)
	var father: People.Build = People.father()
	father.eyes = true
	var mother: People.Build = People.mother()
	mother.eyes = true
	var small: People.Build = People.jack(9, false)
	small.top = PackedByteArray([C.EMBER_DARK, C.EMBER, C.RUST, C.DUSK])
	small.trim = PackedByteArray()
	var hold: Callable = func(clay: RefCounted, chest: Vector3) -> void:
		Toy.add(clay, Transform3D(Basis(Vector3.UP, 0.9), chest + Vector3(0, -5.2, 5.6)), 0.52)
	c.blit(People.draw(father, People.idle(father, 0.0), 0.16, Callable(), 2.1), 34, 14)
	c.blit(People.draw(mother, People.idle(mother, 0.0), -0.16, Callable(), 2.1), 118, 14)
	var held: People.Pose = People.carry(small, 0.0, false)
	held.nod = 0.42
	c.blit(People.draw(small, held, 0.0, hold, 1.5), 90, 56)
	for spot: Rect2i in [Rect2i(12, 12, 46, 18), Rect2i(192, 140, 46, 20)]:
		c.dither(spot.position.x, spot.position.y, spot.size.x, spot.size.y, C.PAPER_LIGHT, 0.35)
	c.line(196, 12, 237, 46, C.CLINIC_WHITE)
	c.line(196, 13, 237, 47, C.ASH)
	return c

## the paper that came with it. there is a man and a child on the front, and they are having a nice time.
static func leaflet() -> Canvas:
	var c: Canvas = Canvas.new(312, 200)
	c.box(0, 0, 312, 200, C.INK, C.DOCUMENT, C.CLINIC_WHITE, C.ASH)
	_advert(c, 10, 10)
	_underside(c, 122, 12)
	for x: int in [110, 211]:
		c.rect(x, 1, 1, 198, C.PALE_STEEL)
		c.rect(x + 1, 1, 1, 198, C.CLINIC_WHITE)
	c.rect(1, 100, 310, 1, C.PALE_STEEL)
	c.rect(1, 101, 310, 1, C.CLINIC_WHITE)
	c.dither(236, 160, 75, 39, C.PAPER_MID, 0.3)
	return c

static func _advert(c: Canvas, x: int, y: int) -> void:
	c.box(x, y, 92, 116, C.INK, C.HEARTH, C.HEARTH, C.LAMPLIGHT)
	var print_of: Canvas = Canvas.new(92, 116)
	var man: People.Build = People.father()
	man.hair = "short"
	man.eyes = true
	var boy: People.Build = People.jack(9, false)
	var bend: People.Pose = People.sit(man, 0.0)
	print_of.blit(People.draw(man, bend, 0.5, Callable(), 2.1), -20, -32)
	print_of.blit(People.draw(boy, People.sit(boy, 0.0), -0.5, Callable(), 2.1), 16, -28)
	print_of.blit(Toy.large(62, 56, 0.7, 0.6, 3.0), 16, 58)
	for py: int in range(print_of.h):
		for px: int in range(print_of.w):
			var tone: int = print_of.at(px, py)
			if tone == C.NONE:
				continue
			# two inks, that was all it was worth
			var dark: bool = tone in [C.INK, C.NIGHT, C.BARK, C.SLATE_DARK, C.WALNUT, C.SLATE, C.EMBER_DARK]
			var mid: bool = tone in [C.STONE, C.TIMBER, C.EMBER, C.RUST, C.DUSK]
			c.put(x + px, y + py, C.INK if dark else (C.RUST if mid else C.PAPER_LIGHT))
	c.rect(x, y + 122, 60, 5, C.INK)
	for i: int in range(6):
		c.rect(x, y + 134 + i * 7, [88, 80, 86, 72, 84, 40][i], 2, C.ASH)

static func _underside(c: Canvas, x: int, y: int) -> void:
	var ink: int = C.INK
	c.frame(x + 14, y + 14, 150, 66, ink)
	c.frame(x + 15, y + 15, 148, 64, ink)
	for wheel: Vector2i in [Vector2i(26, 2), Vector2i(122, 2), Vector2i(26, 81), Vector2i(122, 81)]:
		c.frame(x + wheel.x, y + wheel.y, 28, 12, ink)
		for i: int in range(4, 28, 5):
			c.rect(x + wheel.x + i, y + wheel.y, 1, 12, ink)
	c.frame(x + 34, y + 28, 62, 38, ink)
	for i: int in range(2):
		c.frame(x + 40, y + 32 + i * 16, 48, 13, ink)
		c.rect(x + 88, y + 36 + i * 16, 3, 5, ink)
		c.rect(x + 36, y + 34 + i * 16, 2, 9, C.RUST)
	c.disc(x + 130, y + 47, 13, 13, ink)
	c.disc(x + 130, y + 47, 12, 12, C.DOCUMENT)
	c.disc(x + 130, y + 47, 3, 3, C.RUST)
	c.line(x + 96, y + 36, x + 112, y + 28, C.RUST)
	c.line(x + 112, y + 28, x + 128, y + 45, C.RUST)
	for arrow: Vector2i in [Vector2i(64, 92), Vector2i(130, 92)]:
		c.rect(x + arrow.x, y + arrow.y - 18, 2, 20, C.RUST)
		c.poly(PackedVector2Array([Vector2(x + arrow.x - 4, y + arrow.y - 16), Vector2(x + arrow.x + 6, y + arrow.y - 16), Vector2(x + arrow.x + 1, y + arrow.y - 23)]), C.RUST)
	# up close: the clip, and the post with the wire around it
	for i: int in range(2):
		var cx: int = x + 42 + i * 92
		var cy: int = y + 134
		c.disc(cx, cy, 34, 34, ink)
		c.disc(cx, cy, 32.5, 32.5, C.CLINIC_WHITE)
		if i == 0:
			c.box(cx - 12, cy - 18, 24, 34, ink, C.PALE_STEEL, C.CLINIC_WHITE, C.ASH)
			for ring: int in range(4):
				c.disc(cx, cy, 9 - ring * 2, 9 - ring * 2, ink if ring % 2 == 0 else C.FROST)
		else:
			c.box(cx - 5, cy - 20, 10, 42, ink, C.HEARTH, C.CLINIC_WHITE, C.LAMPLIGHT)
			for ring: int in range(5):
				c.line(cx - 9, cy - 8 + ring * 4, cx + 9, cy - 11 + ring * 4, C.RUST)
				c.line(cx - 9, cy - 7 + ring * 4, cx + 9, cy - 10 + ring * 4, C.RUST)
			c.line(cx + 9, cy + 5, cx + 28, cy + 14, C.RUST)
