class_name PlacedThings
extends Node2D
## What the hero has set down on his land, or (the wasteland pivot, N7) in a map's zone, as it
## lies and stands in the area (the Homestead, phase 2; docs/TECH_DESIGN.md §30). The map's Land
## (GameState.land_of) says what is where; this keeps the area in step with it, whenever it
## changes (EventBus.homestead_changed on his own land, land_changed on a zone map):
## - lying things (paths, floors, flower beds) are drawn flat on the ground under everyone, as
##   the field's soil is, a row of cells to a node (PlacedRow, this node's children), their rims
##   by one node more; they are never in the way;
## - plain standing things (a fence, a gate, a wall, a door, a hedge, a bench: Placement.is_plain)
##   are drawn a row of cells to a node too (PlacedRow, in the area's Interactables at the top
##   of its row, sorted by depth with the hero), and their shadows by one node (PlacedShadows);
## - a standing thing that is more than its picture (it gives light, grows, or is used: a lamp
##   post, a sapling, a chest, a fire) is a PlacedThing in the area's Interactables, as every
##   standing thing was until N7;
## - one that blocks fills its cell the moment it is set down and frees it the moment it is
##   taken up (TerrainQuery.set_occupied, as a villager or a furnishing does);
## - a sapling that has grown is one of the area's tall trees (Scenery.stand): the hero walks
##   behind it and its crown fades when he does, as with every tree. Taken up, it is felled.
## Only what changed is looked at again (Land.touched_since): with five hundred things set down,
## one more costs what one costs. Nothing else in the area changes for any of it: no hit box,
## no collision, no timing. It sits at the area's origin, just over the ground and its shading.

## The rim of a lying thing where nothing lies beside it: a dark line a pixel wide.
const RIM: Color = Color(0.20, 0.13, 0.10, 0.55)

var area: AreaController
## The one node that draws the plain standing things' shadows (the area's child).
var shadows: PlacedShadows

## The node of each standing thing that has one (what gives light, grows or is used).
var _standing: Dictionary[Vector2i, PlacedThing] = {}
## Every standing thing shown: cell -> item id, and the mornings it has seen.
var _shown: Dictionary[Vector2i, StringName] = {}
var _ages: Dictionary[Vector2i, int] = {}
## The plain standing things of each row: row -> { column: true }.
var _plain: Dictionary[int, Dictionary] = {}
## The node that draws each row's plain standing things.
var _rows: Dictionary[int, PlacedRow] = {}
## The standing things of each row that have a node of their own: row -> { column: true }.
var _own: Dictionary[int, Dictionary] = {}
## Every lying thing shown: cell -> item id; each row's columns; each row's node.
var _lying: Dictionary[Vector2i, StringName] = {}
var _lying_cells: Dictionary[int, Dictionary] = {}
var _lying_rows: Dictionary[int, PlacedRow] = {}
## The rims of what lies, each row's, and the node that draws them all (over every picture).
var _rims: Dictionary[int, Array] = {}
var _rim_node: PlacedRow
## The cells this has filled.
var _blocked: Dictionary[Vector2i, bool] = {}
## The cells where this has stood a grown tree among the area's scenery.
var _trees: Dictionary[Vector2i, bool] = {}
## The land last looked at, and how far its journal had come.
var _land: Land
var _seen: int = -1


func _init() -> void:
	name = "PlacedThings"


## Takes up the area it is in, and shows what is set down there already (a loaded game).
func setup(area_controller: AreaController) -> void:
	area = area_controller
	shadows = PlacedShadows.new()
	area.add_child(shadows)
	_rim_node = PlacedRow.new()
	_rim_node.name = "Rims"
	add_child(_rim_node)
	if GameState.homestead_rules().is_land(area.area_id):
		EventBus.homestead_changed.connect(sync)
	else:
		EventBus.land_changed.connect(_on_land_changed)
	sync()


## The land shown here: his own, or (N7) this map's, if it has a zone.
func land() -> Land:
	return GameState.land_of(area.area_id)


func _on_land_changed(changed: StringName) -> void:
	if changed == area.area_id:
		sync()


## The node of what stands in `cell`, or null: only a thing that gives light, grows or is used
## has one (a lamp post, a sapling, a chest, a fire). For any standing thing ask stands_at().
func standing_node(cell: Vector2i) -> PlacedThing:
	return _standing.get(cell)


## Every standing thing's node, in no order (those that have one).
func standing_nodes() -> Array[PlacedThing]:
	var out: Array[PlacedThing] = []
	out.assign(_standing.values())
	return out


## The id of the thing shown standing in `cell`, or &"".
func stands_at(cell: Vector2i) -> StringName:
	return _shown.get(cell, &"")


## The id of the thing shown lying in `cell`, or &"".
func lies_at(cell: Vector2i) -> StringName:
	return _lying.get(cell, &"")


## How many standing things are shown, with a node of their own or in a row.
func standing_count() -> int:
	return _shown.size()


## The node that draws row `y`'s plain standing things, or null if it has none.
func row_node(y: int) -> PlacedRow:
	return _rows.get(y)


