class_name Cover
extends ColorRect
## black over the world, and the few words that are ever written on it.

var _tween: Tween

func _ready() -> void:
	color = Palette.NIGHT
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func cut() -> void:
	_stop()
	color.a = 1.0

func is_shut() -> bool:
	return color.a >= 1.0

func lift() -> void:
	_stop()
	color.a = 0.0

func shut(seconds: float) -> void:
	await _fade(1.0, seconds)

func open(seconds: float) -> void:
	await _fade(0.0, seconds)

## stays until the player presses on, or for a while if it is short enough to read in passing.
func write(text: String, seconds: float = 0.0) -> void:
	var words: TextBlock = TextBlock.new()
	words.align = HORIZONTAL_ALIGNMENT_CENTER
	words.text = TokenResolver.resolve(text, GameState.pronoun, GameState.player_tokens)
	words.modulate.a = 0.0
	add_child(words)
	words.size = Vector2(360, words.height_for(360))
	words.position = ((size - words.size) * 0.5).floor()
	var fade: Tween = words.create_tween()
	fade.tween_property(words, "modulate:a", 1.0, 0.8)
	if seconds > 0.0:
		fade.tween_interval(seconds)
	await fade.finished
	if seconds <= 0.0:
		var act: Act = Act.new(Act.How.TAP, "", 0.0, Vector2(240, 246))
		words.add_child(act)
		await act.done
	fade = words.create_tween()
	fade.tween_property(words, "modulate:a", 0.0, 0.6)
	await fade.finished
	words.queue_free()

func clear() -> void:
	_stop()
	for words: Node in get_children():
		words.queue_free()

func _stop() -> void:
	if _tween != null:
		_tween.kill()

func _fade(to: float, seconds: float) -> void:
	_stop()
	_tween = create_tween()
	_tween.tween_property(self, "color:a", to, maxf(seconds, 0.01))
	await _tween.finished
