class_name FloatPage
extends Page
## a float on still water, and then not so still.

const TIP: Vector2 = Vector2(215, 15)
const SPOT: Vector2 = Vector2(112, 96)
const FLOAT_CELL: Vector2 = Vector2(44, 34)
const WATERLINE: Vector2 = Vector2(22, 22)

enum Shown { UP, UNDER, FISH }

var _cast: float = 0.0
var _under: bool = false
var _caught_for: float = -1.0
var _ringing: float = 9.0

func _init() -> void:
	super(11)

func cast(progress: float) -> void:
	if _cast < 1.0 and progress >= 1.0:
		_ringing = 0.0
	_cast = progress

func pull_under(under: bool) -> void:
	_under = under
	_ringing = 0.0

func land_it() -> void:
	_caught_for = 0.0

func _process(delta: float) -> void:
	_ringing += delta
	if _under and _ringing > 0.7:
		_ringing = 0.0
	if _caught_for >= 0.0:
		_caught_for += delta
	super(delta)

func paint(on: Control) -> void:
	if _cast <= 0.0:
		return
	var at: Vector2 = TIP.lerp(SPOT, _cast) - Vector2(0, sin(_cast * PI) * 46.0)
	var shown: Shown = Shown.UP
	if _caught_for >= 0.0:
		var up: float = minf(_caught_for * 2.4, 1.0)
		at = SPOT.lerp(TIP + Vector2(-18, 74), up) + Vector2(sin(_caught_for * 7.0) * 9.0 * exp(-_caught_for * 0.6), 0) * up
		shown = Shown.FISH
		_drops(on, at)
	elif _under:
		shown = Shown.UNDER
	elif _cast >= 1.0:
		at.y += sin(time * 2.2) * 1.4
	if _ringing < 1.0 and _cast >= 1.0:
		strip(on, preload(ART + "rings.png"), 4, int(_ringing * 4.0), SPOT - Vector2(40, 13))
	_line(on, at + Vector2(12 if shown == Shown.FISH else 0, -10 if shown == Shown.UP else -4))
	strip(on, preload(ART + "float.png"), 3, shown, at - WATERLINE)

func _line(on: Control, to: Vector2) -> void:
	var slack: float = 26.0 if _caught_for < 0.0 and not _under else 0.0
	var last: Vector2 = TIP
	for i: int in range(1, 25):
		var t: float = i / 24.0
		var next: Vector2 = TIP.lerp(to, t) + Vector2(0, sin(t * PI) * slack)
		on.draw_line(last, next, Palette.FROST, 1.0)
		last = next

func _drops(on: Control, from: Vector2) -> void:
	for i: int in range(6):
		var fallen: float = fmod(_caught_for * 1.3 + i * 0.17, 1.0)
		if _caught_for < 2.4:
			on.draw_rect(Rect2((from + Vector2(i * 5 - 14, 8 + fallen * fallen * 60.0)).round(), Vector2(1, 2)), Palette.FROST)
