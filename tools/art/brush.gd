extends RefCounted
## surfaces: boards, tiles, wallpaper, grass, water edges. every random choice is seeded by its caller,
## so the same code always draws the same picture.

const Canvas = preload("canvas.gd")

static func dice(seed_value: int) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng

## floorboards running away from the viewer. tones are seam, dark, base, light.
static func boards(c: Canvas, x: int, y: int, w: int, h: int, tones: Array, width: int, rng: RandomNumberGenerator) -> void:
	var bx: int = x
	while bx < x + w:
		var bw: int = mini(width + rng.randi_range(-1, 1), x + w - bx)
		var joint: int = y + rng.randi_range(8, 46)
		var tone: int = tones[2]
		c.rect(bx, y, bw, h, tone)
		while joint < y + h:
			tone = tones[[2, 2, 1, 2, 3][rng.randi_range(0, 4)]]
			c.rect(bx, joint, bw, y + h - joint, tone)
			c.rect(bx, joint, bw, 1, tones[0])
			c.put(bx + 2, joint + 2, tones[0])
			c.put(bx + bw - 3, joint + 2, tones[0])
			joint += rng.randi_range(34, 62)
		for _i: int in range(maxi(1, h / 22)):
			var gy: int = y + rng.randi_range(2, h - 12)
			c.rect(bx + rng.randi_range(2, maxi(2, bw - 3)), gy, 1, rng.randi_range(4, 11), tones[1])
		c.rect(bx, y, 1, h, tones[0])
		bx += bw

## two-colour tiles with a dark joint. a few are cracked or worn pale.
static func tiles(c: Canvas, x: int, y: int, w: int, h: int, tw: int, th: int, a: PackedByteArray, b: PackedByteArray, joint: int, rng: RandomNumberGenerator) -> void:
	for ty: int in range(ceili(h / float(th))):
		for tx: int in range(ceili(w / float(tw))):
			var tone: PackedByteArray = a if (tx + ty) % 2 == 0 else b
			var px: int = x + tx * tw
			var py: int = y + ty * th
			var rw: int = mini(tw, x + w - px)
			var rh: int = mini(th, y + h - py)
			c.rect(px, py, rw, rh, tone[0])
			c.rect(px, py, rw, 1, joint)
			c.rect(px, py, 1, rh, joint)
			c.rect(px + 1, py + 1, maxi(0, rw - 2), 1, tone[1])
			match rng.randi_range(0, 11):
				0:
					c.line(px + 3, py + 2, px + rng.randi_range(5, 9), py + rh - 3, joint)
				1, 2:
					c.rect(px + rng.randi_range(3, 6), py + rng.randi_range(3, 5), rng.randi_range(3, 6), 2, tone[1])

static func wallpaper(c: Canvas, x: int, y: int, w: int, h: int, base: int, stripe: int, motif: int) -> void:
	c.rect(x, y, w, h, base)
	for i: int in range(0, w, 12):
		c.rect(x + i, y, 1, h, stripe)
		c.rect(x + i + 2, y, 1, h, stripe)
		if i + 9 > w:
			continue
		for my: int in range(6 + (i / 12) % 2 * 6, h - 3, 12):
			c.put(x + i + 7, y + my, motif)
			c.put(x + i + 6, y + my + 1, motif)
			c.put(x + i + 8, y + my + 1, motif)
			c.put(x + i + 7, y + my + 2, motif)

## overlapping boards on the outside of a building.
static func cladding(c: Canvas, x: int, y: int, w: int, h: int, tones: Array, rise: int, rng: RandomNumberGenerator) -> void:
	c.rect(x, y, w, h, tones[2])
	for by: int in range(0, h, rise):
		c.rect(x, y + by, w, 1, tones[0])
		c.rect(x, y + by + 1, w, 1, tones[3])
		var jx: int = rng.randi_range(12, 60)
		while jx < w:
			c.rect(x + jx, y + by, 1, mini(rise, h - by), tones[0])
			if rng.randf() < 0.4:
				c.rect(x + jx + 1, y + by + 2, mini(rng.randi_range(8, 24), w - jx - 1), mini(rise, h - by) - 2, tones[1])
			jx += rng.randi_range(36, 80)

## value noise, 0 to 1, for patches of ground and foliage.
static func noise(seed_value: int, period: float) -> FastNoiseLite:
	var n: FastNoiseLite = FastNoiseLite.new()
	n.seed = seed_value
	n.noise_type = FastNoiseLite.TYPE_VALUE_CUBIC
	n.frequency = 1.0 / period
	n.fractal_octaves = 3
	return n

const TUFTS: Array = [
	["..a..", "a.a.a", "aba.a", ".bab."],
	["a...", "a.a.", ".ab."],
	["..a", "a.a", "bab"],
	["a.", "ba"],
]

## grass, mud or snow in flat patches with small marks along them, so it reads as ground and not as static.
static func ground(c: Canvas, x: int, y: int, w: int, h: int, tones: Array, seed_value: int, tuft_every: int = 170) -> void:
	var n: FastNoiseLite = noise(seed_value, 34.0)
	for py: int in range(y, y + h):
		for px: int in range(x, x + w):
			var v: float = n.get_noise_2d(px, py * 2.1) * 0.5 + 0.5
			c.put(px, py, tones[1] if v < 0.36 else (tones[3] if v > 0.68 else tones[2]))
	var rng: RandomNumberGenerator = dice(seed_value)
	for _i: int in range(w * h / tuft_every):
		var tx: int = x + rng.randi_range(0, w - 5)
		var ty: int = y + rng.randi_range(0, h - 5)
		var here: int = c.at(tx + 2, ty + 2)
		var bright: int = tones[3] if here != tones[3] else tones[2]
		c.stamp(tx, ty, TUFTS[rng.randi_range(0, TUFTS.size() - 1)], {"a": bright, "b": tones[0] if here == tones[1] else tones[1]})

## a soft-edged stain. used for wear, damp and shadow in corners.
static func stain(c: Canvas, cx: float, cy: float, rx: float, ry: float, to: Dictionary, seed_value: int) -> void:
	var n: FastNoiseLite = noise(seed_value, 9.0)
	for py: int in range(floori(cy - ry), ceili(cy + ry)):
		for px: int in range(floori(cx - rx), ceili(cx + rx)):
			var d: float = Vector2((px - cx) / rx, (py - cy) / ry).length()
			if d + n.get_noise_2d(px, py) * 0.5 < 0.8 and to.has(c.at(px, py)):
				c.put(px, py, to[c.at(px, py)])
