extends RefCounted
## which people and cats exist, and which poses each of them needs.

const Canvas = preload("canvas.gd")
const Clay = preload("clay.gd")
const People = preload("people.gd")
const Cats = preload("cats.gd")
const Sheets = preload("sheets.gd")

const FACINGS: Dictionary = {"down": 0.0, "right": PI * 0.5, "up": PI, "left": -PI * 0.5}
const WALK_FRAMES: int = 8
const CARDBOARD: PackedByteArray = [Canvas.WALNUT, Canvas.PINE, Canvas.SAWN, Canvas.PAPER_MID]
const PLANK: PackedByteArray = [Canvas.BARK, Canvas.TIMBER, Canvas.PINE, Canvas.SAWN]
const BLANKET: PackedByteArray = [Canvas.POND_DEEP, Canvas.POND, Canvas.WATER, Canvas.COLD_BLUE]
const HEM: PackedByteArray = [Canvas.POND_DEEP, Canvas.ASH, Canvas.PALE_STEEL, Canvas.FROST]
const PAPER: PackedByteArray = [Canvas.ASH, Canvas.PALE_STEEL, Canvas.DOCUMENT, Canvas.CLINIC_WHITE]

const PEOPLE: String = "res://assets/sprites/people/"
const CATS: String = "res://assets/sprites/cats/"

static func draw() -> void:
	for girl: bool in [false, true]:
		var who: String = "girl" if girl else "boy"
		_jack(9, girl, ["cat", "board"]).save(PEOPLE + "jack09_" + who)
		for age: int in [11, 13, 15]:
			_jack(age, girl, []).save(PEOPLE + "jack%02d_%s" % [age, who])
		_jack(16, girl, ["box", "board"], true).save(PEOPLE + "jack16_" + who)
		_jack_after(girl).save(PEOPLE + "jack16_coat_" + who)
	_father().save(PEOPLE + "father")
	_mother().save(PEOPLE + "mother")
	for id: String in ["cat", "kit_calico", "kit_ginger", "kit_grey", "kit_patch"]:
		_cat(id).save(CATS + id)

static func _jack(age: int, girl: bool, carries: Array, runs: bool = false) -> Sheets:
	var b: People.Build = People.jack(age, girl)
	var sheet: Sheets = Sheets.new(People.CELL)
	for facing: String in FACINGS:
		_stand_and_walk(sheet, b, facing, Callable())
		var yaw: float = FACINGS[facing]
		sheet.add("sit_" + facing, _pair(b, People.sit, yaw), 1.2)
		sheet.add("tend_" + facing, _pair(b, People.tend, yaw), 2.4)
		if runs:
			sheet.add("run_" + facing, _cycle(b, People.run, yaw), 13.0)
	for thing: String in carries:
		for facing: String in FACINGS:
			_carry(sheet, b, facing, thing)
	return sheet

## sixteen, soaked, with one hand kept against the front of the jacket. and then once more with the
## blanket from his bed over his shoulder.
static func _jack_after(girl: bool) -> Sheets:
	var b: People.Build = People.jack(16, girl)
	b.top = PackedByteArray([Canvas.NIGHT, Canvas.FOREST_DEEP, Canvas.FOREST, Canvas.MOSS])
	b.legs = PackedByteArray([Canvas.NIGHT, Canvas.SLATE_DARK, Canvas.SLATE, Canvas.SLATE])
	var kitten: Callable = func(clay: Clay, chest: Vector3) -> void:
		var c: Cats.Coat = Cats.coat("kit_calico")
		clay.ball(chest + Vector3(0.4, -3.4, 2.6), 3.0, 2, People.Part.TORSO)
		Cats.head(clay, c, chest + Vector3(0.6, 0.6, 4.2), 2.6)
	var both: Callable = func(clay: Clay, chest: Vector3) -> void:
		kitten.call(clay, chest)
		var wool: int = clay.ramp(BLANKET[0], BLANKET[1], BLANKET[2], BLANKET[3])
		var hem: int = clay.ramp(HEM[0], HEM[1], HEM[2], HEM[3])
		clay.ball(chest + Vector3(-1.6, -1.0, -b.chest_r - 3.6), 4.4, wool, People.Part.HELD)
		clay.ball(chest + Vector3(-0.6, -5.0, -b.chest_r - 3.8), 5.0, wool, People.Part.HELD)
		clay.limb(chest + Vector3(-2.6, 2.2, -b.chest_r - 1.6), chest + Vector3(-3.6, 2.6, 0.6), 1.8, 1.5, wool, People.Part.HELD + 1)
		clay.limb(chest + Vector3(-3.6, 2.6, 0.6), chest + Vector3(-3.4, 0.6, b.chest_r + 1.4), 1.5, 1.2, hem, People.Part.HELD + 2)
	var sheet: Sheets = Sheets.new(People.CELL)
	for load_of: Array in [["", kitten], ["blanket_", both]]:
		var held: Callable = load_of[1]
		for facing: String in FACINGS:
			var yaw: float = FACINGS[facing]
			var hold: Callable = func(p: People.Pose) -> People.Pose:
				var arm: float = b.shoulder_y - b.hip_y
				p.hand_l = Vector3(-b.shoulder_w * 0.9, arm * 0.5, b.chest_r + 3.0)
				if load_of[0] == "blanket_":
					p.hand_r = Vector3(1.6, arm * 0.94, b.chest_r + 1.6)
				return p
			sheet.add("idle_" + load_of[0] + facing, [
				People.draw(b, hold.call(People.idle(b, 0.0)), yaw, held),
				People.draw(b, hold.call(People.idle(b, 0.5)), yaw, held),
			] as Array[Canvas], 1.4)
			for gait: Array in [["walk_", People.walk, 10.0], ["run_", People.run, 13.0]]:
				var frames: Array[Canvas] = []
				for i: int in range(WALK_FRAMES):
					frames.append(People.draw(b, hold.call(gait[1].call(b, float(i) / WALK_FRAMES)), yaw, held))
				sheet.add(gait[0] + load_of[0] + facing, frames, gait[2])
	for facing: String in FACINGS:
		var yaw: float = FACINGS[facing]
		sheet.add("sit_" + facing, [People.draw(b, People.sit(b, 0.0), yaw, kitten), People.draw(b, People.sit(b, 0.5), yaw, kitten)] as Array[Canvas], 1.2)
		sheet.add("tend_" + facing, [People.draw(b, People.tend(b, 0.0), yaw, kitten), People.draw(b, People.tend(b, 0.5), yaw, kitten)] as Array[Canvas], 2.4)
	return sheet

