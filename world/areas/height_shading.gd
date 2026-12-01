class_name HeightShading
extends Node2D
## Draws over the Height layer what its square tiles can't show (TECH_DESIGN §3). Static: put
## together once, when the grid is shown, and drawn in as few of the engine's batches as its
## kinds allow (batched()).
## - Heights: below every drop to the south there's a cliff face (earth, or cut stone in a
##   dungeon; taller drops, taller faces) with a dark lip and a soft shadow at its foot; below
##   solid things (walls, houses) just a soft shadow. A thin dark edge marks a lower neighbour
##   to the west, east or north; out of doors a rise's ground is lit just inside its north and
##   west edges and shaded inside its east one (rise_edges).
## - Soft edges (ground_edges()): grass laps over the edge of a path where the two meet on the
##   same level, and water gets a bank of earth and foam against everything else; lava (the
##   Ember Hollow) a rim of dark rock with a glowing edge, found as water's bank is (RIM).
## The fringe, the bank and the cliff faces are pictures since the farm-look plan's phase A
## (world/tiles/ground_edges.png, cut from the art pack's own edge tiles; EdgeAtlas says which
## piece goes where); the shadows, the lip and the thin dark edges are still drawn in code.

const T: float = 16.0
const SHEET: Texture2D = preload("res://world/tiles/ground_edges.png")
const EDGE_COLOR: Color = Color(0.16, 0.07, 0.10, 0.35)

## Cut-stone cliff faces (dungeons) instead of earthy ones; the area sets it.
var stone_faces: bool = false
## The dark line along a drop's top: the art pack's outline.
const LIP_COLOR: Color = Color(0.08, 0.11, 0.11, 0.95)
## Shadows fade out in two steps (P1b): the whole shadow in the faint shade, and the half of
## it nearest the thing that casts it darkened again.
const SHADE_FAR: Color = Color(0.22, 0.09, 0.18, 0.15)
const SHADE_NEAR: Color = Color(0.22, 0.09, 0.18, 0.18)
## The sun stands in the north-west: tall solid things also shade the ground to their east.
## How far a shadow reaches (px); its darker half is nearest the thing.
const CAST: float = 6.0
const SIDES: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]
## A rise's edges (the polish plan's G10), as the walls' tops are edged (WallRelief): out of doors,
## where open ground stands above its neighbour to the north or west, a lip of light runs just
## inside the thin dark edge; where it stands above its neighbour to the east, a shade.
const RISE_LIGHT: Color = Color(1.0, 0.98, 0.85, 0.30)
const RISE_SHADE: Color = Color(0.16, 0.07, 0.10, 0.26)
const ALL_SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
## Kinds of soft edge: grass lapping over a path, and water against its bank.
const FRINGE: StringName = &"fringe"
const BANK: StringName = &"bank"
## Lava against its rim (the lava cavern plan, step 1): found as water's bank is.
const RIM: StringName = &"rim"

var _grid: HeightGrid
## Soft edges to draw: [cell, side, kind].
var _edges: Array = []
## The sides of each cell that have an edge, by kind (sides_of), and the corners where the
## other ground touches a cell only diagonally (find_corners): what is drawn from the sheet.
var _sides: Dictionary = {}
var _corners: Array = []


## Shows `grid`'s heights. With the Height `layer` too, the soft edges of its paths and water.
func show_grid(grid: HeightGrid, layer: TileMapLayer = null) -> void:
	_grid = grid
	_edges = find_ground_edges(grid, layer) if layer != null else []
	_sides = sides_of(_edges)
	_corners = find_corners(grid, layer, _sides) if layer != null else []
	_put_together()
	queue_redraw()


## The soft edges drawn: [cell, the side of it the edge is on, FRINGE, BANK or RIM].
func ground_edges() -> Array:
	return _edges


## The corners drawn: [cell, the corner of it (an index into EdgeAtlas.CORNERS), FRINGE, BANK or RIM].
func ground_corners() -> Array:
	return _corners


