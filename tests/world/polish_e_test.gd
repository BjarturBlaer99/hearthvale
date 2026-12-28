extends GdUnitTestSuite
## The polish plan's step E (2026-12-01): one fence for the whole game (the maps' fences are the
## placed fence's pieces, joined to their neighbours), chimneys by the roof they stand on, the
## closed canopy in four tiles laid by a fixed rule, the coop and the barn furnished for their
## animals with nothing moved a cell, and a room's back wall of plaster between posts with a
## window now and then.

const FENCE_AREAS: Array[StringName] = [&"village", &"north_fields"]


func test_a_chimney_is_brick_on_clay_and_stone_on_every_other_roof() -> void:
	for kind: String in ["roof", "roof_top", "roof_eave", "roof_l", "roof_r", "roof_top_l", "roof_eave_r"]:
		assert_str(GreyboxTiles.chimney_on(kind)).override_failure_message(kind).is_equal("chimney_brick")
	for kind: String in ["roof_thatch", "roof_thatch_top_l", "roof_blue", "roof_blue_eave_r", "roof_shingle_top", "roof_green"]:
		assert_str(GreyboxTiles.chimney_on(kind)).override_failure_message(kind).is_equal("chimney_stone")
	for kind: String in GreyboxTiles.HOUSE_DECOR_B_KINDS:
		assert_bool(GreyboxTiles.is_decor(kind)).override_failure_message("%s never blocks" % kind).is_true()
	# The shed's chimney stands on slate.
	var shed: Dictionary = DataRegistry.get_building(&"shed")
	assert_array(Buildings.decor_of(Buildings.look_of(shed)).values()).is_equal([GreyboxTiles.FARM_CHIMNEY])


func test_the_canopy_is_four_tiles_laid_by_a_fixed_rule() -> void:
	assert_int(GreyboxTiles.CANOPY_KINDS.size()).is_equal(4)
	assert_str(GreyboxTiles.canopy_kind(Vector2i(0, 0))).is_equal("prop_canopy_a")
	assert_str(GreyboxTiles.canopy_kind(Vector2i(1, 0))).is_equal("prop_canopy_b")
	assert_str(GreyboxTiles.canopy_kind(Vector2i(0, 1))).override_failure_message("a row down is half the round on").is_equal("prop_canopy_c")
	assert_str(GreyboxTiles.canopy_kind(Vector2i(-1, -1))).override_failure_message("any cell has one").is_equal("prop_canopy_b")
	assert_str(GreyboxTiles.canopy_kind(Vector2i(4, 2))).is_equal(GreyboxTiles.canopy_kind(Vector2i(0, 0)))
	var atlas: Image = _atlas()
	var seen: Dictionary = {}
	for kind: String in GreyboxTiles.CANOPY_KINDS:
		assert_bool(GreyboxTiles.is_prop(kind)).is_true()
		var tile: Image = atlas.get_region(Rect2i(GreyboxTiles.coords(kind) * GreyboxTiles.TILE_SIZE, Vector2i(16, 16)))
		for y: int in 16:
			for x: int in 16:
				assert_float(tile.get_pixel(x, y).a).override_failure_message("%s is closed: no gap at (%d, %d)" % [kind, x, y]).is_equal(1.0)
		seen[tile.get_data()] = true
	assert_int(seen.size()).override_failure_message("four different pictures").is_equal(4)


