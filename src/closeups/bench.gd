class_name Bench
extends Node2D
## the jeep on its back on the floor, open. two clips gone green, one wire off its post.

const ART: String = "res://assets/sprites/closeups/"
const CLIPS: Array[Vector2] = [Vector2(166, 112), Vector2(166, 152)]
const POST: Vector2 = Vector2(316, 130)
const WIRE_FROM: Vector2 = Vector2(254, 111)
const WHEELS: Array[Vector2] = [Vector2(164, 50), Vector2(320, 50), Vector2(164, 216), Vector2(320, 216)]
## where the coin and the fingertip are in the pictures of his hand.
const COIN: Vector2 = Vector2(23, 16)
const FINGERTIP: Vector2 = Vector2(28, 14)
const OUT_OF_SIGHT: Vector2 = Vector2(400, 310)
## going back and forth is what scrapes. leaning on one side works too, only slower.
const PER_TURN: float = 0.11
const PER_SECOND: float = 0.16
const TURNS: int = 4

var clean: Array[float] = [0.0, 0.0]
var twisted: float = 0.0
var spin: float = 0.0

var _hand: Vector2 = OUT_OF_SIGHT
var _hand_to: Vector2 = OUT_OF_SIGHT
var _has_coin: bool = true
var _last_side: float = 0.0

func scrape(clip: int) -> void:
	_has_coin = true
	await Act.steer(self, "scrape", ["move_left", "move_right"], func(act: Act) -> void:
		act.here = CLIPS[clip]
		var side: float = Steering.way().x
		if absf(side) > 0.3:
			if signf(side) != _last_side:
				_last_side = signf(side)
				act.progress = minf(act.progress + PER_TURN, 1.0)
				Sound.play("scratch")
			act.progress = minf(act.progress + PER_SECOND * get_process_delta_time(), 1.0)
		_hand_to = CLIPS[clip] + Vector2(_last_side * 9.0, 2.0)
		clean[clip] = act.progress, CLIPS[clip] + Vector2(0, -26))
	_hand_to = OUT_OF_SIGHT

func twist() -> void:
	_has_coin = false
	await Act.hold(self, "twist", 2.4, POST + Vector2(0, -40), func(progress: float, _busy: bool) -> void:
		if int(progress * TURNS) > int(twisted * TURNS):
			Sound.play("twist")
		twisted = progress
		_hand_to = POST + Vector2.from_angle(progress * TAU * TURNS) * Vector2(7, 4) + Vector2(6, 6))
	_hand_to = OUT_OF_SIGHT

func run_wheels(seconds: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "spin", seconds * 26.0, seconds).set_ease(Tween.EASE_IN_OUT)
	Sound.bed("motor", 0.05)
	await tween.finished
	Sound.hush("motor", 0.2)

func _process(delta: float) -> void:
	_hand = _hand.lerp(_hand_to, 1.0 - exp(-delta * 16.0))
	queue_redraw()

func _draw() -> void:
	draw_texture(preload(ART + "bench.png"), Vector2.ZERO)
	for at: Vector2 in WHEELS:
		_strip(preload(ART + "bench_wheel.png"), 4, posmod(int(spin), 4), at)
	for i: int in range(CLIPS.size()):
		_strip(preload(ART + "bench_clip.png"), 6, mini(int(clean[i] * 6.0), 5), CLIPS[i])
	_wire()
	var hand: Texture2D = preload(ART + "hand_coin.png") if _has_coin else preload(ART + "hand_open.png")
	draw_texture(hand, (_hand - (COIN if _has_coin else FINGERTIP)).floor())

## it reaches for the post first and then goes around it.
func _wire() -> void:
	var there: float = clampf(twisted * 4.0, 0.0, 1.0)
	var end: Vector2 = Vector2(296, 84).lerp(POST + Vector2(-3, -4), there)
	var bend: Vector2 = Vector2(276, 74).lerp(Vector2(284, 92), there)
	var points: Array[Vector2] = []
	for i: int in range(33):
		var t: float = i / 32.0
		points.append(WIRE_FROM.lerp(bend, t).lerp(bend.lerp(end, t), t))
	var around: float = maxf(0.0, twisted - 0.25) / 0.75 * TAU * TURNS
	for i: int in range(int(around * 5.0)):
		var a: float = i / 5.0
		points.append(POST + Vector2.from_angle(a - 2.2) * (7.0 - a * 0.1) * Vector2(1.0, 0.8))
	for p: Vector2 in points:
		draw_rect(Rect2(p.floor() - Vector2(2, 2), Vector2(4, 4)), Palette.INK)
	for p: Vector2 in points:
		draw_rect(Rect2(p.floor() - Vector2(1, 1), Vector2(2, 2)), Palette.CALICO_RED)
	if there < 1.0:
		draw_rect(Rect2(end.floor() - Vector2(1, 1), Vector2(5, 2)), Palette.LAMPLIGHT)

func _strip(sheet: Texture2D, frames: int, frame: int, at: Vector2) -> void:
	var cell: Vector2 = Vector2(sheet.get_width() / float(frames), sheet.get_height())
	draw_texture_rect_region(sheet, Rect2((at - cell * 0.5).floor(), cell), Rect2(Vector2(cell.x * frame, 0), cell))
