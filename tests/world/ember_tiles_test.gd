extends GdUnitTestSuite
## The Ember Hollow's tiles (the lava cavern plan, step 1): atlas rows 38 and 39 at the end of
## the atlas, lava solid and animated as water is (four frames, more slowly, its swirls rolled
## along), the basalt floor, crust and ladder walked on, the walls not; ash and the ember seam
## are looks for the Decor layer.

const TILESET: String = "res://world/tiles/greybox_tiles.tres"


func test_the_new_tiles_are_at_the_end_of_the_atlas() -> void:
	# (The farm's own copies of the house tiles are four rows after them, since the old city.)
	assert_int(GreyboxTiles.ROWS).is_equal(44)
	assert_that(GreyboxTiles.coords(GreyboxTiles.LAVA)).is_equal(Vector2i(0, 38))
	assert_that(GreyboxTiles.coords("basalt_floor")).is_equal(Vector2i(4, 38))
	assert_that(GreyboxTiles.coords("basalt_solid")).is_equal(Vector2i(5, 38))
	assert_that(GreyboxTiles.coords("basalt_wall")).is_equal(Vector2i(6, 38))
	assert_that(GreyboxTiles.coords("basalt_wall_face")).is_equal(Vector2i(7, 38))
	assert_that(GreyboxTiles.coords("crust")).is_equal(Vector2i(0, 39))
	assert_that(GreyboxTiles.coords("ladder_up_basalt")).is_equal(Vector2i(1, 39))
	assert_that(GreyboxTiles.coords("ash")).is_equal(Vector2i(2, 39))
	assert_that(GreyboxTiles.coords("ember_seam")).is_equal(Vector2i(3, 39))
	# An older tile never changes place.
	assert_that(GreyboxTiles.coords("water")).is_equal(Vector2i(0, GreyboxTiles.ROW_WATER))
	assert_that(GreyboxTiles.coords("cave_wall")).is_equal(Vector2i(2, GreyboxTiles.ROW_QUARRY))
	assert_that(GreyboxTiles.coords("ladder_up")).is_equal(Vector2i(6, GreyboxTiles.ROW_QUARRY))
	for kind: String in [GreyboxTiles.LAVA, "basalt_floor", "basalt_solid", "basalt_wall", "basalt_wall_face", "crust", "ladder_up_basalt", "ash", "ember_seam"]:
		assert_bool(GreyboxTiles.is_known_kind(kind)).override_failure_message(kind).is_true()
		assert_bool(GreyboxTiles.is_decor(kind)).override_failure_message(kind + ": a look only?").is_equal(kind in ["ash", "ember_seam"])
		assert_bool(GreyboxTiles.is_prop(kind)).is_false()


func test_lava_is_solid_and_plays_four_slow_frames_and_the_basalt_is_as_the_quarrys() -> void:
	var tiles: TileSet = load(TILESET)
	var source: TileSetAtlasSource = tiles.get_source(GreyboxTiles.SOURCE_ID)
	var lava: Vector2i = GreyboxTiles.coords(GreyboxTiles.LAVA)
	assert_int(source.get_tile_animation_frames_count(lava)).is_equal(GreyboxTiles.LAVA_FRAMES)
	assert_int(GreyboxTiles.LAVA_FRAMES).is_equal(4)
	assert_int(source.get_tile_animation_columns(lava)).is_equal(GreyboxTiles.LAVA_FRAMES)
	for frame: int in GreyboxTiles.LAVA_FRAMES:
		assert_float(source.get_tile_animation_frame_duration(lava, frame)).is_equal_approx(0.6, 0.001)
	assert_float(GreyboxTiles.LAVA_FRAME_TIME).override_failure_message("a slower churn than the water's").is_greater(GreyboxTiles.WATER_FRAME_TIME)
	var expect: Dictionary = {
		GreyboxTiles.LAVA: [true, 0], "basalt_floor": [false, 0], "basalt_solid": [true, 0], "basalt_wall": [true, 3],
		"basalt_wall_face": [true, 3], "crust": [false, 0], "ladder_up_basalt": [false, 0],
	}
	for kind: String in expect:
		var data: TileData = source.get_tile_data(GreyboxTiles.coords(kind), 0)
		assert_bool(data.get_custom_data(GreyboxTiles.DATA_SOLID)).override_failure_message(kind + " solid?").is_equal(expect[kind][0])
		assert_int(data.get_custom_data(GreyboxTiles.DATA_HEIGHT)).override_failure_message(kind + " height").is_equal(expect[kind][1])
		assert_bool(data.get_custom_data(GreyboxTiles.DATA_RAMP)).is_false()