func test_the_maps_fences_are_the_placed_fence_joined_to_their_neighbours() -> void:
	var fence_tiles: Dictionary = {}
	for kind: String in GreyboxTiles.FENCE_KINDS:
		fence_tiles[GreyboxTiles.coords(kind)] = GreyboxTiles.FENCE_KINDS.find(kind)
	for area_id: StringName in FENCE_AREAS:
		var decor: TileMapLayer = _scene(area_id).get_node(^"Decor")
		var fences: Dictionary = {}
		for cell: Vector2i in decor.get_used_cells():
			if fence_tiles.has(decor.get_cell_atlas_coords(cell)):
				fences[cell] = int(fence_tiles[decor.get_cell_atlas_coords(cell)])
		assert_int(fences.size()).override_failure_message("%s has its fences" % area_id).is_greater(20)
		for cell: Vector2i in fences:
			var bits: int = 0
			for way: Array in PlacedArt.WAYS:
				if fences.has(cell + (way[0] as Vector2i)):
					bits |= int(way[1])
			assert_int(fences[cell]).override_failure_message("%s %s joins the fences beside it" % [area_id, cell]).is_equal(bits)
	var village: TileMapLayer = _scene(&"village").get_node(^"Decor")
	assert_that(village.get_cell_atlas_coords(Vector2i(4, 27))).override_failure_message("the field's north-west corner").is_equal(GreyboxTiles.coords("prop_fence_6"))
	assert_that(village.get_cell_atlas_coords(Vector2i(4, 30))).override_failure_message("its west side runs north and south").is_equal(GreyboxTiles.coords("prop_fence_5"))
	assert_that(village.get_cell_atlas_coords(Vector2i(7, 27))).override_failure_message("the gap's west end").is_equal(GreyboxTiles.coords("prop_fence_8"))


func test_a_maps_railing_joins_on_the_same_sides_as_the_placed_fence() -> void:
	# Until the old city (2026-12-28) a map's fence was the placed fence's own pieces; now the maps'
	# are iron railings and what he sets down is timber still. Each joins the neighbours in its bits:
	# painted out to that side of its cell, and to no other.
	var atlas: Image = _atlas()
	var placed: Image = (load("res://gameplay/art/placed.png") as Texture2D).get_image()
	placed.convert(Image.FORMAT_RGBA8)
	var fence: Dictionary = DataRegistry.get_item(&"fence")
	for bits: int in 16:
		var made: Image = Image.create(16, 16, false, Image.FORMAT_RGBA8)
		for piece: Array in PlacedArt.pieces(fence, 0, bits):
			var frame: Image = placed.get_region(Rect2i(int(PlacedArt.FRAMES[piece[0]]) * 16, 0, 16, 16))
			if piece[1]:
				frame.flip_x()
			made.blend_rect(frame, Rect2i(0, 0, 16, 16), Vector2i.ZERO)
		var tile: Image = atlas.get_region(Rect2i(GreyboxTiles.coords(GreyboxTiles.fence_kind(bits)) * 16, Vector2i(16, 16)))
		for side: Array in [[2, 15], [8, 0]]:
			for picture: Image in [made, tile]:
				var reaches: bool = range(16).any(func(y: int) -> bool: return picture.get_pixel(side[1], y).a > 0.0)
				assert_bool(reaches).override_failure_message("%s, bits %d, column %d" % ["placed" if picture == made else "railing", bits, side[1]]).is_equal(bits & int(side[0]) != 0)
		if bits & 4:
			assert_bool(range(16).any(func(x: int) -> bool: return tile.get_pixel(x, 15).a > 0.0)).override_failure_message("bits %d runs south" % bits).is_true()
		# Iron, not timber: no warm brown in it.
		for y: int in 16:
			for x: int in 16:
				var got: Color = tile.get_pixel(x, y)
				if got.a > 0.0 and got.r - got.b > 0.2:
					assert_bool(false).override_failure_message("bits %d (%d, %d) is timber: %s" % [bits, x, y, got.to_html(false)]).is_true()
					return


