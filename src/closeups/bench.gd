class_name Bench
extends Node2D
## the jeep on its back on the floor, open. two clips gone green, one wire off its post.

const CLIPS: Array[Vector2] = [Vector2(190, 130), Vector2(230, 130)]
const POST: Vector2 = Vector2(300, 150)
## going back and forth is what scrapes. leaning on one side works too, only slower.
const PER_TURN: float = 0.11
const PER_SECOND: float = 0.16

var clean: Array[float] = [0.0, 0.0]
var twisted: float = 0.0
var spin: float = 0.0
var coin: Vector2 = Vector2(190, 150)

var _last_side: float = 0.0

func scrape(clip: int) -> void:
	await Act.steer(self, "scrape", ["move_left", "move_right"], func(act: Act) -> void:
		var side: float = Input.get_axis("move_left", "move_right")
		if absf(side) > 0.3:
			if signf(side) != _last_side:
				_last_side = signf(side)
				act.progress = minf(act.progress + PER_TURN, 1.0)
				Sound.step("stone")
			act.progress = minf(act.progress + PER_SECOND * get_process_delta_time(), 1.0)
		coin = CLIPS[clip] + Vector2(_last_side * 7.0, 14)
		clean[clip] = act.progress
		queue_redraw(), CLIPS[clip] + Vector2(0, -44))

func twist() -> void:
	await Act.hold(self, "twist", 2.4, POST + Vector2(0, -44), func(progress: float, _busy: bool) -> void:
		twisted = progress
		queue_redraw())

func run_wheels(seconds: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_method(func(value: float) -> void:
		spin = value
		queue_redraw(), 0.0, seconds * 14.0, seconds)
	await tween.finished

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Palette.BARK)
	draw_rect(Rect2(150, 90, 190, 90), Palette.EMBER)
	for i: int in range(2):
		draw_rect(Rect2(CLIPS[i] - Vector2(8, 10), Vector2(16, 20)), Palette.LEAF.lerp(Palette.PALE_STEEL, clean[i]))
	draw_circle(POST, 6, Palette.BRASS)
	draw_line(Vector2(330, 110), POST + Vector2(20, -20) * (1.0 - twisted), Palette.CALICO_RED, 2)
	draw_circle(coin, 7, Palette.BRASS)
	for corner: Vector2 in [Vector2(150, 84), Vector2(330, 84), Vector2(150, 186), Vector2(330, 186)]:
		draw_circle(corner, 14, Palette.NIGHT)
		draw_line(corner, corner + Vector2.from_angle(spin) * 12, Palette.CONCRETE, 2)
