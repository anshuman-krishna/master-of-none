extends Node
## what the player has asked for: sound, text, comfort, keys. kept apart from the saves, so it outlives
## a run. a value that is missing, of the wrong type or out of range falls back to its default on its own;
## a broken settings file must never stop anybody from starting the game.

signal changed

const DEFAULTS: Dictionary = {
	"master_volume": 1.0,
	"music_volume": 0.8,
	"sfx_volume": 1.0,
	# the written pace is the slowest one. see docs/DIALOGUE_FORMAT.md on silences.
	"text_speed": 1.0,
	"large_text": false,
	"reading_font": false,
	"captions": true,
	"reduced_motion": false,
	"tap_instead_of_hold": false,
	"ask_before_hard_scenes": true,
	"whole_pixels": false,
	"fullscreen": false,
}
const RANGES: Dictionary = {
	"master_volume": Vector2(0.0, 1.0),
	"music_volume": Vector2(0.0, 1.0),
	"sfx_volume": Vector2(0.0, 1.0),
	"text_speed": Vector2(1.0, 3.0),
}
const BUSES: Dictionary = {"master_volume": "Master", "music_volume": "Music", "sfx_volume": "SFX"}
const PICTURE: Vector2 = Vector2(480, 270)
const REBINDABLE: Array[String] = ["move_up", "move_down", "move_left", "move_right", "interact", "open_map", "pause"]

var path: String = "user://settings.json"

var _values: Dictionary = DEFAULTS.duplicate()
var _keys: Dictionary = {}
var _buttons: Dictionary = {}

func _ready() -> void:
	load_file()

func on(option: String) -> bool:
	return _values[option]

func amount(option: String) -> float:
	return _values[option]

func put(option: String, value: Variant) -> void:
	if not _fits(option, value):
		push_error("settings: %s cannot be %s" % [option, value])
		return
	_values[option] = value
	_apply(option)
	changed.emit()

## the physical key a player chose for an action, or KEY_NONE while it is on the default ones.
func key_for(action: String) -> Key:
	return _keys.get(action, KEY_NONE)

func button_for(action: String) -> JoyButton:
	return _buttons.get(action, JOY_BUTTON_INVALID)

## gives the action this key and takes it away from whatever had it, by swapping, so no action is ever
## left without one. returns the action it swapped with, or "".
func bind_key(action: String, key: Key) -> String:
	return _bind(_keys, action, key, func(a: String) -> int: return first_key(a))

func bind_button(action: String, button: JoyButton) -> String:
	return _bind(_buttons, action, button, func(a: String) -> int: return first_button(a))

func reset_bindings() -> void:
	_keys.clear()
	_buttons.clear()
	_use_bindings()
	changed.emit()

func first_key(action: String) -> Key:
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventKey:
			return (event as InputEventKey).physical_keycode
	return KEY_NONE

func first_button(action: String) -> JoyButton:
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventJoypadButton:
			return (event as InputEventJoypadButton).button_index
	return JOY_BUTTON_INVALID

func save_file() -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("settings: cannot write %s: %s" % [path, error_string(FileAccess.get_open_error())])
		return
	var stored: Dictionary = _values.duplicate()
	stored["keys"] = _keys
	stored["buttons"] = _buttons
	file.store_string(JSON.stringify(stored, "\t"))
	file.close()

func load_file() -> void:
	_values = DEFAULTS.duplicate()
	_keys.clear()
	_buttons.clear()
	var json: JSON = JSON.new()
	if FileAccess.file_exists(path) and json.parse(FileAccess.get_file_as_string(path)) == OK and json.data is Dictionary:
		var stored: Dictionary = json.data
		for option: String in DEFAULTS:
			if stored.has(option) and _fits(option, stored[option]):
				_values[option] = stored[option]
		_read_bindings(stored.get("keys"), _keys)
		_read_bindings(stored.get("buttons"), _buttons)
	_use_bindings()
	for option: String in DEFAULTS:
		_apply(option)
	changed.emit()

