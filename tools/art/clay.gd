extends RefCounted
## poses small solid figures out of balls and photographs them straight into palette colours.
## one unit is one pixel. x is right, y is up, z comes towards the viewer. the camera looks down
## by PITCH, which is the three-quarter angle the rooms are drawn at.

const Canvas = preload("canvas.gd")

const PITCH: float = 0.36
const LIGHT: Vector3 = Vector3(-0.52, 0.62, 0.59)
const EMPTY: float = -1.0e6

var ramps: Array[PackedByteArray] = []
## for close-ups. the figure is built as always and photographed larger, not a small picture blown up.
var zoom: float = 1.0

var _at: PackedVector3Array = []
var _radius: PackedFloat32Array = []
var _ramp: PackedInt32Array = []
var _part: PackedInt32Array = []
var _dots: Array[Dictionary] = []
var _flat_at: PackedVector3Array = []
var _flat_normal: PackedVector3Array = []
var _flat_ramp: PackedInt32Array = []
var _flat_part: PackedInt32Array = []

## a ramp is four palette numbers: outline, shade, base, light.
func ramp(line: int, shade: int, base: int, light: int) -> int:
	ramps.append(PackedByteArray([line, shade, base, light]))
	return ramps.size() - 1

func clear() -> void:
	_at.clear()
	_radius.clear()
	_ramp.clear()
	_part.clear()
	_dots.clear()
	_flat_at.clear()
	_flat_normal.clear()
	_flat_ramp.clear()
	_flat_part.clear()

func ball(at: Vector3, radius: float, ramp_id: int, part: int) -> void:
	_at.append(at * zoom)
	_radius.append(radius * zoom)
	_ramp.append(ramp_id)
	_part.append(part)

func limb(a: Vector3, b: Vector3, ra: float, rb: float, ramp_id: int, part: int) -> void:
	var steps: int = maxi(1, ceili(a.distance_to(b) * sqrt(zoom) / 0.6))
	for i: int in range(steps + 1):
		var t: float = float(i) / steps
		ball(a.lerp(b, t), lerpf(ra, rb, t), ramp_id, part)

## a box with flat faces. half is half its size, place turns and moves it.
func slab(place: Transform3D, half: Vector3, ramp_id: int, part: int) -> void:
	for axis: int in range(3):
		var u: int = (axis + 1) % 3
		var v: int = (axis + 2) % 3
		var along_u: int = maxi(1, ceili(half[u] * zoom * 2.0 / 0.45))
		var along_v: int = maxi(1, ceili(half[v] * zoom * 2.0 / 0.45))
		for side: int in [-1, 1]:
			var normal: Vector3 = Vector3.ZERO
			normal[axis] = side
			for i: int in range(along_u + 1):
				for j: int in range(along_v + 1):
					var p: Vector3 = Vector3.ZERO
					p[axis] = half[axis] * side
					p[u] = lerpf(-half[u], half[u], float(i) / along_u)
					p[v] = lerpf(-half[v], half[v], float(j) / along_v)
					_flat_at.append(place * p * zoom)
					_flat_normal.append((place.basis * normal).normalized())
					_flat_ramp.append(ramp_id)
					# each face counts as its own part, so its shading stays flat
					_flat_part.append(part * 10 + 1000 + axis * 2 + (side + 1) / 2)

func shift(by: Vector3) -> void:
	for i: int in range(_at.size()):
		_at[i] += by * zoom
	for i: int in range(_flat_at.size()):
		_flat_at[i] += by * zoom
	for d: Dictionary in _dots:
		d["at"] += by * zoom

## a single pixel that shows only while nothing is in front of it. used for eyes.
func dot(at: Vector3, colour: int, tall: float = 1.0) -> void:
	_dots.append({"at": at * zoom, "colour": colour, "tall": maxi(1, roundi(tall * zoom)), "wide": maxi(1, roundi(zoom * 0.8))})

