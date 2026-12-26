extends RefCounted
## marigolds in food tins, close enough to count the petals.

const Canvas = preload("canvas.gd")
const Brush = preload("brush.gd")
const C = Canvas

## base is the bottom of the tin, x its middle.
static func tin(c: Canvas, x: int, base: int, wide: int, tall: int, label: int) -> void:
	var left: int = x - wide / 2
	var rim: float = wide * 0.085
	c.disc(x, base - rim, wide * 0.5 + 1, rim + 1.5, C.INK)
	c.rect(left - 1, base - tall, wide + 2, tall - int(rim), C.INK)
	for dx: int in range(wide):
		var u: float = (dx + 0.5) / wide
		var metal: int = C.PALE_STEEL if u < 0.12 else (C.FROST if u < 0.3 else (C.PALE_STEEL if u < 0.55 else (C.ASH if u < 0.8 else C.CONCRETE)))
		var drop: int = int(sqrt(maxf(0.0, 1.0 - pow(u * 2.0 - 1.0, 2.0))) * rim)
		c.rect(left + dx, base - tall, 1, tall - int(rim) + drop, metal)
		var dark: int = {C.EMBER: C.EMBER_DARK, C.COLD_BLUE: C.WATER}[label]
		var bright: int = {C.EMBER: C.RUST, C.COLD_BLUE: C.SKY}[label]
		c.rect(left + dx, base - int(tall * 0.72) + drop, 1, int(tall * 0.42), bright if u > 0.14 and u < 0.34 else (dark if u > 0.74 else label))
	c.disc(x, base - tall, wide * 0.5 + 1, rim + 1, C.INK)
	c.disc(x, base - tall, wide * 0.5, rim, C.FROST)
	c.disc(x, base - tall, wide * 0.5 - maxf(1.0, wide * 0.03), rim * 0.78, C.WALNUT)
	c.disc(x, base - tall + rim * 0.25, wide * 0.44, rim * 0.5, C.TIMBER)

static func bloom(c: Canvas, root: Vector2, tall: float, size: float, seed_value: int) -> void:
	var rng: RandomNumberGenerator = Brush.dice(seed_value)
	var heads: Array[Vector2] = []
	for i: int in range(5):
		var head: Vector2 = root + Vector2((i - 2) * 9.0 * size + rng.randf_range(-2, 2), -tall * rng.randf_range(0.62, 1.0))
		heads.append(head)
		_stem(c, root + Vector2(i - 2, 0), head, C.LEAF, size, rng)
	for head: Vector2 in heads:
		flower(c, head, 8.0 * size, [C.RUST, C.DUSK, C.LAMPLIGHT, C.HEARTH], rng)

static func _stem(c: Canvas, from: Vector2, to: Vector2, tone: int, size: float, rng: RandomNumberGenerator) -> void:
	var steps: int = int(from.distance_to(to)) + 1
	for i: int in range(steps):
		var t: float = float(i) / steps
		var p: Vector2 = from.lerp(to, t) + Vector2(sin(t * 3.0) * 2.0 * size, 0)
		c.rect(int(p.x), int(p.y), maxi(1, int(1.6 * size)), 1, tone)
		if i % maxi(3, int(9 * size)) == 2 and t < 0.85:
			for side: int in [-1, 1]:
				for leaf: int in range(int(8 * size)):
					c.put(int(p.x + side * leaf), int(p.y - leaf * 0.7 + leaf * leaf * 0.09), tone if (leaf + i) % 3 else {C.LEAF: C.GRASS}.get(tone, C.TIMBER))
					if leaf % 2 and size > 0.9:
						c.rect(int(p.x + side * leaf), int(p.y - leaf * 0.7 + leaf * leaf * 0.09) - 2, 1, 5, tone)

## rows of petals, the outer ones in the shade.
static func flower(c: Canvas, at: Vector2, r: float, tones: PackedByteArray, rng: RandomNumberGenerator) -> void:
	c.disc(at.x, at.y + r * 0.7, r * 0.5, r * 0.5, C.MOSS if tones[0] == C.RUST else C.BARK)
	for row: int in range(4):
		var out: float = r * (1.0 - row * 0.26)
		var many: int = maxi(5, int(out * 2.2))
		for i: int in range(many):
			var a: float = i * TAU / many + row * 0.4 + rng.randf_range(-0.1, 0.1)
			var p: Vector2 = at + Vector2(cos(a), sin(a) * 0.78) * out * 0.78 - Vector2(0, row * r * 0.09)
			c.disc(p.x, p.y, maxf(1.0, r * 0.26), maxf(0.8, r * 0.2), tones[clampi(row + (1 if p.y < at.y and row < 3 else 0) - (1 if p.y > at.y + r * 0.3 else 0), 0, 3)])

