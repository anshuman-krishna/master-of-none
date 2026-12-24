class_name Wave
extends RefCounted
## a sound in the making: a row of samples and what can be done to them. calls hand the same wave back,
## so they can be strung together.

const RATE: int = 24000

var s: PackedFloat32Array = []

static func silence(seconds: float) -> Wave:
	var wave: Wave = Wave.new()
	wave.s.resize(int(seconds * RATE))
	return wave

static func noise(seconds: float) -> Wave:
	var wave: Wave = silence(seconds)
	for i: int in range(wave.s.size()):
		wave.s[i] = randf() * 2.0 - 1.0
	return wave

func seconds() -> float:
	return s.size() / float(RATE)

func low(hz: float, q: float = 0.707) -> Wave:
	var c: float = cos(TAU * hz / RATE)
	var alpha: float = sin(TAU * hz / RATE) / (2.0 * q)
	return _filter((1.0 - c) * 0.5, 1.0 - c, (1.0 - c) * 0.5, 1.0 + alpha, -2.0 * c, 1.0 - alpha)

func high(hz: float, q: float = 0.707) -> Wave:
	var c: float = cos(TAU * hz / RATE)
	var alpha: float = sin(TAU * hz / RATE) / (2.0 * q)
	return _filter((1.0 + c) * 0.5, -1.0 - c, (1.0 + c) * 0.5, 1.0 + alpha, -2.0 * c, 1.0 - alpha)

func band(hz: float, q: float) -> Wave:
	var c: float = cos(TAU * hz / RATE)
	var alpha: float = sin(TAU * hz / RATE) / (2.0 * q)
	return _filter(alpha, 0.0, -alpha, 1.0 + alpha, -2.0 * c, 1.0 - alpha)

## a band that moves. where is asked for the middle in hz, given the time.
func band_along(where: Callable, q: float) -> Wave:
	var x1: float = 0.0
	var x2: float = 0.0
	var y1: float = 0.0
	var y2: float = 0.0
	var a: float = 0.0
	var a1: float = 0.0
	var a2: float = 0.0
	for i: int in range(s.size()):
		if i % 64 == 0:
			var turn: float = TAU * clampf(where.call(i / float(RATE)), 30.0, RATE * 0.45) / RATE
			var alpha: float = sin(turn) / (2.0 * q)
			a = alpha / (1.0 + alpha)
			a1 = -2.0 * cos(turn) / (1.0 + alpha)
			a2 = (1.0 - alpha) / (1.0 + alpha)
		var x: float = s[i]
		var y: float = a * (x - x2) - a1 * y1 - a2 * y2
		x2 = x1
		x1 = x
		y2 = y1
		y1 = y
		s[i] = y
	return self

func gain(by: float) -> Wave:
	for i: int in range(s.size()):
		s[i] *= by
	return self

## louder and quieter along the way. points are (seconds, gain), straight lines in between.
func shape(points: PackedVector2Array) -> Wave:
	var leg: int = 0
	for i: int in range(s.size()):
		var t: float = i / float(RATE)
		while leg < points.size() - 2 and t > points[leg + 1].x:
			leg += 1
		var share: float = clampf(inverse_lerp(points[leg].x, points[leg + 1].x, t), 0.0, 1.0)
		s[i] *= lerpf(points[leg].y, points[leg + 1].y, share)
	return self

func shape_by(how_loud: Callable) -> Wave:
	var now: float = how_loud.call(0.0)
	for i: int in range(0, s.size(), 32):
		var next: float = how_loud.call((i + 32) / float(RATE))
		for k: int in range(i, mini(i + 32, s.size())):
			s[k] *= lerpf(now, next, (k - i) / 32.0)
		now = next
	return self

## what runs over the end comes in again at the start, which is right for a loop and harmless otherwise.
func put(other: Wave, at: float, by: float = 1.0) -> Wave:
	var from: int = int(at * RATE)
	for i: int in range(other.s.size()):
		var k: int = (from + i) % s.size()
		s[k] += other.s[i] * by
	return self

## something struck: one tone dying away. decay is the time until a third is left.
func ring(at: float, hz: float, decay: float, by: float) -> Wave:
	var from: int = int(at * RATE)
	var turn: float = TAU * hz / RATE
	var fall: float = exp(-1.0 / (decay * RATE))
	var level: float = by
	for i: int in range(mini(int(decay * 7.0 * RATE), s.size() - from)):
		s[from + i] += sin(turn * i) * level * minf(1.0, i / 12.0)
		level *= fall
	return self

## a bubble in water, which is most of what water sounds like. radius in millimetres, rise is how much
## higher it ends than it began.
func bubble(at: float, radius: float, by: float, rise: float = 0.1) -> Wave:
	var from: int = int(at * RATE)
	var r: float = radius * 0.001
	var damping: float = 0.13 / r + 0.0072 * pow(r, -1.5)
	var turn: float = 0.0
	var fall: float = exp(-damping / RATE)
	var level: float = by
	for i: int in range(int(6.0 / damping * RATE)):
		turn += TAU * (3.0 / r) * (1.0 + rise * damping * i / RATE) / RATE
		var k: int = (from + i) % s.size()
		s[k] += sin(turn) * level * minf(1.0, i / 8.0)
		level *= fall
	return self

