extends RefCounted
## the cats. size 1 is a grown cat, about 0.6 is a kitten at eight weeks. kittens keep a bigger head.

const Canvas = preload("canvas.gd")
const Clay = preload("clay.gd")

const CELL: Vector2i = Vector2i(32, 28)

const WHITE: PackedByteArray = [Canvas.STONE, Canvas.ASH, Canvas.FROST, Canvas.CLINIC_WHITE]
const GINGER: PackedByteArray = [Canvas.EMBER_DARK, Canvas.RUST, Canvas.DUSK, Canvas.LAMPLIGHT]
const DARK: PackedByteArray = [Canvas.INK, Canvas.INK, Canvas.BARK, Canvas.WALNUT]
const GREY: PackedByteArray = [Canvas.NIGHT, Canvas.SLATE_DARK, Canvas.SLATE, Canvas.STONE]
const PALE_GINGER: PackedByteArray = [Canvas.EMBER, Canvas.DUSK, Canvas.LAMPLIGHT, Canvas.HEARTH]

enum Part { BODY, HEAD, TAIL, LEG_A, LEG_B, LEG_C, LEG_D }

class Coat:
	var body: PackedByteArray = WHITE
	var belly: PackedByteArray = WHITE
	var saddle: PackedByteArray = WHITE
	var rump: PackedByteArray = WHITE
	var ear_l: PackedByteArray = WHITE
	var ear_r: PackedByteArray = WHITE
	var tail: PackedByteArray = WHITE
	var tail_tip: PackedByteArray = WHITE
	var size: float = 1.0
	var head: float = 1.0

static func coat(id: String) -> Coat:
	var c: Coat = Coat.new()
	match id:
		"cat", "kit_calico":
			c.saddle = GINGER
			c.rump = DARK
			c.ear_l = GINGER
			c.ear_r = DARK
			c.tail = GINGER
			c.tail_tip = DARK
		"kit_ginger":
			c.body = GINGER
			c.belly = PALE_GINGER
			c.saddle = GINGER
			c.rump = GINGER
			c.ear_l = GINGER
			c.ear_r = GINGER
			c.tail = GINGER
			c.tail_tip = PALE_GINGER
		"kit_grey":
			c.body = GREY
			c.belly = GREY
			c.saddle = GREY
			c.rump = GREY
			c.ear_l = GREY
			c.ear_r = GREY
			c.tail = GREY
			c.tail_tip = GREY
		"kit_patch":
			c.saddle = DARK
			c.rump = DARK
			c.ear_l = DARK
			c.ear_r = DARK
			c.tail = DARK
			c.tail_tip = WHITE
	if id != "cat":
		c.size = 0.6
		c.head = 1.28
	return c

static func draw(id: String, pose: String, phase: float, yaw: float, zoom: float = 1.0) -> Canvas:
	var c: Coat = coat(id)
	var clay: Clay = Clay.new()
	clay.zoom = zoom
	add(clay, c, pose, phase, Transform3D.IDENTITY)
	return clay.shoot(int(CELL.x * zoom), int(CELL.y * zoom), yaw)

