class_name Keepsakes
extends Node2D
## the wooden box from above, and whatever is in it. left and right move the hand.

const ART: String = "res://assets/sprites/closeups/"
const THINGS: Dictionary = {
	"pen": {"at": Vector2(164, 80), "verb": "blow"},
	"photograph": {"at": Vector2(146, 152), "verb": "look"},
	"paper": {"at": Vector2(246, 122), "verb": "unfold"},
	"coin": {"at": Vector2(236, 190), "verb": "take"},
	"jeep": {"at": Vector2(332, 138), "verb": "take out"},
	"line": {"at": Vector2(236, 190), "verb": "look"},
	"tin": {"at": Vector2(246, 114), "verb": "look"},
}
const OTHER_LABEL: Vector2 = Vector2(240, 246)
const FAN: Vector2 = Vector2(45, 0)
const FAN_FRAMES: int = 6

enum Look { LYING, UNDER_HAND, GONE }

var things: Array[String] = []
var picked: int = 0
var taken: Array[String] = []
var spin: float = 0.0
var unfolded: Texture2D

var _art: Dictionary = {}

func _init(inside: Array[String]) -> void:
	things = inside
	for thing: String in things:
		_art[thing] = load(ART + thing + ".png")

func _ready() -> void:
	Sound.play("lid")

## the next thing the player reaches for.
func touch(verb: String = "") -> String:
	var act: Act = Act.new(Act.How.TAP, "", 0.0)
	act.other = "something else"
	act.other_by.assign(["move_left", "move_right"])
	act.other_at = OTHER_LABEL
	act.pointed_at = func(at: Vector2) -> void: picked = _under(at)
	var aim: Callable = func(_progress: float, _busy: bool) -> void:
		act.verb = verb if not verb.is_empty() else THINGS[things[picked]]["verb"]
		act.at = _above(things[picked])
	await Act.ask(self, act, aim)
	return things[picked]

func take(thing: String) -> void:
	taken.append(thing)
	Sound.play("rustle")
	picked = _along(1)
	queue_redraw()

## what there is to do with the thing under the hand.
func look_at_picked() -> void:
	var thing: String = things[picked]
	match thing:
		"pen":
			await Act.hold(self, "blow", 1.4, _above(thing), func(progress: float, busy: bool) -> void:
				spin += progress * 0.5 if busy else 0.0
				Sound.during("breath", busy)
				queue_redraw())
			Sound.during("breath", false)
			await _run_down()
		"photograph", "paper":
			unfolded = load(ART + thing + "_big.png")
			queue_redraw()
			Sound.play("paper")
			await Act.tap(self, "put it back")
			unfolded = null
			Sound.play("paper")
		"coin":
			take(thing)
	queue_redraw()

## the next one in that direction that is still there.
func _along(step: int) -> int:
	for i: int in range(1, things.size() + 1):
		var at: int = wrapi(picked + step * i, 0, things.size())
		if not taken.has(things[at]):
			return at
	return picked

func _under(at: Vector2) -> int:
	var nearest: int = picked
	for i: int in range(things.size()):
		if not taken.has(things[i]) and THINGS[things[i]]["at"].distance_to(at) < THINGS[things[nearest]]["at"].distance_to(at):
			nearest = i
	return nearest

func _above(thing: String) -> Vector2:
	return THINGS[thing]["at"] - Vector2(0, (_art[thing] as Texture2D).get_height() * 0.5 + 6.0)

## it keeps turning for a while after he stops.
func _run_down() -> void:
	var tween: Tween = create_tween()
	tween.tween_method(func(value: float) -> void:
		spin = value
		queue_redraw(), spin, spin + 9.0, 1.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	await tween.finished

func _unhandled_input(event: InputEvent) -> void:
	var step: int = 0
	if event.is_action_pressed("move_right") or event.is_action_pressed("move_down"):
		step = 1
	elif event.is_action_pressed("move_left") or event.is_action_pressed("move_up"):
		step = -1
	if step != 0 and unfolded == null and Act.newest() != null and Act.newest().how == Act.How.TAP:
		picked = _along(step)
		Sound.tick()
		queue_redraw()
		get_viewport().set_input_as_handled()

func _draw() -> void:
	draw_texture(preload(ART + "box.png"), Vector2.ZERO)
	for i: int in range(things.size()):
		var thing: String = things[i]
		var look: Look = Look.GONE if taken.has(thing) else (Look.UNDER_HAND if i == picked else Look.LYING)
		_strip(_art[thing], 3, look, THINGS[thing]["at"])
		if thing == "pen" and look != Look.GONE:
			_strip(preload(ART + "fan.png"), FAN_FRAMES, posmod(int(spin), FAN_FRAMES), THINGS[thing]["at"] + FAN)
	if unfolded != null:
		draw_rect(Rect2(0, 0, 480, 270), Color(Palette.INK, 0.66))
		draw_texture(unfolded, ((Vector2(480, 262) - unfolded.get_size()) * 0.5).floor())

func _strip(sheet: Texture2D, frames: int, frame: int, at: Vector2) -> void:
	var cell: Vector2 = Vector2(sheet.get_width() / float(frames), sheet.get_height())
	draw_texture_rect_region(sheet, Rect2((at - cell * 0.5).floor(), cell), Rect2(Vector2(cell.x * frame, 0), cell))
