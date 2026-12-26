class_name Act
extends Node
## one thing asked of the player: press, hold, keep still or steer. it is a child of whoever asked, so
## it pauses with the game and goes when they go. the hud shows the newest one, and the playthrough
## test plays by reading the same thing, so an act without a visible prompt fails the build.

signal done
## told every frame while it lasts: how far along, and whether the player is at it.
signal going(progress: float, busy: bool)

enum How { TAP, HOLD, STILL, STEER }

const CORNER: Vector2 = Vector2(-1, -1)

static var _asking: Array[Act] = []

var how: How
var verb: String
var seconds: float
var at: Vector2
var actions: Array[String] = ["interact"]
## 0 to 1. for STEER whoever asked moves it.
var progress: float = 0.0
## the player is doing it right now.
var busy: bool = false
## how fast it runs back out when the player lets go, measured against how fast it fills.
var spill: float = 0.4
## what else there would be to do, which keys lead there, and where that is written.
var other: String = ""
var other_by: Array[String] = []
var other_at: Vector2 = CORNER
## told where a finger or the mouse came down, before the press itself counts.
var pointed_at: Callable
## for STEER, on the screen: the thing that is steered, and the finger leading it, if there is one.
var here: Vector2 = CORNER
var finger: Vector2 = Vector2.INF
## the prompt waits this long, for things worth finding out alone.
var hint_after: float = 0.0
var lasted: float = 0.0

var _latched: bool = false
var _fresh: bool = false

func _init(new_how: How, new_verb: String, new_seconds: float = 0.0, new_at: Vector2 = CORNER) -> void:
	how = new_how
	verb = new_verb
	seconds = new_seconds
	at = new_at

static func newest() -> Act:
	return null if _asking.is_empty() else _asking.back()

## these hand back the signal to wait for. they do not wait themselves: a static function that is still
## waiting when its scene goes away is never freed.
static func tap(under: Node, new_verb: String, where: Vector2 = CORNER) -> Signal:
	return ask(under, Act.new(How.TAP, new_verb, 0.0, where))

static func hold(under: Node, new_verb: String, long: float, where: Vector2 = CORNER, during: Callable = Callable()) -> Signal:
	return ask(under, Act.new(How.HOLD, new_verb, long, where), during)

## goes on for as long as the player does nothing at all.
static func still(under: Node, new_verb: String, long: float, where: Vector2 = CORNER, during: Callable = Callable()) -> Signal:
	return ask(under, Act.new(How.STILL, new_verb, long, where), during)

## during gets the act itself and has to move its progress along.
static func steer(under: Node, new_verb: String, with: Array[String], during: Callable, where: Vector2 = CORNER) -> Signal:
	var act: Act = Act.new(How.STEER, new_verb, 0.0, where)
	act.actions = with
	return ask(under, act, func(_progress: float, _busy: bool) -> void: during.call(act))

static func ask(under: Node, act: Act, during: Callable = Callable()) -> Signal:
	if during.is_valid():
		act.going.connect(during)
	under.add_child(act)
	return act.done

func _enter_tree() -> void:
	_asking.append(self)

func _exit_tree() -> void:
	_asking.erase(self)

func _process(delta: float) -> void:
	lasted += delta
	match how:
		How.HOLD:
			busy = _held()
		How.STILL:
			busy = not _fidgeting()
	if how == How.HOLD or how == How.STILL:
		if busy:
			progress = minf(progress + delta / seconds, 1.0)
		else:
			progress = maxf(progress - delta * spill / seconds, 0.0)
	going.emit(progress, busy)
	if progress >= 1.0:
		finish()

func finish() -> void:
	set_process(false)
	set_process_unhandled_input(false)
	busy = false
	_asking.erase(self)
	done.emit()
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact") or newest() != self:
		return
	if how == How.TAP:
		get_viewport().set_input_as_handled()
		finish()
	elif how == How.HOLD:
		get_viewport().set_input_as_handled()
		_fresh = true
		_latched = not _latched

## a button that was already down when this was asked does not count until it is pressed again.
func _held() -> bool:
	if newest() != self:
		return false
	if Settings.on("tap_instead_of_hold"):
		return _latched
	if not Input.is_action_pressed("interact"):
		_fresh = false
	return _fresh

func _fidgeting() -> bool:
	return Steering.way().length() > 0.2
