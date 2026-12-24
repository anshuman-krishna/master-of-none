class_name Weather
extends RefCounted
## water, wind, and what lives beside them. all of these are loops.

## one small wave running out on the bank.
static func lap(out: Wave, at: float, size: float) -> void:
	var wash: Wave = Wave.noise(1.4).band(620.0, 0.6).low(1700.0)
	out.put(wash.shape([Vector2(0, 0), Vector2(0.3, 1), Vector2(0.55, 0.5), Vector2(1.4, 0)]), at, 0.2 * size)
	for i: int in range(int(26 * size)):
		out.bubble(at + 0.12 + randf() * randf() * 1.1, lerpf(1.7, 6.5, pow(randf(), 2.0)), 0.07 * size * randf(), 0.16)

static func water(length: float, laps_every: float) -> Wave:
	var out: Wave = Wave.noise(length).low(380.0).high(70.0)
	out.shape_by(func(t: float) -> float: return 0.08 + 0.035 * sin(TAU * t / 6.1) + 0.02 * sin(TAU * t / 3.7 + 1.0))
	var at: float = 0.4
	while at < length - 0.5:
		lap(out, at, randf_range(0.45, 1.0))
		at += laps_every * randf_range(0.7, 1.5)
	return out

static func lake_day() -> Wave:
	var out: Wave = water(19.0, 1.9)
	var birds: Wave = Wave.silence(19.0)
	_two_notes(birds, 2.1, 4)
	_fluted(birds, 6.4)
	_two_notes(birds, 11.6, 3)
	_fluted(birds, 15.2)
	birds.room(1.1, 0.5)
	return out.put(birds, 0.0, 0.22).into_a_loop(1.5)

static func lake_night() -> Wave:
	var out: Wave = water(19.0, 2.8).gain(0.7)
	for cricket: Array in [[4150.0, 0.62, 0.030], [4420.0, 0.74, 0.018], [3880.0, 0.57, 0.011]]:
		var at: float = randf()
		var left_to_sing: int = randi_range(5, 9)
		while at < 18.6:
			for pulse: int in range(3):
				out.chirp(at + pulse * 0.030, cricket[0] * 0.99, cricket[0], 0.019, cricket[2])
			at += cricket[1] * randf_range(0.97, 1.03)
			left_to_sing -= 1
			if left_to_sing == 0:
				left_to_sing = randi_range(5, 11)
				at += randf_range(0.8, 2.6)
	return out.into_a_loop(1.5)

## nothing but the water itself.
static func lake_dusk() -> Wave:
	return water(20.0, 2.3).into_a_loop(1.5)

static func rain() -> Wave:
	var length: float = 12.0
	var out: Wave = Wave.noise(length).high(800.0).low(6500.0).gain(0.13)
	for i: int in range(int(length * 260)):
		out.grain(randf() * length, randf_range(0.001, 0.004), pow(randf(), 4.0) * 0.5)
	for i: int in range(int(length * 45)):
		out.bubble(randf() * length, randf_range(0.7, 1.9), pow(randf(), 3.0) * 0.16, 0.22)
	return out.low(7800.0).into_a_loop(1.0)

## the same rain from inside, on boards and tar paper.
static func rain_on_a_roof() -> Wave:
	var length: float = 12.0
	var out: Wave = Wave.noise(length).low(700.0).high(110.0).gain(0.34)
	for i: int in range(int(length * 70)):
		out.ring(randf() * (length - 0.2), randf_range(210.0, 680.0), randf_range(0.006, 0.018), pow(randf(), 4.0) * 0.28)
	var at: float = 0.6
	while at < length - 0.4:
		out.bubble(at, randf_range(3.2, 5.2), 0.13, 0.12)
		at += randf_range(0.5, 1.7)
	return out.room(1.0, 0.35).into_a_loop(1.0)

static func snow_wind() -> Wave:
	var out: Wave = Wave.noise(17.0)
	out.band_along(func(t: float) -> float: return 400.0 + 170.0 * sin(TAU * t / 7.3) + 80.0 * sin(TAU * t / 2.9 + 1.0), 1.6)
	out.shape_by(func(t: float) -> float: return 0.5 + 0.3 * sin(TAU * t / 5.2) + 0.15 * sin(TAU * t / 2.3 + 2.0))
	return out.put(Wave.noise(17.0).low(130.0), 0.0, 0.4).into_a_loop(2.0)

static func road_wind() -> Wave:
	var out: Wave = Wave.noise(14.0)
	out.band_along(func(t: float) -> float: return 260.0 + 90.0 * sin(TAU * t / 6.1), 0.9)
	out.shape_by(func(t: float) -> float: return 0.4 + 0.2 * sin(TAU * t / 4.7 + 1.0))
	# the wires over it
	for wire: float in [196.0, 247.0, 294.0]:
		out.put(Wave.noise(14.0).band(wire, 60.0), 0.0, 0.5)
	return out.into_a_loop(1.5)

## an empty building with water under one end of it.
static func warehouse() -> Wave:
	var out: Wave = Wave.noise(18.0).low(120.0).gain(0.3)
	var inside: Wave = Wave.silence(18.0)
	var at: float = 0.8
	while at < 17.0:
		inside.bubble(at, randf_range(3.4, 5.4), 0.2, 0.1)
		at += randf_range(1.4, 4.2)
	for creak: float in [5.3, 13.1]:
		_creak(inside, creak, 0.5, 0.05)
	lap(inside, 9.0, 0.35)
	return out.put(inside.room(1.8, 0.7), 0.0).into_a_loop(1.5)

## wood that moves a little: it sticks and slips, and each slip is a small knock.
static func _creak(out: Wave, at: float, length: float, by: float) -> void:
	var t: float = 0.0
	while t < length:
		var share: float = t / length
		for mode: Array in [[430.0, 0.012], [890.0, 0.008], [1420.0, 0.005]]:
			out.ring(at + t, mode[0] * (1.0 + 0.1 * share), mode[1], by * sin(PI * share) * randf_range(0.6, 1.0))
		t += 1.0 / lerpf(38.0, 74.0, sin(PI * share * 0.8)) * randf_range(0.9, 1.1)

static func creak(length: float, by: float) -> Wave:
	var out: Wave = Wave.silence(length + 0.2)
	_creak(out, 0.0, length, by)
	return out

static func _two_notes(out: Wave, at: float, times: int) -> void:
	for i: int in range(times):
		out.chirp(at + i * 0.27, 4300.0, 4150.0, 0.10, 0.30)
		out.chirp(at + i * 0.27 + 0.13, 3300.0, 3240.0, 0.11, 0.34)

static func _fluted(out: Wave, at: float) -> void:
	for note: Array in [[0.0, 2050.0, 2240.0, 0.17], [0.22, 2560.0, 2360.0, 0.13], [0.40, 1980.0, 2010.0, 0.24], [0.72, 2900.0, 3300.0, 0.07], [0.81, 3300.0, 2800.0, 0.08]]:
		out.chirp(at + note[0], note[1], note[2], note[3], 0.3)
