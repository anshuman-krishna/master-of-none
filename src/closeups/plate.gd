class_name Plate
extends Node2D
## his own plate, under the lamp. every piece is eaten or goes under the edge of the table, and the
## player says which.

const ART: String = "res://assets/sprites/closeups/"
const ON_THE_PLATE: Array[Vector2] = [Vector2(210, 104), Vector2(246, 96), Vector2(276, 112), Vector2(206, 132), Vector2(240, 126), Vector2(270, 142)]
const ON_THE_NAPKIN: Array[Vector2] = [Vector2(200, 241), Vector2(232, 239), Vector2(264, 238), Vector2(214, 256), Vector2(246, 255), Vector2(278, 253)]
const MOUTH: Vector2 = Vector2(262, 292)
const EAT_LABEL: Vector2 = Vector2(240, 62)
const KEEP_LABEL: Vector2 = Vector2(240, 214)
const UNDER_THE_EDGE: float = 196.0
## where the fork ends and where the fingers close in the pictures of his hand.
const TINES: Vector2 = Vector2(8, 22)
const FINGERS: Vector2 = Vector2(28, 14)
const PIECE: Vector2 = Vector2(26, 18)
const KINDS: int = 3

var eaten: int = 0
var kept: int = 0
var keeping: bool = false

var _left: Array[int] = [0, 1, 2, 3, 4, 5]
var _under_the_table: Array[int] = []
var _held: int = -1
var _hand: Vector2 = MOUTH
var _hand_to: Vector2 = MOUTH
var _busy: bool = false
var _time: float = 0.0

func finish() -> void:
	while not _left.is_empty():
		var act: Act = Act.new(Act.How.TAP, "", 0.0)
		act.pointed_at = func(at: Vector2) -> void: keeping = at.y > UNDER_THE_EDGE
		var name_it: Callable = func(_progress: float, _doing: bool) -> void:
			act.verb = "keep it" if keeping else "eat it"
			act.at = KEEP_LABEL if keeping else EAT_LABEL
			act.other = "eat it" if keeping else "keep it"
			act.other_at = EAT_LABEL if keeping else KEEP_LABEL
			act.other_by.assign(["move_up"] if keeping else ["move_down"])
		_hand_to = _over(_left.front())
		await Act.ask(self, act, name_it)
		await _take(_left.front())

func _take(piece: int) -> void:
	_busy = true
	var where: Vector2 = ON_THE_NAPKIN[_under_the_table.size()] if keeping else MOUTH
	_hand_to = ON_THE_PLATE[piece]
	await _pause(0.22)
	_left.erase(piece)
	_held = piece
	Sound.play("paper" if keeping else "fork")
	_hand_to = where
	await _pause(0.4)
	_held = -1
	if keeping:
		kept += 1
		_under_the_table.append(piece)
	else:
		eaten += 1
	await _pause(0.2)
	_busy = false

func _over(piece: int) -> Vector2:
	return ON_THE_PLATE[piece] + (Vector2(16, 26) if keeping else Vector2(20, 12))

func _pause(seconds: float) -> Signal:
	return get_tree().create_timer(seconds, false).timeout

func _unhandled_input(event: InputEvent) -> void:
	for action: String in ["move_left", "move_right", "move_up", "move_down"]:
		if event.is_action_pressed(action) and not _busy:
			keeping = action in ["move_right", "move_down"]
			if not _left.is_empty():
				_hand_to = _over(_left.front())
			Sound.tick()
			get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if _dip(_time) <= 0.0 and _dip(_time + delta) > 0.0:
		Sound.play("page")
	_time += delta
	_hand = _hand.lerp(_hand_to, 1.0 - exp(-delta * 13.0))
	queue_redraw()

func _draw() -> void:
	draw_texture(preload(ART + "table.png"), Vector2.ZERO)
	for i: int in range(_under_the_table.size()):
		_draw_piece(_under_the_table[i], ON_THE_NAPKIN[i])
	for piece: int in _left:
		_draw_piece(piece, ON_THE_PLATE[piece])
	var dip: float = 0.0 if Settings.on("reduced_motion") else _dip(_time)
	draw_texture(preload(ART + "newspaper.png"), Vector2(80, -4 + roundf(dip)))
	if _held >= 0:
		_draw_piece(_held, _hand)
	draw_texture(preload(ART + "hand_open.png") if keeping else preload(ART + "hand_fork.png"), (_hand - (FINGERS if keeping else TINES)).round())

## somebody turns a page behind it from time to time. it never comes down.
func _dip(at: float) -> float:
	return maxf(0.0, sin(at * 0.7) - 0.8) * 12.0

func _draw_piece(piece: int, at: Vector2) -> void:
	draw_texture_rect_region(preload(ART + "pieces.png"), Rect2((at - PIECE * 0.5).round(), PIECE), Rect2(Vector2(PIECE.x * (piece % KINDS), 0), PIECE))
