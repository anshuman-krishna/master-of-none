class_name Animals
extends RefCounted
## one cat and her four.

## twenty-five small knocks a second, a little faster out than in.
static func purr(rate: float, size: float) -> Wave:
	var out: Wave = Wave.silence(7.4)
	var t: float = 0.0
	while t < 7.2:
		var breath: float = fmod(t, 1.8)
		var going_in: bool = breath < 0.8
		var strength: float = sin(PI * (breath / 0.8 if going_in else (breath - 0.8) / 1.0))
		strength = pow(maxf(strength, 0.0), 0.5) * (0.65 if going_in else 1.0) * randf_range(0.8, 1.1)
		out.ring(t, 96.0 * size, 0.013, 0.5 * strength).ring(t, 235.0 * size, 0.008, 0.36 * strength).ring(t, 430.0 * size, 0.005, 0.22 * strength)
		out.grain(t, 0.012, 0.05 * strength)
		t += 1.0 / (rate * (0.94 if going_in else 1.03))
	out.low(1300.0)
	out.s.resize(int(7.2 * Wave.RATE))
	return out

## a voice: harmonics of a pitch that rises and falls, through a mouth that opens and shuts again.
static func mew(long: float, start: float, top: float, end: float, open: float = 1.0) -> Wave:
	var out: Wave = Wave.silence(long + 0.1)
	var turn: float = 0.0
	var count: int = int(long * Wave.RATE)
	for i: int in range(count):
		var share: float = i / float(count)
		var hz: float = lerpf(start, top, sin(PI * 0.5 * share / 0.35)) if share < 0.35 else lerpf(top, end, pow((share - 0.35) / 0.65, 1.4))
		hz *= 1.0 + 0.012 * sin(TAU * 7.5 * share * long)
		turn += TAU * hz / Wave.RATE
		var wide: float = sin(PI * pow(share, 0.8)) * open
		var first: float = lerpf(620.0, 1500.0, wide)
		var second: float = lerpf(2100.0, 3100.0, wide)
		var sum: float = 0.0
		for h: int in range(1, 9):
			var at: float = hz * h
			if at > 9000.0:
				break
			sum += sin(turn * h) / h * (1.0 / (1.0 + pow((at - first) / 420.0, 2.0)) + 0.45 / (1.0 + pow((at - second) / 600.0, 2.0)) + 0.05)
		out.s[i] = sum * pow(sin(PI * pow(share, 0.7)), 0.8)
	return out.put(Wave.noise(long).band(3000.0, 0.8).ends_softly(long * 0.3, long * 0.5), 0.0, 0.03).room(0.5, 0.15)

## a mew with its mouth shut, for somebody she knows.
static func trill() -> Wave:
	var out: Wave = mew(0.36, 330.0, 470.0, 560.0, 0.2)
	return out.shape_by(func(t: float) -> float: return 0.6 + 0.4 * sin(TAU * 27.0 * t))

## a rough tongue on fur.
static func washing() -> Wave:
	var out: Wave = Wave.silence(3.2)
	for i: int in range(9):
		var lick: Wave = Wave.noise(0.15).band(2100.0, 0.7).shape([Vector2(0, 0), Vector2(0.05, 1), Vector2(0.15, 0)])
		out.put(lick, i * 0.34 + randf() * 0.03, randf_range(0.5, 0.9))
	return out

static func eating() -> Wave:
	var out: Wave = Wave.silence(2.2)
	for i: int in range(7):
		out.put(Wave.noise(0.05).band(randf_range(900.0, 1700.0), 1.2).ends_softly(0.01, 0.03), i * 0.29 + randf() * 0.05, randf_range(0.5, 1.0))
	return out

## something small turning over in a cardboard box.
static func in_cardboard(long: float) -> Wave:
	var out: Wave = Things.paper(long, true)
	for i: int in range(3):
		out.put(Wave.noise(0.09).low(330.0).ends_softly(0.01, 0.07), randf() * long * 0.7, 0.7)
	return out

## one of the reasons for the tins by the window.
static func mosquitoes() -> Wave:
	var out: Wave = Wave.silence(9.0)
	for one: Array in [[0.0, 560.0, 1.0], [1.7, 610.0, 0.6]]:
		var turn: float = 0.0
		for i: int in range(out.s.size()):
			var t: float = i / float(Wave.RATE)
			turn += TAU * one[1] * (1.0 + 0.035 * sin(TAU * t / 2.3 + one[0]) + 0.015 * sin(TAU * t * 1.9)) / Wave.RATE
			var near: float = pow(maxf(0.0, sin(TAU * t / 4.6 + one[0])), 2.0)
			out.s[i] += (sin(turn) + 0.6 * sin(turn * 2.0) + 0.3 * sin(turn * 3.0)) * near * one[2] * 0.3
	return out.into_a_loop(1.0)
