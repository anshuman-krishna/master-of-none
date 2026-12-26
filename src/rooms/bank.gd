class_name Bank
extends Shore
## the long way round.

## how far through the run it is. the other side comes no nearer.
func across(share: float) -> void:
	var figure: Sprite2D = $Lake/Figure
	figure.position.x = 330.0 - top_left().x * Lake.FAR
	figure.frame = 0 if share < 0.45 else 1
	figure.visible = share < 0.7
	($Lake/Figure/Behind as Sprite2D).visible = figure.frame == 0
