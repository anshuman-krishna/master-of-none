extends RefCounted
## the table behind the palette pass (src/world/palette_pass.gdshader). for each of 32 x 32 x 32 colours
## it stores the two palette colours that mix closest to it and how much of the second to use.
## three bands of 32 rows: first colour, second colour, share. a colour that is already in the
## palette maps to itself with a share of 0, so unlit art passes through untouched.

const LEVELS: int = 32
const NEAREST: int = 7
## pairs that differ a lot shimmer when dithered, so a close pair wins over a slightly better far one.
const CONTRAST_COST: float = 0.55
## the palette has no warm grey, and lamplight on slate comes out as one. without this it turned green.
const GREENER_COST: float = 3.0
## colours with one job in the story. they pass through, but light never mixes them in.
const RESERVED: Array[Color] = [Palette.MEMORY_PURPLE, Palette.DEEP_RED, Palette.CALICO_RED, Palette.SHAVING, Palette.NEW_GROWTH]

static func build() -> Image:
	var colours: PackedColorArray = Palette.all_colors()
	var lab: PackedVector3Array = PackedVector3Array()
	for colour: Color in colours:
		lab.append(_oklab(colour))
	var exact: Dictionary = {}
	for i: int in range(colours.size()):
		var cell: Vector3i = _cell(colours[i])
		assert(not exact.has(cell), "two palette colours share a cell")
		exact[cell] = i
	var mixable: PackedInt32Array = PackedInt32Array()
	for i: int in range(colours.size()):
		if not RESERVED.has(colours[i]):
			mixable.append(i)

	var out: Image = Image.create_empty(LEVELS * LEVELS, LEVELS * 3, false, Image.FORMAT_RGB8)
	for blue: int in range(LEVELS):
		for green: int in range(LEVELS):
			for red: int in range(LEVELS):
				var pick: Vector3 = Vector3.ZERO
				var cell: Vector3i = Vector3i(red, green, blue)
				if exact.has(cell):
					pick = Vector3(exact[cell], exact[cell], 0)
				else:
					pick = _best_pair(_oklab(Color(red, green, blue) / float(LEVELS - 1)), lab, mixable)
				var x: int = blue * LEVELS + red
				out.set_pixel(x, green, colours[int(pick.x)])
				out.set_pixel(x, green + LEVELS, colours[int(pick.y)])
				out.set_pixel(x, green + LEVELS * 2, Color(pick.z, pick.z, pick.z))
	return out

## the one palette colour closest to it, counted from 0 as in Palette.all_colors().
static func nearest(colour: Color) -> int:
	var colours: PackedColorArray = Palette.all_colors()
	var target: Vector3 = _oklab(colour)
	var best: int = 0
	var best_apart: float = INF
	for i: int in range(colours.size()):
		var apart: float = _apart(target, _oklab(colours[i]))
		if apart < best_apart and not RESERVED.has(colours[i]):
			best_apart = apart
			best = i
	return best

static func _cell(colour: Color) -> Vector3i:
	return Vector3i(roundi(colour.r * (LEVELS - 1)), roundi(colour.g * (LEVELS - 1)), roundi(colour.b * (LEVELS - 1)))

static func _best_pair(target: Vector3, lab: PackedVector3Array, mixable: PackedInt32Array) -> Vector3:
	var near: Array[Vector2] = []
	for i: int in mixable:
		near.append(Vector2(_apart(target, lab[i]), i))
	near.sort()
	var best: Vector3 = Vector3(near[0].y, near[0].y, 0)
	var best_cost: float = near[0].x
	for m: int in range(NEAREST):
		for n: int in range(NEAREST):
			if m == n:
				continue
			var a: Vector3 = lab[int(near[m].y)]
			var span: Vector3 = lab[int(near[n].y)] - a
			var share: float = (target - a).dot(span) / span.length_squared()
			if share <= 0.03 or share > 0.5:
				continue
			var cost: float = _apart(target, a + span * share) + CONTRAST_COST * share * (1.0 - share) * span.length_squared()
			if cost < best_cost:
				best_cost = cost
				best = Vector3(near[m].y, near[n].y, share)
	return best

static func _apart(asked: Vector3, got: Vector3) -> float:
	var off: Vector3 = got - asked
	if off.y < 0.0:
		off.y *= GREENER_COST
	return off.length_squared()

static func _oklab(colour: Color) -> Vector3:
	var c: Color = colour.srgb_to_linear()
	var l: float = pow(0.4122214708 * c.r + 0.5363325363 * c.g + 0.0514459929 * c.b, 1.0 / 3.0)
	var m: float = pow(0.2119034982 * c.r + 0.6806995451 * c.g + 0.1073969566 * c.b, 1.0 / 3.0)
	var s: float = pow(0.0883024619 * c.r + 0.2817188376 * c.g + 0.6299787005 * c.b, 1.0 / 3.0)
	return Vector3(
		0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
		1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
		0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
	)