## Every side of a path cell that meets grass on the same level (FRINGE: the grass frays over
## it), every side of a water cell that meets anything else (BANK), and every side of a lava
## cell that meets anything else (RIM).
static func find_ground_edges(grid: HeightGrid, layer: TileMapLayer) -> Array:
	var out: Array = []
	for y: int in grid.size.y:
		for x: int in grid.size.x:
			var cell: Vector2i = Vector2i(x, y)
			var tile: Vector2i = layer.get_cell_atlas_coords(cell)
			var pool: StringName = _pool_of(tile)
			if pool == &"" and tile.y != GreyboxTiles.ROW_PATH:
				continue
			for side: Vector2i in ALL_SIDES:
				var neighbour: Vector2i = cell + side
				if not grid.in_bounds(neighbour):
					continue
				var other: Vector2i = layer.get_cell_atlas_coords(neighbour)
				if pool != &"":
					if other != tile:
						out.append([cell, side, pool])
				elif _is_grass(other) and grid.height_at(neighbour) == grid.height_at(cell):
					out.append([cell, side, FRINGE])
	return out


## The edge a pool of the atlas tile `tile` has against other ground: BANK for water, RIM for
## lava, &"" for anything else.
static func _pool_of(tile: Vector2i) -> StringName:
	if tile == GreyboxTiles.coords("water"):
		return BANK
	if tile == GreyboxTiles.coords(GreyboxTiles.LAVA):
		return RIM
	return &""


## Whether the atlas tile `tile` is grass, or the same grass under a prop.
static func _is_grass(tile: Vector2i) -> bool:
	return tile.y == GreyboxTiles.ROW_GROUND or tile.y == GreyboxTiles.ROW_SOLID_GROUND


## `edges` gathered by cell: { FRINGE: { cell: sides }, BANK: { cell: sides } }, the sides as
## EdgeAtlas.SIDES adds them up. One picture then shows all of a cell's edges of a kind.
static func sides_of(edges: Array) -> Dictionary:
	var out: Dictionary = {FRINGE: {}, BANK: {}, RIM: {}}
	for edge: Array in edges:
		var by_cell: Dictionary = out[edge[2]]
		by_cell[edge[0]] = int(by_cell.get(edge[0], 0)) | int(EdgeAtlas.SIDES[edge[1]])
	return out


## Every corner of a path cell that grass on the same level touches only diagonally, and every
## corner of a water or lava cell that land touches only diagonally: [cell, corner, kind], the corner
## an index into EdgeAtlas.CORNERS. A corner between two sides, one of which has an edge
## already (`sides`, from sides_of), is that side's picture's to show.
static func find_corners(grid: HeightGrid, layer: TileMapLayer, sides: Dictionary) -> Array:
	var out: Array = []
	for y: int in grid.size.y:
		for x: int in grid.size.x:
			var cell: Vector2i = Vector2i(x, y)
			var tile: Vector2i = layer.get_cell_atlas_coords(cell)
			var pool: StringName = _pool_of(tile)
			if pool == &"" and tile.y != GreyboxTiles.ROW_PATH:
				continue
			var kind: StringName = pool if pool != &"" else FRINGE
			var edged: int = int((sides.get(kind, {}) as Dictionary).get(cell, 0))
			for corner: int in EdgeAtlas.CORNERS.size():
				var way: Vector2i = EdgeAtlas.CORNERS[corner]
				var between: int = int(EdgeAtlas.SIDES[Vector2i(way.x, 0)]) | int(EdgeAtlas.SIDES[Vector2i(0, way.y)])
				var neighbour: Vector2i = cell + way
				if edged & between or not grid.in_bounds(neighbour):
					continue
				var other: Vector2i = layer.get_cell_atlas_coords(neighbour)
				if pool != &"":
					if other != tile:
						out.append([cell, corner, pool])
				elif _is_grass(other) and grid.height_at(neighbour) == grid.height_at(cell):
					out.append([cell, corner, FRINGE])
	return out


## What _draw() draws, in the order it was always drawn: pictures from the edge sheet
## ([PICTURE, target, region]), filled rectangles ([FILL, rect, colour]) and one-pixel lines
## ([LINE, from, to]). Put together once, when the grid is shown.
const PICTURE: int = 0
const FILL: int = 1
const LINE: int = 2


