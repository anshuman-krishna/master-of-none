class_name TradesSheet
extends Control
## the ten trades, how far he is with each, and the line that is there from the first day.

const REMARK: String = "mastery: requires certification"

var lit: String = ""

func _init(trade: String = "") -> void:
	lit = trade

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Settings.changed.connect(queue_redraw)
	Sound.play("page")

func _draw() -> void:
	var face: Lettering.Face = Lettering.Face.PRINTED
	var line: int = Lettering.line_height(face) + 2
	var ids: Array = SkillSystem.get_trade_ids()
	# in large text the ten do not fit, so only the one in question is listed
	if ids.size() * line > 190:
		ids = [lit if not lit.is_empty() else "repair"]
	var wide: float = minf(440, 250 * Lettering.scale())
	var tall: float = (ids.size() + 2) * line + 22
	var r: Rect2 = Rect2(Vector2(480 - wide, 270 - tall) * 0.5, Vector2(wide, tall)).abs()
	draw_rect(Rect2(Vector2.ZERO, size), Color(Palette.NIGHT, 0.55))
	Frames.sheet(self, r)
	var pen: Vector2 = r.position + Vector2(12, 9)
	for id: String in ids:
		var level: int = SkillSystem.get_level(id)
		var ink: Color = Palette.EMBER if id == lit else (Palette.INK if level > 0 else Palette.STONE)
		Lettering.draw(self, pen, SkillSystem.get_display_name(id), face, ink)
		var bar: Rect2 = Rect2(pen.x + 90 * Lettering.scale(), pen.y + line * 0.5 - 3, wide - 24 - 118 * Lettering.scale(), 4)
		draw_rect(bar, Palette.PALE_STEEL)
		if level > 0:
			draw_rect(Rect2(bar.position, Vector2(maxf(2.0, bar.size.x * level / 100.0), bar.size.y)), ink)
		Lettering.draw(self, Vector2(r.end.x - 12 - Lettering.measure(str(level), face), pen.y), str(level), face, ink)
		pen.y += line
	draw_rect(Rect2(pen.x, pen.y + 4, wide - 24, 1), Palette.PALE_STEEL)
	Lettering.draw(self, pen + Vector2(0, 9), REMARK, face, Palette.STONE)