static func _stand_and_walk(sheet: Sheets, b: People.Build, facing: String, held: Callable) -> void:
	var yaw: float = FACINGS[facing]
	var blink: People.Pose = People.idle(b, 0.0)
	blink.blink = true
	var stills: Array[Canvas] = [People.draw(b, People.idle(b, 0.0), yaw, held), People.draw(b, People.idle(b, 0.5), yaw, held), People.draw(b, blink, yaw, held)]
	sheet.add("idle_" + facing, stills, 4.0, true, [0, 0, 0, 1, 1, 1, 0, 0, 0, 1, 1, 1, 2, 0, 0, 1, 1, 1])
	sheet.add("walk_" + facing, _cycle(b, People.walk, yaw, held), 10.0)

static func _cycle(b: People.Build, pose: Callable, yaw: float, held: Callable = Callable()) -> Array[Canvas]:
	var frames: Array[Canvas] = []
	for i: int in range(WALK_FRAMES):
		frames.append(People.draw(b, pose.call(b, float(i) / WALK_FRAMES), yaw, held))
	return frames

static func _pair(b: People.Build, pose: Callable, yaw: float) -> Array[Canvas]:
	return [People.draw(b, pose.call(b, 0.0), yaw), People.draw(b, pose.call(b, 0.5), yaw)]

static func _carry(sheet: Sheets, b: People.Build, facing: String, thing: String) -> void:
	var yaw: float = FACINGS[facing]
	var still: Array[Canvas] = [People.draw(b, People.carry(b, 0.0, false), yaw, _held(thing, b)), People.draw(b, People.carry(b, 0.5, false), yaw, _held(thing, b))]
	sheet.add("idle_%s_%s" % [thing, facing], still, 1.4)
	var frames: Array[Canvas] = []
	for i: int in range(WALK_FRAMES):
		frames.append(People.draw(b, People.carry(b, float(i) / WALK_FRAMES, true), yaw, _held(thing, b)))
	sheet.add("walk_%s_%s" % [thing, facing], frames, 8.0)

static func _held(thing: String, b: People.Build) -> Callable:
	match thing:
		"cat":
			return func(clay: Clay, chest: Vector3) -> void:
				var c: Cats.Coat = Cats.coat("cat")
				c.size = 0.82
				Cats.add(clay, c, "loaf", 0.0, Transform3D(Basis(Vector3.UP, 1.25), chest + Vector3(-0.6, -6.4, b.chest_r + 3.0)))
		"board":
			return func(clay: Clay, chest: Vector3) -> void:
				var plank: int = clay.ramp(PLANK[0], PLANK[1], PLANK[2], PLANK[3])
				for i: int in range(3):
					clay.slab(Transform3D(Basis(), chest + Vector3(0, -1.6 - i * 3.2, b.chest_r + 2.6)), Vector3(10.0, 1.2, 0.7), plank, People.Part.HELD + i)
		"box":
			return func(clay: Clay, chest: Vector3) -> void:
				var card: int = clay.ramp(CARDBOARD[0], CARDBOARD[1], CARDBOARD[2], CARDBOARD[3])
				clay.slab(Transform3D(Basis(), chest + Vector3(0, -3.6, b.chest_r + 5.4)), Vector3(8.4, 4.4, 4.6), card, People.Part.HELD)
	return Callable()

