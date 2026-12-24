class_name MenuPage
extends Control
## words on a dark sheet with a menu under them. when the words do not fit, they are turned over a
## page at a time and the menu waits on the last one.

var menu: Menu = Menu.new()

var _heading: String
var _body: String
var _rows: Array[Dictionary] = []
var _wide: float = 220.0
var _dark: float = 0.92
var _text: TextBlock = TextBlock.new()
var _pages: Array[String] = []
var _page: int = 0

func _init(heading: String, body: String, rows: Array[Dictionary], back: Callable = Callable(), wide: float = 220.0) -> void:
	_heading = heading
	_body = body
	_rows = rows
	_wide = wide
	if back.is_valid():
		menu.backed_out.connect(back)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_text.color = Palette.PALE_STEEL
	add_child(_text)
	add_child(menu)
	menu.centred = _rows.all(func(row: Dictionary) -> bool: return not row.has("value"))
	Settings.changed.connect(_lay_out)
	_lay_out()

func _lay_out() -> void:
	var line: int = Lettering.line_height(Lettering.Face.SPOKEN)
	var top: float = 18.0 + (line + 8.0 if not _heading.is_empty() else 0.0)
	var wide: float = 400.0 if Lettering.scale() > 1 else 320.0
	var rows_need: float = mini(_rows.size(), 4 if not _body.is_empty() else 99) * menu.row_height()
	var room_for: int = int((262.0 - top - (rows_need + 12.0 if not _body.is_empty() else 0.0)) / line)
	_pages.clear()
	if not _body.is_empty():
		var lines: PackedStringArray = Lettering.wrap(_body, Lettering.Face.SPOKEN, wide)
		for i: int in range(0, lines.size(), room_for):
			_pages.append("\n".join(lines.slice(i, i + room_for)))
	_page = clampi(_page, 0, maxi(0, _pages.size() - 1))
	_text.position = Vector2(floorf((480 - wide) * 0.5), top)
	_text.size = Vector2(wide, room_for * line)
	_text.text = _pages[_page] if not _pages.is_empty() else ""
	var below: float = top
	if not _pages.is_empty():
		below += _text.height_for(wide) + 12.0
	var last: bool = _page >= _pages.size() - 1
	var tall: float = 262.0 - below
	menu.position = Vector2(floorf((480 - _wide * Lettering.scale()) * 0.5) if _wide * Lettering.scale() < 460 else 10.0, below)
	menu.size = Vector2(minf(_wide * Lettering.scale(), 460), tall)
	if last:
		menu.fill(_rows, menu.picked if menu.rows == _rows else 0)
	else:
		menu.fill([Menu.press_row("more", _turn_over)] as Array[Dictionary])
	queue_redraw()

func _turn_over() -> void:
	_page += 1
	_lay_out()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Palette.NIGHT, _dark))
	if not _heading.is_empty():
		var wide: float = Lettering.measure(_heading, Lettering.Face.SPOKEN)
		Lettering.draw(self, Vector2(floorf((480 - wide) * 0.5), 18), _heading, Lettering.Face.SPOKEN, Palette.FROST)
