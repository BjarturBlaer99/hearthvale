class_name ReliefAtlas
extends RefCounted
## Layout of the relief atlas (P1d): the pictures that give walls and buildings height. A wall
## has a front face (seen where the floor lies south of it) and a top; a pillar stands taller
## than its cell; a roof has a strip of ridge that rises above its top row. Read by WallRelief
## and Scenery.

const TEXTURE_PATH: String = "res://world/tiles/relief.png"
const SIZE: Vector2i = Vector2i(96, 192)
## The wall tiles (GreyboxTiles kinds) that get relief, and what each is built of.
const MATERIALS: Dictionary = {"dungeon_wall": "stone", "inner_wall": "timber", "stone": "ruin"}
const MATERIAL_ORDER: Array[String] = ["stone", "timber", "ruin"]
## A wall's front face is taller than a cell: its top FACE_RISE pixels are drawn over the foot
## of the wall cell behind it, so walls stand a third taller than the grid. Where there is no
## wall behind it to rise over (or that wall belongs to the next room), the short face is used,
## which fits its own cell.
const FACE_SIZE: Vector2i = Vector2i(16, 24)
const FACE_RISE: int = 8
const SHORT_FACE_SIZE: Vector2i = Vector2i(16, 16)
const TOP_SIZE: Vector2i = Vector2i(16, 16)
## A pillar: its picture, and where it meets the floor in it.
const PILLAR_SIZE: Vector2i = Vector2i(16, 28)
const PILLAR_FOOT: Vector2 = Vector2(8, 26)
## A roof's ridge strip: its size, the roof styles (the first part of a roof tile's kind) and
## the parts of a ridge. The last two styles are the buildings' of the hero's land (the coop's
## shingles, the big barn's green boards), whose strips made the atlas 16 pixels taller. Since the
## old city (2026-12-28) the houses' roofs are flat and their strips are the back parapet's coping;
## the farm keeps the clay's and the slate's as they were (FARM_ROOF_STYLES), below the back walls.
const RIDGE_SIZE: Vector2i = Vector2i(16, 8)
const ROOF_STYLES: Array[String] = ["roof", "roof_blue", "roof_thatch", "roof_shingle", "roof_green"]
const RIDGE_PARTS: Array[String] = ["mid", "l", "r"]
const FARM_ROOF_STYLES: Array[String] = ["roof_clay", "roof_slate"]
const FARM_RIDGE_Y: int = 160


## A room's back wall (the polish plan's step E, G3), in a row of its own below the ridges, each
## as tall as a face: plaster under a wall plate, the same with a window, and a timber post laid
## over a face's west edge (mirrored for an east one). Only "timber" walls, and only the tall
## faces that rise over a wall behind them, show these. Since the old city (2026-12-28) the plaster
## is a flat's faded wallpaper; the rooms of the farm's buildings keep the plaster as it was
## (`plain`), in the same three pieces below it.
const BACK_WALL_Y: int = 112
const PLAIN_WALL_Y: int = 136
const BACK_WALL_PARTS: Array[String] = ["plaster", "window", "post"]


## Where the front face of a wall of `material` is in the atlas.
static func face(material: String) -> Rect2:
	return Rect2(maxi(MATERIAL_ORDER.find(material), 0) * 32, 0, FACE_SIZE.x, FACE_SIZE.y)


## Where the short front face of a wall of `material` is: a cell high.
static func short_face(material: String) -> Rect2:
	return Rect2(maxi(MATERIAL_ORDER.find(material), 0) * 32 + 16, 16, SHORT_FACE_SIZE.x, SHORT_FACE_SIZE.y)


## Where the top of a wall of `material` is.
static func top(material: String) -> Rect2:
	return Rect2(maxi(MATERIAL_ORDER.find(material), 0) * 32 + 16, 0, TOP_SIZE.x, TOP_SIZE.y)


static func pillar() -> Rect2:
	return Rect2(0, 32, PILLAR_SIZE.x, PILLAR_SIZE.y)


## Where the ridge strip for a roof of `style` is: its middle, or its left or right end.
static func ridge(style: String, part: String) -> Rect2:
	var farm: int = FARM_ROOF_STYLES.find(style)
	if farm >= 0:
		return Rect2(32 + maxi(RIDGE_PARTS.find(part), 0) * 16, FARM_RIDGE_Y + farm * 16, RIDGE_SIZE.x, RIDGE_SIZE.y)
	return Rect2(32 + maxi(RIDGE_PARTS.find(part), 0) * 16, 32 + maxi(ROOF_STYLES.find(style), 0) * 16, RIDGE_SIZE.x, RIDGE_SIZE.y)


## The roof style and ridge part of a roof's top-row tile kind ("roof_blue_top_l" -> ["roof_blue",
## "l"]), or an empty array if `kind` isn't the top row of a roof.
static func ridge_of(kind: String) -> Array:
	for style: String in ["roof_thatch", "roof_blue", "roof_shingle", "roof_green", "roof_clay", "roof_slate", "roof"]:
		if kind == style + "_top":
			return [style, "mid"]
		if kind == style + "_top_l":
			return [style, "l"]
		if kind == style + "_top_r":
			return [style, "r"]
	return []


## Where a part of a room's back wall is ("plaster", "window" or "post"): papered, or `plain`, the
## farm's.
static func back_wall(part: String, plain: bool = false) -> Rect2:
	return Rect2(maxi(BACK_WALL_PARTS.find(part), 0) * 16, PLAIN_WALL_Y if plain else BACK_WALL_Y, FACE_SIZE.x, FACE_SIZE.y)
