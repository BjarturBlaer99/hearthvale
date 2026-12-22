extends GdUnitTestSuite
## Ruins (the wasteland pivot's N3, 2026-12-22; docs/progress/N3-plan.md): the houses, the insides,
## the props and the homestead's overgrowth redrawn as patched and scavenged things, each in the
## place of what it replaced, a working choice until the user says otherwise. What a later picture
## must keep to: the glass of every window where WindowGlow lights it, the furniture standing on
## the room's own floor, the land's rubble without moss, the dead watch engine standing where a
## map has a standing stone (the cell blocking as it did), and the two road signs' words.

const ATLAS: String = "res://world/tiles/greybox_tiles.png"
const ROCKS: String = "res://gameplay/art/rocks.png"
const ENGINE: String = "res://world/tiles/watch_engine.png"
const T: int = GreyboxTiles.TILE_SIZE


func test_the_glass_of_every_window_is_where_the_glow_lights_it() -> void:
	# A window was drawn again with its boards outside the glass: the glass is still a pane of
	# its own, lighter than the frame round it, exactly where the night's light is laid.
	var atlas: Image = _image(ATLAS)
	for kind: String in WindowGlow.BUILDING_GLASS:
		var glass: Rect2i = WindowGlow.BUILDING_GLASS[kind]
		var place: Vector2i = GreyboxTiles.coords(kind) * T
		var inside: Dictionary = {}
		var light: float = 0.0
		for y: int in range(glass.position.y, glass.end.y):
			for x: int in range(glass.position.x, glass.end.x):
				var pixel: Color = atlas.get_pixel(place.x + x, place.y + y)
				inside[pixel.to_html(false)] = true
				light += pixel.get_luminance()
		light /= glass.get_area()
		var frame: float = 0.0
		var ring: int = 0
		for y: int in range(glass.position.y - 1, glass.end.y + 1):
			for x: int in range(glass.position.x - 1, glass.end.x + 1):
				if glass.has_point(Vector2i(x, y)):
					continue
				frame += atlas.get_pixel(place.x + x, place.y + y).get_luminance()
				ring += 1
		frame /= ring
		assert_int(inside.size()).override_failure_message("%s: the glass is glass and its bars, no boards over it (%d colours)" % [kind, inside.size()]).is_less(4)
		assert_float(light).override_failure_message("%s: the glass is lighter than its frame (%.2f, %.2f)" % [kind, light, frame]).is_greater(frame + 0.2)


func test_the_furniture_stands_on_the_rooms_own_floor() -> void:
	# The floor was drawn again, and every piece of furniture with it: each tile still shows
	# the floor's own planks round the thing that stands on it.
	var atlas: Image = _image(ATLAS)
	var floor_at: Vector2i = GreyboxTiles.coords("floor") * T
	var kinds: Array[String] = ["table", "bed", "shelf", "barrel", "hearth"]
	kinds.append_array(GreyboxTiles.FURNITURE_B_KINDS)
	kinds.append_array(GreyboxTiles.FURNITURE_C_KINDS)
	kinds.append_array(GreyboxTiles.FURNITURE_D_KINDS)
	for kind: String in kinds:
		var place: Vector2i = GreyboxTiles.coords(kind) * T
		var same: int = 0
		for y: int in T:
			for x: int in T:
				same += 1 if atlas.get_pixel(place.x + x, place.y + y) == atlas.get_pixel(floor_at.x + x, floor_at.y + y) else 0
		assert_int(same).override_failure_message("%s: the floor shows round it (%d px)" % [kind, same]).is_greater(40)
		assert_int(same).override_failure_message("%s: something stands on the floor" % kind).is_less(T * T - 20)


func test_the_lands_rubble_has_no_moss() -> void:
	# The homestead's rock, boulder and great boulder are pale rubble, broken masonry and a
	# great block of old wall: dry, nothing green on them.
	var rocks: Image = _image(ROCKS)
	for frame: StringName in [&"rock", &"boulder", &"great_boulder"]:
		var left: int = int(Rock.FRAMES[frame]) * T
		var painted: int = 0
		var green: int = 0
		for y: int in T:
			for x: int in T:
				var pixel: Color = rocks.get_pixel(left + x, y)
				if pixel.a < 1.0:
					continue
				painted += 1
				green += 1 if pixel.g > pixel.r * 1.02 else 0
		assert_int(painted).override_failure_message("%s is painted" % frame).is_greater(60)
		assert_int(green).override_failure_message("%s: no moss" % frame).is_equal(0)


