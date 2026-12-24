class_name Keepsakes
extends Node2D
## the wooden box from above, and whatever is in it. left and right move the hand.

const THINGS: Dictionary = {
	"pen": {"at": Vector2(118, 110), "verb": "blow"},
	"photograph": {"at": Vector2(178, 150), "verb": "look"},
	"paper": {"at": Vector2(240, 104), "verb": "unfold"},
	"coin": {"at": Vector2(296, 156), "verb": "take"},
	"jeep": {"at": Vector2(356, 118), "verb": "take out"},
	"line": {"at": Vector2(296, 156), "verb": "look"},
	"tin": {"at": Vector2(178, 104), "verb": "look"},
}

var things: Array[String] = []
var picked: int = 0
var taken: Array[String] = []
var spin: float = 0.0
var unfolded: String = ""

func _init(inside: Array[String]) -> void:
	things = inside

## the next thing the player reaches for.
func touch(verb: String = "") -> String:
	var act: Act = Act.new(Act.How.TAP, "", 0.0)
	var aim: Callable = func(_progress: float, _busy: bool) -> void:
		var thing: String = things[picked]
		act.verb = verb if not verb.is_empty() else THINGS[thing]["verb"]
		act.at = THINGS[thing]["at"] + Vector2(0, -34)
	await Act.ask(self, act, aim)
	return things[picked]

## what there is to do with the thing under the hand.
func look_at_picked() -> void:
	var thing: String = things[picked]
	var at: Vector2 = THINGS[thing]["at"]
	match thing:
		"pen":
			await Act.hold(self, "blow", 1.4, at + Vector2(0, -34), func(progress: float, busy: bool) -> void:
				spin += progress * 0.6 if busy else 0.0
				queue_redraw())
		"photograph", "paper":
			unfolded = thing
			queue_redraw()
			await Act.tap(self, "put it back")
			unfolded = ""
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	var step: int = 0
	if event.is_action_pressed("move_right") or event.is_action_pressed("move_down"):
		step = 1
	elif event.is_action_pressed("move_left") or event.is_action_pressed("move_up"):
		step = -1
	if step != 0 and Act.newest() != null and Act.newest().how == Act.How.TAP:
		picked = wrapi(picked + step, 0, things.size())
		Sound.tick()
		queue_redraw()
		get_viewport().set_input_as_handled()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Palette.BARK)
	draw_rect(Rect2(80, 50, 320, 170), Palette.WALNUT)
	for i: int in range(things.size()):
		var at: Vector2 = THINGS[things[i]]["at"]
		var color: Color = Palette.SLATE if taken.has(things[i]) else (Palette.HEARTH if i == picked else Palette.SAWN)
		draw_rect(Rect2(at - Vector2(18, 12), Vector2(36, 24)), color)
		Lettering.draw(self, at + Vector2(-16, 14), things[i], Lettering.Face.SPOKEN, color, 1)