## the feet stand at (w / 2, h - 2) in the picture. yaw 0 faces the viewer, a quarter turn faces right.
func shoot(w: int, h: int, yaw: float, tilt: float = PITCH) -> Canvas:
	var depth: PackedFloat32Array = PackedFloat32Array()
	depth.resize(w * h)
	depth.fill(EMPTY)
	var normal: PackedVector3Array = PackedVector3Array()
	normal.resize(w * h)
	var ramp_at: PackedInt32Array = PackedInt32Array()
	ramp_at.resize(w * h)
	var part_at: PackedInt32Array = PackedInt32Array()
	part_at.resize(w * h)
	part_at.fill(-1)
	var turn: Basis = Basis(Vector3.RIGHT, tilt) * Basis(Vector3.UP, yaw)
	var origin: Vector2 = Vector2(w * 0.5, h - 2.0)

	for i: int in range(_at.size()):
		var c: Vector3 = turn * _at[i]
		var r: float = _radius[i]
		var sx: float = origin.x + c.x
		var sy: float = origin.y - c.y
		for y: int in range(maxi(0, floori(sy - r)), mini(h, ceili(sy + r) + 1)):
			for x: int in range(maxi(0, floori(sx - r)), mini(w, ceili(sx + r) + 1)):
				var dx: float = (x + 0.5 - sx) / r
				var dy: float = (sy - y - 0.5) / r
				var flat: float = dx * dx + dy * dy
				if flat > 1.0:
					continue
				var nz: float = sqrt(1.0 - flat)
				var z: float = c.z + nz * r
				var at: int = y * w + x
				if z <= depth[at]:
					continue
				depth[at] = z
				ramp_at[at] = _ramp[i]
				part_at[at] = _part[i]
				normal[at] = Vector3(dx, dy, nz)

	for i: int in range(_flat_at.size()):
		var facing: Vector3 = turn * _flat_normal[i]
		if facing.z <= 0.0:
			continue
		var p: Vector3 = turn * _flat_at[i]
		var x: int = floori(origin.x + p.x)
		var y: int = floori(origin.y - p.y)
		if x < 0 or y < 0 or x >= w or y >= h or p.z <= depth[y * w + x]:
			continue
		var at: int = y * w + x
		depth[at] = p.z
		normal[at] = facing
		ramp_at[at] = _flat_ramp[i]
		part_at[at] = _flat_part[i]

	var out: Canvas = Canvas.new(w, h)
	for y: int in range(h):
		for x: int in range(w):
			var at: int = y * w + x
			if depth[at] > EMPTY:
				var colours: PackedByteArray = ramps[ramp_at[at]]
				if _is_edge(depth, part_at, ramp_at, x, y, w, h):
					out.px[at] = colours[0]
				else:
					out.px[at] = colours[_tone(normal, part_at, x, y, w, h)]
			else:
				out.px[at] = _outline(depth, ramp_at, x, y, w, h)
	for d: Dictionary in _dots:
		var c: Vector3 = turn * (d["at"] as Vector3)
		var x: int = floori(origin.x + c.x)
		var y: int = floori(origin.y - c.y)
		if x >= 0 and y >= 0 and x < w and y < h and c.z > depth[y * w + x] - 1.2 * zoom:
			out.rect(x, y, d["wide"], d["tall"], d["colour"])
	return out

## the balls leave dimples, so the surface is averaged over its own part before it is lit.
func _tone(normal: PackedVector3Array, part_at: PackedInt32Array, x: int, y: int, w: int, h: int) -> int:
	var sum: Vector3 = Vector3.ZERO
	for ny: int in range(maxi(0, y - 1), mini(h, y + 2)):
		for nx: int in range(maxi(0, x - 1), mini(w, x + 2)):
			if part_at[ny * w + nx] == part_at[y * w + x]:
				sum += normal[ny * w + nx]
	var lit: float = sum.normalized().dot(LIGHT)
	return 3 if lit > 0.84 else (2 if lit > 0.4 else 1)

## true where this pixel sits behind a nearer, different part, so an arm reads against a chest.
## parts of one colour need the line sooner, because nothing else separates them.
func _is_edge(depth: PackedFloat32Array, part_at: PackedInt32Array, ramp_at: PackedInt32Array, x: int, y: int, w: int, h: int) -> bool:
	var at: int = y * w + x
	for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]:
		var nx: int = x + step.x
		var ny: int = y + step.y
		if nx < 0 or ny < 0 or nx >= w or ny >= h:
			continue
		var next: int = ny * w + nx
		if part_at[next] == part_at[at] or part_at[next] < 0:
			continue
		if depth[next] > depth[at] + zoom * (0.35 if ramp_at[next] == ramp_at[at] else 1.6):
			return true
	return false

func _outline(depth: PackedFloat32Array, ramp_at: PackedInt32Array, x: int, y: int, w: int, h: int) -> int:
	for step: Vector2i in [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]:
		var nx: int = x + step.x
		var ny: int = y + step.y
		if nx < 0 or ny < 0 or nx >= w or ny >= h:
			continue
		if depth[ny * w + nx] > EMPTY:
			return ramps[ramp_at[ny * w + nx]][0]
	return Canvas.NONE
