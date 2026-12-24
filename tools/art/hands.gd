extends RefCounted
## hands from above. x is right, y is up the picture, z towards the viewer.

const Canvas = preload("canvas.gd")
const Clay = preload("clay.gd")
const C = Canvas

const SKIN: PackedByteArray = [C.WALNUT, C.TIMBER, C.PINE, C.SAWN]
const PALE_SKIN: PackedByteArray = [C.TIMBER, C.PINE, C.SAWN, C.PAPER_MID]
const JUMPER: PackedByteArray = [C.BARK, C.WALNUT, C.TIMBER, C.PINE]
const JACKET: PackedByteArray = [C.FOREST_DEEP, C.FOREST, C.MOSS, C.LEAF]
const SHIRT: PackedByteArray = [C.SLATE_DARK, C.SLATE, C.STONE, C.CONCRETE]
const METAL: PackedByteArray = [C.STONE, C.ASH, C.PALE_STEEL, C.CLINIC_WHITE]

## a sleeve from the wrist outwards. the jumper has its stripes here too, or sleeve and hand run into one.
static func _sleeve(clay: Clay, wrist: Vector3, out: Vector3, narrow: float, wide: float, colours: PackedByteArray, part: int) -> void:
	clay.limb(wrist, out, narrow, wide, clay.ramp(colours[0], colours[1], colours[2], colours[3]), part)
	if colours != JUMPER:
		return
	var pale: int = clay.ramp(C.TIMBER, C.SAWN, C.PAPER_MID, C.PAPER_LIGHT)
	var long: float = wrist.distance_to(out)
	var at: float = 0.0
	while at < long:
		var from: float = at / long
		var to: float = minf(1.0, (at + 1.3) / long)
		clay.limb(wrist.lerp(out, from), wrist.lerp(out, to), lerpf(narrow, wide, from) + 0.12, lerpf(narrow, wide, to) + 0.12, pale, part)
		at += 11.0

## his right hand reaching in from the lower right, with thumb and finger together.
static func reaching(holding: String = "", sleeve: PackedByteArray = JUMPER) -> Canvas:
	var clay: Clay = Clay.new()
	clay.zoom = 3.4
	var skin: int = clay.ramp(SKIN[0], SKIN[1], SKIN[2], SKIN[3])
	var palm: Vector3 = Vector3(3, 11, 0)
	_sleeve(clay, Vector3(8, 5, -0.5), Vector3(40, -30, -3), 4.2, 6.4, sleeve, 1)
	clay.limb(Vector3(8, 5, -0.4), Vector3(6, 7.5, 0), 2.9, 2.9, skin, 2)
	clay.limb(palm + Vector3(-1.4, 0.6, 0), palm + Vector3(2.2, -1.8, 0), 3.3, 3.2, skin, 2)
	var fingers: Array = [
		[Vector3(-0.8, 13.6, 1.4), Vector3(-4.6, 17.8, 3.0), Vector3(-7.4, 19.8, 2.0), 1.35, 3],
		[Vector3(1.8, 14.2, 0.8), Vector3(-0.4, 18.2, 1.4), Vector3(-3.6, 17.0, 0.4), 1.35, 4],
		[Vector3(4.2, 13.6, 0.2), Vector3(3.2, 17.2, 0.6), Vector3(0.6, 16.2, -0.4), 1.3, 5],
		[Vector3(6.0, 12.2, -0.4), Vector3(6.0, 15.2, -0.2), Vector3(4.0, 15.0, -1.0), 1.15, 6],
		[Vector3(-0.2, 9.6, 0.8), Vector3(-4.8, 13.4, 2.0), Vector3(-7.6, 17.6, 1.0), 1.45, 7],
	]
	match holding:
		"coin":
			var brass: int = clay.ramp(C.INK, C.SAWDUST, C.BRASS, C.HEARTH)
			for i: int in range(3):
				clay.ball(Vector3(-8.2, 20.4, -0.6 + i * 0.3), 3.3, brass, 9)
		"fork":
			var steel: int = clay.ramp(METAL[0], METAL[1], METAL[2], METAL[3])
			clay.limb(Vector3(4, 10, 2.4), Vector3(-14, 25.4, 0.6), 0.62, 0.62, steel, 9)
			clay.limb(Vector3(-14, 25.4, 0.6), Vector3(-15.6, 26.8, 0.4), 1.3, 1.5, steel, 9)
			for tine: int in range(3):
				var side: Vector3 = Vector3(0.65, 0.76, 0) * (tine - 1) * 1.35
				clay.limb(Vector3(-15.6, 26.8, 0.4) + side, Vector3(-19.4, 30.0, -0.4) + side, 0.42, 0.34, steel, 9)
		"pen":
			var blue: int = clay.ramp(C.POND, C.WATER, C.COLD_BLUE, C.SKY)
			clay.limb(Vector3(7, 12, 5.0), Vector3(-9.4, 20.6, 1.2), 1.0, 0.9, blue, 9)
			clay.limb(Vector3(-9.4, 20.6, 1.2), Vector3(-11.4, 21.7, 0.6), 0.8, 0.25, clay.ramp(METAL[0], METAL[1], METAL[2], METAL[3]), 10)
			for blade: int in range(3):
				var out: Vector3 = Vector3(cos(blade * TAU / 3.0), sin(blade * TAU / 3.0), 0.0) * 3.0
				clay.limb(Vector3(8, 11.4, 5.6), Vector3(8, 11.4, 5.6) + out, 0.9, 0.7, blue, 11 + blade)
		_:
			fingers[0][2] = Vector3(-6.2, 20.8, 1.6)
			fingers[4][2] = Vector3(-6.0, 17.4, 1.0)
	for finger: Array in fingers:
		clay.limb(finger[0], finger[1], finger[3] * 1.05, finger[3], skin, finger[4])
		clay.limb(finger[1], finger[2], finger[3], finger[3] * 0.86, skin, finger[4])
	clay.shift(Vector3(-11 if holding == "fork" else -16, 32, 0))
	return clay.shoot(210, 230 if holding == "fork" else 196, 0.0, 0.0)

