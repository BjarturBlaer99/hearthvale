class_name SwordArt
extends RefCounted
## The sword in the hero's paw (the sword plan, step 1, 2026-12-01): gameplay/art/sword.png, the
## probe's two PixelLab swords (candidate 3, the Wooden Sword, and 10, the Iron Sword) turned by
## script to ANGLES angles at the art's own pixels (art/pixellab/sword-probe/fit/sword_sheet.py).
## Each frame is SIZE with the grip at GRIP; angle 0 points right and they go clockwise on screen.
## The wooden sword's ANGLES frames come first, then the iron sword's. Never turned by the engine:
## a turned sprite would show turned pixels.
##
## Since the wasteland pivot's N9 there is a second sheet, gameplay/art/scrap_blades.png: the
## scavenged blades (SCAVENGED: the Plough Blade, then the Harrow Pike), made the same way, in
## frames of BIG_SIZE with the grip at BIG_GRIP, since a blade longer than 23 px does not fit a
## frame of SIZE. Each blade's own length, grip to point, is LENGTHS: the item's `length` in data
## (a test holds the two together, and the picture to both). **A new blade is its item, 32 frames
## at the end of a sheet and its picture's name here.**

const SHEET: Texture2D = preload("res://gameplay/art/sword.png")
const SIZE: Vector2i = Vector2i(48, 48)
## The grip's pixel in a frame: where the paw holds it.
const GRIP: Vector2i = Vector2i(24, 24)
const ANGLES: int = 32
## From the grip's pixel to the point's, in px, in every frame of both swords (the plan's D5 and
## D11; a test holds the picture to it). Step 2 makes it the reach.
const LENGTH: float = 20.0
## The swords drawn, by the weapon's picture (ItemIcons), in the sheet's order.
const SWORDS: Array[StringName] = [&"sword", &"iron_sword"]
## The scavenged blades' sheet (N9), its frames and its grip.
const BIG_SHEET: Texture2D = preload("res://gameplay/art/scrap_blades.png")
const BIG_SIZE: Vector2i = Vector2i(64, 64)
const BIG_GRIP: Vector2i = Vector2i(32, 32)
## The blades drawn there, by the weapon's picture, in the sheet's order.
const SCAVENGED: Array[StringName] = [&"plough_blade", &"harrow_pike"]
## Grip to point, px, of each picture that is not LENGTH long.
const LENGTHS: Dictionary = {&"plough_blade": 18.0, &"harrow_pike": 28.0}


## The angle's index nearest `angle` (radians, 0 right, clockwise on screen).
static func angle_index(angle: float) -> int:
	return posmod(roundi(angle / (TAU / ANGLES)), ANGLES)


## The angle a frame's sword points at, in radians.
static func angle_of(index: int) -> float:
	return TAU / ANGLES * posmod(index, ANGLES)


## Whether `picture` is drawn on the scavenged blades' sheet.
static func is_big(picture: StringName) -> bool:
	return SCAVENGED.has(picture)


## The sheet `picture` is drawn on, the size of its frames and the grip's pixel in one.
static func sheet_of(picture: StringName) -> Texture2D:
	return BIG_SHEET if is_big(picture) else SHEET


static func size_of(picture: StringName) -> Vector2i:
	return BIG_SIZE if is_big(picture) else SIZE


static func grip_of(picture: StringName) -> Vector2i:
	return BIG_GRIP if is_big(picture) else GRIP


## The picture's length from its grip to its point, px.
static func length_of(picture: StringName) -> float:
	return float(LENGTHS.get(picture, LENGTH))


## The frame, on its own sheet, of the blade `picture` (ItemIcons: anything else is the wooden
## sword) pointing nearest `angle`.
static func frame_of(picture: StringName, angle: float) -> int:
	if is_big(picture):
		return SCAVENGED.find(picture) * ANGLES + angle_index(angle)
	return maxi(SWORDS.find(picture), 0) * ANGLES + angle_index(angle)


## The frame's place on the swords' sheet (its first row; the white flash row is under it).
static func region_of(frame: int) -> Rect2:
	return Rect2(Vector2(frame * SIZE.x, 0), Vector2(SIZE))


## The place of `picture`'s frame `frame` on its own sheet.
static func region_for(picture: StringName, frame: int) -> Rect2:
	var size: Vector2i = size_of(picture)
	return Rect2(Vector2(frame * size.x, 0), Vector2(size))
