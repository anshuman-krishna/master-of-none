extends RefCounted
## everybody in chapter zero, built from the same skeleton. heights, clothes and colours follow the
## reference lineup: brown jumper at nine, green jacket at sixteen, the father wide and slate blue.
## jack has eyes. his parents do not, except in the photograph.

const Canvas = preload("canvas.gd")
const Clay = preload("clay.gd")

const CELL: Vector2i = Vector2i(48, 64)

enum Part { TORSO, HEAD, HAIR, ARM_L, ARM_R, LEG_L, LEG_R, SKIRT, HELD }

class Build:
	var tall: float = 46.0
	var head_r: float = 5.2
	var head_y: float = 38.6
	var shoulder_y: float = 31.0
	var shoulder_w: float = 4.6
	var hip_y: float = 19.0
	var hip_w: float = 2.4
	var chest_r: float = 3.3
	var belly_r: float = 3.2
	var arm_r: float = 1.7
	var leg_r: float = 2.1
	var sleeve: float = 1.0
	var hair: String = "short"
	var eyes: bool = true
	var zip: bool = false
	var skin: PackedByteArray = [Canvas.WALNUT, Canvas.TIMBER, Canvas.PINE, Canvas.SAWN]
	var hair_ramp: PackedByteArray = [Canvas.INK, Canvas.INK, Canvas.BARK, Canvas.WALNUT]
	var top: PackedByteArray = [Canvas.FOREST_DEEP, Canvas.FOREST, Canvas.MOSS, Canvas.LEAF]
	## stripes, collar and cuffs. none if empty.
	var trim: PackedByteArray = []
	var legs: PackedByteArray = [Canvas.SLATE_DARK, Canvas.SLATE, Canvas.STONE, Canvas.STONE]
	var shoes: PackedByteArray = [Canvas.INK, Canvas.INK, Canvas.BARK, Canvas.WALNUT]

class Pose:
	var hip: Vector3 = Vector3.ZERO
	var lean: float = 0.0
	var foot_l: Vector3 = Vector3.ZERO
	var foot_r: Vector3 = Vector3.ZERO
	var hand_l: Vector3 = Vector3.ZERO
	var hand_r: Vector3 = Vector3.ZERO
	var nod: float = 0.0
	var look: float = 0.0
	var toes: float = 0.0
	var knee_out: float = 0.0
	var blink: bool = false

static func jack(age: int, girl: bool) -> Build:
	var b: Build = Build.new()
	var t: float = clampf((age - 9) / 7.0, 0.0, 1.0)
	b.head_r = lerpf(5.0, 5.3, t)
	b.head_y = lerpf(27.6, 39.4, t)
	b.shoulder_y = lerpf(20.4, 31.4, t)
	b.shoulder_w = lerpf(3.1, 4.5, t)
	b.hip_y = lerpf(11.6, 18.8, t)
	b.hip_w = lerpf(1.9, 2.4, t)
	b.chest_r = lerpf(2.9, 3.3, t)
	b.belly_r = lerpf(3.1, 3.2, t)
	b.arm_r = lerpf(1.4, 1.75, t)
	b.leg_r = lerpf(1.85, 2.15, t)
	b.hair = "long" if girl else "short"
	if age < 16:
		b.top = PackedByteArray([Canvas.BARK, Canvas.WALNUT, Canvas.TIMBER, Canvas.PINE])
		# close to his skin in colour. the stripes are what makes it read as wool.
		b.trim = PackedByteArray([Canvas.TIMBER, Canvas.SAWN, Canvas.PAPER_MID, Canvas.PAPER_LIGHT])
		# the jumper is the same one every year until sixteen
		b.sleeve = 1.0 if age < 11 else lerpf(0.94, 0.72, (age - 11) / 4.0)
	else:
		b.zip = true
	return b

static func father(old: bool = false) -> Build:
	var b: Build = Build.new()
	b.head_r = 5.5
	b.head_y = 42.4
	b.shoulder_y = 34.0
	b.shoulder_w = 7.6
	b.hip_y = 20.0
	b.hip_w = 3.8
	b.chest_r = 5.2
	b.belly_r = 5.8
	b.arm_r = 2.6
	b.leg_r = 3.1
	b.hair = "beard"
	b.eyes = false
	b.skin = PackedByteArray([Canvas.TIMBER, Canvas.PINE, Canvas.SAWN, Canvas.PAPER_MID])
	b.top = PackedByteArray([Canvas.SLATE_DARK, Canvas.SLATE, Canvas.STONE, Canvas.CONCRETE])
	b.legs = PackedByteArray([Canvas.NIGHT, Canvas.SLATE_DARK, Canvas.SLATE, Canvas.SLATE])
	if old:
		b.hair_ramp = PackedByteArray([Canvas.STONE, Canvas.CONCRETE, Canvas.ASH, Canvas.PALE_STEEL])
	return b

