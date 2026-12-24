class_name Page
extends Node2D
## a year on one page: two small pictures, a big one the player has a hand in, and the same strip of
## shore every time. they come up one after another.

const ART: String = "res://assets/sprites/pages/"
const PANELS: Array[Rect2] = [Rect2(12, 10, 146, 92), Rect2(12, 108, 146, 78), Rect2(164, 10, 304, 176), Rect2(12, 192, 456, 68)]
const PICTURES: Array[String] = ["a", "b", "work", "shore"]
const WORK: int = 2
const SHORE: int = 3
## jack is in the first picture of these, so there are two of it.
const WITH_JACK: Array[int] = [10, 11, 13, 15]

var panels: Array[Control] = []
var time: float = 0.0

func _init(year: int) -> void:
	for i: int in range(PANELS.size()):
		var panel: Control = Control.new()
		panel.position = PANELS[i].position + Vector2.ONE
		panel.size = PANELS[i].size - Vector2(2, 2)
		panel.clip_contents = true
		panel.modulate.a = 0.0
		var who: String = "_" + GameState.who() if i == 0 and year in WITH_JACK else ""
		var picture: Texture2D = load("%s%d_%s%s.png" % [ART, year, PICTURES[i], who])
		panel.draw.connect(func() -> void:
			panel.draw_texture(picture, Vector2.ZERO)
			if i == WORK:
				paint(panel))
		add_child(panel)
		panels.append(panel)

## whatever moves in the big picture. points count from its corner.
func paint(_on: Control) -> void:
	pass

func reveal(panel: int, seconds: float = 0.9) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(panels[panel], "modulate:a", 1.0, seconds)
	await tween.finished

func below() -> Vector2:
	return Vector2(PANELS[WORK].get_center().x, PANELS[WORK].end.y - 14)

func _process(delta: float) -> void:
	time += delta
	panels[WORK].queue_redraw()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Palette.DOCUMENT)
	for i: int in range(PANELS.size()):
		draw_rect(PANELS[i], Color(Palette.INK, panels[i].modulate.a))

static func strip(on: Control, sheet: Texture2D, frames: int, frame: int, at: Vector2) -> void:
	var cell: Vector2 = Vector2(sheet.get_width() / float(frames), sheet.get_height())
	on.draw_texture_rect_region(sheet, Rect2(at.round(), cell), Rect2(Vector2(cell.x * frame, 0), cell))
