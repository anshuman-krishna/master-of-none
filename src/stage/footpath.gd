class_name Footpath
extends RefCounted
## the way through a room for somebody who only says where to: a grid over the floor, solid wherever
## jack's feet would touch something.

const CELL: float = 6.0
## his feet around the point he stands on, as in jack.tscn.
const FEET: Rect2 = Rect2(-4.5, -4.5, 9.0, 5.0)
## whoever points at a table means the floor next to it. this many cells away at most.
const BESIDE: int = 12

var _grid: AStarGrid2D = AStarGrid2D.new()

func _init(room: Room) -> void:
	_grid.region = Rect2i(Vector2i.ZERO, Vector2i(room.extent / CELL))
	_grid.cell_size = Vector2(CELL, CELL)
	_grid.offset = _grid.cell_size * 0.5
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	for body: Node in room.get_children():
		# the front door is still there when it stands open, only switched off
		if body is StaticBody2D and body.process_mode != Node.PROCESS_MODE_DISABLED:
			for shape: Node in body.get_children():
				_block(shape as CollisionShape2D)

## the corners to walk to, one after another. it ends as near as one can get.
func between(from: Vector2, to: Vector2) -> PackedVector2Array:
	var cells: PackedVector2Array = _grid.get_point_path(_open_cell(from), _open_cell(to), true)
	if not cells.is_empty() and _is_open(to) and cells[-1].distance_to(to) < CELL:
		cells[-1] = to
	var corners: PackedVector2Array = []
	var at: Vector2 = from
	var next: int = 0
	while next < cells.size():
		while next + 1 < cells.size() and _can_see(at, cells[next + 1]):
			next += 1
		at = cells[next]
		corners.append(at)
		next += 1
	return corners

## everything solid in the rooms is a rectangle.
func _block(shape: CollisionShape2D) -> void:
	var half: Vector2 = (shape.shape as RectangleShape2D).size * 0.5
	var from: Vector2 = shape.global_position - half - FEET.end
	var to: Vector2 = shape.global_position + half - FEET.position
	var first: Vector2i = Vector2i((from / CELL - Vector2(0.5, 0.5)).ceil())
	var last: Vector2i = Vector2i((to / CELL - Vector2(0.5, 0.5)).floor())
	_grid.fill_solid_region(Rect2i(first, last - first + Vector2i.ONE).intersection(_grid.region))

func _is_open(at: Vector2) -> bool:
	var cell: Vector2i = Vector2i(at / CELL)
	return _grid.is_in_boundsv(cell) and not _grid.is_point_solid(cell)

func _open_cell(at: Vector2) -> Vector2i:
	var cell: Vector2i = Vector2i(at / CELL).clamp(Vector2i.ZERO, _grid.region.size - Vector2i.ONE)
	for ring: int in range(BESIDE):
		var found: Vector2i = -Vector2i.ONE
		for y: int in range(-ring, ring + 1):
			for x: int in range(-ring, ring + 1):
				var near: Vector2i = cell + Vector2i(x, y)
				if maxi(absi(x), absi(y)) == ring and _grid.is_in_boundsv(near) and not _grid.is_point_solid(near) \
						and (found.x < 0 or near.distance_squared_to(cell) < found.distance_squared_to(cell)):
					found = near
		if found.x >= 0:
			return found
	return cell

func _can_see(from: Vector2, to: Vector2) -> bool:
	var steps: int = ceili(from.distance_to(to) / 2.0)
	for i: int in range(1, steps + 1):
		if not _is_open(from.lerp(to, i / float(steps))):
			return false
	return true