static func mother() -> Build:
	var b: Build = Build.new()
	b.head_r = 5.0
	b.head_y = 39.2
	b.shoulder_y = 31.2
	b.shoulder_w = 4.0
	b.hip_y = 18.6
	b.chest_r = 3.1
	b.belly_r = 3.3
	b.arm_r = 1.5
	b.leg_r = 2.2
	b.hair = "bun"
	b.eyes = false
	b.skin = PackedByteArray([Canvas.TIMBER, Canvas.PINE, Canvas.SAWN, Canvas.PAPER_MID])
	b.hair_ramp = PackedByteArray([Canvas.INK, Canvas.BARK, Canvas.WALNUT, Canvas.TIMBER])
	b.top = PackedByteArray([Canvas.CONCRETE, Canvas.PALE_STEEL, Canvas.FROST, Canvas.CLINIC_WHITE])
	b.legs = PackedByteArray([Canvas.NIGHT, Canvas.SLATE_DARK, Canvas.SLATE, Canvas.STONE])
	return b

## held is an optional callable(clay, chest) that adds whatever is being carried.
static func draw(b: Build, p: Pose, yaw: float, held: Callable = Callable(), zoom: float = 1.0, tilt: float = Clay.PITCH) -> Canvas:
	var clay: Clay = Clay.new()
	clay.zoom = zoom
	var skin: int = clay.ramp(b.skin[0], b.skin[1], b.skin[2], b.skin[3])
	var hair: int = clay.ramp(b.hair_ramp[0], b.hair_ramp[1], b.hair_ramp[2], b.hair_ramp[3])
	var top: int = clay.ramp(b.top[0], b.top[1], b.top[2], b.top[3])
	var legs: int = clay.ramp(b.legs[0], b.legs[1], b.legs[2], b.legs[3])
	var shoes: int = clay.ramp(b.shoes[0], b.shoes[1], b.shoes[2], b.shoes[3])
	var striped: bool = not b.trim.is_empty()
	var trim: int = clay.ramp(b.trim[0], b.trim[1], b.trim[2], b.trim[3]) if striped else top

	var hip: Vector3 = Vector3(0, b.hip_y, 0) + p.hip
	var spine: Basis = Basis(Vector3.RIGHT, p.lean)
	var chest: Vector3 = hip + spine * Vector3(0, b.shoulder_y - b.hip_y - b.chest_r * 0.7, 0)
	var rows: int = 7
	for i: int in range(rows + 1):
		var t: float = float(i) / rows
		var centre: Vector3 = hip.lerp(chest, t) + Vector3(0, b.belly_r * 0.3 * (1.0 - t), 0)
		var half: float = lerpf(b.hip_w * 0.9, b.shoulder_w * 0.86, t)
		var r: float = lerpf(b.belly_r, b.chest_r, t)
		clay.limb(centre - Vector3(half, 0, 0), centre + Vector3(half, 0, 0), r, r, trim if i in [2, 5] else top, Part.TORSO)

	for side: int in [-1, 1]:
		var leg_part: int = Part.LEG_L if side > 0 else Part.LEG_R
		var socket: Vector3 = hip + Vector3(side * b.hip_w, 0, 0)
		var foot: Vector3 = (p.foot_l if side > 0 else p.foot_r) + Vector3(side * b.hip_w, b.leg_r * 0.9, 0)
		var bone: float = (b.hip_y - b.leg_r * 0.9) * 0.505
		var knee: Vector3 = _joint(socket, foot, bone, bone, Vector3(side * p.knee_out, 0, 1))
		clay.limb(socket, knee, b.leg_r * 1.08, b.leg_r, legs, leg_part)
		clay.limb(knee, foot, b.leg_r, b.leg_r * 0.86, legs, leg_part)
		clay.limb(foot + Vector3(0, -0.2, 0), foot + Vector3(0, -0.4 + p.toes, b.leg_r * 1.15), b.leg_r, b.leg_r * 0.92, shoes, leg_part)

		var arm_part: int = Part.ARM_L if side > 0 else Part.ARM_R
		var shoulder: Vector3 = chest + spine * Vector3(side * (b.shoulder_w + b.arm_r * 0.55), b.chest_r * 0.35, 0)
		var reach: float = (b.shoulder_y - b.hip_y) * 1.02
		var hand: Vector3 = shoulder + Vector3(0, -reach, 0) + (p.hand_l if side > 0 else p.hand_r)
		var elbow: Vector3 = _joint(shoulder, hand, reach * 0.52, reach * 0.52, Vector3(side * 0.5, -0.2, -1))
		clay.limb(shoulder, elbow, b.arm_r, b.arm_r * 0.95, top, arm_part)
		var cuff: Vector3 = elbow.lerp(hand, 0.82 * b.sleeve)
		clay.limb(elbow, cuff, b.arm_r * 0.95, b.arm_r * 0.95, top, arm_part)
		if striped:
			clay.limb(shoulder.lerp(elbow, 0.62), shoulder.lerp(elbow, 0.82), b.arm_r + 0.05, b.arm_r + 0.05, trim, arm_part)
			clay.limb(elbow.lerp(cuff, 0.86), cuff, b.arm_r, b.arm_r, trim, arm_part)
		clay.limb(cuff, hand, b.arm_r * 0.72, b.arm_r * 0.86, skin, arm_part)

	var neck: Vector3 = chest + spine * Vector3(0, b.chest_r, 0)
	var head: Vector3 = neck + spine * Vector3(0, b.head_y - b.shoulder_y - b.chest_r * 0.3, 0.3)
	var turn: Basis = Basis(Vector3.UP, p.look) * Basis(Vector3.RIGHT, p.lean * 0.6 + p.nod)
	clay.limb(neck, head, b.arm_r * 1.15, b.arm_r * 1.15, skin, Part.HEAD)
	if striped:
		for i: int in range(12):
			var round_it: Vector3 = Vector3(sin(i * TAU / 12.0), 0, cos(i * TAU / 12.0)) * b.arm_r * 1.25
			clay.ball(neck + spine * (round_it + Vector3(0, 0.1, 0.2)), b.arm_r * 0.62, trim, Part.TORSO)
	_head(clay, b, head, turn, skin, hair, p.blink)
	if b.zip:
		for i: int in range(12):
			var t: float = i / 11.0
			clay.dot(hip.lerp(chest, t * 0.96 + 0.1) + spine * Vector3(0, 0, lerpf(b.belly_r, b.chest_r, t) + 0.1), b.top[0])
	if held.is_valid():
		held.call(clay, chest)
	return clay.shoot(int(CELL.x * zoom), int(CELL.y * zoom), yaw, tilt)

