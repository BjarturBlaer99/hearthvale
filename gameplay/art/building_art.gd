class_name BuildingArt
extends RefCounted
## How a building of the hero's land is drawn (the Homestead, phase 3; docs/TECH_DESIGN.md
## §30): as the farmhouse is, which is the village's own house tiles laid on its map. A
## building's look (Buildings.look_of) names those tiles, and the few of its own (the site, the
## barn's planks and doors, the silo), all tiles of the one atlas
## (world/tiles/greybox_tiles.png); they are drawn flat on the ground, under everyone, with the shadow a tall
## thing casts east and south (HeightShading's), and a roof's ridge rises over its top row as a
## strip that the hero walks behind (Scenery's, ReliefAtlas). A site is dug ground over its cells
## with its stack of timber (tiles), pegged out with one string round its outside (twine(), drawn
## here: tool polish D10; until then each tile carried its own string, and a site read as a grid).

const T: float = float(GreyboxTiles.TILE_SIZE)
## The shadow a tall thing casts on the ground (HeightShading's numbers).
const CAST: float = HeightShading.CAST
## A site's string, and its peg (a corner of three by three: the post, its light and shade).
const TWINE: Color = Color("efda98")
const PEG: Array[String] = ["794a1a", "794a1a", "795930", "794a1a", "b37b40", "74532c", "795930", "74532c", "7b5c33"]

static var _atlas: Texture2D
static var _relief: Texture2D


static func atlas() -> Texture2D:
	if _atlas == null:
		_atlas = load(GreyboxTiles.TEXTURE_PATH)
	return _atlas


static func relief() -> Texture2D:
	if _relief == null:
		_relief = load(ReliefAtlas.TEXTURE_PATH)
	return _relief


## The tiles to draw for `building` (a data entry): its look (or its upgrade's, `big`), or a
## site's. cell (from its top-left) -> GreyboxTiles kind.
static func tiles(building: Dictionary, big: bool, site: bool) -> Dictionary:
	return Buildings.site_tiles(Buildings.size_of(building)) if site else Buildings.tiles_of(Buildings.look_of(building, big))


## Draws `building` on `canvas` with its top-left corner at `origin` (px): its shadow (unless
## `shadow` is false, or its data says it casts none), its tiles and decorations, tinted by
## `tint`. The ridge is drawn here too only with `ridge` (the ghost's); in the world it is a
## strip of the area's scenery.
static func draw(canvas: CanvasItem, building: Dictionary, origin: Vector2, big: bool = false, site: bool = false,
		tint: Color = Color.WHITE, shadow: bool = true, ridge: bool = false) -> void:
	if shadow and Buildings.casts_shadow(building) and not site:
		draw_shadow_of(canvas, building, origin, big, tint.a)
	var size: Vector2 = Vector2(Buildings.size_of(building)) * T
	var laid: Dictionary = tiles(building, big, site)
	for cell: Vector2i in laid:
		draw_tile(canvas, str(laid[cell]), origin + Vector2(cell) * T, tint)
	if site:
		for piece: Array in twine(size):
			canvas.draw_rect(Rect2(origin + (piece[0] as Rect2).position, (piece[0] as Rect2).size), piece[1] * tint)
	if not site:
		var decor: Dictionary = Buildings.decor_of(Buildings.look_of(building, big))
		for cell: Vector2i in decor:
			draw_tile(canvas, str(decor[cell]), origin + Vector2(cell) * T, tint)
		if ridge:
			for strip: Dictionary in ridges(building, big):
				canvas.draw_texture_rect_region(relief(), Rect2(origin + strip["at"], Vector2(ReliefAtlas.RIDGE_SIZE)), strip["region"], tint)


