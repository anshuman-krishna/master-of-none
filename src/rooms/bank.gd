class_name Bank
extends Room
## the long way round.

## how far through the run it is. the other side comes no nearer.
func across(share: float) -> void:
	($Far as Node2D).position.x = top_left().x * 0.94
	($Far/Figure as CanvasItem).visible = share < 0.72