static func _head(clay: Clay, b: Build, at: Vector3, turn: Basis, skin: int, hair: int, blink: bool) -> void:
	var r: float = b.head_r
	clay.limb(at + turn * Vector3(0, 0.8, 0), at + turn * Vector3(0, -0.9, 0.3), r, r * 0.88, skin, Part.HEAD)
	clay.ball(at + turn * Vector3(0, 1.7, -1.4), r + 0.45, hair, Part.HAIR)
	# the fringe and the back are uneven on purpose. nobody in this house takes him to a barber.
	for i: int in range(6):
		var x: float = lerpf(-r * 0.74, r * 0.74, i / 5.0)
		var drop: float = [1.5, 0.3, 1.0, 0.1, 0.5, 1.3][i]
		clay.ball(at + turn * Vector3(x, r * 0.8 - drop, sqrt(maxf(r * r - x * x, 0.0)) * 0.72), 1.5, hair, Part.HAIR)
	clay.ball(at + turn * Vector3(0, r * 0.94, r * 0.5), 1.7, hair, Part.HAIR)
	if b.hair == "short" or b.hair == "beard":
		for tuft: Vector3 in [Vector3(-0.5, 1.12, -0.35), Vector3(0.35, 1.18, -0.1), Vector3(-0.95, 0.62, -0.5), Vector3(0.92, 0.7, -0.6), Vector3(0.1, 0.85, -1.05), Vector3(-0.4, 0.05, -1.2), Vector3(0.45, -0.1, -1.15)]:
			clay.ball(at + turn * (tuft * r), 1.5, hair, Part.HAIR)
		for side: int in [-1, 1]:
			clay.limb(at + turn * Vector3(side * r * 0.86, 0.9, 0.5), at + turn * Vector3(side * r * 0.86, -0.9, 0.2), 1.1, 0.8, hair, Part.HAIR)
			clay.ball(at + turn * Vector3(side * r * 0.98, -0.9, -0.5), 1.05, skin, Part.HEAD)
	match b.hair:
		"long":
			for side: int in [-1, 1]:
				clay.limb(at + turn * Vector3(side * r * 0.86, 0.6, -0.6), at + turn * Vector3(side * r * 0.92, -r * 1.55, -0.9), 1.9, 1.5, hair, Part.HAIR)
			clay.limb(at + turn * Vector3(0, 0, -r * 0.62), at + turn * Vector3(0, -r * 1.7, -r * 0.6), r * 0.74, r * 0.62, hair, Part.HAIR)
			clay.limb(at + turn * Vector3(-r * 0.5, -1, -r * 0.6), at + turn * Vector3(-r * 0.55, -r * 1.7, -r * 0.5), 2.4, 1.7, hair, Part.HAIR)
			clay.limb(at + turn * Vector3(r * 0.5, -1, -r * 0.6), at + turn * Vector3(r * 0.55, -r * 1.7, -r * 0.5), 2.4, 1.7, hair, Part.HAIR)
		"bun":
			clay.ball(at + turn * Vector3(0, 2.6, -r - 0.6), 2.7, hair, Part.HAIR)
			for side: int in [-1, 1]:
				clay.limb(at + turn * Vector3(side * r * 0.9, 1.4, -0.4), at + turn * Vector3(side * r * 0.86, -1.4, -0.6), 1.3, 0.9, hair, Part.HAIR)
		"beard":
			for i: int in range(9):
				var a: float = lerpf(-1.25, 1.25, i / 8.0)
				clay.ball(at + turn * Vector3(sin(a) * r * 0.92, -r * 0.62, cos(a) * r * 0.78), 1.75, hair, Part.HAIR)
				clay.ball(at + turn * Vector3(sin(a) * r * 0.7, -r * 0.95, cos(a) * r * 0.66), 1.7, hair, Part.HAIR)
	if b.eyes:
		for side: int in [-1, 1]:
			var eye: Vector3 = at + turn * Vector3(side * r * 0.42, -r * 0.04, r * 0.92)
			clay.dot(eye - Vector3(0, 1.0 if blink else 0.0, 0), b.skin[0] if blink else Canvas.INK, 1 if blink else 2)

