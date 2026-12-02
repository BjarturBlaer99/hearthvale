class_name SwordArt
extends RefCounted
## The sword in the hero's paw (the sword plan, step 1, 2026-12-01): gameplay/art/sword.png, the
## probe's two PixelLab swords (candidate 3, the Wooden Sword, and 10, the Iron Sword) turned by
## script to ANGLES angles at the art's own pixels (art/pixellab/sword-probe/fit/sword_sheet.py).
## Each frame is SIZE with the grip at GRIP; angle 0 points right and they go clockwise on screen.
## The wooden sword's ANGLES frames come first, then the iron sword's. Never turned by the engine:
## a turned sprite would show turned pixels.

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


## The angle's index nearest `angle` (radians, 0 right, clockwise on screen).
static func angle_index(angle: float) -> int:
	return posmod(roundi(angle / (TAU / ANGLES)), ANGLES)


## The angle a frame's sword points at, in radians.
static func angle_of(index: int) -> float:
	return TAU / ANGLES * posmod(index, ANGLES)


## The frame of the sword `picture` (ItemIcons: anything else is the wooden one) pointing nearest
## `angle`.
static func frame_of(picture: StringName, angle: float) -> int:
	return maxi(SWORDS.find(picture), 0) * ANGLES + angle_index(angle)


## The frame's place on the sheet (its first row; the white flash row is under it).
static func region_of(frame: int) -> Rect2:
	return Rect2(Vector2(frame * SIZE.x, 0), Vector2(SIZE))
