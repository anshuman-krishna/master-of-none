class_name Things
extends RefCounted
## what is picked up, put down, hit, shut and turned over.

## a board. a bar that is free at both ends rings at these distances from its lowest tone.
static func board(lowest: float, by: float = 1.0) -> Wave:
	var out: Wave = Wave.silence(0.5)
	out.ring(0.0, lowest, 0.050, 0.6 * by).ring(0.0, lowest * 2.76, 0.028, 0.35 * by).ring(0.0, lowest * 5.4, 0.014, 0.2 * by)
	return out.put(Wave.noise(0.02).low(2600.0).ends_softly(0.001, 0.015), 0.0, 0.4 * by)

static func boards_falling() -> Wave:
	var out: Wave = Wave.silence(1.9)
	var at: float = 0.02
	for i: int in range(15):
		out.put(board(randf_range(130.0, 340.0)), at, randf_range(0.35, 1.0) * (1.0 - i * 0.05))
		at += randf_range(0.02, 0.07) + i * 0.011
	out.put(Wave.noise(0.7).low(240.0).shape([Vector2(0, 0), Vector2(0.03, 1), Vector2(0.7, 0)]), 0.12, 1.2)
	return out.room(1.0, 0.4)

## iron on a nail, with the board underneath. it rings higher the less of the nail is left.
static func hammer(left: float) -> Wave:
	var out: Wave = Wave.silence(0.6)
	var nail: float = lerpf(3100.0, 1700.0, left)
	out.ring(0.0, nail, 0.045, 0.32).ring(0.0, nail * 1.63, 0.024, 0.18).ring(0.0, nail * 2.31, 0.014, 0.10)
	return out.put(board(165.0), 0.0, 0.8).room(0.7, 0.22)

## the coin on what has grown on the metal.
static func scratch(long: float) -> Wave:
	var out: Wave = Wave.noise(long).band(4300.0, 1.4)
	out.shape_by(func(t: float) -> float: return sin(PI * clampf(t / long, 0.0, 1.0)) * (0.45 + 0.55 * absf(sin(TAU * 31.0 * t + sin(t * 90.0)))))
	return out

static func twist_of_wire() -> Wave:
	var out: Wave = Wave.silence(0.22)
	for i: int in range(3):
		out.ring(0.01 + i * 0.055, 3600.0 + i * 240.0, 0.004, 0.4).ring(0.01 + i * 0.055, 5900.0, 0.003, 0.25)
	return out

## a very small electric motor and its gears. exactly one second, so that it closes on itself.
static func motor() -> Wave:
	var out: Wave = Wave.silence(1.0)
	for i: int in range(Wave.RATE):
		var t: float = i / float(Wave.RATE)
		var brush: float = 0.0
		for h: int in range(1, 9):
			brush += sin(TAU * 118.0 * h * t + h * h) / h
		var gears: float = sin(TAU * 826.0 * t + 0.6 * sin(TAU * 59.0 * t)) + 0.5 * sin(TAU * 1652.0 * t)
		out.s[i] = brush * 0.16 + gears * 0.09 * (0.7 + 0.3 * sin(TAU * 59.0 * t))
	return out.put(Wave.noise(1.0).band(2300.0, 0.8), 0.0, 0.05).low(4200.0).high(360.0)

## blowing on something light.
static func breath() -> Wave:
	return Wave.noise(1.3).band(1300.0, 0.7).shape([Vector2(0, 0), Vector2(0.16, 1), Vector2(0.8, 0.7), Vector2(1.3, 0)])

static func wood_sliding(long: float) -> Wave:
	var out: Wave = Wave.noise(long + 0.3).band(420.0, 0.8)
	out.shape_by(func(t: float) -> float: return maxf(0.0, sin(PI * clampf(t / long, 0.0, 1.0))) * (0.7 + 0.3 * sin(TAU * 17.0 * t + 2.0 * sin(t * 40.0))))
	return out.put(board(240.0), long * 0.94, 0.35)

static func lid() -> Wave:
	return Weather.creak(0.24, 0.10).put(board(310.0), 0.26, 0.4)

## paper: hundreds of small folds giving way.
static func paper(long: float, thick: bool = false) -> Wave:
	var out: Wave = Wave.silence(long + 0.05)
	for i: int in range(int(long * 420)):
		var t: float = randf()
		out.grain(t * long, randf_range(0.0008, 0.004), pow(randf(), 2.5) * sin(PI * t) * 0.8)
	out.put(Wave.noise(long).high(1500.0).shape([Vector2(0, 0), Vector2(long * 0.4, 1), Vector2(long, 0)]), 0.0, 0.10)
	return out.low(2400.0).high(160.0) if thick else out.high(1100.0)

static func fork() -> Wave:
	var out: Wave = Wave.silence(0.5)
	out.ring(0.0, 2630.0, 0.055, 0.4).ring(0.0, 4180.0, 0.038, 0.25).ring(0.0, 6350.0, 0.018, 0.15)
	return out.room(0.5, 0.18)

## a tap running in a sink, and plates.
static func dishes() -> Wave:
	var out: Wave = Wave.noise(11.0).band(1500.0, 0.5).gain(0.06)
	for i: int in range(700):
		out.bubble(randf() * 11.0, randf_range(1.4, 4.2), pow(randf(), 2.0) * 0.11, 0.2)
	for at: float in [1.2, 1.5, 3.9, 6.1, 6.35, 8.8]:
		var pitch: float = randf_range(0.86, 1.12)
		out.ring(at, 1870.0 * pitch, 0.05, 0.16).ring(at, 3150.0 * pitch, 0.035, 0.11).ring(at, 4720.0 * pitch, 0.02, 0.06)
	return out.room(0.6, 0.25).into_a_loop(0.8)