## where an elbow or a knee has to be so that both bones reach.
static func _joint(a: Vector3, c: Vector3, upper: float, lower: float, towards: Vector3) -> Vector3:
	var span: Vector3 = c - a
	var d: float = clampf(span.length(), 0.01, upper + lower - 0.01)
	var dir: Vector3 = span.normalized()
	var along: float = (upper * upper - lower * lower + d * d) / (2.0 * d)
	var off: float = sqrt(maxf(upper * upper - along * along, 0.0))
	var pole: Vector3 = (towards - dir * towards.dot(dir)).normalized()
	return a + dir * along + pole * off

static func idle(b: Build, phase: float) -> Pose:
	var p: Pose = Pose.new()
	p.hip.y = -0.5 if phase >= 0.5 else 0.0
	p.hand_l = Vector3(0.5, 0.4, 0.6)
	p.hand_r = Vector3(-0.5, 0.4, 0.6)
	p.foot_l = Vector3(0.2, 0, 0.4)
	p.foot_r = Vector3(-0.2, 0, -0.2)
	return p

static func walk(b: Build, phase: float) -> Pose:
	var p: Pose = Pose.new()
	var a: float = phase * TAU
	var stride: float = b.hip_y * 0.36
	p.hip.y = -absf(sin(a)) * 0.9
	p.lean = 0.05
	p.foot_l = Vector3(0, maxf(cos(a), 0.0) * 2.2, sin(a) * stride)
	p.foot_r = Vector3(0, maxf(-cos(a), 0.0) * 2.2, -sin(a) * stride)
	p.hand_l = Vector3(0.2, absf(sin(a)) * 0.7, -sin(a) * stride * 0.85 + 0.5)
	p.hand_r = Vector3(-0.2, absf(sin(a)) * 0.7, sin(a) * stride * 0.85 + 0.5)
	return p