## puts a cat into an existing piece of clay, so jack can carry one.
static func add(clay: Clay, c: Coat, pose: String, phase: float, place: Transform3D) -> void:
	var body: int = _ramp(clay, c.body)
	var belly: int = _ramp(clay, c.belly)
	var saddle: int = _ramp(clay, c.saddle)
	var rump: int = _ramp(clay, c.rump)
	var a: float = phase * TAU
	var s: float = c.size
	var at: Callable = func(x: float, y: float, z: float) -> Vector3: return place * (Vector3(x, y, z) * s)

	match pose:
		"walk", "run", "stand", "stalk":
			var low: float = -1.6 if pose == "stalk" else 0.0
			var bob: float = absf(sin(a)) * 0.4 if pose != "stand" else 0.0
			var arch: float = sin(a) * 0.9 if pose == "run" else 0.0
			clay.limb(at.call(0, 6.4 + low + bob + arch, -4.6), at.call(0, 6.6 + low + bob - arch, 3.8), 3.0 * s, 2.7 * s, body, Part.BODY)
			clay.limb(at.call(0, 5.4 + low + bob, -3.4), at.call(0, 5.6 + low + bob, 3.2), 2.6 * s, 2.4 * s, belly, Part.BODY)
			clay.limb(at.call(0.7, 7.6 + low + bob, -1.6), at.call(-0.4, 7.7 + low + bob, 1.4), 2.3 * s, 2.0 * s, saddle, Part.BODY)
			clay.ball(at.call(-0.6, 7.3 + low + bob + arch, -4.8), 2.6 * s, rump, Part.BODY)
			var stride: float = {"walk": 2.4, "run": 4.4, "stand": 0.0, "stalk": 1.6}[pose]
			var legs: Array = [[1.4, 3.6, 0.0, Part.LEG_A], [-1.4, 3.6, PI, Part.LEG_B], [1.5, -4.6, PI * 1.1, Part.LEG_C], [-1.5, -4.6, PI * 0.1, Part.LEG_D]]
			if pose == "run":
				legs[1][2] = 0.5
				legs[2][2] = PI
				legs[3][2] = PI + 0.5
			for leg: Array in legs:
				var swing: float = sin(a + leg[2]) * stride
				var lift: float = maxf(cos(a + leg[2]), 0.0) * (0.0 if pose == "stand" else 1.3)
				clay.limb(at.call(leg[0], 5.0 + low + bob, leg[1]), at.call(leg[0], 0.9 + lift, leg[1] + swing + 0.4), 1.35 * s, 0.95 * s, belly, leg[3])
			_tail(clay, c, at, Vector3(0, 7.2 + low, -6.8), Vector3(sin(a) * 1.4, 13.0 + low * 3.0, -10.0 - low), s)
			_head(clay, c, at, Vector3(0, 9.8 + low * 0.6 + bob, 6.8), 0.0, s)
		"sit", "look", "bat":
			clay.ball(at.call(0, 3.7, -2.6), 3.7 * s, body, Part.BODY)
			clay.limb(at.call(0, 4.4, -1.6), at.call(0, 8.6, 1.0), 3.3 * s, 2.5 * s, body, Part.BODY)
			clay.limb(at.call(0, 4.0, 0.6), at.call(0, 8.0, 2.0), 2.5 * s, 2.1 * s, belly, Part.BODY)
			clay.ball(at.call(0.9, 6.8, -2.0), 2.6 * s, saddle, Part.BODY)
			clay.ball(at.call(-1.2, 4.2, -4.0), 2.7 * s, rump, Part.BODY)
			for side: int in [-1, 1]:
				var paw: Vector3 = at.call(side * 1.2, 0.9, 3.2)
				if pose == "bat" and side > 0:
					paw = at.call(1.6, 7.6 + sin(a) * 2.0, 6.4)
				clay.limb(at.call(side * 1.3, 6.2, 1.8), paw, 1.2 * s, 0.95 * s, belly, Part.LEG_A if side > 0 else Part.LEG_B)
				clay.limb(at.call(side * 2.5, 1.7, -1.4), at.call(side * 2.6, 0.9, 1.6), 1.7 * s, 1.0 * s, body, Part.LEG_C if side > 0 else Part.LEG_D)
			_tail(clay, c, at, Vector3(1.0, 1.4, -5.6), Vector3(5.2, 1.2 + absf(sin(a)) * 1.2, -1.0), s)
			_head(clay, c, at, Vector3(0, 12.4, 2.6), -0.55 if pose == "look" else 0.0, s)
		"loaf":
			var breath: float = sin(a) * 0.18
			clay.limb(at.call(0, 3.1, -4.0), at.call(0, 3.3, 2.6), (3.3 + breath) * s, 3.0 * s, body, Part.BODY)
			clay.limb(at.call(0.8, 4.4, -1.4), at.call(-0.3, 4.5, 1.0), (2.5 + breath) * s, 2.2 * s, saddle, Part.BODY)
			clay.ball(at.call(-0.8, 3.9, -4.4), 2.8 * s, rump, Part.BODY)
			clay.limb(at.call(-1.0, 1.0, 4.4), at.call(1.0, 1.0, 4.4), 1.0 * s, 1.0 * s, belly, Part.LEG_A)
			_tail(clay, c, at, Vector3(1.6, 1.4, -6.0), Vector3(4.4, 1.0, 0.6), s)
			_head(clay, c, at, Vector3(0, 7.4, 4.6), 0.1, s)
		"sleep":
			var breath: float = sin(a) * 0.22
			for i: int in range(12):
				var turn: float = lerpf(-0.4, TAU * 0.78, i / 11.0)
				var ramp_id: int = saddle if i in [4, 5, 6] else (rump if i in [8, 9] else body)
				clay.ball(at.call(cos(turn) * 3.5, 2.7, sin(turn) * 3.1), (2.7 + breath) * s, ramp_id, Part.BODY)
			clay.limb(at.call(-4.4, 1.3, -2.0), at.call(-3.4, 1.2, 3.2), 1.2 * s, 1.1 * s, _ramp(clay, c.tail), Part.TAIL)
			clay.limb(at.call(-3.4, 1.2, 3.2), at.call(0.6, 1.2, 5.0), 1.1 * s, 0.9 * s, _ramp(clay, c.tail_tip), Part.TAIL)
			_head(clay, c, at, Vector3(3.0, 3.3, 3.2), 0.5, s, true)
		"side":
			# lying on her side with her belly to the viewer when yaw is 0.
			var breath: float = sin(a) * 0.2
			clay.limb(at.call(-5.0, 2.9, 0), at.call(4.4, 2.9, 0), (3.1 + breath) * s, 2.8 * s, body, Part.BODY)
			clay.limb(at.call(-3.8, 2.4, 1.4), at.call(3.2, 2.4, 1.4), 2.4 * s, 2.2 * s, belly, Part.BODY)
			clay.limb(at.call(-2.0, 4.4, -1.0), at.call(0.8, 4.6, -1.0), 2.2 * s, 2.0 * s, saddle, Part.BODY)
			clay.ball(at.call(-5.4, 3.4, -0.6), 2.7 * s, rump, Part.BODY)
			for x: float in [-4.6, 3.6]:
				clay.limb(at.call(x, 2.0, 2.0), at.call(x + 0.8, 0.9, 6.0), 1.3 * s, 0.9 * s, belly, Part.LEG_A)
			_tail(clay, c, at, Vector3(-7.6, 1.6, 0), Vector3(-10.4, 1.0, 4.6), s)
			_head(clay, c, at, Vector3(7.4, 4.2, 1.0), 0.15, s, true)

