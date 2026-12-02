extends GdUnitTestSuite
## The roofs' ridges and the pillars found by a lookup (the polish plan, step A1): Scenery's
## tables from atlas place to kind give every map's tiles the kind the old walk through the
## kinds gave, and build_stone() stands its ridges and pillars on the same cells as before.

const AREAS_DIR: String = "res://world/areas"


## The kind the old code found: the first of ROOF_TILES whose atlas place is the cell's.
static func _roof_kind_walked(layer: TileMapLayer, cell: Vector2i) -> String:
	var coords: Vector2i = layer.get_cell_atlas_coords(cell)
	if coords.x < 0:
		return ""
	for kind: String in Scenery.ROOF_TILES:
		if GreyboxTiles.coords(kind) == coords:
			return kind
	return ""


static func _tree_kind_walked(coords: Vector2i) -> String:
	for tile: String in SceneryAtlas.FROM_DECOR:
		if GreyboxTiles.coords(tile) == coords:
			return SceneryAtlas.FROM_DECOR[tile]
	return ""


## Every area scene: res://world/areas/<id>/<id>.tscn.
static func _area_scenes() -> PackedStringArray:
	var out: PackedStringArray = []
	for dir: String in DirAccess.get_directories_at(AREAS_DIR):
		var path: String = "%s/%s/%s.tscn" % [AREAS_DIR, dir, dir]
		if ResourceLoader.exists(path):
			out.append(path)
	return out


func test_every_area_is_found() -> void:
	assert_int(_area_scenes().size()).is_greater_equal(25)


func test_every_tile_of_every_map_gets_the_kind_the_walk_gave() -> void:
	for path: String in _area_scenes():
		var area: Node = (load(path) as PackedScene).instantiate()
		for layer_name: String in ["Height", "Decor"]:
			var layer: TileMapLayer = area.get_node_or_null(layer_name) as TileMapLayer
			if layer == null:
				continue
			for cell: Vector2i in layer.get_used_cells():
				assert_str(Scenery.kind_at(layer, cell)).override_failure_message("%s %s %s" % [path, layer_name, cell]) \
					.is_equal(_roof_kind_walked(layer, cell))
				var coords: Vector2i = layer.get_cell_atlas_coords(cell)
				assert_str(Scenery.kind_of_tile(coords)).override_failure_message("%s %s %s tree" % [path, layer_name, cell]) \
					.is_equal(_tree_kind_walked(coords))
		area.free()


func test_ridges_and_pillars_stand_on_the_same_cells_as_before() -> void:
	var ridged: int = 0
	for path: String in _area_scenes():
		var area: Node = (load(path) as PackedScene).instantiate()
		var layer: TileMapLayer = area.get_node("Height") as TileMapLayer
		# What the old build_stone() found, asked of the walk.
		var want_ridges: Array[Vector2i] = []
		for cell: Vector2i in layer.get_used_cells():
			var ridge: Array = ReliefAtlas.ridge_of(_roof_kind_walked(layer, cell))
			var above: String = _roof_kind_walked(layer, cell + Vector2i.UP)
			if ridge.is_empty() or not ReliefAtlas.ridge_of(above).is_empty() or Scenery.is_roof(above):
				continue
			want_ridges.append(cell)
		var want_pillars: Array[Vector2i] = layer.get_used_cells_by_id(GreyboxTiles.SOURCE_ID, GreyboxTiles.coords("pillar"))
		var scenery: Scenery = Scenery.new()
		scenery.build_stone(layer)
		var got_ridges: Array = scenery.ridges.keys()
		var got_pillars: Array = scenery.pillars.keys()
		want_ridges.sort()
		got_ridges.sort()
		want_pillars.sort()
		got_pillars.sort()
		assert_array(got_ridges).override_failure_message("%s ridges" % path).is_equal(want_ridges)
		assert_array(got_pillars).override_failure_message("%s pillars" % path).is_equal(want_pillars)
		# Each ridge is the same piece of the relief as before.
		for cell: Vector2i in scenery.ridges:
			var ridge: Array = ReliefAtlas.ridge_of(_roof_kind_walked(layer, cell))
			assert_that(scenery.ridges[cell].region_rect).is_equal(ReliefAtlas.ridge(ridge[0], ridge[1]))
		ridged += got_ridges.size()
		scenery.free()
		area.free()
	assert_int(ridged).override_failure_message("some map has roofs").is_greater(10)
