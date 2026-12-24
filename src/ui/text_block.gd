class_name TextBlock
extends Control
## a paragraph that wraps to its own width.

@export_multiline var text: String = "":
	set(value):
		text = value
		_lay_out()
@export var face: Lettering.Face = Lettering.Face.SPOKEN:
	set(value):
		face = value
		_lay_out()
@export var color: Color = Palette.FROST:
	set(value):
		color = value
		queue_redraw()
@export var align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
## 0 follows the text size setting.
@export var fixed_scale: int = 0
@export var italic: bool = false
@export var wobble: int = 0

## how many characters are showing. -1 is all of them.
var shown: int = -1:
	set(value):
		shown = value
		queue_redraw()

var _lines: PackedStringArray = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_lay_out)
	Settings.changed.connect(_lay_out)
	_lay_out()

func height_for(width: float) -> float:
	return Lettering.wrap(text, face, width, fixed_scale).size() * Lettering.line_height(face, fixed_scale)

func _lay_out() -> void:
	if is_inside_tree():
		_lines = Lettering.wrap(text, face, maxf(size.x, 8.0), fixed_scale)
		queue_redraw()

func _draw() -> void:
	var left: int = shown if shown >= 0 else text.length()
	var y: float = 0.0
	for i: int in range(_lines.size()):
		var line: String = _lines[i]
		var x: float = 0.0
		if align != HORIZONTAL_ALIGNMENT_LEFT:
			var spare: float = size.x - Lettering.measure(line, face, fixed_scale)
			x = floorf(spare * (0.5 if align == HORIZONTAL_ALIGNMENT_CENTER else 1.0))
		Lettering.draw(self, Vector2(x, y), line.left(left), face, color, fixed_scale, italic, wobble, 7 + i * 13)
		# the space or line break that was swallowed by wrapping counts as read
		left -= line.length() + 1
		if left <= 0:
			return
		y += Lettering.line_height(face, fixed_scale)