static func _father() -> Sheets:
	var b: People.Build = People.father()
	var sheet: Sheets = Sheets.new(People.CELL)
	for facing: String in FACINGS:
		_stand_and_walk(sheet, b, facing, Callable())
	var paper: Callable = func(clay: Clay, chest: Vector3) -> void:
		var page: int = clay.ramp(PAPER[0], PAPER[1], PAPER[2], PAPER[3])
		for side: int in [-1, 1]:
			clay.slab(Transform3D(Basis(Vector3.UP, side * 0.35) * Basis(Vector3.RIGHT, -0.35), chest + Vector3(side * 4.6, -2.0, 12.0)), Vector3(4.8, 5.6, 0.3), page, People.Part.HELD + side)
	for facing: String in FACINGS:
		var yaw: float = FACINGS[facing]
		var frames: Array[Canvas] = []
		for phase: float in [0.0, 0.5]:
			frames.append(People.draw(b, People.seated(b, phase, Vector2(10.0, 5.0)), yaw, paper))
		sheet.add("read_" + facing, frames, 1.0)
		sheet.add("seated_" + facing, [People.draw(b, People.seated(b, 0.0, Vector2(7.0, 3.5)), yaw), People.draw(b, People.seated(b, 0.5, Vector2(7.0, 3.5)), yaw)] as Array[Canvas], 1.0)
		sheet.add("carry_" + facing, _cycle(b, func(build: People.Build, phase: float) -> People.Pose: return People.carry(build, phase, true), yaw, _held("box", b)), 7.0)
	return sheet

static func _mother() -> Sheets:
	var b: People.Build = People.mother()
	var sheet: Sheets = Sheets.new(People.CELL)
	for facing: String in FACINGS:
		var yaw: float = FACINGS[facing]
		_stand_and_walk(sheet, b, facing, Callable())
		# hands in the sink, on the board, in a bowl: always busy with something below the picture
		var busy: Array[Canvas] = []
		for i: int in range(4):
			var p: People.Pose = People.carry(b, 0.0, false)
			p.lean = 0.12
			p.hand_l += Vector3(sin(i * TAU / 4.0) * 1.6, -1.0, cos(i * TAU / 4.0) * 0.8)
			p.hand_r += Vector3(-0.4, -1.4 + cos(i * TAU / 4.0) * 0.8, 0.0)
			busy.append(People.draw(b, p, yaw))
		sheet.add("busy_" + facing, busy, 3.0)
		var tears: Array[Canvas] = []
		for i: int in range(4):
			tears.append(People.draw(b, People.weep(b, i / 4.0), yaw))
		sheet.add("weep_" + facing, tears, 2.6)
		sheet.add("seated_" + facing, [People.draw(b, People.seated(b, 0.0, Vector2(6.0, 4.0)), yaw), People.draw(b, People.seated(b, 0.5, Vector2(6.0, 4.0)), yaw)] as Array[Canvas], 1.0)
	return sheet

static func _cat(id: String) -> Sheets:
	var sheet: Sheets = Sheets.new(Cats.CELL)
	for facing: String in FACINGS:
		var yaw: float = FACINGS[facing]
		for move: Array in [["walk", 6, 10.0], ["run", 6, 14.0], ["stalk", 6, 6.0]]:
			var frames: Array[Canvas] = []
			for i: int in range(move[1]):
				frames.append(Cats.draw(id, move[0], float(i) / move[1], yaw))
			sheet.add("%s_%s" % [move[0], facing], frames, move[2])
		sheet.add("idle_" + facing, [Cats.draw(id, "stand", 0.0, yaw)] as Array[Canvas], 1.0)
		for still: String in ["sit", "look", "loaf"]:
			sheet.add("%s_%s" % [still, facing], [Cats.draw(id, still, 0.0, yaw), Cats.draw(id, still, 0.25, yaw)] as Array[Canvas], 1.0)
		sheet.add("bat_" + facing, [Cats.draw(id, "bat", 0.0, yaw), Cats.draw(id, "bat", 0.25, yaw), Cats.draw(id, "bat", 0.75, yaw)] as Array[Canvas], 7.0)
	sheet.add("sleep", [Cats.draw(id, "sleep", 0.0, 0.0), Cats.draw(id, "sleep", 0.25, 0.0), Cats.draw(id, "sleep", 0.0, 0.0), Cats.draw(id, "sleep", 0.75, 0.0)] as Array[Canvas], 1.2)
	sheet.add("side", [Cats.draw(id, "side", 0.0, 0.0), Cats.draw(id, "side", 0.25, 0.0)] as Array[Canvas], 1.0)
	return sheet
