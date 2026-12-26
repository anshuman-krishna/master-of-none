class_name Telling
extends Node
## plays the chapter from some beat to its end, saving before each. freeing it is how the chapter is
## left: whatever it or a beat was still waiting for goes with it.

signal finished
signal beat_over(skipped: bool)

var stage: Stage
var beat: Beat

func tell(from: String) -> void:
	for i: int in range(maxi(0, Chapter.index_of(from)), Chapter.BEATS.size()):
		await _play(Chapter.BEATS[i])
	finished.emit()

func skip() -> void:
	beat_over.emit(true)

func _process(delta: float) -> void:
	GameState.seconds_played += delta

func _play(entry: Dictionary) -> void:
	GameState.beat = entry["id"]
	SaveManager.save_game()
	beat = Chapter.script_of(entry["id"]).new()
	beat.stage = stage
	beat.age = entry["age"]
	add_child(beat)
	var skipped: bool = false
	if beat.hard and Settings.on("ask_before_hard_scenes"):
		stage.cover.cut()
		skipped = not await stage.menus.ask_about_next()
	if not skipped:
		_perform.call_deferred(beat)
		skipped = await beat_over
	var summary: String = beat.summary
	beat.settle()
	beat.queue_free()
	beat = null
	stage.clear()
	if skipped:
		Sound.silence(0.6)
		stage.cover.cut()
		await stage.cover.write(summary)

func _perform(what: Beat) -> void:
	await what.play()
	beat_over.emit(false)