## The drawing, in the order it was put together (commands()), and the same in the order it
## is drawn (batched()): the engine starts a new batch whenever the kind changes, which the
## order put together did at nearly every command (the polish plan's B1: 200 to 340 of a
## dungeon's draw calls). The order drawn changes no pixel: a command is only moved past one of
## another kind that can't touch any pixel of it.
var _commands: Array = []
var _batched: Array = []
## Whether the drawing is batched (tests and tools draw it in the old order to compare).
var grouped: bool = true


## The drawing as it was put together, in order.
func commands() -> Array:
	return _commands


## The drawing in the order it is drawn.
func drawn() -> Array:
	return _batched if grouped else _commands


## `commands` reordered so that each kind is drawn in as long runs as it can be: each kind keeps
## its own order, and a command that may touch a command of another kind put together before it
## (reach_of) is still drawn after it. Every other pair is drawn on pixels of its own, so the
## picture is the same. A run of one kind goes on while it can; then another kind's turn comes.
static func batched(commands: Array) -> Array:
	var out: Array = []
	for index: int in batched_order(commands):
		out.append(commands[index])
	return out


## The order batched() draws `commands` in, as their places in `commands`.
static func batched_order(commands: Array) -> PackedInt32Array:
	var count: int = commands.size()
	# The commands of another kind put together before each one that may touch it: found through
	# the cells each one reaches.
	var waits_for: Array[PackedInt32Array] = []
	waits_for.resize(count)
	var reaches: Array[Rect2] = []
	var kinds: PackedInt32Array = []
	for command: Array in commands:
		reaches.append(reach_of(command))
		kinds.append(command[0])
	var by_cell: Dictionary[Vector2i, PackedInt32Array] = {}
	for index: int in count:
		var reach: Rect2 = reaches[index]
		var kind_here: int = kinds[index]
		var waits: PackedInt32Array = []
		for cell: Vector2i in _cells_of(reach):
			var there: PackedInt32Array = by_cell.get(cell, PackedInt32Array())
			for earlier: int in there:
				if kinds[earlier] != kind_here and reaches[earlier].intersects(reach) and not waits.has(earlier):
					waits.append(earlier)
			there.append(index)
			by_cell[cell] = there
		waits_for[index] = waits
	# Each kind's commands in order; the next of a kind can be drawn once all it waits for is.
	var queues: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]
	for index: int in count:
		queues[kinds[index]].append(index)
	var heads: PackedInt32Array = [0, 0, 0]
	var done: PackedByteArray = []
	done.resize(count)
	var out: PackedInt32Array = []
	var kind: int = PICTURE
	while out.size() < count:
		var moved: bool = false
		while heads[kind] < queues[kind].size() and _ready_to_draw(queues[kind][heads[kind]], waits_for, done):
			var index: int = queues[kind][heads[kind]]
			done[index] = 1
			out.append(index)
			heads[kind] += 1
			moved = true
		if not moved or heads[kind] >= queues[kind].size():
			# Another kind's turn: the first whose next command can be drawn (the earliest
			# command not drawn yet always can).
			for other: int in [PICTURE, FILL, LINE]:
				if other != kind and heads[other] < queues[other].size() and _ready_to_draw(queues[other][heads[other]], waits_for, done):
					kind = other
					break
	return out


static func _ready_to_draw(index: int, waits_for: Array[PackedInt32Array], done: PackedByteArray) -> bool:
	for earlier: int in waits_for[index]:
		if done[earlier] == 0:
			return false
	return true


## The map's cells (16 px) a rectangle reaches.
static func _cells_of(reach: Rect2) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var from: Vector2i = Vector2i((reach.position / T).floor())
	var to: Vector2i = Vector2i((reach.end / T).floor())
	for y: int in range(from.y, to.y + 1):
		for x: int in range(from.x, to.x + 1):
			out.append(Vector2i(x, y))
	return out