## A site's string round the outside of `size` (px) and a peg at each corner, as [rect from the
## site's top-left, colour]: a line a pixel in from each edge, and the pegs over its ends.
static func twine(size: Vector2) -> Array[Array]:
	var out: Array[Array] = [
		[Rect2(1.0, 1.0, size.x - 2.0, 1.0), TWINE], [Rect2(1.0, size.y - 2.0, size.x - 2.0, 1.0), TWINE],
		[Rect2(1.0, 1.0, 1.0, size.y - 2.0), TWINE], [Rect2(size.x - 2.0, 1.0, 1.0, size.y - 2.0), TWINE],
	]
	for corner: Vector2 in [Vector2.ZERO, Vector2(size.x - 3.0, 0.0), Vector2(0.0, size.y - 3.0), size - Vector2(3.0, 3.0)]:
		for i: int in PEG.size():
			out.append([Rect2(corner + Vector2(i % 3, i / 3), Vector2.ONE), Color(PEG[i])])
	return out


## Draws the atlas tile `kind` on `canvas` with its top-left at `at`.
static func draw_tile(canvas: CanvasItem, kind: String, at: Vector2, tint: Color = Color.WHITE) -> void:
	var coords: Vector2i = GreyboxTiles.coords(kind)
	canvas.draw_texture_rect_region(atlas(), Rect2(at.round(), Vector2(T, T)), Rect2(Vector2(coords) * T, Vector2(T, T)), tint)


## The shadow a tall thing of `size` (px) at `origin` casts: a band along its south side, one
## down its east side and the corner between, each darker nearest it (HeightShading's look). A
## building casts its picture's own (draw_shadow_of), which is this for one that fills its cells.
static func draw_shadow(canvas: CanvasItem, origin: Vector2, size: Vector2, strength: float = 1.0) -> void:
	var far: Color = Color(HeightShading.SHADE_FAR, HeightShading.SHADE_FAR.a * strength)
	var near: Color = Color(HeightShading.SHADE_NEAR, HeightShading.SHADE_NEAR.a * strength)
	var half: float = CAST / 2.0
	canvas.draw_rect(Rect2(origin + Vector2(0.0, size.y), Vector2(size.x, CAST)), far)
	canvas.draw_rect(Rect2(origin + Vector2(0.0, size.y), Vector2(size.x, half)), near)
	canvas.draw_rect(Rect2(origin + Vector2(size.x, 0.0), Vector2(CAST, size.y)), far)
	canvas.draw_rect(Rect2(origin + Vector2(size.x, 0.0), Vector2(half, size.y)), near)
	canvas.draw_rect(Rect2(origin + size, Vector2(CAST, CAST)), far)
	canvas.draw_rect(Rect2(origin + size, Vector2(half, half)), near)


## Draws the shadow `building` casts east and south, from the shape of its picture (the polish
## plan's G7): a building whose picture fills its cells casts what draw_shadow() casts, pixel for
## pixel; a smaller one (the silo, round in its square) casts its own shape's, not its cells'.
static func draw_shadow_of(canvas: CanvasItem, building: Dictionary, origin: Vector2, big: bool = false, strength: float = 1.0) -> void:
	var far: Color = Color(HeightShading.SHADE_FAR, HeightShading.SHADE_FAR.a * strength)
	var near: Color = Color(HeightShading.SHADE_NEAR, HeightShading.SHADE_NEAR.a * strength)
	var shade: Dictionary = shadow_of(building, big)
	for rect: Rect2 in shade["far"]:
		canvas.draw_rect(Rect2(origin + rect.position, rect.size), far)
	for rect: Rect2 in shade["near"]:
		canvas.draw_rect(Rect2(origin + rect.position, rect.size), near)


static var _shadows: Dictionary = {}