func test_the_lavas_frames_are_its_first_rolled_along_and_the_floor_is_whole() -> void:
	var atlas: Image = (load(GreyboxTiles.TEXTURE_PATH) as Texture2D).get_image()
	atlas.convert(Image.FORMAT_RGBA8)
	var size: int = GreyboxTiles.TILE_SIZE
	var first: Image = atlas.get_region(Rect2i(Vector2i(0, GreyboxTiles.ROW_LAVA) * size, Vector2i(size, size)))
	for frame: int in range(1, GreyboxTiles.LAVA_FRAMES):
		var shown: Image = atlas.get_region(Rect2i(Vector2i(frame, GreyboxTiles.ROW_LAVA) * size, Vector2i(size, size)))
		var differ: int = 0
		for y: int in size:
			for x: int in size:
				var from: Color = first.get_pixel(x, y)
				assert_that(shown.get_pixel((x + 4 * frame) % size, (y + 4 * frame) % size)).override_failure_message("frame %d (%d, %d)" % [frame, x, y]).is_equal(from)
				differ += 0 if shown.get_pixel(x, y) == from else 1
		assert_int(differ).override_failure_message("frame %d moves" % frame).is_greater(size * size / 4)
	# Lava, the basalt and the crust fill their cells; the ash and the seam are mostly clear.
	for kind: String in [GreyboxTiles.LAVA, "basalt_floor", "basalt_solid", "basalt_wall", "basalt_wall_face", "crust", "ladder_up_basalt"]:
		assert_int(_painted(atlas, GreyboxTiles.coords(kind))).override_failure_message(kind + " fills its cell").is_equal(size * size)
	for kind: String in ["ash", "ember_seam"]:
		assert_int(_painted(atlas, GreyboxTiles.coords(kind))).override_failure_message(kind + " is a look over the ground").is_between(4, size * size / 2)
	# The floor and its solid twin are one picture: a prop's ground looks like the floor.
	var floor_tile: Image = atlas.get_region(Rect2i(GreyboxTiles.coords("basalt_floor") * size, Vector2i(size, size)))
	var solid_tile: Image = atlas.get_region(Rect2i(GreyboxTiles.coords("basalt_solid") * size, Vector2i(size, size)))
	assert_that(solid_tile.get_data()).is_equal(floor_tile.get_data())


func test_the_floor_is_lifted_toward_the_quarry_earths_lightness() -> void:
	var atlas: Image = (load(GreyboxTiles.TEXTURE_PATH) as Texture2D).get_image()
	var basalt: float = _lightness(atlas, GreyboxTiles.coords("basalt_floor"))
	var earth: float = _lightness(atlas, GreyboxTiles.coords("cave_floor"))
	var wall: float = _lightness(atlas, GreyboxTiles.coords("basalt_wall"))
	assert_float(basalt).override_failure_message("not near black").is_greater(0.35)
	assert_float(basalt).override_failure_message("still darker than the quarry's earth").is_less(earth)
	assert_float(wall).override_failure_message("the walls darker than the floor they stand round").is_less(basalt)


func _painted(atlas: Image, at: Vector2i) -> int:
	var size: int = GreyboxTiles.TILE_SIZE
	var count: int = 0
	for y: int in size:
		for x: int in size:
			if atlas.get_pixel(at.x * size + x, at.y * size + y).a > 0.0:
				count += 1
	return count


func _lightness(atlas: Image, at: Vector2i) -> float:
	var size: int = GreyboxTiles.TILE_SIZE
	var total: float = 0.0
	for y: int in size:
		for x: int in size:
			total += atlas.get_pixel(at.x * size + x, at.y * size + y).get_luminance()
	return total / float(size * size)