## The part of the map (px) a command touches: a picture's or a fill's rectangle, and a line's
## pixel: every line runs along a cell's side half a pixel in, through the middle of a row or a
## column of pixels, and a thin line covers that row or column from its start up to its end
## (OpenGL's rule for lines; whatever the scale, its ends fall on the corners of pixels).
static func reach_of(command: Array) -> Rect2:
	if command[0] == LINE:
		var from: Vector2 = command[1]
		var to: Vector2 = command[2]
		var corner: Vector2 = from.min(to)
		if from.x == to.x:
			return Rect2(floorf(corner.x), corner.y, 1.0, absf(to.y - from.y))
		return Rect2(corner.x, floorf(corner.y), absf(to.x - from.x), 1.0)
	return command[1]


func _draw() -> void:
	for command: Array in drawn():
		match command[0]:
			PICTURE:
				draw_texture_rect_region(SHEET, command[1], command[2])
			FILL:
				draw_rect(command[1], command[2])
			LINE:
				draw_line(command[1], command[2], EDGE_COLOR)


## Puts together what is drawn (once, when the grid is shown).
func _put_together() -> void:
	_commands = []
	if _grid != null:
		_draw_edges()
		for y: int in _grid.size.y:
			for x: int in _grid.size.x:
				var cell: Vector2i = Vector2i(x, y)
				var height: int = _grid.height_at(cell)
				var origin: Vector2 = Vector2(cell) * T
				_draw_cast(cell)
				var below: Vector2i = cell + Vector2i.DOWN
				if _grid.in_bounds(below) and _grid.height_at(below) < height:
					_draw_drop(cell, origin + Vector2(0.0, T), height - _grid.height_at(below))
				var rise: int = 0
				for side: Vector2i in SIDES:
					var neighbour: Vector2i = cell + side
					if not _grid.in_bounds(neighbour) or _grid.height_at(neighbour) >= height:
						continue
					rise |= int(EdgeAtlas.SIDES[side])
					match side:
						Vector2i.LEFT:
							_line(origin + Vector2(0.5, 0.0), origin + Vector2(0.5, T))
						Vector2i.RIGHT:
							_line(origin + Vector2(T - 0.5, 0.0), origin + Vector2(T - 0.5, T))
						Vector2i.UP:
							_line(origin + Vector2(0.0, 0.5), origin + Vector2(T, 0.5))
				# The same sides as rise_sides(), found here on the way.
				if rise != 0 and not stone_faces and not _grid.is_solid(cell):
					for lip: Array in rise_edges(rise):
						_fill(Rect2(origin + (lip[0] as Rect2).position, (lip[0] as Rect2).size), lip[1])
	_batched = batched(_commands)


## The sides of `cell` (EdgeAtlas.SIDES' bits: north 1, east 2, west 8) whose neighbour lies
## lower: where it is the top of a rise.
static func rise_sides(grid: HeightGrid, cell: Vector2i) -> int:
	var out: int = 0
	for side: Vector2i in SIDES:
		var neighbour: Vector2i = cell + side
		if grid.in_bounds(neighbour) and grid.height_at(neighbour) < grid.height_at(cell):
			out |= int(EdgeAtlas.SIDES[side])
	return out


## What a rise's edges add inside a cell whose `sides` stand above their neighbours (as
## rise_sides gives): [rect in the cell (px), colour]. A pixel row of light inside the north
## edge's dark line, a column inside the west one, a column of shade inside the east one; none
## crosses another, nor any dark line.
static func rise_edges(sides: int) -> Array[Array]:
	var out: Array[Array] = []
	var north: bool = sides & 1 != 0
	var east: bool = sides & 2 != 0
	var west: bool = sides & 8 != 0
	var below_north: float = 2.0 if north else 0.0
	if north:
		var from: float = 1.0 if west else 0.0
		var to: float = T - 1.0 if east else T
		out.append([Rect2(from, 1.0, to - from, 1.0), RISE_LIGHT])
	if west:
		out.append([Rect2(1.0, below_north, 1.0, T - below_north), RISE_LIGHT])
	if east:
		out.append([Rect2(T - 2.0, below_north, 1.0, T - below_north), RISE_SHADE])
	return out


func _picture(target: Rect2, region: Rect2) -> void:
	_commands.append([PICTURE, target, region])


func _fill(rect: Rect2, color: Color) -> void:
	_commands.append([FILL, rect, color])


