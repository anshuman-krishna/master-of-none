extends RefCounted
## a grid of palette numbers. 0 is empty, 1 to 44 follow Palette.all_colors(), so nothing drawn
## here can leave the closed palette.

enum {
	NONE,
	INK, BARK, WALNUT, TIMBER, PINE, SAWN, PAPER_MID, PAPER_LIGHT,
	NIGHT, SLATE_DARK, SLATE, STONE, CONCRETE, ASH, PALE_STEEL, FROST,
	EMBER_DARK, EMBER, RUST, DUSK, LAMPLIGHT, HEARTH,
	POND_DEEP, POND, WATER, COLD_BLUE, SKY, ICE,
	FOREST_DEEP, FOREST, MOSS, LEAF, GRASS, NEW_GROWTH,
	SAWDUST_DARK, SAWDUST, BRASS, SHAVING,
	DEEP_RED, CALICO_RED, MEMORY_PURPLE, DOCUMENT,
	GREY_GREEN, CLINIC_WHITE,
}

const BAYER: PackedByteArray = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

var w: int
var h: int
var px: PackedByteArray

func _init(width: int, height: int, fill: int = NONE) -> void:
	w = width
	h = height
	px.resize(w * h)
	px.fill(fill)

func at(x: int, y: int) -> int:
	return px[y * w + x] if x >= 0 and y >= 0 and x < w and y < h else NONE

func put(x: int, y: int, c: int) -> void:
	if x >= 0 and y >= 0 and x < w and y < h:
		px[y * w + x] = c

func rect(x: int, y: int, rw: int, rh: int, c: int) -> void:
	for py: int in range(maxi(y, 0), mini(y + rh, h)):
		for i: int in range(maxi(x, 0), mini(x + rw, w)):
			px[py * w + i] = c

func frame(x: int, y: int, rw: int, rh: int, c: int) -> void:
	rect(x, y, rw, 1, c)
	rect(x, y + rh - 1, rw, 1, c)
	rect(x, y, 1, rh, c)
	rect(x + rw - 1, y, 1, rh, c)

## a filled box with a dark edge, lit from the top left.
func box(x: int, y: int, rw: int, rh: int, line: int, body: int, light: int, shade: int) -> void:
	rect(x, y, rw, rh, body)
	rect(x + 1, y + 1, rw - 2, 1, light)
	rect(x + 1, y + 1, 1, rh - 2, light)
	rect(x + rw - 2, y + 1, 1, rh - 2, shade)
	rect(x + 1, y + rh - 2, rw - 2, 1, shade)
	frame(x, y, rw, rh, line)

func line(x0: int, y0: int, x1: int, y1: int, c: int) -> void:
	var steps: int = maxi(absi(x1 - x0), absi(y1 - y0))
	for i: int in range(steps + 1):
		var t: float = float(i) / maxf(steps, 1)
		put(roundi(lerpf(x0, x1, t)), roundi(lerpf(y0, y1, t)), c)

func disc(cx: float, cy: float, rx: float, ry: float, c: int) -> void:
	for y: int in range(floori(cy - ry), ceili(cy + ry) + 1):
		for x: int in range(floori(cx - rx), ceili(cx + rx) + 1):
			var dx: float = (x - cx) / rx
			var dy: float = (y - cy) / ry
			if dx * dx + dy * dy <= 1.0:
				put(x, y, c)

func poly(points: PackedVector2Array, c: int) -> void:
	var box_area: Rect2 = Rect2(points[0], Vector2.ZERO)
	for p: Vector2 in points:
		box_area = box_area.expand(p)
	for y: int in range(floori(box_area.position.y), ceili(box_area.end.y) + 1):
		for x: int in range(floori(box_area.position.x), ceili(box_area.end.x) + 1):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), points):
				put(x, y, c)

## covers a share of the area (0 to 1) with an ordered pattern.
func dither(x: int, y: int, rw: int, rh: int, c: int, amount: float) -> void:
	for py: int in range(maxi(y, 0), mini(y + rh, h)):
		for i: int in range(maxi(x, 0), mini(x + rw, w)):
			if BAYER[(py & 3) * 4 + (i & 3)] < amount * 16.0:
				px[py * w + i] = c

## rows of characters, one per pixel. the legend maps a character to a palette number;
## a space or a dot is empty.
func stamp(x: int, y: int, rows: Array, legend: Dictionary, flip: bool = false) -> void:
	for ry: int in range(rows.size()):
		var row: String = rows[ry]
		for rx: int in range(row.length()):
			var key: String = row[row.length() - 1 - rx] if flip else row[rx]
			if legend.has(key):
				put(x + rx, y + ry, legend[key])

func blit(src: RefCounted, x: int, y: int) -> void:
	for sy: int in range(src.h):
		for sx: int in range(src.w):
			var c: int = src.px[sy * src.w + sx]
			if c != NONE:
				put(x + sx, y + sy, c)

func mirrored() -> RefCounted:
	var out: RefCounted = (get_script() as GDScript).new(w, h)
	for y: int in range(h):
		for x: int in range(w):
			out.px[y * w + x] = px[y * w + w - 1 - x]
	return out

func swap(from: int, to: int) -> void:
	for i: int in range(px.size()):
		if px[i] == from:
			px[i] = to

func to_image() -> Image:
	var colours: PackedColorArray = Palette.all_colors()
	var data: PackedByteArray = PackedByteArray()
	data.resize(w * h * 4)
	for i: int in range(px.size()):
		if px[i] != NONE:
			var colour: Color = colours[px[i] - 1]
			data[i * 4] = colour.r8
			data[i * 4 + 1] = colour.g8
			data[i * 4 + 2] = colour.b8
			data[i * 4 + 3] = 255
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, data)

func save(path: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var error: Error = to_image().save_png(ProjectSettings.globalize_path(path))
	if error != OK:
		push_error("could not write %s: %s" % [path, error_string(error)])