## The shadow of `building` (or its upgrade, `big`): { "far": rects, "near": rects }, in px from
## its top-left. Every clear pixel south and east of its picture is shaded by how far it lies from
## the nearest drawn pixel north-west of it, counted in steps right, down or both (a corner is as
## far as its two sides): within CAST the faint shade, within half of it the darker one too, as
## HeightShading shades. Worked out once a run for each look.
static func shadow_of(building: Dictionary, big: bool = false) -> Dictionary:
	var key: String = "%s/%s" % [Buildings.size_of(building), Buildings.look_of(building, big)]
	if _shadows.has(key):
		return _shadows[key]
	var size: Vector2i = Buildings.size_of(building) * GreyboxTiles.TILE_SIZE
	var cast: int = int(CAST)
	var drawn: PackedByteArray = picture_mask(building, big)
	var width: int = size.x + cast
	var height: int = size.y + cast
	# How far each pixel lies from the picture, north-west of it (0 on the picture).
	var far_off: PackedInt32Array = []
	far_off.resize(width * height)
	for y: int in height:
		for x: int in width:
			if x < size.x and y < size.y and drawn[y * size.x + x] == 1:
				far_off[y * width + x] = 0
				continue
			var best: int = 999
			if x > 0:
				best = mini(best, far_off[y * width + x - 1])
			if y > 0:
				best = mini(best, far_off[(y - 1) * width + x])
			if x > 0 and y > 0:
				best = mini(best, far_off[(y - 1) * width + x - 1])
			far_off[y * width + x] = mini(best + 1, 999)
	var out: Dictionary = {"far": _runs(far_off, width, height, cast), "near": _runs(far_off, width, height, cast / 2)}
	_shadows[key] = out
	return out


## Which pixels of `building`'s picture are drawn: its tiles and decorations, row by row over
## its size (1 drawn, 0 clear).
static func picture_mask(building: Dictionary, big: bool = false) -> PackedByteArray:
	var size: Vector2i = Buildings.size_of(building) * GreyboxTiles.TILE_SIZE
	var out: PackedByteArray = []
	out.resize(size.x * size.y)
	var image: Image = atlas().get_image()
	var look: Array = Buildings.look_of(building, big)
	for laid: Dictionary in [Buildings.tiles_of(look), Buildings.decor_of(look)]:
		for cell: Vector2i in laid:
			var from: Vector2i = GreyboxTiles.coords(str(laid[cell])) * GreyboxTiles.TILE_SIZE
			for y: int in GreyboxTiles.TILE_SIZE:
				for x: int in GreyboxTiles.TILE_SIZE:
					var at: Vector2i = cell * GreyboxTiles.TILE_SIZE + Vector2i(x, y)
					if at.x < size.x and at.y < size.y and image.get_pixel(from.x + x, from.y + y).a > 0.0:
						out[at.y * size.x + at.x] = 1
	return out


## The pixels whose distance (`far_off`) is 1 to `reach`, as rectangles: runs along each row,
## and rows with the same runs one under another made one.
static func _runs(far_off: PackedInt32Array, width: int, height: int, reach: int) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var open: Dictionary = {}
	for y: int in height + 1:
		var spans: Array[Vector2i] = []
		if y < height:
			var start: int = -1
			for x: int in width + 1:
				var shaded: bool = x < width and far_off[y * width + x] >= 1 and far_off[y * width + x] <= reach
				if shaded and start < 0:
					start = x
				elif not shaded and start >= 0:
					spans.append(Vector2i(start, x))
					start = -1
		var still: Dictionary = {}
		for span: Vector2i in spans:
			still[span] = open.get(span, y)
		for span: Vector2i in open:
			if not still.has(span):
				out.append(Rect2(span.x, open[span], span.y - span.x, y - int(open[span])))
		open = still
	return out


## The strips of ridge over `building`'s roof: for each cell of a roof's top row with no roof
## above it, { "cell": its cell (from the top-left), "at": where the strip's top-left is (px,
## from the building's top-left), "region": its picture in the relief atlas }.
static func ridges(building: Dictionary, big: bool = false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var laid: Dictionary = Buildings.tiles_of(Buildings.look_of(building, big))
	for cell: Vector2i in laid:
		var ridge: Array = ReliefAtlas.ridge_of(str(laid[cell]))
		if ridge.is_empty() or Scenery.is_roof(str(laid.get(cell + Vector2i.UP, ""))):
			continue
		out.append({"cell": cell, "at": Vector2(cell) * T + Vector2(0.0, -float(ReliefAtlas.RIDGE_SIZE.y)),
			"region": ReliefAtlas.ridge(ridge[0], ridge[1])})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (a["cell"] as Vector2i).x < (b["cell"] as Vector2i).x)
	return out