func _line(from: Vector2, to: Vector2) -> void:
	_commands.append([LINE, from, to])


## Kinds of cast shadow on an open cell: down its west side, the same but starting below the
## shadow from the north, or only its north-west corner.
const CAST_SIDE: StringName = &"side"
const CAST_SIDE_BELOW: StringName = &"side_below"
const CAST_CORNER: StringName = &"corner"


## The shadow a taller solid neighbour to the west (or north-west) casts on open `cell`, or
## empty for none. The shadow from the north is _draw_drop's.
static func cast_on(grid: HeightGrid, cell: Vector2i) -> StringName:
	if grid.is_solid(cell):
		return &""
	var north: bool = _casts(grid, cell + Vector2i.UP, cell)
	if _casts(grid, cell + Vector2i.LEFT, cell):
		return CAST_SIDE_BELOW if north else CAST_SIDE
	if not north and _casts(grid, cell + Vector2i(-1, -1), cell):
		return CAST_CORNER
	return &""


func _draw_cast(cell: Vector2i) -> void:
	var origin: Vector2 = Vector2(cell) * T
	var near: float = CAST / 2.0
	match cast_on(_grid, cell):
		CAST_SIDE:
			_fill(Rect2(origin, Vector2(CAST, T)), SHADE_FAR)
			_fill(Rect2(origin, Vector2(near, T)), SHADE_NEAR)
		CAST_SIDE_BELOW:
			_fill(Rect2(origin + Vector2(0.0, CAST), Vector2(CAST, T - CAST)), SHADE_FAR)
			_fill(Rect2(origin + Vector2(0.0, near), Vector2(near, T - near)), SHADE_NEAR)
		CAST_CORNER:
			_fill(Rect2(origin, Vector2(CAST, CAST)), SHADE_FAR)
			_fill(Rect2(origin, Vector2(near, near)), SHADE_NEAR)


## Whether `from` is a solid thing standing taller than `onto`.
static func _casts(grid: HeightGrid, from: Vector2i, onto: Vector2i) -> bool:
	return grid.in_bounds(from) and grid.is_solid(from) and grid.height_at(from) > grid.height_at(onto)


## What shows below a cell that's `levels` higher than the one south of it, from `top` down.
func _draw_drop(cell: Vector2i, top: Vector2, levels: int) -> void:
	if _grid.is_solid(cell):
		_fill(Rect2(top, Vector2(T, CAST)), SHADE_FAR)
		_fill(Rect2(top, Vector2(T, CAST / 2.0)), SHADE_NEAR)
		return
	var face: float = minf(float(levels) * 4.0, float(EdgeAtlas.FACE_ROWS))
	_picture(Rect2(top, Vector2(T, face)), EdgeAtlas.face(stone_faces, int(face)))
	_fill(Rect2(top, Vector2(T, 1.0)), LIP_COLOR)
	_fill(Rect2(top + Vector2(0.0, face), Vector2(T, 4.0)), SHADE_FAR)
	_fill(Rect2(top + Vector2(0.0, face), Vector2(T, 2.0)), SHADE_NEAR)


## The fringe and the bank, from the edge sheet: for each cell one picture for all its sides,
## and one for each corner the other ground touches only diagonally.
func _draw_edges() -> void:
	for kind: StringName in _sides:
		var by_cell: Dictionary = _sides[kind]
		for cell: Vector2i in by_cell:
			var sides: int = by_cell[cell]
			var piece: Rect2 = EdgeAtlas.fringe(sides, _grid.height_at(cell)) if kind == FRINGE else (EdgeAtlas.rim(sides) if kind == RIM else EdgeAtlas.bank(sides))
			_picture(Rect2(Vector2(cell) * T, Vector2(T, T)), piece)
	for corner: Array in _corners:
		var cell: Vector2i = corner[0]
		var piece: Rect2 = EdgeAtlas.fringe_corner(corner[1], _grid.height_at(cell)) if corner[2] == FRINGE else (EdgeAtlas.rim_corner(corner[1]) if corner[2] == RIM else EdgeAtlas.bank_corner(corner[1]))
		_picture(Rect2(Vector2(cell) * T, Vector2(T, T)), piece)
