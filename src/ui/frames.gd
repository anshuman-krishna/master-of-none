class_name Frames
extends RefCounted
## the three kinds of box in the game: paper for speech, purple hatching for thoughts, a printed sheet
## for documents. drawn, not pictures, because they have to grow with the text.

## how large a portrait is with its frame.
const PORTRAIT: float = 50.0

static var _hatch: ImageTexture

static func paper(on: CanvasItem, r: Rect2) -> void:
	on.draw_rect(r, Palette.INK)
	on.draw_rect(r.grow(-1), Palette.DOCUMENT)
	on.draw_rect(Rect2(r.position + Vector2(1, 1), Vector2(r.size.x - 2, 1)), Palette.CLINIC_WHITE)
	on.draw_rect(Rect2(r.position + Vector2(1, r.size.y - 2), Vector2(r.size.x - 2, 1)), Palette.PAPER_MID)

static func thought(on: CanvasItem, r: Rect2) -> void:
	on.draw_rect(r, Palette.INK)
	on.draw_texture_rect(_hatching(), r.grow(-1), true)
	on.draw_rect(Rect2(r.grow(-4)).grow(-0.5), Palette.STONE, false, 1.0)

static func sheet(on: CanvasItem, r: Rect2) -> void:
	on.draw_rect(r, Palette.INK)
	on.draw_rect(r.grow(-1), Palette.CLINIC_WHITE)

static func portrait(on: CanvasItem, at: Vector2, who: Texture2D) -> void:
	var r: Rect2 = Rect2(at, Vector2(PORTRAIT, PORTRAIT))
	on.draw_rect(r, Palette.INK)
	on.draw_rect(r.grow(-1), Palette.PAPER_MID)
	on.draw_texture(who, at + Vector2(2, 2))

static func tag(on: CanvasItem, at: Vector2, name: String) -> void:
	var width: float = Lettering.measure(name, Lettering.Face.SPOKEN)
	var r: Rect2 = Rect2(at, Vector2(width + 5, Lettering.line_height(Lettering.Face.SPOKEN)))
	on.draw_rect(r, Palette.INK)
	on.draw_rect(r.grow(-1), Palette.PAPER_MID)
	Lettering.draw(on, at + Vector2(3, 1), name, Lettering.Face.SPOKEN, Palette.INK)

static func _hatching() -> ImageTexture:
	if _hatch == null:
		var image: Image = Image.create_empty(4, 4, false, Image.FORMAT_RGB8)
		for y: int in range(4):
			for x: int in range(4):
				image.set_pixel(x, y, Palette.NIGHT if (x + y) % 4 == 3 else Palette.MEMORY_PURPLE)
		_hatch = ImageTexture.create_from_image(image)
	return _hatch