static func run(b: Build, phase: float) -> Pose:
	var p: Pose = Pose.new()
	var a: float = phase * TAU
	var stride: float = b.hip_y * 0.62
	var arm: float = b.shoulder_y - b.hip_y
	p.hip = Vector3(0, -1.0 + absf(cos(a)) * 1.8, 0.6)
	p.lean = 0.3
	p.foot_l = Vector3(0, maxf(cos(a), 0.0) * 5.0 + maxf(-sin(a), 0.0) * 3.4, sin(a) * stride)
	p.foot_r = Vector3(0, maxf(-cos(a), 0.0) * 5.0 + maxf(sin(a), 0.0) * 3.4, -sin(a) * stride)
	p.hand_l = Vector3(-0.6, arm * 0.5, -sin(a) * stride * 0.7 + 3.0)
	p.hand_r = Vector3(0.6, arm * 0.5, sin(a) * stride * 0.7 + 3.0)
	return p

## arms in front, holding something against the chest.
static func carry(b: Build, phase: float, moving: bool) -> Pose:
	var p: Pose = walk(b, phase) if moving else idle(b, phase)
	var arm: float = b.shoulder_y - b.hip_y
	p.hand_l = Vector3(-b.shoulder_w * 0.55, arm * 0.52, b.chest_r + 3.4)
	p.hand_r = Vector3(b.shoulder_w * 0.55, arm * 0.52, b.chest_r + 3.4)
	p.nod = 0.12
	return p

## sitting on the floor with the knees up.
static func sit(b: Build, phase: float) -> Pose:
	var p: Pose = Pose.new()
	p.hip = Vector3(0, -b.hip_y + b.belly_r * 0.9 - (0.4 if phase >= 0.5 else 0.0), -2.0)
	p.lean = 0.16
	p.foot_l = Vector3(0.3, 0, b.hip_y * 0.52)
	p.foot_r = Vector3(-0.3, 0, b.hip_y * 0.52)
	var arm: float = b.shoulder_y - b.hip_y
	p.hand_l = Vector3(-b.shoulder_w * 0.5, arm * 0.42, b.hip_y * 0.46)
	p.hand_r = Vector3(b.shoulder_w * 0.5, arm * 0.42, b.hip_y * 0.46)
	return p

## both hands in front of the face.
static func weep(b: Build, phase: float) -> Pose:
	var p: Pose = idle(b, 0.0)
	var arm: float = b.shoulder_y - b.hip_y
	p.hip.y = [0.0, -0.4, -0.9, -0.3][int(phase * 4.0)]
	p.lean = 0.1
	p.nod = 0.12
	p.hand_l = Vector3(-b.shoulder_w * 0.72, arm * 1.62, b.chest_r + 4.6)
	p.hand_r = Vector3(b.shoulder_w * 0.72, arm * 1.62, b.chest_r + 4.6)
	return p

## one knee down, hands out to whatever needs seeing to.
static func tend(b: Build, phase: float) -> Pose:
	var p: Pose = Pose.new()
	p.hip = Vector3(0, -b.hip_y * 0.52, -1.0)
	p.lean = 0.34
	p.foot_l = Vector3(0.4, 0, b.hip_y * 0.34)
	p.foot_r = Vector3(-0.4, 0, -b.hip_y * 0.46)
	var arm: float = b.shoulder_y - b.hip_y
	var dip: float = 0.8 if phase >= 0.5 else 0.0
	p.hand_l = Vector3(-b.shoulder_w * 0.3, arm * 0.34 - dip, arm * 0.62)
	p.hand_r = Vector3(b.shoulder_w * 0.3, arm * 0.42 - dip, arm * 0.7)
	p.nod = 0.2
	return p

## on a chair. hands is how far forward and up they rest.
static func seated(b: Build, phase: float, hands: Vector2) -> Pose:
	var p: Pose = Pose.new()
	p.hip = Vector3(0, -b.hip_y * 0.42 - (0.4 if phase >= 0.5 else 0.0), 0)
	p.foot_l = Vector3(0.6, 0, b.hip_y * 0.5)
	p.foot_r = Vector3(-0.6, 0, b.hip_y * 0.42)
	p.hand_l = Vector3(-b.shoulder_w * 0.25, hands.y, hands.x)
	p.hand_r = Vector3(b.shoulder_w * 0.25, hands.y, hands.x)
	p.nod = 0.2
	return p
