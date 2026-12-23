class_name HeldBows
extends RefCounted
## A scavenged bow in the hero's paws (the wasteland pivot, N9): gameplay/art/held_bows.png
## (art/sheets.json lists its frames). The plain Bow is painted into the hero's own frames (the
## three bow columns of his sheet), and those never change; a ranged weapon whose stats name a
## picture here ("held") is laid over him while he shoots: the same bow's pixels, cut from those
## frames by script and painted as that weapon. Each frame is the hero's frame's size and lies
## exactly over it, so it mirrors with him. Frames are "<bow>_<facing>_<pose>", the facings in
## the sheet's row order (down, up, side) and the poses in a shot's order (BowShot's draw, full,
## loose). **A new bow of this kind is its item, nine frames at the sheet's end and its name
## here.** For show only.

const SHEET: Texture2D = preload("res://gameplay/art/held_bows.png")
const SIZE: Vector2i = PlayerAnimator.FRAME_SIZE
const FACINGS: Array[String] = ["down", "up", "side"]
const POSES: Array[StringName] = [BowShot.DRAW, BowShot.FULL, BowShot.LOOSE]
## The bows drawn, by the name a weapon's stats give ("held"), in the sheet's order.
const BOWS: Array[StringName] = [&"spring_bow"]


## Every frame's name, in the sheet's order.
static func frame_names() -> Array[String]:
	var out: Array[String] = []
	for bow: StringName in BOWS:
		for facing: String in FACINGS:
			for pose: StringName in POSES:
				out.append("%s_%s_%s" % [bow, facing, pose])
	return out


## The picture a ranged weapon `item` (an item entry) names for his paws, or "" (the plain Bow,
## which is in his own frames).
static func held_of(item: Dictionary) -> StringName:
	var stats: Variant = item.get("stats", {})
	return StringName(str((stats as Dictionary).get("held", ""))) if typeof(stats) == TYPE_DICTIONARY else &""


static func has(held: StringName) -> bool:
	return BOWS.has(held)


## The frame of the bow `held` seen from `facing` (the hero's sheet row: 0 down, 1 up, 2 side)
## in `pose` (BowShot's), or -1 if there is none.
static func frame_of(held: StringName, facing: int, pose: StringName) -> int:
	var bow: int = BOWS.find(held)
	var at: int = POSES.find(pose)
	if bow == -1 or at == -1 or facing < 0 or facing >= FACINGS.size():
		return -1
	return (bow * FACINGS.size() + facing) * POSES.size() + at


## The frame's place in the sheet.
static func region_of(frame: int) -> Rect2:
	return Rect2(frame * SIZE.x, 0, SIZE.x, SIZE.y)
