extends RefCounted
## his window from the grass, by night. there is a light on in the next room, and one half of the
## curtain is always drawn.

const Canvas = preload("canvas.gd")
const Brush = preload("brush.gd")
const Flowers = preload("flowers.gd")
const People = preload("people.gd")
const Portraits = preload("portraits.gd")
const C = Canvas

const OUT: String = "res://assets/sprites/closeups/"
const PANES: Rect2i = Rect2i(142, 42, 196, 120)
const HALF: int = 94
const BAR: int = 46
const CHILD: Vector2i = Vector2i(HALF, 68)
const ZOOM: float = 4.0
## as much darker as a face is with the lamp behind it.
const IN_THE_SHADE: Dictionary = {
	C.BARK: C.INK, C.WALNUT: C.BARK, C.TIMBER: C.WALNUT, C.PINE: C.TIMBER, C.SAWN: C.PINE,
	C.PAPER_MID: C.SAWN, C.PAPER_LIGHT: C.SAWN,
}

static func draw() -> void:
	wall().save(OUT + "outside.png")
	frame().save(OUT + "outside_frame.png")
	curtain().save(OUT + "outside_curtain.png")
	for girl: bool in [false, true]:
		child(girl).save(OUT + "outside_%s.png" % ["girl" if girl else "boy"])

static func wall() -> Canvas:
	var c: Canvas = Canvas.new(480, 270, C.SLATE_DARK)
	var rng: RandomNumberGenerator = Brush.dice(23)
	for row: int in range(12):
		var y: int = row * 24 - 6
		for _grain: int in range(9):
			c.rect(rng.randi_range(-30, 470), y + rng.randi_range(5, 21), rng.randi_range(20, 90), 1, C.NIGHT)
		c.rect(0, y + 1, 480, 1, C.SLATE)
		c.dither(0, y + 2, 480, 2, C.SLATE, 0.4)
		c.rect(0, y + 22, 480, 1, C.NIGHT)
		c.rect(0, y + 23, 480, 1, C.INK)
		var joint: int = rng.randi_range(30, 450)
		c.rect(joint, y, 1, 23, C.INK)
		for nail: int in [joint - 4, joint + 4]:
			c.put(nail, y + 6, C.STONE)
			c.put(nail, y + 17, C.STONE)
	# what comes out through the panes lies on the boards around them
	for y: int in range(c.h):
		for x: int in range(c.w):
			var away: float = Vector2(x, y).distance_to(Vector2(x, y).clamp(PANES.position, PANES.end)) / 64.0
			if c.at(x, y) == C.SLATE_DARK and C.BAYER[(y & 3) * 4 + (x & 3)] < (1.0 - away) * 9.0:
				c.put(x, y, C.SLATE)
	c.rect(PANES.position.x, PANES.position.y, PANES.size.x, PANES.size.y, C.LAMPLIGHT)
	c.dither(PANES.position.x, PANES.position.y + 34, PANES.size.x, 12, C.HEARTH, 0.3)
	c.dither(PANES.position.x, PANES.position.y + 46, PANES.size.x, 14, C.HEARTH, 0.6)
	c.rect(PANES.position.x, PANES.position.y + 60, PANES.size.x, PANES.size.y - 60, C.HEARTH)
	return c

static func frame() -> Canvas:
	var c: Canvas = Canvas.new(480, 270)
	var left: int = PANES.position.x
	var top: int = PANES.position.y
	for bar: Rect2i in [
		Rect2i(left - 10, top - 10, PANES.size.x + 20, 10), Rect2i(left - 10, top - 1, 10, PANES.size.y + 10),
		Rect2i(PANES.end.x, top - 1, 10, PANES.size.y + 10), Rect2i(left + HALF, top, PANES.size.x - HALF * 2, PANES.size.y),
		Rect2i(left, top + BAR, PANES.size.x, 6),
	]:
		c.box(bar.position.x, bar.position.y, bar.size.x, bar.size.y, C.INK, C.WALNUT, C.TIMBER, C.BARK)
	Flowers.against_the_light(c, left + 13, PANES.end.y + 1, 0, 0.6)
	Flowers.against_the_light(c, PANES.end.x - 13, PANES.end.y + 1, 2, 0.6)
	c.box(left - 22, PANES.end.y, PANES.size.x + 44, 14, C.INK, C.TIMBER, C.PINE, C.WALNUT)
	c.rect(left, PANES.end.y + 1, PANES.size.x, 2, C.LAMPLIGHT)
	c.dither(left - 16, PANES.end.y + 14, PANES.size.x + 32, 6, C.INK, 0.8)
	return c

static func curtain() -> Canvas:
	var c: Canvas = Canvas.new(HALF, PANES.size.y)
	for x: int in range(HALF):
		var fold: float = sin(x * 0.55) + sin(x * 0.23 + 1.0) * 0.6
		c.rect(x, 0, 1, PANES.size.y, C.EMBER_DARK if fold < -0.5 else (C.EMBER if fold < 0.9 else C.RUST))
	c.rect(0, 0, HALF, 3, C.BARK)
	return c

## eyes open, eyes shut, and the shadow on the curtain of the one who is not it.
static func child(girl: bool) -> Canvas:
	var out: Canvas = Canvas.new(CHILD.x * 3, CHILD.y)
	var b: People.Build = People.jack(9, girl)
	for look: int in range(3):
		var pose: People.Pose = People.idle(b, 0.0)
		pose.blink = look == 1
		var body: Canvas = People.draw(b, pose, 0.0, Callable(), ZOOM, 0.06)
		var face: Vector2i = Portraits.features(body, b, 0, ZOOM)
		var here: Canvas = Canvas.new(CHILD.x, CHILD.y)
		here.blit(body, CHILD.x / 2 - body.w / 2, 34 - face.y)
		if look == 2:
			_fall_on_the_curtain(here)
		else:
			_stand_against_the_light(here)
		out.blit(here, CHILD.x * look, 0)
	return out

static func _stand_against_the_light(c: Canvas) -> void:
	var before: Canvas = Canvas.new(c.w, c.h)
	before.px = c.px.duplicate()
	for y: int in range(c.h):
		for x: int in range(c.w):
			var tone: int = before.at(x, y)
			if tone == C.NONE:
				continue
			if y > 0 and before.at(x, y - 1) == C.NONE:
				c.put(x, y, C.RUST)
			else:
				c.put(x, y, IN_THE_SHADE.get(tone, tone))

static func _fall_on_the_curtain(c: Canvas) -> void:
	for y: int in range(c.h):
		for x: int in range(c.w):
			if c.at(x, y) != C.NONE:
				c.put(x, y, C.BARK if C.BAYER[(y & 3) * 4 + (x & 3)] < 10 else C.NONE)
