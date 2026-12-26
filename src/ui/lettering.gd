class_name Lettering
extends RefCounted
## measures, wraps and draws text. everything written on screen goes through here, which is what lets
## the text size and the plain reading font reach all of it.

enum Face { SPOKEN, PRINTED }

const FONTS: String = "res://assets/fonts/fonts.json"
const NAMES: Dictionary = {Face.SPOKEN: "dialogue", Face.PRINTED: "institutional"}
const PLAIN_SIZE: int = 9
const CELL: Vector2i = Vector2i(8, 9)
const SPACE: int = 3
## digits are all as wide as each other, so that numbers stand under each other.
const DIGIT: int = 5
const WAIST: int = 4

static var _faces: Dictionary = {}
static var _plain: FontVariation

static func scale() -> int:
	return 2 if Settings.on("large_text") else 1

static func line_height(face: Face, scaled: int = 0) -> int:
	var by: int = scaled if scaled > 0 else scale()
	return 14 * by if Settings.on("reading_font") else int(_face(face)["line"]) * by

## from the top of a line down to where the letters stand.
static func foot(scaled: int = 0) -> int:
	return (10 if Settings.on("reading_font") else 7) * (scaled if scaled > 0 else scale())

static func measure(text: String, face: Face, scaled: int = 0) -> float:
	var by: int = scaled if scaled > 0 else scale()
	if Settings.on("reading_font"):
		return _plain_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, PLAIN_SIZE * by).x
	var width: float = 0.0
	for character: String in text:
		width += _advance(character, face, by)
	return width

static func wrap(text: String, face: Face, width: float, scaled: int = 0) -> PackedStringArray:
	var lines: PackedStringArray = []
	for paragraph: String in text.split("\n"):
		var line: String = ""
		for word: String in paragraph.split(" "):
			var longer: String = word if line.is_empty() else line + " " + word
			if line.is_empty() or measure(longer, face, scaled) <= width:
				line = longer
			else:
				lines.append(line)
				line = word
		lines.append(line)
	return lines

## wobble is how unsteady the hand is, 0 for print. the same seed always gives the same line.
static func draw(on: CanvasItem, at: Vector2, line: String, face: Face, color: Color, scaled: int = 0,
		italic: bool = false, wobble: int = 0, wobble_seed: int = 7) -> void:
	var by: int = scaled if scaled > 0 else scale()
	if Settings.on("reading_font"):
		on.draw_string(_plain_font(), at + Vector2(0, foot(by)), line, HORIZONTAL_ALIGNMENT_LEFT, -1, PLAIN_SIZE * by, color)
		return
	var data: Dictionary = _face(face)
	var pen: float = at.x
	for i: int in range(line.length()):
		var glyph: Variant = data["glyphs"].get(_as_drawn(line[i], face))
		var y: float = at.y
		if wobble != 0:
			y += int(sin(float(i + wobble_seed) * 2.399) * wobble + 0.5) * by
		if glyph == null:
			on.draw_char(ThemeDB.fallback_font, Vector2(pen, y + 7 * by), line[i], 8 * by, color)
		elif italic:
			# they lean by one pixel and no more, or they run into each other
			for half: int in range(2):
				var slice: Rect2 = Rect2(glyph.position + Vector2(0, half * WAIST), Vector2(glyph.size.x, WAIST if half == 0 else glyph.size.y - WAIST))
				on.draw_texture_rect_region(data["sheet"], Rect2(Vector2(pen + (1 - half) * by, y + half * WAIST * by), slice.size * by), slice, color)
		else:
			on.draw_texture_rect_region(data["sheet"], Rect2(Vector2(pen, y), glyph.size * by), glyph, color)
		pen += _advance(line[i], face, by)

static func _as_drawn(character: String, face: Face) -> String:
	return character.to_lower() if _face(face)["lowercase"] else character

static func _advance(character: String, face: Face, by: int) -> float:
	var glyph: Variant = _face(face)["glyphs"].get(_as_drawn(character, face))
	if glyph != null:
		return (_face(face)["advance"] if face == Face.PRINTED else glyph.size.x + 1.0) * by
	# a name can hold any letter there is. the ones the pixel font lacks come from the plain one.
	return ceilf(ThemeDB.fallback_font.get_string_size(character, HORIZONTAL_ALIGNMENT_LEFT, -1, 8 * by).x) + by

static func _plain_font() -> FontVariation:
	if _plain == null:
		_plain = FontVariation.new()
		_plain.base_font = ThemeDB.fallback_font
		_plain.spacing_glyph = 1
		_plain.spacing_space = 2
	return _plain

static func _face(face: Face) -> Dictionary:
	if _faces.is_empty():
		var stored: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FONTS))
		for id: Face in NAMES:
			_faces[id] = _cut(stored[NAMES[id]], id == Face.SPOKEN)
	return _faces[face]

## the font file is rows of "#" and ".". this puts every letter side by side in one texture. a fitted
## face gives an i no more room than an i needs, print keeps to its grid.
static func _cut(stored: Dictionary, fitted: bool) -> Dictionary:
	var letters: Array = stored["glyphs"].keys()
	var sheet: Image = Image.create_empty(CELL.x * letters.size(), CELL.y, false, Image.FORMAT_LA8)
	var glyphs: Dictionary = {}
	for i: int in range(letters.size()):
		var rows: Array = stored["glyphs"][letters[i]]
		for y: int in range(rows.size()):
			for x: int in range(rows[y].length()):
				if rows[y][x] == "#":
					sheet.set_pixel(i * CELL.x + x, y, Color.WHITE)
		var cell: Rect2i = Rect2i(Vector2i(i * CELL.x, 0), CELL)
		var ink: Rect2i = sheet.get_region(cell).get_used_rect()
		if fitted and String(letters[i]).is_valid_int():
			cell = Rect2i(ink.get_center().x + cell.position.x - DIGIT / 2, 0, DIGIT, CELL.y)
		elif fitted:
			cell = Rect2i(cell.position.x + ink.position.x, 0, ink.size.x if ink.has_area() else SPACE, CELL.y)
		glyphs[letters[i]] = Rect2(cell)
	return {
		"sheet": ImageTexture.create_from_image(sheet),
		"glyphs": glyphs,
		"advance": int(stored["advance"]),
		"line": int(stored["lineHeight"]),
		"lowercase": stored["case"] == "lowercase only by design",
	}
