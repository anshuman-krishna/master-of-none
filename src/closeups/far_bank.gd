class_name FarBank
extends Node2D
## the lake from his window, late. somebody very small on the other side, and something smaller.

const HORIZON: float = 104.0
const PACE: float = 1.6

var _figure: Sprite2D = Sprite2D.new()
var _behind: Sprite2D = Sprite2D.new()
var _hurries: bool = false

func _ready() -> void:
	var lake: Lake = Lake.new()
	lake.size = Vector2(480, 270)
	lake.horizon = HORIZON
	lake.light = "dusk"
	add_child(lake)
	_figure.texture = preload("res://assets/sprites/shore/figure.png")
	_figure.hframes = 2
	_figure.position = Vector2(300, HORIZON - 4)
	_figure.hide()
	add_child(_figure)
	_behind.texture = preload("res://assets/sprites/shore/small_figure.png")
	_behind.position = _figure.position + Vector2(19, 3)
	_behind.hide()
	add_child(_behind)
	var window: Sprite2D = Sprite2D.new()
	window.texture = preload("res://assets/sprites/closeups/window.png")
	window.centered = false
	add_child(window)

func somebody() -> void:
	_figure.show()
	_behind.show()

func _process(delta: float) -> void:
	if not _figure.visible:
		return
	_figure.position.x -= PACE * delta
	# in stops and starts, as they do
	var gap: float = _behind.position.x - _figure.position.x
	if gap > 22.0 or gap < 13.0:
		_hurries = gap > 22.0
	if _hurries:
		_behind.position.x -= PACE * 5.0 * delta