## his left, lying flat.
static func resting(zoom: float = 4.6, sleeve: PackedByteArray = JACKET) -> Canvas:
	var clay: Clay = Clay.new()
	clay.zoom = zoom
	var skin: int = clay.ramp(SKIN[0], SKIN[1], SKIN[2], SKIN[3])
	_sleeve(clay, Vector3(6, 6, -0.4), Vector3(27, -33, -2), 4.8, 8.4, sleeve, 1)
	clay.limb(Vector3(6, 6, -0.4), Vector3(4, 10, 0), 2.8, 2.8, skin, 2)
	clay.limb(Vector3(2.4, 13.4, 0), Vector3(4.6, 12.2, 0), 3.4, 3.2, skin, 2)
	for i: int in range(4):
		var from: Vector3 = Vector3(-0.2 + i * 1.9, 15.8 - i * 0.7, 0.4)
		var way: Vector3 = Vector3(-0.62 + i * 0.13, 1.0, 0).normalized()
		var long: float = [5.4, 6.4, 5.8, 4.4][i]
		clay.limb(from, from + way * long * 0.55 + Vector3(0, 0, 0.7), 1.3, 1.22, skin, 3 + i)
		clay.limb(from + way * long * 0.55 + Vector3(0, 0, 0.7), from + way * long, 1.22, 1.02, skin, 3 + i)
	clay.limb(Vector3(0.4, 11.6, 0.6), Vector3(-4.2, 13.6, 0.6), 1.4, 1.15, skin, 8)
	clay.shift(Vector3(-4, 16.5, 0))
	return clay.shoot(int(28.3 * zoom), int(41.3 * zoom), 0.0, 0.0)

## the father's left. the arm belongs behind his paper and the fingers in front of it.
static func gripping(arm: bool) -> Canvas:
	var clay: Clay = Clay.new()
	clay.zoom = 2.6
	var skin: int = clay.ramp(PALE_SKIN[0], PALE_SKIN[1], PALE_SKIN[2], PALE_SKIN[3])
	var cloth: int = clay.ramp(SHIRT[0], SHIRT[1], SHIRT[2], SHIRT[3])
	if arm:
		clay.limb(Vector3(-1, 40, -4), Vector3(-6, 16, -2), 5.6, 4.6, cloth, 1)
		clay.limb(Vector3(-6, 15, -2), Vector3(-4, 9, -2), 3.4, 4.2, skin, 2)
	else:
		for i: int in range(4):
			clay.limb(Vector3(-4.6, 13.6 - i * 2.9, 0), Vector3(1.4 - absf(i - 1.4) * 0.5, 13.2 - i * 2.9, 1.0), 1.7, 1.45, skin, 3 + i)
	return clay.shoot(70, 84, 0.0, 0.0)

## a hammer in his right hand, raised and then down. what it hits is at STRIKE in both pictures.
const HAMMER_CELL: Vector2i = Vector2i(280, 206)
const STRIKE: Vector2i = Vector2i(24, 118)

static func hammering() -> Canvas:
	var out: Canvas = Canvas.new(HAMMER_CELL.x * 2, HAMMER_CELL.y)
	out.blit(_hammer(-0.5), 0, 0)
	out.blit(_hammer(0.0), HAMMER_CELL.x, 0)
	return out