## The node that draws row `y`'s lying things, or null if it has none.
func lying_row_node(y: int) -> PlacedRow:
	return _lying_rows.get(y)


## The neighbours the thing standing in `cell` is drawn joined to (PlacedArt's bits), or 0.
func joined_at(cell: Vector2i) -> int:
	if not _shown.has(cell):
		return 0
	return PlacedThing.joined_at(land(), cell, DataRegistry.get_item(_shown[cell]))


## The frames the thing standing in `cell` is drawn with now, in order: [frame, mirrored] each.
func pieces_at(cell: Vector2i) -> Array:
	if not _shown.has(cell):
		return []
	if _standing.has(cell):
		var node: PlacedThing = _standing[cell]
		return [] if node.is_grown() else PlacedArt.pieces(node.item, node.age, node.joined(), node.is_lit())
	return _rows[cell.y].pieces_at(cell.x) if _rows.has(cell.y) else []


## Brings the area in step with the land: what stands and lies, the cells filled, the trees.
## Only the cells touched since the last look are looked at, and the rows round them drawn
## again; after a load or a morning's growth, all of it.
func sync() -> void:
	var home: Land = land()
	var cells: Array[Vector2i] = []
	if home == _land and home.knows_since(_seen):
		cells = home.touched_since(_seen)
	else:
		var all: Dictionary[Vector2i, bool] = {}
		for cell: Vector2i in _shown:
			all[cell] = true
		for cell: Vector2i in _lying:
			all[cell] = true
		for layer: StringName in Placement.LAYERS:
			for cell: Vector2i in home.cells_on(layer):
				all[cell] = true
		cells.assign(all.keys())
	_land = home
	_seen = home.serial()
	var standing_rows: Dictionary[int, bool] = {}
	var lying_rows: Dictionary[int, bool] = {}
	for cell: Vector2i in cells:
		if _show_standing(home, cell):
			# A neighbour set down or taken up changes how a fence or a wall is joined.
			for y: int in [cell.y - 1, cell.y, cell.y + 1]:
				standing_rows[y] = true
			for way: Array in PlacedArt.WAYS:
				var beside: PlacedThing = _standing.get(cell + (way[0] as Vector2i))
				if beside != null:
					beside.queue_redraw()
		if _show_lying(home, cell):
			for y: int in [cell.y - 1, cell.y, cell.y + 1]:
				lying_rows[y] = true
	for y: int in standing_rows:
		_draw_standing_row(home, y)
	for y: int in lying_rows:
		_draw_lying_row(home, y)
	if not lying_rows.is_empty():
		_draw_rims()


## Whether what stands in `cell` fills it (a wall, not a gate or a door).
func blocks_at(cell: Vector2i) -> bool:
	return _blocked.has(cell)


## Whether a tree this stood is in `cell` (a sapling that has grown).
func has_tree(cell: Vector2i) -> bool:
	return _trees.has(cell)


## Shows what stands in `cell` now, in place of what stood there: its node if it has one, the
## cell filled or freed, a grown tree stood or felled. Returns whether anything changed.
func _show_standing(home: Land, cell: Vector2i) -> bool:
	var id: StringName = home.standing_at(cell)
	var age: int = home.age_at(cell)
	var was: StringName = _shown.get(cell, &"")
	if id == was and age == int(_ages.get(cell, 0)):
		return false
	if was != &"":
		if _standing.has(cell):
			_standing[cell].free()
			_standing.erase(cell)
		if _plain.has(cell.y):
			_plain[cell.y].erase(cell.x)
		if _own.has(cell.y):
			_own[cell.y].erase(cell.x)
		if _blocked.has(cell):
			area.terrain.set_occupied(cell, false)
			_blocked.erase(cell)
		if _trees.has(cell):
			area.scenery.fell(cell)
			_trees.erase(cell)
		_shown.erase(cell)
		_ages.erase(cell)
	if id == &"":
		return true
	var item: Dictionary = DataRegistry.get_item(id)
	_shown[cell] = id
	_ages[cell] = age
	if Placement.is_plain(item):
		if not _plain.has(cell.y):
			_plain[cell.y] = {}
		_plain[cell.y][cell.x] = true
	else:
		var node: PlacedThing = PlacedThing.new()
		node.name = "Placed_%d_%d" % [cell.x, cell.y]
		node.position = Vector2(cell * GreyboxTiles.TILE_SIZE)
		node.land = home
		area.interactables.add_child(node)
		_standing[cell] = node
		if not _own.has(cell.y):
			_own[cell.y] = {}
		_own[cell.y][cell.x] = true
		node.show_as(id, age)
	if Placement.blocks(item):
		area.terrain.set_occupied(cell, true)
		_blocked[cell] = true
	if Placement.is_grown(item, age):
		area.scenery.stand(cell, Placement.tree_of(item))
		_trees[cell] = true
	return true


