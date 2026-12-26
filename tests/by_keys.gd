extends "res://tests/player.gd"
## with the keys, whichever they are bound to.

const WAYS: Array[String] = ["move_left", "move_right", "move_up", "move_down"]

var _down: Dictionary = {}
var _shake: float = 0.0
var _way: Vector2 = Vector2.ZERO

func let_go() -> void:
	for action: String in WAYS + (["interact"] as Array[String]):
		_release(action)

## anything at all, for as long as this is called.
func mash(delta: float) -> void:
	_shake -= delta
	if _shake > 0.0:
		return
	_shake = dice.randf_range(0.03, 0.4)
	for action: String in WAYS + (["interact"] as Array[String]):
		if dice.randf() < 0.4:
			_hold(action)
		else:
			_release(action)

func _choose(menu: Menu, row: int) -> void:
	_steer(Vector2.ZERO)
	if _tick % 8 == 0:
		_tap("interact" if menu.picked == row else "move_down")

func _choose_who(page: WhoPage) -> void:
	_steer(Vector2.ZERO)
	if _tick % 8 == 0:
		_tap("move_right" if girl and page._picked == 0 else "interact")

func _open_map() -> void:
	if _tick % 8 == 0:
		_tap("open_map")

func _close_map() -> void:
	if _tick % 8 == 0:
		_tap("open_map")

func _go_on() -> void:
	_tap("interact")

func _do(act: Act) -> void:
	match act.how:
		Act.How.TAP:
			_steer(Vector2.ZERO)
			# the hand in the wooden box starts on the wrong thing more often than not
			if _tick % 90 == 0:
				_tap("move_right")
			elif _tick % 12 == 0:
				_tap("interact")
		Act.How.HOLD:
			_steer(Vector2.ZERO)
			# still leaning on the button from before: let go and press again, as anybody would
			if _down.get("interact", false) and not act.busy and _tick % 30 == 0:
				_release("interact")
			else:
				_hold("interact")
		Act.How.STEER:
			_shake -= _delta
			if _shake <= 0.0:
				_shake = dice.randf_range(0.15, 1.8)
				var with: String = act.actions[dice.randi_range(0, act.actions.size() - 1)]
				_way = {"move_left": Vector2.LEFT, "move_right": Vector2.RIGHT, "move_up": Vector2.UP, "move_down": Vector2.DOWN}[with]
			_steer(_way)

func _walk(goal: Vector2) -> void:
	_release("interact")
	var at: Vector2 = stage.room.jack.position
	for corner: Vector2 in stage.room.ways.between(at, goal):
		if at.distance_to(corner) > 2.0:
			_steer(at.direction_to(corner))
			return
	_steer(at.direction_to(goal))

func _type_name(form: Naming) -> void:
	let_go()
	if _tick % 6 != 0:
		return
	var name_now: String = names[names_given % names.size()]
	var key: InputEventKey = InputEventKey.new()
	key.pressed = true
	if form.typed.length() < name_now.length():
		key.unicode = name_now.unicode_at(form.typed.length())
		key.physical_keycode = KEY_E
	else:
		key.physical_keycode = KEY_ENTER
		names_given += 1
	Input.parse_input_event(key)

func _tap(action: String) -> void:
	_release(action)
	_send(action, true)
	_send(action, false)

func _hold(action: String) -> void:
	if not _down.get(action, false):
		_down[action] = true
		_send(action, true)

func _release(action: String) -> void:
	if _down.get(action, false):
		_down[action] = false
		_send(action, false)

func _steer(way: Vector2) -> void:
	for pair: Array in [["move_left", way.x < -0.38], ["move_right", way.x > 0.38], ["move_up", way.y < -0.38], ["move_down", way.y > 0.38]]:
		if pair[1]:
			_hold(pair[0])
		else:
			_release(pair[0])

func _send(action: String, pressed: bool) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = Settings.first_key(action)
	event.keycode = event.physical_keycode
	event.pressed = pressed
	Input.parse_input_event(event)
