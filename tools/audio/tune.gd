class_name Tune
extends RefCounted
## one tune on a few strips of tin, and pieces of it. it gets longer every year.

const NOTES: Dictionary = {
	"d3": 146.83, "e3": 164.81, "f#3": 185.0, "g3": 196.0, "a3": 220.0, "b3": 246.94, "c#4": 277.18,
	"d4": 293.66, "e4": 329.63, "f#4": 369.99, "g4": 392.0, "a4": 440.0, "b4": 493.88, "c#5": 554.37, "d5": 587.33, "e5": 659.26,
}
## name and beats, a bar of three to a line.
const BARS: Array[String] = [
	"a4 1.5 f#4 0.5 b4 1", "a4 3",
	"a4 1.5 f#4 0.5 b4 1", "d5 3",
	"c#5 1 b4 1 a4 1", "f#4 2 e4 1",
	"g4 1.5 f#4 0.5 e4 1", "e4 3",
	"a4 1.5 f#4 0.5 b4 1", "a4 3",
	"a4 1.5 f#4 0.5 b4 1", "e5 2 d5 1",
	"c#5 1 b4 1 a4 1", "b4 1 g4 1 e4 1",
	"f#4 1.5 e4 0.5 e4 1", "d4 3",
]
const UNDER: Array[Array] = [
	["d3", "a3", "f#3"], ["d3", "a3", "f#3"], ["d3", "a3", "f#3"], ["g3", "d4", "b3"], ["a3", "e4", "c#4"], ["b3", "f#4", "d4"],
	["e3", "b3", "g3"], ["a3", "e4", "c#4"], ["d3", "a3", "f#3"], ["d3", "a3", "f#3"], ["d3", "a3", "f#3"], ["g3", "d4", "b3"],
	["a3", "e4", "c#4"], ["e3", "b3", "g3"], ["a3", "e4", "c#4"], ["d3", "a3", "d3"],
]

## the two soft tones a hair out of tune are the room. a real echo lifts some notes and swallows others.
static func pluck(out: Wave, at: float, note: String, by: float) -> void:
	var hz: float = NOTES[note]
	out.ring(at, hz, 0.62 * pow(440.0 / hz, 0.6), by)
	out.ring(at + 0.021, hz * 1.0021, 1.2, by * 0.11).ring(at + 0.047, hz * 0.9983, 1.5, by * 0.08)
	out.ring(at, hz * 2.004, 0.24, by * 0.16)
	out.ring(at, hz * 5.42, 0.06, by * 0.13)
	if hz * 8.9 < Wave.RATE * 0.42:
		out.ring(at, hz * 8.9, 0.025, by * 0.05)
	out.put(Wave.noise(0.018).low(800.0).ends_softly(0.002, 0.012), at, by * 0.3)

## some of the bars, one note at a time, and what is under them if there is anybody to play it.
static func bars(from: int, to: int, beat: float, accompanied: bool = false) -> Wave:
	var out: Wave = Wave.silence((to - from) * 3 * beat + 3.4)
	for bar: int in range(from, to):
		var at: float = (bar - from) * 3 * beat + 0.02
		if accompanied:
			for i: int in range(3):
				pluck(out, at + i * beat, UNDER[bar][i], 0.34 if i == 0 else 0.2)
		var words: PackedStringArray = BARS[bar].split(" ")
		for i: int in range(0, words.size(), 2):
			pluck(out, at + randf_range(0.0, 0.012), words[i], randf_range(0.7, 0.8))
			at += float(words[i + 1]) * beat
	return out.room(1.6, 0.10)

static func single(note: String) -> Wave:
	var out: Wave = Wave.silence(4.0)
	pluck(out, 0.02, note, 0.8)
	return out.room(1.6, 0.10)

static func few(line: String, beat: float, long: float) -> Wave:
	var out: Wave = Wave.silence(long)
	var words: PackedStringArray = line.split(" ")
	var at: float = 0.02
	for i: int in range(0, words.size(), 2):
		if words[i] != "-":
			pluck(out, at, words[i], 0.8)
		at += float(words[i + 1]) * beat
	return out.room(1.6, 0.10)
