extends RefCounted
## shapes that light falls in: white, and as solid as the light is strong. they work added to a room and
## mixed into it. a warm light on a cool floor has to be mixed in. added, it passes through a grey the
## palette does not have, and comes out in rings of other colours.

const Canvas = preload("canvas.gd")

## a few flat steps with a little dither between them. the first is a big one, straight across the grey.
const STEPS: PackedFloat32Array = [0.0, 0.42, 0.62, 0.82, 1.0]

## four panes thrown across a floor, leaning the way the sun or the moon stands.
static func window(lean: float) -> Image:
	var wide: int = 96
	var tall: int = 84
	var image: Image = Image.create_empty(wide, tall, false, Image.FORMAT_LA8)
	for y: int in range(tall):
		var down: float = float(y) / tall
		var left: float = 24.0 + lean * (down - 0.5) * 40.0 - down * 5.0
		var span: float = 40.0 + down * 10.0
		for x: int in range(wide):
			var across: float = (x - left) / span
			var light: float = _pane(across) * _pane(down * 1.08 - 0.04)
			image.set_pixel(x, y, Color(1, 1, 1, light * (1.0 - down * 0.45)))
	image.resize(wide * 2, tall * 2, Image.INTERPOLATE_BILINEAR)
	image.resize(wide, tall, Image.INTERPOLATE_BILINEAR)
	return image

static func _pane(t: float) -> float:
	return 1.0 if (t > 0.0 and t < 0.46) or (t > 0.54 and t < 1.0) else 0.0

## daylight through one wide opening, strongest at the sill.
static func opening() -> Image:
	var wide: int = 230
	var tall: int = 170
	var image: Image = Image.create_empty(wide, tall, false, Image.FORMAT_LA8)
	for y: int in range(tall):
		var down: float = float(y) / tall
		var left: float = 88.0 - down * 84.0
		var right: float = 212.0 - down * 60.0
		for x: int in range(wide):
			var soft: float = 3.0 + down * 26.0
			var light: float = smoothstep(left - soft, left + soft, x) * (1.0 - smoothstep(right - soft, right + soft, x))
			image.set_pixel(x, y, _step(light * pow(1.0 - down, 0.7), x, y))
	return image

## what a street lamp leaves on the ground.
static func pool(wide: int, tall: int) -> Image:
	var image: Image = Image.create_empty(wide, tall, false, Image.FORMAT_LA8)
	for y: int in range(tall):
		for x: int in range(wide):
			var away: float = Vector2((x + 0.5) / wide - 0.5, (y + 0.5) / tall - 0.5).length() * 2.0
			image.set_pixel(x, y, _step(clampf(1.0 - away, 0.0, 1.0), x, y))
	return image

static func _step(light: float, x: int, y: int) -> Color:
	var along: float = light * (STEPS.size() - 1)
	var under: int = mini(int(along), STEPS.size() - 2)
	var over: float = smoothstep(0.3, 0.7, along - under)
	var dot: float = (Canvas.BAYER[(y & 3) * 4 + (x & 3)] + 0.5) / 16.0
	return Color(1, 1, 1, STEPS[under + 1] if dot < over else STEPS[under])