static func _hammer(raised: float) -> Canvas:
	var clay: Clay = Clay.new()
	clay.zoom = 3.4
	var skin: int = clay.ramp(SKIN[0], SKIN[1], SKIN[2], SKIN[3])
	var iron: int = clay.ramp(C.SLATE_DARK, C.STONE, C.CONCRETE, C.PALE_STEEL)
	var wood: int = clay.ramp(C.WALNUT, C.PINE, C.SAWN, C.PAPER_MID)
	var wrist: Vector3 = Vector3(31, 5, 0)
	var swing: Transform3D = Transform3D(Basis(Vector3.BACK, raised), Vector3.ZERO)
	var at: Callable = func(x: float, y: float, z: float) -> Vector3: return wrist + swing * (Vector3(x, y, z) - wrist)
	clay.slab(Transform3D(swing.basis, at.call(0, 4.6, 0)), Vector3(1.9, 4.6, 1.8), iron, 1)
	clay.limb(at.call(1.5, 6.0, 0), at.call(29, 6.0, 0), 0.95, 1.15, wood, 2)
	clay.limb(at.call(22.5, 5.6, -1.6), at.call(28, 4.8, -1.6), 3.0, 2.8, skin, 3)
	for i: int in range(4):
		clay.limb(at.call(19.4 + i * 2.3, 8.0 - i * 0.2, 0.8), at.call(19.8 + i * 2.2, 3.9, 1.5), 1.35, 1.2, skin, 4 + i)
	clay.limb(at.call(20.0, 8.2, 0.2), at.call(16.0, 7.0, 1.0), 1.3, 1.05, skin, 8)
	clay.limb(at.call(28, 4.6, -1.4), Vector3(34, 1.5, -1.4), 2.4, 2.4, skin, 3)
	_sleeve(clay, Vector3(33, 2.0, -1.4), Vector3(74, -30, -2), 3.8, 7.0, JUMPER, 9)
	clay.shift(Vector3((STRIKE.x - HAMMER_CELL.x * 0.5) / 3.4, (HAMMER_CELL.y - 2 - STRIKE.y) / 3.4, 0))
	return clay.shoot(HAMMER_CELL.x, HAMMER_CELL.y, 0.0, 0.0)

## an old cup, tipped.
static func pouring() -> Canvas:
	var clay: Clay = Clay.new()
	clay.zoom = 3.4
	var skin: int = clay.ramp(SKIN[0], SKIN[1], SKIN[2], SKIN[3])
	var enamel: int = clay.ramp(C.SLATE_DARK, C.WATER, C.COLD_BLUE, C.SKY)
	var tip: Basis = Basis(Vector3.BACK, 1.15)
	var middle: Vector3 = Vector3(-7, 17, 0)
	for i: int in range(24):
		clay.ball(middle + tip * Vector3(0, lerpf(-4.6, 4.6, i / 23.0), 0), 4.6, enamel, 1)
	for i: int in range(16):
		var a: float = i * TAU / 16.0
		clay.ball(middle + tip * Vector3(cos(a) * 4.4, 6.0, sin(a) * 4.4), 0.7, clay.ramp(C.STONE, C.ASH, C.FROST, C.CLINIC_WHITE), 2)
	for i: int in range(4):
		clay.limb(middle + tip * Vector3(4.8 - i * 0.2, 2.4 - i * 2.1, 1.0), middle + tip * Vector3(0.4, 2.0 - i * 2.1, 5.0), 1.35, 1.15, skin, 3 + i)
	clay.limb(middle + tip * Vector3(6.4, 1.0, 0), middle + tip * Vector3(6.6, -4.4, 0), 2.6, 2.8, skin, 7)
	clay.limb(middle + tip * Vector3(6.6, -4.4, 0), Vector3(12, 12, -1), 2.3, 2.4, skin, 7)
	_sleeve(clay, Vector3(11, 12.6, -1), Vector3(36, -8, -2), 3.8, 5.8, JUMPER, 8)
	return clay.shoot(170, 110, 0.0, 0.0)

## the edge of a board, fingers in front and the arm behind it.
static func holding() -> Canvas:
	var clay: Clay = Clay.new()
	clay.zoom = 2.6
	var skin: int = clay.ramp(SKIN[0], SKIN[1], SKIN[2], SKIN[3])
	_sleeve(clay, Vector3(-5, 13, -2), Vector3(-10, -6, -3), 3.0, 3.8, JUMPER, 1)
	clay.limb(Vector3(-4.8, 17, -2), Vector3(-5, 13, -2), 2.6, 2.4, skin, 2)
	for i: int in range(4):
		clay.limb(Vector3(-4.4, 20.6 - i * 2.4, 0), Vector3(1.0 - absf(i - 1.4) * 0.5, 20.8 - i * 2.4, 0.8), 1.4, 1.15, skin, 3 + i)
	return clay.shoot(46, 64, 0.0, 0.0)