## tick, tock.
static func clock() -> Wave:
	var out: Wave = Wave.silence(4.0)
	for i: int in range(8):
		var tock: float = 0.82 if i % 2 else 1.0
		out.ring(i * 0.5 + 0.02, 2250.0 * tock, 0.006, 0.4).ring(i * 0.5 + 0.02, 1240.0 * tock, 0.010, 0.4).ring(i * 0.5 + 0.02, 410.0 * tock, 0.022, 0.3)
	return out

static func splash(size: float) -> Wave:
	var out: Wave = Wave.silence(1.2)
	out.put(Wave.noise(0.7).band(1500.0, 0.6).shape([Vector2(0, 0), Vector2(0.02, 1), Vector2(0.14, 0.4), Vector2(0.7, 0)]), 0.0, 0.5 * size)
	for i: int in range(int(46 * size)):
		out.bubble(0.02 + randf() * randf() * 0.8, lerpf(1.6, 7.5, pow(randf(), 2.0)), 0.25 * randf(), 0.2)
	return out

static func plop() -> Wave:
	return Wave.silence(0.5).bubble(0.01, 5.2, 0.7, 0.18).bubble(0.05, 3.1, 0.3, 0.2).bubble(0.09, 2.2, 0.2, 0.2)

static func pouring() -> Wave:
	var out: Wave = Wave.noise(2.6).band(1900.0, 0.6).gain(0.10)
	for i: int in range(420):
		out.bubble(randf() * 2.6, lerpf(1.3, 5.0, pow(randf(), 1.6)), 0.16 * randf(), 0.2)
	return out.into_a_loop(0.4)

static func pen() -> Wave:
	var out: Wave = Wave.noise(1.5).band(3600.0, 0.9)
	out.shape_by(func(t: float) -> float: return 0.5 + 0.3 * sin(TAU * 7.0 * t) + 0.2 * sin(TAU * 19.0 * t + 1.0))
	return out.into_a_loop(0.25)

## the lamp over the table going off.
static func switch() -> Wave:
	return Wave.silence(0.25).ring(0.0, 1900.0, 0.004, 0.6).ring(0.0, 640.0, 0.010, 0.5).ring(0.035, 2600.0, 0.003, 0.3)

static func bed() -> Wave:
	var out: Wave = Wave.silence(0.9)
	out.put(Weather.creak(0.32, 0.06), 0.05)
	return out.put(Wave.noise(0.4).low(420.0).shape([Vector2(0, 0), Vector2(0.06, 1), Vector2(0.4, 0)]), 0.0, 0.7)

## the front door, shut for good.
static func door() -> Wave:
	var out: Wave = Wave.silence(3.4)
	out.put(Weather.creak(0.85, 0.05), 0.0)
	out.ring(1.0, 74.0, 0.16, 0.9).ring(1.0, 118.0, 0.12, 0.6).ring(1.0, 193.0, 0.08, 0.45).ring(1.0, 305.0, 0.05, 0.3).ring(1.0, 520.0, 0.03, 0.2)
	out.put(Wave.noise(0.12).low(900.0).ends_softly(0.001, 0.1), 1.0, 0.8)
	out.ring(1.075, 2350.0, 0.010, 0.22).ring(1.075, 3720.0, 0.007, 0.15).ring(1.11, 1980.0, 0.012, 0.16)
	return out.room(1.5, 0.35)

## two people shouting, two walls away. only the tune of it comes through.
static func voices() -> Wave:
	var out: Wave = Wave.silence(21.0)
	var at: float = 0.2
	var his_turn: bool = true
	while at < 18.6:
		var long: float = randf_range(0.9, 2.5)
		_sentence(out, at, long, 118.0 if his_turn else 215.0, 0.62 if his_turn else 0.44)
		at += long * randf_range(0.78, 1.0) + randf_range(0.02, 0.35)
		if randf() < 0.78:
			his_turn = not his_turn
	return out.low(520.0).low(700.0).room(0.8, 0.3).into_a_loop(1.0)

static func _sentence(out: Wave, at: float, long: float, pitch: float, by: float) -> void:
	var t: float = 0.0
	while t < long:
		var syllable: float = randf_range(0.11, 0.24)
		var stress: float = randf_range(0.45, 1.0)
		var top: float = pitch * (1.18 - 0.28 * t / long) * (1.0 + 0.22 * stress)
		var mouth: float = [330.0, 480.0, 620.0, 700.0].pick_random()
		var turn: float = 0.0
		var from: int = int((at + t) * Wave.RATE)
		var count: int = int(syllable * Wave.RATE)
		for i: int in range(mini(count, out.s.size() - from)):
			var share: float = i / float(count)
			turn += TAU * top * (1.0 - 0.12 * share) / Wave.RATE
			var sum: float = 0.0
			for h: int in range(1, 6):
				sum += sin(turn * h) / h / (1.0 + pow((top * h - mouth) / 170.0, 2.0))
			out.s[from + i] += sum * by * stress * pow(sin(PI * share), 0.6)
		t += syllable + (randf_range(0.06, 0.2) if randf() < 0.18 else 0.015)

## a fingernail on a table, for menus.
static func tick() -> Wave:
	var out: Wave = Wave.silence(0.09)
	out.ring(0.001, 1180.0, 0.007, 0.5).ring(0.001, 2350.0, 0.003, 0.2)
	return out.put(Wave.noise(0.012).band(900.0, 1.2).ends_softly(0.002, 0.008), 0.0, 0.4)