## a whistle that slides from one height to another.
func chirp(at: float, from_hz: float, to_hz: float, length: float, by: float) -> Wave:
	var from: int = int(at * RATE)
	var count: int = int(length * RATE)
	var turn: float = 0.0
	for i: int in range(count):
		var share: float = i / float(count)
		turn += TAU * lerpf(from_hz, to_hz, share) / RATE
		var k: int = (from + i) % s.size()
		s[k] += sin(turn) * by * sin(PI * share)
	return self

## a short grain of noise, for anything that crackles.
func grain(at: float, length: float, by: float) -> Wave:
	var from: int = int(at * RATE)
	var count: int = maxi(3, int(length * RATE))
	for i: int in range(count):
		var k: int = (from + i) % s.size()
		s[k] += (randf() * 2.0 - 1.0) * by * sin(PI * i / count)
	return self

## walls. seconds is how long until nothing is left of it, wet how much of it is heard.
func room(seconds_long: float, wet: float, damp: float = 0.35) -> Wave:
	var dry: PackedFloat32Array = s.duplicate()
	var sum: PackedFloat32Array = []
	sum.resize(s.size())
	for delay: float in [0.0297, 0.0371, 0.0411, 0.0437, 0.0531]:
		var line: PackedFloat32Array = []
		line.resize(int(delay * RATE))
		var back: float = pow(0.001, delay / seconds_long)
		var held: float = 0.0
		var k: int = 0
		for i: int in range(s.size()):
			var out: float = line[k]
			held = lerpf(out, held, damp)
			line[k] = dry[i] + held * back
			sum[i] += out * 0.2
			k = (k + 1) % line.size()
	for delay: float in [0.0051, 0.0017]:
		var line: PackedFloat32Array = []
		line.resize(int(delay * RATE))
		var k: int = 0
		for i: int in range(s.size()):
			var late: float = line[k]
			var x: float = sum[i] + late * 0.6
			line[k] = x
			sum[i] = late - x * 0.6
			k = (k + 1) % line.size()
	for i: int in range(s.size()):
		s[i] = dry[i] * (1.0 - wet * 0.5) + sum[i] * wet
	return self

## the last stretch is laid over the first, so that the end runs into the beginning.
func into_a_loop(overlap: float) -> Wave:
	var over: int = int(overlap * RATE)
	var length: int = s.size() - over
	for i: int in range(over):
		var share: float = i / float(over)
		s[i] = s[i] * sqrt(share) + s[length + i] * sqrt(1.0 - share)
	s.resize(length)
	return self

func ends_softly(into: float, out: float) -> Wave:
	var a: int = int(into * RATE)
	var b: int = mini(int(out * RATE), s.size())
	for i: int in range(mini(a, s.size())):
		s[i] *= i / float(a)
	for i: int in range(b):
		s[s.size() - 1 - i] *= i / float(b)
	return self

func loudest() -> float:
	var top: float = 0.0
	for x: float in s:
		top = maxf(top, absf(x))
	return top

func average() -> float:
	var sum: float = 0.0
	for x: float in s:
		sum += x * x
	return sqrt(sum / maxi(1, s.size()))

func to_peak(db: float) -> Wave:
	return gain(db_to_linear(db) / maxf(loudest(), 0.000001))

## 16 bit, one channel. godot reads the loop from the smpl chunk, so nobody has to set it by hand.
func save(path: String, loops: bool) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	var bytes: int = s.size() * 2
	file.store_string("RIFF")
	file.store_32(36 + bytes + (68 if loops else 0))
	file.store_string("WAVEfmt ")
	file.store_32(16)
	file.store_16(1)
	file.store_16(1)
	file.store_32(RATE)
	file.store_32(RATE * 2)
	file.store_16(2)
	file.store_16(16)
	file.store_string("data")
	file.store_32(bytes)
	var row: PackedByteArray = []
	row.resize(bytes)
	for i: int in range(s.size()):
		row.encode_s16(i * 2, roundi(clampf(s[i], -1.0, 1.0) * 32767.0))
	file.store_buffer(row)
	if loops:
		file.store_string("smpl")
		file.store_32(60)
		for value: int in [0, 0, 1000000000 / RATE, 60, 0, 0, 0, 1, 0, 0, 0, 0, s.size() - 1, 0, 0]:
			file.store_32(value)

func _filter(b0: float, b1: float, b2: float, a0: float, a1: float, a2: float) -> Wave:
	b0 /= a0
	b1 /= a0
	b2 /= a0
	a1 /= a0
	a2 /= a0
	var x1: float = 0.0
	var x2: float = 0.0
	var y1: float = 0.0
	var y2: float = 0.0
	for i: int in range(s.size()):
		var x: float = s[i]
		var y: float = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
		x2 = x1
		x1 = x
		y2 = y1
		y1 = y
		s[i] = y
	return self
