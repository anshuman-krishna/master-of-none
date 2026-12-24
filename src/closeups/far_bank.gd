class_name FarBank
extends Node2D
## the lake from his window, late. somebody very small on the other side.

const HORIZON: float = 104.0
const PACE: float = 1.6

var _figure: Sprite2D = Sprite2D.new()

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
	var window: Sprite2D = Sprite2D.new()
	window.texture = preload("res://assets/sprites/closeups/window.png")
	window.centered = false
	add_child(window)

func somebody() -> void:
	_figure.show()

func _process(delta: float) -> void:
	if _figure.visible:
		_figure.position.x -= PACE * delta
