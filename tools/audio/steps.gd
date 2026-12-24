class_name Steps
extends RefCounted
## a child's shoes on four kinds of ground: the heel, then the rest of the foot. pitch keeps the three of
## each kind apart.

const HEEL: PackedVector2Array = [Vector2(0, 0), Vector2(0.006, 1), Vector2(0.03, 0.4), Vector2(0.11, 0)]
const EDGE: PackedVector2Array = [Vector2(0, 0), Vector2(0.003, 1), Vector2(0.012, 0.3), Vector2(0.05, 0)]
const BRUSH: PackedVector2Array = [Vector2(0, 0), Vector2(0.022, 1), Vector2(0.07, 0.4), Vector2(0.17, 0)]

static func wood(pitch: float) -> Wave:
	var out: Wave = Wave.silence(0.32)
	out.put(Wave.noise(0.12).band(165.0 * pitch, 2.2).shape(HEEL), 0.0, 3.0)
	out.put(Wave.noise(0.06).band(610.0 * pitch, 1.6).shape(EDGE), 0.0, 0.5)
	out.put(Wave.noise(0.12).band(215.0 * pitch, 2.2).shape(HEEL), 0.078, 1.3)
	out.put(Wave.noise(0.06).band(840.0 * pitch, 1.6).shape(EDGE), 0.078, 0.2)
	return out.room(0.22, 0.12)

static func stone(pitch: float) -> Wave:
	var out: Wave = Wave.silence(0.32)
	out.put(Wave.noise(0.12).band(240.0 * pitch, 1.1).shape(HEEL), 0.0, 1.0)
	out.put(Wave.noise(0.06).band(1500.0 * pitch, 1.0).shape(EDGE), 0.0, 0.34)
	out.put(Wave.noise(0.18).band(2700.0 * pitch, 0.8).shape(BRUSH), 0.05, 0.05)
	out.put(Wave.noise(0.06).band(1900.0 * pitch, 1.0).shape(EDGE), 0.082, 0.14)
	return out.room(0.34, 0.16)

static func grass(pitch: float) -> Wave:
	var out: Wave = Wave.silence(0.3)
	out.put(Wave.noise(0.12).band(120.0 * pitch, 1.4).shape(HEEL), 0.0, 1.6)
	out.put(Wave.noise(0.18).band(3400.0 * pitch, 0.6).shape(BRUSH), 0.0, 0.2)
	for i: int in range(16):
		out.grain(0.012 + pow(randf(), 1.4) * 0.16, randf_range(0.001, 0.003), randf_range(0.05, 0.18))
	return out.low(6500.0)

static func water(pitch: float) -> Wave:
	var out: Wave = Wave.silence(0.5)
	out.put(Wave.noise(0.3).band_along(func(t: float) -> float: return (700.0 + 5200.0 * t) * pitch, 0.9).shape(
		[Vector2(0, 0), Vector2(0.03, 1), Vector2(0.1, 0.35), Vector2(0.3, 0)]), 0.0, 0.6)
	for i: int in range(7):
		out.bubble(0.03 + randf() * 0.2, randf_range(1.6, 4.2) / pitch, randf_range(0.1, 0.3), 0.12)
	return out
