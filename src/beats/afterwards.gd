extends Beat
## the one that is left is cold, and very small.

func play() -> void:
	var shore: Shore = enter("shore", "waterside") as Shore
	shore.mood("night")
	shore.jack.free = false
	shore.jack.dress(16, true)
	shore.jack.body.facing = "down"
	shore.jack.act("sit")
	var bundle: Sprite2D = Sprite2D.new()
	bundle.texture = preload("res://assets/sprites/house/bundle.png")
	bundle.position = shore.jack.position + Vector2(25, 3)
	bundle.offset = Vector2(0, -7)
	shore.actors.add_child(bundle)
	await stage.cover.open(3.0)
	await wait(2.0)
	await Act.hold(self, "keep her warm", 5.0, shore.on_screen(shore.jack.position + Vector2(0, -44)))  # about: the kitten
	Sound.also("small_purr", 2.0)
	await wait(2.6)
	await stage.say("c0_afterwards")
	await wait(2.4)
	await stage.cover.shut(2.0)
