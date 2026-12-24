class_name Plate
extends Node2D
## his own plate at the table. every piece is eaten or kept back in a napkin, and the player says which.

const PIECES: int = 6

var eaten: int = 0
var kept: int = 0
var keeping: bool = false

func finish() -> void:
	while eaten + kept < PIECES:
		var act: Act = Act.new(Act.How.TAP, "", 0.0, Vector2(240, 214))
		var name_it: Callable = func(_progress: float, _busy: bool) -> void: act.verb = "keep it" if keeping else "eat it"
		await Act.ask(self, act, name_it)
		if keeping:
			kept += 1
		else:
			eaten += 1
		Sound.tick()
		queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("move_left") or event.is_action_pressed("move_right"):
		keeping = event.is_action_pressed("move_right")
		Sound.tick()
		queue_redraw()
		get_viewport().set_input_as_handled()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Palette.TIMBER)
	draw_circle(Vector2(240, 130), 62, Palette.PALE_STEEL)
	draw_circle(Vector2(240, 130), 48, Palette.FROST)
	for i: int in range(PIECES - eaten - kept):
		draw_rect(Rect2(212 + (i % 3) * 20, 114 + (i / 3) * 18, 14, 11), Palette.PINE)
	draw_rect(Rect2(360, 90, 70, 80), Palette.HEARTH if keeping else Palette.PAPER_MID)
	for i: int in range(kept):
		draw_rect(Rect2(370 + (i % 3) * 18, 110 + (i / 3) * 18, 14, 11), Palette.PINE)
	draw_rect(Rect2(60, 110, 60, 40), Palette.HEARTH if not keeping else Palette.PAPER_MID)
