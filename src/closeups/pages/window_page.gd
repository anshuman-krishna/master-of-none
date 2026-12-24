class_name WindowPage
extends Page
## the lake from his window while the sun goes down.

const HORIZON: float = 84.0
const SUN_X: float = 196.0

var _lake: Lake = Lake.new()

func _init() -> void:
	super(15)
	_lake.size = PANELS[WORK].size
	_lake.horizon = HORIZON
	_lake.show_behind_parent = true
	panels[WORK].add_child(_lake)

func _ready() -> void:
	down(0.0)

## 0 with the sun still up, 1 with the first stars.
func down(share: float) -> void:
	if share < 0.6:
		_lake.between("evening", "dusk", share / 0.6)
	else:
		_lake.between("dusk", "night", (share - 0.6) / 0.4)
	_lake.put_sun(Vector3(SUN_X, lerpf(30.0, HORIZON + 34.0, share), 11.0))