func test_the_coop_and_the_barn_are_furnished_for_their_animals_and_nothing_moved() -> void:
	# The cells that were solid before step E, and the heights they were shaded at.
	var rooms: Dictionary = {
		&"coop": {
			Vector2i(1, 2): ["nest_egg", 2], Vector2i(2, 2): ["nest_straw", 2], Vector2i(3, 2): ["nest_eggs", 2],
			Vector2i(7, 2): ["roost", 2], Vector2i(8, 2): ["roost", 2], Vector2i(9, 2): ["roost", 2],
			Vector2i(1, 7): ["feeder", 1], Vector2i(9, 7): ["grain_sack", 1],
		},
		&"barn": {
			Vector2i(1, 2): ["milk_churn", 1], Vector2i(2, 2): ["hay_rack", 1], Vector2i(3, 2): ["hay_rack", 1], Vector2i(4, 2): ["hay_rack", 1],
			Vector2i(6, 2): ["stall_door", 1], Vector2i(7, 2): ["stall_door", 1], Vector2i(8, 2): ["stall_door", 1], Vector2i(9, 2): ["grain_bin", 1],
			Vector2i(1, 6): ["hay_bale", 1], Vector2i(1, 7): ["hay_bale", 1], Vector2i(9, 7): ["milk_pail", 1],
		},
	}
	var straw: Dictionary = {&"coop": Rect2i(4, 4, 3, 2), &"barn": Rect2i(4, 5, 3, 2)}
	for id: StringName in rooms:
		var height: TileMapLayer = _scene(id).get_node(^"Height")
		var grid: HeightGrid = HeightGridBuilder.from_layer(height)
		var furniture: Dictionary = rooms[id]
		for y: int in range(2, 8):
			for x: int in range(1, 10):
				var cell: Vector2i = Vector2i(x, y)
				if furniture.has(cell):
					assert_that(height.get_cell_atlas_coords(cell)).override_failure_message("%s %s" % [id, cell]).is_equal(GreyboxTiles.coords(furniture[cell][0]))
					assert_bool(grid.is_solid(cell)).override_failure_message("%s %s stands where the old furniture stood" % [id, cell]).is_true()
					assert_int(grid.height_at(cell)).override_failure_message("%s %s as tall as before" % [id, cell]).is_equal(furniture[cell][1])
				else:
					assert_bool(grid.is_solid(cell)).override_failure_message("%s %s stays open" % [id, cell]).is_false()
				if (straw[id] as Rect2i).has_point(cell):
					assert_that(height.get_cell_atlas_coords(cell)).override_failure_message("%s %s: straw" % [id, cell]).is_equal(GreyboxTiles.coords(GreyboxTiles.STRAW))


func test_a_rooms_back_wall_is_plaster_between_posts_with_a_window_now_and_then() -> void:
	assert_array([1, 2, 3, 4, 5, 6, 7, 8, 9].map(WallRelief.back_wall_part)).is_equal(
		["plaster", "window", "plaster", "plaster", "plaster", "plaster", "plaster", "window", "plaster"])
	assert_array([1, 2, 3, 4, 5, 6, 7, 8, 9].filter(func(x: int) -> bool: return WallRelief.has_post(x, true))).is_equal([1, 4, 7])
	assert_bool(WallRelief.has_post(6, false)).override_failure_message("where the back wall begins").is_true()
	# In the farmhouse the window at column 2 is drawn as the atlas has it, risen over the wall behind.
	var home: Node = _scene(&"home")
	var layer: TileMapLayer = home.get_node(^"Height")
	var relief: WallRelief = auto_free(WallRelief.make(layer, Vector2i(11, 9)))
	var picture: Image = relief.picture.get_image()
	var atlas: Image = (load(ReliefAtlas.TEXTURE_PATH) as Texture2D).get_image()
	atlas.convert(Image.FORMAT_RGBA8)
	var window: Rect2i = Rect2i(ReliefAtlas.back_wall("window"))
	var corner: Vector2i = Vector2i(2, 1) * 16 - Vector2i(0, ReliefAtlas.FACE_RISE)
	for y: int in window.size.y:
		for x: int in window.size.x:
			assert_that(picture.get_pixel(corner.x + x, corner.y + y)).override_failure_message("(%d, %d)" % [x, y]).is_equal(atlas.get_pixel(window.position.x + x, window.position.y + y))
	# A post stands on column 4's west edge, and on each side of the hearth's gap (column 5).
	var post: Color = atlas.get_pixel(int(ReliefAtlas.back_wall("post").position.x) + 1, ReliefAtlas.BACK_WALL_Y + 10)
	assert_that(picture.get_pixel(4 * 16 + 1, 16 + 2)).is_equal(post)
	assert_that(picture.get_pixel(4 * 16 + 14, 16 + 2)).override_failure_message("west of the hearth").is_equal(post)
	assert_that(picture.get_pixel(6 * 16 + 1, 16 + 2)).override_failure_message("east of the hearth").is_equal(post)


func _atlas() -> Image:
	var atlas: Image = (load(GreyboxTiles.TEXTURE_PATH) as Texture2D).get_image()
	atlas.convert(Image.FORMAT_RGBA8)
	return atlas


func _scene(area_id: StringName) -> Node:
	return auto_free((load(WorldPaths.scene_for(area_id)) as PackedScene).instantiate())
