class_name MapSheet
extends Control
## the paper map, out of a pocket for a moment. the road on it is the one the player drew.

const CREASES: int = 3
## enough to put the house and the shore out of sight.
const FOLD: int = 128

var _put_away: Callable

func _init(put_away: Callable) -> void:
	_put_away = put_away

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Sound.play("paper")

func _unhandled_input(event: InputEvent) -> void:
	for action: String in ["interact", "open_map", "pause", "ui_accept", "ui_cancel"]:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			_leave()
			return

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		accept_event()
		_leave()

func _leave() -> void:
	Sound.play("paper")
	_put_away.call()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Palette.NIGHT, 0.92))
	var sheet: Rect2 = Rect2(((size - MapPage.SHEET.size) * 0.5).floor(), MapPage.SHEET.size)
	draw_rect(sheet.grow(1), Palette.INK)
	draw_texture_rect_region(preload("res://assets/sprites/pages/13_work.png"), sheet, MapPage.SHEET)
	MapPage.draw_creases(self, CREASES, sheet)
	var road: PackedVector2Array = []
	for point: Array in GameState.road:
		road.append(Vector2(point[0], point[1]))
	MapPage.draw_road(self, road, sheet)
	if GameState.get_flag("corner_folded"):
		_fold_corner(Vector2(sheet.position.x, sheet.end.y - FOLD))

func _fold_corner(at: Vector2) -> void:
	for row: int in range(FOLD + 1):
		draw_rect(Rect2(at + Vector2(-1, row), Vector2(row + 1, 1)), Palette.NIGHT)
		draw_rect(Rect2(at + Vector2(row, row), Vector2(FOLD - row, 1)), Palette.CLINIC_WHITE)
		draw_rect(Rect2(at + Vector2(row, row), Vector2.ONE), Palette.INK)
	draw_rect(Rect2(at, Vector2(FOLD, 1)), Palette.PALE_STEEL)
	draw_rect(Rect2(at + Vector2(FOLD, 0), Vector2(1, FOLD)), Palette.ASH)
