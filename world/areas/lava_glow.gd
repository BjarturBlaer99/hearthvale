class_name LavaGlow
extends RefCounted
## The lava's glow (the lava cavern plan, step 1, 2026-12-01), pure: the Ember Hollow's lava
## shines through AreaLighting's GLOW lights, for show only. A light for every cell of lava
## would be some forty, and the engine shows AreaLighting.MAX_LIGHTS at most, so the map is cut
## into blocks of BLOCK by BLOCK cells and each block that holds lava gives one glow: at the
## middle of its lava, reaching further the more lava it holds. The glow is steady (no flicker:
## only the lava's own tile moves) and lights no pool round it (`"pool": false`), so each block
## is one engine light.

## How many cells across a block is.
const BLOCK: int = 3
## The most glows the lava gives: with the hero's own pool, under AreaLighting.MAX_LIGHTS.
const MOST: int = 12
## The lava's light: warm orange, a little red.
const COLOR: Color = Color(1.0, 0.46, 0.18)
## How far a block's glow reaches (px): RADIUS for its first cell of lava, and RADIUS_PER_CELL
## more for each other one.
const RADIUS: float = 18.0
const RADIUS_PER_CELL: float = 3.0
## How strongly its glow is drawn.
const STRENGTH: float = 0.36


## The glows (Ambience.glow dictionaries, with "pool": false) for lava in `cells` (any order):
## one for each block that holds lava, at most `most`, the fullest blocks kept first, in the
## order of their blocks (by row, then column).
static func glows(cells: Array[Vector2i], most: int = MOST) -> Array:
	var blocks: Dictionary = {}
	for cell: Vector2i in cells:
		var block: Vector2i = Vector2i(floori(float(cell.x) / BLOCK), floori(float(cell.y) / BLOCK))
		if not blocks.has(block):
			blocks[block] = []
		if not (blocks[block] as Array).has(cell):
			(blocks[block] as Array).append(cell)
	var order: Array = blocks.keys()
	order.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var count_a: int = (blocks[a] as Array).size()
		var count_b: int = (blocks[b] as Array).size()
		if count_a != count_b:
			return count_a > count_b
		return a.y < b.y or (a.y == b.y and a.x < b.x))
	var kept: Array = order.slice(0, maxi(most, 0))
	kept.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	var out: Array = []
	for block: Vector2i in kept:
		var lava: Array = blocks[block]
		var middle: Vector2 = Vector2.ZERO
		for cell: Vector2i in lava:
			middle += GridBody.cell_center(cell)
		middle /= float(lava.size())
		var one: Dictionary = Ambience.glow(middle, radius_for(lava.size()), COLOR, STRENGTH, false)
		one["pool"] = false
		out.append(one)
	return out


## How far the glow of a block holding `count` cells of lava reaches (px).
static func radius_for(count: int) -> float:
	return RADIUS + RADIUS_PER_CELL * float(maxi(count, 1) - 1)


## Every cell of lava on `layer` (the Height layer).
static func lava_cells(layer: TileMapLayer) -> Array[Vector2i]:
	if layer == null:
		return []
	return layer.get_used_cells_by_id(GreyboxTiles.SOURCE_ID, GreyboxTiles.coords(GreyboxTiles.LAVA))