func _fits(option: String, value: Variant) -> bool:
	if not DEFAULTS.has(option):
		return false
	if DEFAULTS[option] is bool:
		return value is bool
	return (value is float or value is int) and value >= RANGES[option].x and value <= RANGES[option].y

func _read_bindings(stored: Variant, into: Dictionary) -> void:
	if not stored is Dictionary:
		return
	var used: Array = []
	for action: String in REBINDABLE:
		var code: Variant = stored.get(action)
		if (code is float or code is int) and code >= 0 and code < 1 << 24 and not used.has(int(code)):
			into[action] = int(code)
			used.append(int(code))

func _bind(table: Dictionary, action: String, code: int, current: Callable) -> String:
	if not REBINDABLE.has(action):
		push_error("settings: %s cannot be rebound" % action)
		return ""
	var before: int = current.call(action)
	var other: String = ""
	for candidate: String in REBINDABLE:
		if candidate != action and current.call(candidate) == code:
			other = candidate
	table[action] = code
	if not other.is_empty():
		table[other] = before
	_use_bindings()
	changed.emit()
	return other

func _use_bindings() -> void:
	InputMap.load_from_project_settings()
	for action: String in _buttons:
		_replace_events(action, _button_event(_buttons[action]))
	for action: String in _keys:
		_replace_events(action, _key_event(_keys[action]))
	# most actions come with a spare key. once somebody wants it for something else, it is only that
	for action: String in REBINDABLE:
		for event: InputEvent in InputMap.action_get_events(action):
			if event is InputEventKey and not _keys.has(action) and first_key(action) != (event as InputEventKey).physical_keycode \
					and _keys.values().has(int((event as InputEventKey).physical_keycode)):
				InputMap.action_erase_event(action, event)

func _key_event(code: int) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = code as Key
	return event

func _button_event(code: int) -> InputEventJoypadButton:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.button_index = code as JoyButton
	return event

func _replace_events(action: String, with: InputEvent) -> void:
	for event: InputEvent in InputMap.action_get_events(action):
		if (event is InputEventKey and with is InputEventKey) or (event is InputEventJoypadButton and with is InputEventJoypadButton):
			InputMap.action_erase_event(action, event)
	InputMap.action_add_event(action, with)

func _apply(option: String) -> void:
	if BUSES.has(option):
		var bus: int = AudioServer.get_bus_index(BUSES[option])
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(_values[option], 0.0001)))
		AudioServer.set_bus_mute(bus, _values[option] <= 0.0)
	elif option == "fullscreen" and DisplayServer.get_name() != "headless":
		get_window().mode = Window.MODE_FULLSCREEN if _values[option] else Window.MODE_WINDOWED
		if not _values[option] and not OS.has_feature("web"):
			_fit_window()
	elif option == "whole_pixels":
		get_window().content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER if _values[option] else Window.CONTENT_SCALE_STRETCH_FRACTIONAL

## what suits a desktop of 1080 lines hangs over the edges of a small one and is lost on a large one. a
## window that somebody has already given a size of its own keeps it.
func _fit_window() -> void:
	var window: Window = get_window()
	var first_size: Vector2i = Vector2i(ProjectSettings.get_setting("display/window/size/window_width_override"),
		ProjectSettings.get_setting("display/window/size/window_height_override"))
	if window.size != first_size:
		return
	window.size = size_for(DisplayServer.screen_get_usable_rect(window.current_screen).size)
	if window.size != first_size:
		window.move_to_center()

## the picture as many whole times as fit, with some of the desktop left around it.
static func size_for(desktop: Vector2) -> Vector2i:
	var times: float = minf(desktop.x / PICTURE.x, desktop.y / PICTURE.y) * 0.92
	return Vector2i(PICTURE * (floorf(times) if times >= 2.0 else times))
