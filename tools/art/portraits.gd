extends RefCounted
## the small pictures that go with what is said. the ones of his parents stop short of their eyes.

const Canvas = preload("canvas.gd")
const People = preload("people.gd")
const C = Canvas

const OUT: String = "res://assets/sprites/portraits/"
const SIZE: int = 46
const ZOOM: float = 3.0
const TILT: float = 0.06

static func draw() -> void:
	for girl: bool in [false, true]:
		for age: int in [9, 16]:
			jack(age, girl).save(OUT + "jack%02d_neutral_%s.png" % [age, "girl" if girl else "boy"])
	parent(People.father(), 0.22, 64).save(OUT + "father_neutral.png")
	parent(People.mother(), -0.3, 73).save(OUT + "mother_neutral.png")

static func jack(age: int, girl: bool) -> Canvas:
	var b: People.Build = People.jack(age, girl)
	var c: Canvas = _wall(C.SLATE_DARK, C.SLATE)
	var body: Canvas = People.draw(b, People.idle(b, 0.0), 0.24, Callable(), ZOOM, TILT)
	var face: Vector2i = features(body, b, 3)
	c.blit(body, SIZE / 2 - body.w / 2, SIZE / 2 - face.y + 1)
	return c

## from close by he has a nose, and a mouth he keeps shut. turned is how far the face is off the middle.
static func features(body: Canvas, b: People.Build, turned: int, zoom: float = ZOOM) -> Vector2i:
	var face: Vector2i = Vector2i(body.w / 2 + turned, body.h - 2 - int(b.head_y * zoom))
	var by: float = zoom / ZOOM
	for part: Array in [
		[1, 4, 2, 3, b.skin[1]], [1, 7, 3, 1, b.skin[0]], [-3, 11, 7, 1, b.skin[0]], [-2, 12, 5, 1, b.skin[1]],
		[-9, -6, 5, 1, b.hair_ramp[1]], [5, -6, 5, 1, b.hair_ramp[1]],
	]:
		body.rect(face.x + roundi(part[0] * by), face.y + roundi(part[1] * by), roundi(part[2] * by), roundi(part[3] * by), part[4])
	return face

## top is where the picture is cut, counted down the figure.
static func parent(b: People.Build, turned: float, top: int) -> Canvas:
	var c: Canvas = _wall(C.BARK, C.WALNUT)
	var body: Canvas = People.draw(b, People.idle(b, 0.0), turned, Callable(), ZOOM, TILT)
	var neck: Vector2i = Vector2i(body.w / 2 + int(turned * 6.0), body.h - 2 - int((b.shoulder_y + b.chest_r * 0.5) * ZOOM))
	for side: int in [-1, 1]:
		for i: int in range(7):
			body.rect(neck.x + side * i, neck.y + 7 - i, 1, 3, b.top[3])
			body.rect(neck.x + side * i, neck.y + 10 - i, 1, 1, b.top[0])
	for i: int in range(5):
		body.rect(neck.x, neck.y + 12 + i * 7, 2, 2, b.top[0])
	c.blit(body, SIZE / 2 - body.w / 2, -top)
	return c

static func _wall(dark: int, light: int) -> Canvas:
	var c: Canvas = Canvas.new(SIZE, SIZE, dark)
	for x: int in range(SIZE):
		c.dither(x, 0, 1, SIZE, light, 0.9 - x / float(SIZE) * 1.1)
	return c
