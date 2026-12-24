extends SceneTree
## makes the sounds in assets/audio, all of them or only the ones that are named.
## godot --headless --path . -s res://tools/audio/make.gd -- [name ...]
##
## prints how long and how loud each one came out, and for loops how large the step at the seam is
## compared to an ordinary step. nobody has to listen to find a click.

const OUT: String = "res://assets/audio/"

## file, how to make it, how loud the loudest moment is in db, and whether it goes round.
var _sounds: Array[Array] = [
	["ambience/lake_day", Weather.lake_day, -10.0, true],
	["ambience/lake_night", Weather.lake_night, -12.0, true],
	["ambience/lake_dusk", Weather.lake_dusk, -8.0, true],
	["ambience/rain", Weather.rain, -8.0, true],
	["ambience/rain_on_a_roof", Weather.rain_on_a_roof, -8.0, true],
	["ambience/snow_wind", Weather.snow_wind, -8.0, true],
	["ambience/road_wind", Weather.road_wind, -8.0, true],
	["ambience/warehouse", Weather.warehouse, -12.0, true],
	["ambience/mosquitoes", Animals.mosquitoes, -14.0, true],
	["ambience/dishes", Things.dishes, -12.0, true],
	["ambience/clock", Things.clock, -14.0, true],
	["ambience/voices", Things.voices, -6.0, true],
	["animals/purr", Animals.purr.bind(25.5, 1.0), -10.0, true],
	["animals/small_purr", Animals.purr.bind(28.0, 1.7), -14.0, true],
	["animals/mew_1", Animals.mew.bind(0.34, 640.0, 980.0, 700.0), -10.0, false],
	["animals/mew_2", Animals.mew.bind(0.28, 760.0, 1120.0, 860.0), -10.0, false],
	["animals/mew_3", Animals.mew.bind(0.42, 580.0, 900.0, 600.0), -10.0, false],
	["animals/mew_4", Animals.mew.bind(0.24, 820.0, 1240.0, 980.0), -10.0, false],
	["animals/crying", Animals.mew.bind(0.85, 760.0, 1180.0, 720.0, 1.15), -6.0, false],
	["animals/greeting", Animals.trill, -10.0, false],
	["animals/washing", Animals.washing, -16.0, false],
	["animals/eating", Animals.eating, -16.0, false],
	["animals/cardboard_1", Animals.in_cardboard.bind(0.45), -10.0, false],
	["animals/cardboard_2", Animals.in_cardboard.bind(0.32), -10.0, false],
	["animals/cardboard_3", Animals.in_cardboard.bind(0.6), -10.0, false],
	["things/board_1", Things.board.bind(205.0), -8.0, false],
	["things/board_2", Things.board.bind(232.0), -8.0, false],
	["things/board_3", Things.board.bind(184.0), -8.0, false],
	["things/boards_falling", Things.boards_falling, -4.0, false],
	["things/hammer_1", Things.hammer.bind(1.0), -6.0, false],
	["things/hammer_2", Things.hammer.bind(0.5), -6.0, false],
	["things/hammer_3", Things.hammer.bind(0.0), -5.0, false],
	["things/scratch_1", Things.scratch.bind(0.13), -12.0, false],
	["things/scratch_2", Things.scratch.bind(0.17), -12.0, false],
	["things/twist", Things.twist_of_wire, -14.0, false],
	["things/motor", Things.motor, -14.0, true],
	["things/breath", Things.breath, -16.0, false],
	["things/sliding", Things.wood_sliding.bind(0.55), -10.0, false],
	["things/lid", Things.lid, -10.0, false],
	["things/paper_1", Things.paper.bind(0.5), -14.0, false],
	["things/paper_2", Things.paper.bind(0.36), -14.0, false],
	["things/page", Things.paper.bind(0.75), -12.0, false],
	["things/fork", Things.fork, -14.0, false],
	["things/splash", Things.splash.bind(1.0), -8.0, false],
	["things/plop", Things.plop, -10.0, false],
	["things/pouring", Things.pouring, -12.0, true],
	["things/pen", Things.pen, -20.0, true],
	["things/switch", Things.switch, -10.0, false],
	["things/bed", Things.bed, -12.0, false],
	["things/door", Things.door, -3.0, false],
	["things/tick", Things.tick, -12.0, false],
	["steps/wood_1", Steps.wood.bind(1.0), -8.0, false],
	["steps/wood_2", Steps.wood.bind(0.9), -8.0, false],
	["steps/wood_3", Steps.wood.bind(1.12), -8.0, false],
	["steps/stone_1", Steps.stone.bind(1.0), -8.0, false],
	["steps/stone_2", Steps.stone.bind(0.91), -8.0, false],
	["steps/stone_3", Steps.stone.bind(1.1), -8.0, false],
	["steps/grass_1", Steps.grass.bind(1.0), -8.0, false],
	["steps/grass_2", Steps.grass.bind(0.88), -8.0, false],
	["steps/grass_3", Steps.grass.bind(1.14), -8.0, false],
	["steps/water_1", Steps.water.bind(1.0), -8.0, false],
	["steps/water_2", Steps.water.bind(0.86), -8.0, false],
	["steps/water_3", Steps.water.bind(1.16), -8.0, false],
	["music/first", Tune.few.bind("a4 1.5 f#4 0.5 b4 3", 0.8, 6.5), -12.0, false],
	["music/ten", Tune.bars.bind(0, 2, 0.74), -12.0, false],
	["music/eleven", Tune.bars.bind(0, 4, 0.74), -12.0, false],
	["music/twelve", Tune.few.bind("a4 1.5 f#4 3", 0.8, 5.5), -12.0, false],
	["music/thirteen", Tune.bars.bind(0, 6, 0.74), -12.0, false],
	["music/fourteen", Tune.bars.bind(0, 8, 0.80), -12.0, false],
	["music/fifteen", Tune.bars.bind(8, 14, 0.80), -12.0, false],
	["music/all_of_it", Tune.bars.bind(0, 16, 0.68, true), -9.0, false],
	["music/the_end", Tune.bars.bind(8, 16, 0.86), -10.0, false],
	["music/title", Tune.few.bind("a4 1.5 f#4 0.5 b4 1 a4 3 - 9 a4 1.5 f#4 0.5 b4 1 d5 3 - 12", 0.82, 28.0), -14.0, true],
	["music/note_1", Tune.single.bind("a4"), -12.0, false],
	["music/note_2", Tune.single.bind("f#4"), -12.0, false],
	["music/note_3", Tune.single.bind("b4"), -12.0, false],
	["music/note_4", Tune.single.bind("d5"), -12.0, false],
]

func _init() -> void:
	var wanted: PackedStringArray = OS.get_cmdline_user_args()
	for sound: Array in _sounds:
		var called: String = sound[0]
		if not wanted.is_empty() and not wanted.has(called.get_file()):
			continue
		seed(called.hash())
		var wave: Wave = (sound[1] as Callable).call()
		if not sound[3]:
			# even a hammer needs a moment. a wave that begins at its loudest is a click
			wave.ends_softly(0.003, 0.03)
		wave.to_peak(sound[2])
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT + called.get_base_dir()))
		wave.save("%s%s.wav" % [OUT, called], sound[3])
		print("%-26s %5.1f s   peak %6.1f db   average %6.1f db%s" % [called, wave.seconds(), linear_to_db(wave.loudest()),
			linear_to_db(maxf(wave.average(), 0.00001)), "   seam %.1f" % _seam(wave) if sound[3] else ""])
	quit()

func _seam(wave: Wave) -> float:
	var sum: float = 0.0
	for i: int in range(1, wave.s.size()):
		sum += absf(wave.s[i] - wave.s[i - 1])
	return absf(wave.s[0] - wave.s[-1]) / maxf(sum / wave.s.size(), 0.0000001)
