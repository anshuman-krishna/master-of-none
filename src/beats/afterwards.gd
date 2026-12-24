extends Beat
## the one that is left is cold, and very small.

func play() -> void:
	var shore: Shore = enter("shore", "waterside") as Shore
	shore.mood("night")
	shore.jack.free = false
	shore.jack.dress(16, true)
	shore.jack.body.facing = "down"
	shore.jack.act("sit")
	await stage.cover.open(3.0)
	await wait(2.0)
	await Act.hold(self, "keep her warm", 5.0, shore.on_screen(shore.jack.position + Vector2(0, -44)))  # about: the kitten
	Sound.also("small_purr", 2.0)
	await wait(4.5)
	await stage.cover.shut(2.0)
