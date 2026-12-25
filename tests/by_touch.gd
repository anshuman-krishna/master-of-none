extends "res://tests/player.gd"
## with one finger on the glass and nothing else.

const MIDDLE: Vector2 = Vector2(240, 135)
const PAUSE: Vector2 = Vector2(468, 12)

var _is_down: bool = false
var _at: Vector2 = MIDDLE
var _rest: float = 0.0
var _went_for: Array = []

func play(delta: float) -> void:
	_rest -= delta
	super(delta)

func let_go() -> void:
	if _is_down:
		_is_down = false
		_touch(false)

## anywhere at all, for as long as this is called, now and then with a second finger.
func mash(delta: float) -> void:
	_rest -= delta
	if _rest > 0.0:
		return
	_rest = dice.randf_range(0.03, 0.5)
	_at = Vector2(dice.randf_range(0, 480), dice.randf_range(0, 270))
	if _is_down and dice.randf() < 0.4:
		let_go()
	elif dice.randf() < 0.2:
		_touch(true, 1)
		_touch(false, 1)
	else:
		_put_down(_at)

func _choose(menu: Menu, row: int) -> void:
	_tap(menu.get_global_transform() * Vector2(menu.size.x * 0.5, (row - menu._top + 0.5) * menu.row_height()))

func _choose_who(page: WhoPage) -> void:
	_tap(page._figures[1 if girl else 0].position + Vector2(0, -30))

func _open_map() -> void:
	_tap(PAUSE)

func _close_map() -> void:
	_tap(MIDDLE)

func _go_on() -> void:
	_tap(MIDDLE)

func _do(act: Act) -> void:
	match act.how:
		Act.How.TAP:
			# with more than one thing on the screen it tries them all
			_tap(MIDDLE + Vector2(dice.randf_range(-110, 110), dice.randf_range(-65, 115)) if act.pointed_at.is_valid() else _on(act))
		Act.How.HOLD:
			if _is_down and not act.busy and _rest <= 0.0:
				let_go()
				_rest = 0.2
			elif not _is_down and _rest <= 0.0:
				_put_down(_on(act))
				_rest = 0.6
		Act.How.STEER:
			if _rest <= 0.0:
				_rest = dice.randf_range(0.15, 1.8)
				_put_down(Vector2(dice.randf_range(20, 440), dice.randf_range(30, 250)))

## one tap on what shines, and he goes there by himself. again if he did not get there.
func _walk() -> void:
	var goal: Vector2 = _nearest_goal()
	if _went_for != [stage.room, goal] or _rest < -8.0:
		_went_for = [stage.room, goal]
		_rest = 0.0
		_tap(stage.hud.shown_at(goal))

func _type_name(form: Naming) -> void:
	var name_now: String = names[names_given % names.size()]
	var next: int = form.typed.length()
	if _rest > 0.0:
		return
	if next < name_now.length():
		_tap(form._cell(Naming.LETTERS.find(name_now[next])).get_center())
	else:
		_tap(form._cell(Naming.LETTERS.length() + 1).get_center())
		names_given += 1

## where the words are, or anywhere if there are none.
func _on(act: Act) -> Vector2:
	return act.at if act.at != Act.CORNER else MIDDLE

func _tap(at: Vector2) -> void:
	if _rest > 0.0:
		return
	_rest = 0.2
	let_go()
	_put_down(at)
	let_go()

func _put_down(at: Vector2) -> void:
	_at = at
	if _is_down:
		var drag: InputEventScreenDrag = InputEventScreenDrag.new()
		drag.position = stage.get_window().get_final_transform() * at
		Input.parse_input_event(drag)
	else:
		_is_down = true
		_touch(true)

func _touch(pressed: bool, finger: int = 0) -> void:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.index = finger
	event.position = stage.get_window().get_final_transform() * _at
	event.pressed = pressed
	Input.parse_input_event(event)
