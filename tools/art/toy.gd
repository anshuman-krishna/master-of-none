extends RefCounted
## the jeep. one model, photographed small for the kitchen floor and large for the box.

const Canvas = preload("canvas.gd")
const Clay = preload("clay.gd")
const C = Canvas

const DIRECTIONS: int = 16
const CELL: Vector2i = Vector2i(26, 22)
const PAINT: PackedByteArray = [C.EMBER_DARK, C.EMBER, C.RUST, C.DUSK]
const TYRE: PackedByteArray = [C.INK, C.NIGHT, C.SLATE_DARK, C.SLATE]
const METAL: PackedByteArray = [C.SLATE_DARK, C.SLATE, C.CONCRETE, C.PALE_STEEL]
const SEAT: PackedByteArray = [C.INK, C.NIGHT, C.BARK, C.WALNUT]
const GLASS: PackedByteArray = [C.SLATE, C.CONCRETE, C.ICE, C.FROST]

static func add(clay: Clay, place: Transform3D, size: float) -> void:
	var paint: int = clay.ramp(PAINT[0], PAINT[1], PAINT[2], PAINT[3])
	var tyre: int = clay.ramp(TYRE[0], TYRE[1], TYRE[2], TYRE[3])
	var metal: int = clay.ramp(METAL[0], METAL[1], METAL[2], METAL[3])
	var seat: int = clay.ramp(SEAT[0], SEAT[1], SEAT[2], SEAT[3])
	var glass: int = clay.ramp(GLASS[0], GLASS[1], GLASS[2], GLASS[3])
	var slab: Callable = func(at: Vector3, half: Vector3, ramp: int, part: int, turn: float = 0.0) -> void:
		clay.slab(place * Transform3D(Basis(Vector3.RIGHT, turn), at * size), half * size, ramp, part)
	slab.call(Vector3(0, 3.3, 0), Vector3(3.5, 1.2, 6.3), paint, 20)
	slab.call(Vector3(0, 4.9, 3.7), Vector3(3.1, 0.6, 2.5), paint, 21)
	slab.call(Vector3(0, 4.55, -2.4), Vector3(2.9, 0.1, 3.3), seat, 22)
	for x: float in [-1.5, 1.5]:
		slab.call(Vector3(x, 5.2, -1.6), Vector3(1.0, 0.6, 0.9), seat, 23)
		slab.call(Vector3(x, 6.3, -2.7), Vector3(1.0, 1.1, 0.3), seat, 24)
	slab.call(Vector3(0, 6.6, 0.7), Vector3(3.0, 1.2, 0.14), glass, 25, -0.25)
	slab.call(Vector3(0, 3.0, 6.7), Vector3(3.7, 0.5, 0.4), metal, 26)
	slab.call(Vector3(0, 3.0, -6.7), Vector3(3.7, 0.5, 0.4), metal, 27)
	for x: float in [-3.0, 3.0]:
		clay.limb(place * (Vector3(x, 4.6, -3.9) * size), place * (Vector3(x, 8.2, -3.9) * size), 0.42 * size, 0.42 * size, metal, 28)
	clay.limb(place * (Vector3(-3.0, 8.2, -3.9) * size), place * (Vector3(3.0, 8.2, -3.9) * size), 0.42 * size, 0.42 * size, metal, 28)
	for x: float in [-1.0, 1.0]:
		for z: float in [-4.1, 4.1]:
			clay.limb(place * (Vector3(x * 3.5, 1.9, z) * size), place * (Vector3(x * 4.7, 1.9, z) * size), 1.9 * size, 1.9 * size, tyre, 30 + int(x + 1) + int(z + 5))
			clay.ball(place * (Vector3(x * 6.1, 1.9, z) * size), 0.75 * size, metal, 45)
	clay.limb(place * (Vector3(0, 4.4, -7.2) * size), place * (Vector3(0, 4.4, -7.6) * size), 1.7 * size, 1.7 * size, tyre, 50)
	for x: float in [-2.3, 2.3]:
		clay.ball(place * (Vector3(x, 4.1, 6.3) * size), 0.62 * size, clay.ramp(C.SAWDUST_DARK, C.BRASS, C.HEARTH, C.CLINIC_WHITE), 51)

static func sheet() -> Canvas:
	var out: Canvas = Canvas.new(CELL.x * DIRECTIONS, CELL.y)
	for i: int in range(DIRECTIONS):
		var clay: Clay = Clay.new()
		add(clay, Transform3D.IDENTITY, 0.84)
		out.blit(clay.shoot(CELL.x, CELL.y, TAU * i / DIRECTIONS, 0.62), i * CELL.x, 0)
	return out

static func large(w: int, h: int, yaw: float, tilt: float, zoom: float) -> Canvas:
	var clay: Clay = Clay.new()
	clay.zoom = zoom
	# seen this far from above, the front of it hangs below its own wheels
	add(clay, Transform3D(Basis.IDENTITY, Vector3(0, 7.4 * sin(tilt) / cos(tilt), 0)), 1.0)
	return clay.shoot(w, h, yaw, tilt)