## only the head, for when the rest of her is inside a jacket.
static func head(clay: Clay, c: Coat, where: Vector3, size: float) -> void:
	var at: Callable = func(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
	var small: Coat = c
	small.head = size / 3.3
	_head(clay, small, at, where, 0.1, 1.0)

static func _ramp(clay: Clay, colours: PackedByteArray) -> int:
	for i: int in range(clay.ramps.size()):
		if clay.ramps[i] == colours:
			return i
	return clay.ramp(colours[0], colours[1], colours[2], colours[3])

static func _tail(clay: Clay, c: Coat, at: Callable, from: Vector3, to: Vector3, s: float) -> void:
	var tail: int = _ramp(clay, c.tail)
	var tip: int = _ramp(clay, c.tail_tip)
	var bend: Vector3 = Vector3(lerpf(from.x, to.x, 0.3), minf(from.y, to.y), lerpf(from.z, to.z, 1.05))
	for i: int in range(15):
		var t: float = i / 14.0
		var p: Vector3 = from.lerp(bend, t).lerp(bend.lerp(to, t), t)
		clay.ball(at.call(p.x, p.y, p.z), lerpf(1.25, 0.85, t) * s, tip if t > 0.72 else tail, Part.TAIL)

static func _head(clay: Clay, c: Coat, at: Callable, where: Vector3, nod: float, s: float, asleep: bool = false) -> void:
	var r: float = 3.3 * c.head
	var turn: Basis = Basis(Vector3.RIGHT, nod)
	var place: Callable = func(offset: Vector3) -> Vector3:
		var p: Vector3 = where + turn * offset
		return at.call(p.x, p.y, p.z)
	clay.ball(place.call(Vector3.ZERO), r * s, _ramp(clay, c.body), Part.HEAD)
	clay.ball(place.call(Vector3(r * 0.34, r * 0.3, -r * 0.1)), r * 0.84 * s, _ramp(clay, c.ear_l), Part.HEAD)
	clay.ball(place.call(Vector3(-r * 0.42, r * 0.34, -r * 0.16)), r * 0.76 * s, _ramp(clay, c.ear_r), Part.HEAD)
	clay.ball(place.call(Vector3(0, -r * 0.3, r * 0.62)), r * 0.52 * s, _ramp(clay, c.belly), Part.HEAD)
	for side: int in [-1, 1]:
		var ear: int = _ramp(clay, c.ear_l if side > 0 else c.ear_r)
		clay.limb(place.call(Vector3(side * r * 0.62, r * 0.66, -r * 0.1)), place.call(Vector3(side * r * 0.82, r * 1.36, -r * 0.1)), 1.15 * s, 0.5 * s, ear, Part.HEAD)
		if asleep:
			clay.dot(place.call(Vector3(side * r * 0.44, -r * 0.05, r * 0.98)), Canvas.STONE, 0.4)
		else:
			clay.dot(place.call(Vector3(side * r * 0.42, r * 0.12, r * 0.96)), Canvas.INK, 2 if s > 0.8 else 1)
	clay.dot(place.call(Vector3(0, -r * 0.18, r * 1.16)), Canvas.EMBER)