## what one dry summer leaves. the roots stop where the tin would hide them.
static func dead(wide: int, tall: int) -> Canvas:
	var c: Canvas = Canvas.new(wide, tall)
	var rng: RandomNumberGenerator = Brush.dice(127)
	var size: float = tall / 80.0
	var root: Vector2 = Vector2(wide * 0.5, tall * 0.82)
	for i: int in range(7):
		var out: float = (i - 3) / 3.0
		var up: Vector2 = root + Vector2(out * wide * 0.2, -tall * (0.62 - absf(out) * 0.12))
		var end: Vector2 = up + Vector2(signf(out + 0.01) * wide * 0.14, tall * rng.randf_range(0.1, 0.26))
		var last: Vector2 = root
		for step: int in range(41):
			var t: float = step / 40.0
			var p: Vector2 = root.lerp(up, t).lerp(up.lerp(end, t), t)
			c.line(int(last.x), int(last.y), int(p.x), int(p.y), C.TIMBER if i % 2 else C.WALNUT)
			if size > 0.7:
				c.line(int(last.x) + 1, int(last.y), int(p.x) + 1, int(p.y), C.PINE if i % 2 else C.TIMBER)
			last = p
			if step % 9 == 6:
				for leaf: int in range(int(7 * size)):
					c.put(int(p.x) + leaf * (1 if i % 2 else -1), int(p.y) + leaf * 3 / 4, C.PINE if leaf % 3 else C.SAWN)
		flower(c, end, 6.4 * size, [C.INK, C.BARK, C.WALNUT, C.TIMBER], rng)
	for i: int in range(9):
		c.line(int(root.x), int(root.y), int(root.x) + (i - 4) * int(3 * size), int(tall * rng.randf_range(0.88, 1.0)), C.PINE if i % 2 else C.SAWN)
	return c

## the only green in the year. first two leaves, then four.
static func sprouts() -> Canvas:
	var c: Canvas = Canvas.new(40 * 2, 30)
	for i: int in range(2):
		var x: int = i * 40 + 20
		var tall: int = 8 + i * 11
		c.rect(x, 30 - tall, 2, tall, C.GRASS)
		c.rect(x, 30 - tall, 1, tall, C.NEW_GROWTH)
		for side: int in [-1, 1]:
			c.disc(x + 0.5 + side * (5 + i * 2), 30 - tall - 2, 5 + i * 1.5, 2.4, C.GRASS)
			c.disc(x + 0.5 + side * (5 + i * 2), 30 - tall - 3, 4 + i * 1.5, 1.5, C.NEW_GROWTH)
			if i:
				c.disc(x + 0.5 + side * 5, 30 - tall + 8, 4, 1.8, C.GRASS)
				c.disc(x + 0.5 + side * 5, 30 - tall + 7, 3, 1.0, C.NEW_GROWTH)
	return c

static func against_the_light(c: Canvas, x: int, base: int, which: int, size: float = 1.0) -> void:
	var rng: RandomNumberGenerator = Brush.dice(86 + which)
	var half: int = int(17 * size)
	c.box(x - half, base - half * 2, half * 2, half * 2, C.INK, C.BARK, C.EMBER, C.INK)
	for y: int in [base - int(28 * size), base - int(8 * size)]:
		c.rect(x - half + 1, y, half * 2 - 2, 1, C.INK)
	for i: int in range(6):
		var foot: int = x + int((i - 3) * 3 * size)
		var top: Vector2 = Vector2(x + (i - 2.5) * 11.0 * size + rng.randf_range(-3, 3) * size, base - (62 + rng.randf_range(0, 26)) * size)
		c.line(foot, base - half * 2, int(top.x), int(top.y), C.INK)
		c.line(foot + 1, base - half * 2, int(top.x) + 1, int(top.y), C.INK)
		for leaf: int in range(3):
			var along: Vector2 = Vector2(foot, base - half * 2).lerp(top, 0.3 + leaf * 0.2)
			c.disc(along.x + rng.randf_range(-5, 5) * size, along.y, 4 * size, 1.8 * size, C.INK)
		c.disc(top.x, top.y, 7.5 * size, 5.6 * size, C.INK)
		c.disc(top.x, top.y - 1, 6.0 * size, 4.0 * size, C.EMBER_DARK)
		for petal: int in range(int(5 * size)):
			c.put(int(top.x) - 4 + petal * 2, int(top.y) - 4 + (petal % 2), C.RUST)
