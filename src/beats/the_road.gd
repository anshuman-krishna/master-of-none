extends Beat
## the last thing the player does is run.

func play() -> void:
	var road: Road = enter("road", "start") as Road
	road.mood("night")
	road.jack.dress(16, true)
	road.jack.carrying = "blanket"
	road.jack.runs = true
	await stage.cover.open(1.0)
	# past it, because he does not stop there
	stage.hud.glint(road.place("line") + Vector2(30, 0))
	while road.jack.position.x < road.place("line").x:
		await get_tree().process_frame
	stage.cover.cut()
	Sound.silence(0.05)
	await wait(3.0)