## Shows what lies in `cell` now. Returns whether anything changed.
func _show_lying(home: Land, cell: Vector2i) -> bool:
	var id: StringName = home.lying_at(cell)
	if id == _lying.get(cell, &""):
		return false
	if id == &"":
		_lying.erase(cell)
		if _lying_cells.has(cell.y):
			_lying_cells[cell.y].erase(cell.x)
	else:
		_lying[cell] = id
		if not _lying_cells.has(cell.y):
			_lying_cells[cell.y] = {}
		_lying_cells[cell.y][cell.x] = true
	return true


## Puts row `y`'s plain standing things together again: its node's pieces, each thing joined
## to its neighbours, and its shadows (PlacedShadows', or its own in the first row).
func _draw_standing_row(home: Land, y: int) -> void:
	var columns: Dictionary = _plain.get(y, {})
	# The shadows' node is drawn before everything below the first row: a thing in the first
	# row draws its own, as every thing did.
	var carried: bool = y * GreyboxTiles.TILE_SIZE > shadows.position.y
	# What has a node of its own in this row (a lamp post, a chest, a fire, a sapling not yet
	# grown) hands its shadow over too, so its node draws its picture and nothing else.
	var own: PackedInt32Array = PackedInt32Array()
	for x: int in _own.get(y, {}):
		var node: PlacedThing = _standing.get(Vector2i(x, y))
		if node == null:
			continue
		if node.shadow_carried != carried:
			node.shadow_carried = carried
			node.queue_redraw()
		if carried and not node.is_grown():
			own.append(x)
	if columns.is_empty():
		_plain.erase(y)
		if _rows.has(y):
			_rows[y].free()
			_rows.erase(y)
		shadows.set_row(y, own)
		return
	var pieces: Array = []
	var xs: PackedInt32Array = PackedInt32Array()
	for x: int in columns:
		var cell: Vector2i = Vector2i(x, y)
		var item: Dictionary = DataRegistry.get_item(_shown[cell])
		for piece: Array in PlacedArt.pieces(item, int(_ages.get(cell, 0)), PlacedThing.joined_at(home, cell, item)):
			pieces.append([piece[0], piece[1], x])
		xs.append(x)
	if not _rows.has(y):
		var node: PlacedRow = PlacedRow.new()
		node.name = "PlacedRow_%d" % y
		node.position = Vector2(0.0, y * GreyboxTiles.TILE_SIZE)
		area.interactables.add_child(node)
		_rows[y] = node
	_rows[y].show_row(pieces, PackedInt32Array() if carried else xs)
	xs.append_array(own)
	shadows.set_row(y, xs if carried else PackedInt32Array())


## Puts row `y`'s lying things together again: its node's pictures, and the row's rims.
func _draw_lying_row(home: Land, y: int) -> void:
	var columns: Dictionary = _lying_cells.get(y, {})
	if columns.is_empty():
		_lying_cells.erase(y)
		_rims.erase(y)
		if _lying_rows.has(y):
			_lying_rows[y].free()
			_lying_rows.erase(y)
		return
	var size: float = float(GreyboxTiles.TILE_SIZE)
	var pieces: Array = []
	var rims: Array[Rect2] = []
	for x: int in columns:
		var cell: Vector2i = Vector2i(x, y)
		var item: Dictionary = DataRegistry.get_item(_lying[cell])
		for piece: Array in PlacedArt.pieces(item):
			pieces.append([piece[0], piece[1], x])
		if not Placement.fills(item):
			continue
		# A rim on each side where no path or floor lies beside it, so it reads as laid, not
		# painted.
		var origin: Vector2 = Vector2(cell) * size
		if not _filled(home, cell + Vector2i.UP):
			rims.append(Rect2(origin, Vector2(size, 1.0)))
		if not _filled(home, cell + Vector2i.DOWN):
			rims.append(Rect2(origin + Vector2(0.0, size - 1.0), Vector2(size, 1.0)))
		if not _filled(home, cell + Vector2i.LEFT):
			rims.append(Rect2(origin, Vector2(1.0, size)))
		if not _filled(home, cell + Vector2i.RIGHT):
			rims.append(Rect2(origin + Vector2(size - 1.0, 0.0), Vector2(1.0, size)))
	_rims[y] = rims
	if not _lying_rows.has(y):
		var node: PlacedRow = PlacedRow.new()
		node.name = "LyingRow_%d" % y
		node.position = Vector2(0.0, y * size)
		add_child(node)
		# The rims' node stays the last: over every row's pictures.
		move_child(_rim_node, get_child_count() - 1)
		_lying_rows[y] = node
	_lying_rows[y].show_row(pieces)


## Hands every row's rims to the one node that draws them.
func _draw_rims() -> void:
	var all: Array[Rect2] = []
	for y: int in _rims:
		all.append_array(_rims[y])
	_rim_node.show_row([], PackedInt32Array(), all)


## The rims drawn now, in the area's coordinates (for tests).
func rims() -> Array[Rect2]:
	return _rim_node.rims


## Whether a path or a floor lies in `cell`: something that covers it edge to edge.
static func _filled(home: Land, cell: Vector2i) -> bool:
	var lying: StringName = home.lying_at(cell)
	return lying != &"" and Placement.fills(DataRegistry.get_item(lying))