func test_the_watch_engine_is_a_tall_picture_on_the_palette() -> void:
	var engine: Image = _image(ENGINE)
	assert_that(engine.get_size()).is_equal(SceneryAtlas.ENGINE_SIZE)
	var palette: Dictionary = _palette()
	var top: int = engine.get_height()
	var foot: int = 0
	for y: int in engine.get_height():
		for x: int in engine.get_width():
			var pixel: Color = engine.get_pixel(x, y)
			if pixel.a == 0.0:
				continue
			assert_float(pixel.a).override_failure_message("no half-clear pixels (%d, %d)" % [x, y]).is_equal(1.0)
			if not palette.has(pixel.to_html(false)):
				assert_bool(false).override_failure_message("(%d, %d) %s is on the master palette" % [x, y, pixel.to_html(false)]).is_true()
				return
			top = mini(top, y)
			foot = maxi(foot, y)
	assert_int(foot).override_failure_message("its struts stand on its foot").is_equal(int(SceneryAtlas.ENGINE_FOOT.y))
	assert_int(foot - top).override_failure_message("taller than the hero, who is 22 px").is_greater(28)
	# One picture among the art: listed, with the same foot.
	var listed: Dictionary = preload("res://tests/support/art_sheets.gd").sheet("watch_engine")
	assert_that(Vector2(listed["pivot"][0], listed["pivot"][1])).is_equal(SceneryAtlas.ENGINE_FOOT)


func test_a_standing_stone_becomes_a_watch_engine_and_no_tree() -> void:
	# Scenery takes the stone's tile off the Decor layer and stands the engine in its cell; it
	# is no tree (by_cell stays empty, nothing fades), and Scenery never touches the Height
	# layer, so the cell blocks as the stone did.
	var decor: TileMapLayer = auto_free(TileMapLayer.new())
	decor.tile_set = load(GreyboxTiles.TILESET_PATH)
	add_child(decor)
	var stone: Vector2i = Vector2i(12, 4)
	var crate: Vector2i = Vector2i(3, 3)
	decor.set_cell(stone, GreyboxTiles.SOURCE_ID, GreyboxTiles.coords(SceneryAtlas.ENGINE_TILE))
	decor.set_cell(crate, GreyboxTiles.SOURCE_ID, GreyboxTiles.coords("prop_crate"))
	var scenery: Scenery = auto_free(Scenery.new())
	add_child(scenery)
	assert_int(scenery.build(decor)).override_failure_message("no trees").is_equal(0)
	assert_bool(scenery.by_cell.is_empty()).is_true()
	assert_array(scenery.engines.keys()).is_equal([stone])
	assert_int(decor.get_cell_source_id(stone)).override_failure_message("the stone's tile is taken off").is_equal(-1)
	assert_int(decor.get_cell_source_id(crate)).override_failure_message("a crate stays a tile").is_equal(GreyboxTiles.SOURCE_ID)
	var engine: Sprite2D = scenery.engines[stone]
	assert_that(engine.position).override_failure_message("stood where a tree would stand").is_equal(Scenery.foot_of(stone))
	assert_that(engine.offset).is_equal(-SceneryAtlas.ENGINE_FOOT)
	assert_str(engine.texture.resource_path).is_equal(SceneryAtlas.ENGINE_TEXTURE_PATH)
	assert_bool(scenery.hiding(Scenery.foot_of(stone) + Vector2(0, -20)).is_empty()).override_failure_message("it never fades: it is no tree").is_true()


func test_the_road_signs_tell_of_the_valley_and_still_point_the_way() -> void:
	var welcome: String = _sign("sign_welcome")
	assert_bool(welcome.begins_with("HEARTHVALE")).override_failure_message("the village keeps its name").is_true()
	assert_bool(welcome.contains("The last hearth in the valley.")).is_true()
	assert_bool(welcome.contains("North: the chapel and the road to the keep.") and welcome.contains("South: the South Field.")).override_failure_message("it still points the way").is_true()
	var fields: String = _sign("sign_north_fields")
	assert_bool(fields.begins_with("THE NORTH FIELDS")).is_true()
	assert_bool(fields.contains("since the engines stopped")).is_true()
	assert_bool(fields.contains("North: the Old Wood and the keep.") and fields.contains("South: Hearthvale.")).override_failure_message("it still points the way").is_true()
	for words: String in [welcome, fields]:
		assert_int(words.split("\n").size()).override_failure_message("two lines, as a sign has").is_equal(2)


func _sign(id: String) -> String:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue/%s.json" % id))
	return str(data["nodes"]["read"]["text"])


func _image(path: String) -> Image:
	return Image.load_from_file(ProjectSettings.globalize_path(path))


## The master palette's colours, as html.
func _palette() -> Dictionary:
	var out: Dictionary = {}
	for line: String in FileAccess.get_file_as_string("res://art/palettes/hearthvale.gpl").split("\n"):
		var parts: PackedStringArray = line.strip_edges().split("\t")
		if parts.size() == 2 and parts[1].length() == 6:
			out[parts[1]] = true
	return out
