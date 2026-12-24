extends RefCounted
## shapes that light falls in. white where it is brightest.

## four panes thrown across a floor, leaning the way the sun or the moon stands.
static func window(lean: float) -> Image:
	var wide: int = 96
	var tall: int = 84
	var image: Image = Image.create_empty(wide, tall, false, Image.FORMAT_L8)
	for y: int in range(tall):
		var down: float = float(y) / tall
		var left: float = 24.0 + lean * (down - 0.5) * 40.0 - down * 5.0
		var span: float = 40.0 + down * 10.0
		for x: int in range(wide):
			var across: float = (x - left) / span
			var light: float = _pane(across) * _pane(down * 1.08 - 0.04)
			image.set_pixel(x, y, Color(1, 1, 1) * light * (1.0 - down * 0.45))
	image.resize(wide * 2, tall * 2, Image.INTERPOLATE_BILINEAR)
	image.resize(wide, tall, Image.INTERPOLATE_BILINEAR)
	return image

static func _pane(t: float) -> float:
	return 1.0 if (t > 0.0 and t < 0.46) or (t > 0.54 and t < 1.0) else 0.0
