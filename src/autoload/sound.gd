extends Node
## everything heard. names are looked up in data/audio/sounds.json, which holds the files, how loud they
## are in the mix, and the words for players who read their sounds.

signal heard(caption: String)

const LIST: String = "res://data/audio/sounds.json"
const FILES: String = "res://assets/audio/"
const VOICES: int = 10
const SILENT: float = -60.0
## as good as at once.
const CUT: float = 0.05

## a player that can be on its way to some other volume.
class Voice extends AudioStreamPlayer:
	var aim: float = SILENT
	var _slide: Tween

	func slide(to: float, seconds: float) -> void:
		stay()
		aim = to
		_slide = create_tween()
		_slide.tween_property(self, "volume_db", to, maxf(seconds, 0.01))

	func stay() -> void:
		if _slide != null:
			_slide.kill()

	## a cut does not wait for a tween, which would stand still in a pause.
	func leave(seconds: float, then: Callable) -> void:
		if seconds <= CUT:
			stop()
			then.call()
			return
		slide(SILENT, seconds)
		_slide.tween_callback(then)

var _sounds: Dictionary = {}
## for single sounds, one after another.
var _voices: Array[Voice] = []
## what goes on by itself.
var _beds: Dictionary = {}
var _around: Array[String] = []

func _ready() -> void:
	_sounds = JSON.parse_string(FileAccess.get_file_as_string(LIST))
	for i: int in range(VOICES):
		var voice: Voice = Voice.new()
		# menus tick while the game is paused
		voice.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(voice)
		_voices.append(voice)

func play(sound: String, louder: float = 0.0, pitch: float = 1.0) -> void:
	var entry: Dictionary = _sounds[sound]
	for voice: Voice in _voices:
		if not voice.playing:
			voice.stay()
			voice.stream = load(FILES + entry["files"].pick_random())
			voice.bus = entry.get("bus", "SFX")
			voice.volume_db = entry["db"] + louder
			var drift: float = entry.get("drift", 0.0)
			voice.pitch_scale = pitch * randf_range(1.0 - drift, 1.0 + drift)
			voice.play()
			break
	_describe(entry)

## a surface without a name makes no sound.
func step(surface: String, louder: float = 0.0, pitch: float = 1.0) -> void:
	if not surface.is_empty():
		play("step_" + surface, louder, pitch)

func tick() -> void:
	play("tick")

## a loop until it is told to stop, or a tune until it is over. asking again for one that is already
## there only changes how loud it is.
func bed(sound: String, fade: float = 1.5, louder: float = 0.0) -> void:
	var entry: Dictionary = _sounds[sound]
	var loud: float = entry["db"] + louder
	if not _beds.has(sound):
		var fresh: Voice = Voice.new()
		fresh.stream = load(FILES + entry["files"][0])
		fresh.bus = entry.get("bus", "SFX")
		fresh.volume_db = SILENT if fade > 0.0 else loud
		fresh.finished.connect(func() -> void:
			if _beds.get(sound) == fresh:
				_beds.erase(sound)
			fresh.queue_free())
		add_child(fresh)
		fresh.play()
		_beds[sound] = fresh
		_describe(entry)
	var there: Voice = _beds[sound]
	if there.aim != loud:
		there.slide(loud, fade)

func hush(sound: String, fade: float = 1.5) -> void:
	if _beds.has(sound):
		var there: Voice = _beds[sound]
		there.leave(fade, there.queue_free)
		_beds.erase(sound)
		_around.erase(sound)

## for what is only heard while somebody does it. can be asked every frame.
func during(sound: String, going: bool) -> void:
	if going:
		bed(sound, 0.08)
	else:
		hush(sound, 0.15)

## higher or lower while it plays, for things that turn.
func turn(sound: String, pitch: float) -> void:
	if _beds.has(sound):
		(_beds[sound] as Voice).pitch_scale = maxf(pitch, 0.05)

## what a place sounds like. whatever belonged to the last place and not to this one fades away.
func around(sounds: Array, fade: float = 1.5) -> void:
	for sound: String in _around.duplicate():
		if not sounds.has(sound):
			hush(sound, fade)
	_around.assign(sounds)
	for sound: String in _around:
		bed(sound, fade)

## one more, for the place that is here now.
func also(sound: String, fade: float = 1.5, louder: float = 0.0) -> void:
	if not _around.has(sound):
		_around.append(sound)
	bed(sound, fade, louder)

## everything, also what is already on its way out.
func silence(fade: float = 1.0) -> void:
	_beds.clear()
	_around.clear()
	for player: Voice in get_children():
		player.leave(fade, player.stop if _voices.has(player) else player.queue_free)

## for the very end. the mixer gives a stopped sound back a moment later, and only while the game still
## runs. whatever it has not given back by then is never freed.
func fall_silent() -> void:
	for player: AudioStreamPlayer in get_children():
		player.stop()
	var enough: int = Time.get_ticks_msec() + 250
	while Time.get_ticks_msec() < enough:
		await get_tree().process_frame

func _describe(entry: Dictionary) -> void:
	if entry.has("caption"):
		heard.emit(entry["caption"])
