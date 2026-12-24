extends Node
## everything heard. names are looked up in data/audio/sounds.json, which also holds the words for
## players who read their sounds.

signal heard(caption: String)

const LIST: String = "res://data/audio/sounds.json"
const VOICES: int = 8

var _sounds: Dictionary = {}
var _steps: Dictionary = {}
var _voices: Array[AudioStreamPlayer] = []
var _beds: Dictionary = {}

func _ready() -> void:
	_sounds = JSON.parse_string(FileAccess.get_file_as_string(LIST))
	_steps = JSON.parse_string(FileAccess.get_file_as_string("res://data/audio/footsteps.json"))
	for i: int in range(VOICES):
		var voice: AudioStreamPlayer = AudioStreamPlayer.new()
		voice.bus = "SFX"
		add_child(voice)
		_voices.append(voice)

func play(sound: String, louder: float = 0.0, pitch: float = 1.0) -> void:
	var entry: Dictionary = _sounds[sound]
	_start(load(entry["file"]), entry["db"] + louder, pitch)
	if entry.has("caption"):
		heard.emit(entry["caption"])

func step(surface: String) -> void:
	var clips: Array = _steps[surface]
	_start(load(clips.pick_random()), -9.0, randf_range(0.92, 1.08))

func tick() -> void:
	_start(load(_steps["wood"][0]), -16.0, 1.6)

## something that goes on in the background until it is told to stop.
func bed(sound: String, fade: float = 1.5, louder: float = 0.0) -> void:
	var entry: Dictionary = _sounds[sound]
	if not _beds.has(sound):
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.stream = load(entry["file"])
		player.bus = entry.get("bus", "SFX")
		player.volume_db = -60.0
		add_child(player)
		player.play()
		_beds[sound] = player
		if entry.has("caption"):
			heard.emit(entry["caption"])
	_slide(_beds[sound], entry["db"] + louder, fade)

func hush(sound: String, fade: float = 1.5) -> void:
	if _beds.has(sound):
		var player: AudioStreamPlayer = _beds[sound]
		_beds.erase(sound)
		_slide(player, -60.0, fade).tween_callback(player.queue_free)

func silence(fade: float = 1.0) -> void:
	for sound: String in _beds.keys():
		hush(sound, fade)

## for the very end. the mixer gives a stopped sound back a moment later, and only while the game still
## runs. whatever it has not given back by then is never freed.
func fall_silent() -> void:
	for player: AudioStreamPlayer in get_children():
		player.stop()
	var enough: int = Time.get_ticks_msec() + 250
	while Time.get_ticks_msec() < enough:
		await get_tree().process_frame

func _slide(player: AudioStreamPlayer, to: float, seconds: float) -> Tween:
	var tween: Tween = player.create_tween()
	tween.tween_property(player, "volume_db", to, maxf(seconds, 0.01))
	return tween

func _start(stream: AudioStream, db: float, pitch: float) -> void:
	for voice: AudioStreamPlayer in _voices:
		if not voice.playing:
			voice.stream = stream
			voice.volume_db = db
			voice.pitch_scale = pitch
			voice.play()
			return
