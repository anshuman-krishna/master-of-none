class_name MenuPage
extends Control
## words on a dark sheet with a menu under them, all from one left edge. when they do not fit, they are
## turned over a page at a time and the menu waits on the last one.

const HIGHEST: float = 18.0
const LOWEST: float = 262.0

var menu: Menu = Menu.new()

var _heading: String
var _body: String
var _rows: Array[Dictionary] = []
var _dark: float = 0.92
var _top: float = HIGHEST
var _text: TextBlock = TextBlock.new()
var _pages: PackedStringArray = []
var _page: int = 0

func _init(heading: String, body: String, rows: Array[Dictionary], back: Callable = Callable()) -> void:
	_heading = heading
	_body = body
	_rows = rows
	if back.is_valid():
		menu.backed_out.connect(back)

## where the writing on a page begins and ends, from left to right.
static func column() -> Vector2:
	return Vector2(40, 440) if Lettering.scale() > 1 else Vector2(100, 380)

static func put_in_column(rows: Menu, y: float) -> void:
	rows.position = Vector2(column().x - Menu.MARGIN, y)
	rows.size = Vector2(column().y - rows.position.x, LOWEST - y)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_text.color = Palette.PALE_STEEL
	add_child(_text)
	add_child(menu)
	Settings.changed.connect(_lay_out)
	_lay_out()

func _lay_out() -> void:
	var line: int = Lettering.line_height(Lettering.Face.SPOKEN)
	var wide: float = column().y - column().x
	var head: float = 0.0 if _heading.is_empty() else line + 8.0
	var rows_need: float = mini(_rows.size(), 4 if not _body.is_empty() else 99) * menu.row_height()
	var room: float = LOWEST - HIGHEST - head - 12.0
	_pages = _turn_into_pages(room - menu.row_height(), room - rows_need)
	_page = clampi(_page, 0, _pages.size() - 1)
	_text.text = _pages[_page]
	var body: float = 0.0 if _body.is_empty() else _tall(_text.text) + 12.0
	_text.size = Vector2(wide, body)
	# a little above the middle, but a page that is turned over stays where it is
	_top = HIGHEST if _pages.size() > 1 else maxf(HIGHEST, floorf((270.0 - head - body - rows_need) * 0.42))
	_text.position = Vector2(column().x, _top + head)
	put_in_column(menu, _top + head + body)
	if _page >= _pages.size() - 1:
		menu.fill(_rows, menu.picked if menu.rows == _rows else 0)
	else:
		menu.fill([Menu.press_row("more", _turn_over)] as Array[Dictionary])
	queue_redraw()

## a page ends where a paragraph does, or at least a sentence. the last one has the rows under it.
func _turn_into_pages(room: float, room_over_rows: float) -> PackedStringArray:
	if _body.is_empty() or _tall(_body) <= room_over_rows:
		return [_body]
	var pages: PackedStringArray = []
	var paragraphs: PackedStringArray = _body.split("\n", false)
	for paragraph: String in paragraphs:
		var sentences: PackedStringArray = paragraph.split(". ")
		var page: String = sentences[0]
		for i: int in range(1, sentences.size()):
			var is_last: bool = i == sentences.size() - 1 and paragraph == paragraphs[-1]
			if _tall(page + ". " + sentences[i]) > (room_over_rows if is_last else room):
				pages.append(page + ".")
				page = sentences[i]
			else:
				page += ". " + sentences[i]
		pages.append(page)
	return pages

func _tall(text: String) -> float:
	return Lettering.wrap(text, Lettering.Face.SPOKEN, column().y - column().x).size() * Lettering.line_height(Lettering.Face.SPOKEN)

func _turn_over() -> void:
	_page += 1
	_lay_out()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Palette.NIGHT, _dark))
	if not _heading.is_empty():
		Lettering.draw(self, Vector2(column().x, _top), _heading, Lettering.Face.SPOKEN, Palette.FROST)
