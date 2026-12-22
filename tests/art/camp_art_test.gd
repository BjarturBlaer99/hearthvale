extends GdUnitTestSuite
## The camp's pictures (the wasteland pivot, N7): thirteen frames at the end of placed.png, after
## the twenty-nine that were there, none of which moved. A wall is a block that fills its cell
## from side to side, with its joins painted over it; a door's posts; a chest; a fire, one frame.

const ArtSheets: GDScript = preload("res://tests/support/art_sheets.gd")

const SHEET: String = "res://gameplay/art/placed.png"
## The frames as they stood before N7, in their places.
const BEFORE: Array[String] = [
	"dirt_path", "stone_path", "wood_path", "fence", "fence_e", "fence_n", "fence_s", "gate", "gate_v", "wooden_flooring",
	"stone_flooring", "hedge", "bench", "lamp_post_lit", "flower_bed_red", "oak_sapling", "oak_sapling_1", "oak_sapling_2", "hand",
	"lamp_post", "flower_bed_yellow", "flower_bed_blue", "cherry_sapling", "cherry_sapling_1", "cherry_sapling_2", "fence_vn",
	"fence_vs", "fence_corner", "gate_ns",
]
const ADDED: Array[String] = [
	"clay_wall", "clay_wall_over_e", "clay_wall_over_n", "clay_wall_s", "plate_wall", "plate_wall_over_e", "plate_wall_over_n",
	"plate_wall_s", "plank_door", "plank_door_over_e", "plank_door_ns", "field_chest", "watch_fire",
]


func test_the_thirteen_stand_at_the_end_and_no_older_frame_moved() -> void:
	var frames: Array = ArtSheets.frames("placed")
	assert_int(frames.size()).is_equal(42)
	assert_array(frames.slice(0, 29)).override_failure_message("an older frame never changes place").is_equal(Array(BEFORE))
	assert_array(frames.slice(29)).is_equal(Array(ADDED))
	for index: int in frames.size():
		assert_int(int(PlacedArt.FRAMES[StringName(str(frames[index]))])).override_failure_message(str(frames[index])).is_equal(index)
	var image: Image = (load(SHEET) as Texture2D).get_image()
	assert_that(image.get_size()).override_failure_message("42 frames of 16 by 16, and the white row under them").is_equal(Vector2i(42 * 16, 32))
	# The older twenty-nine as they were painted: so many pixels, counted when N7 began.
	var painted: int = 0
	for y: int in 16:
		for x: int in 29 * 16:
			if image.get_pixel(x, y).a > 0.0:
				painted += 1
	assert_int(painted).override_failure_message("the older frames' pixels").is_equal(3205)


func test_each_new_frame_is_drawn_and_has_its_white_frame_under_it() -> void:
	var image: Image = (load(SHEET) as Texture2D).get_image()
	for name: String in ADDED:
		var at: int = int(PlacedArt.FRAMES[StringName(name)]) * 16
		var painted: int = 0
		for y: int in 16:
			for x: int in 16:
				var pixel: Color = image.get_pixel(at + x, y)
				var flash: Color = image.get_pixel(at + x, 16 + y)
				assert_bool(pixel.a == 0.0 or pixel.a == 1.0).override_failure_message("%s: a pixel is there or not" % name).is_true()
				assert_bool(flash.a > 0.0).override_failure_message("%s: the white frame has its shape" % name).is_equal(pixel.a > 0.0)
				if flash.a > 0.0:
					assert_that(Color(flash.r, flash.g, flash.b)).is_equal(Color.WHITE)
				if pixel.a > 0.0:
					painted += 1
		assert_int(painted).override_failure_message("%s is drawn" % name).is_greater(8)


func test_a_wall_fills_its_cell_from_side_to_side_and_its_joins_close_the_gaps() -> void:
	var image: Image = (load(SHEET) as Texture2D).get_image()
	for wall: StringName in [&"clay_wall", &"plate_wall"]:
		var at: int = int(PlacedArt.FRAMES[wall]) * 16
		# The block: columns 1 to 14, every row; a clear column at each side when it stands alone.
		for y: int in 16:
			assert_float(image.get_pixel(at, y).a).override_failure_message("%s stands a pixel in from its cell's side" % wall).is_equal(0.0)
			assert_float(image.get_pixel(at + 15, y).a).is_equal(0.0)
			for x: int in range(1, 15):
				assert_float(image.get_pixel(at + x, y).a).override_failure_message("%s is solid at (%d, %d)" % [wall, x, y]).is_equal(1.0)
		# Joined east, the two columns at that side are painted; mirrored, the west's.
		var over: int = int(PlacedArt.FRAMES[StringName("%s_over_e" % wall)]) * 16
		for y: int in 16:
			assert_float(image.get_pixel(over + 15, y).a).override_failure_message("%s runs on to the cell's east side" % wall).is_equal(1.0)
			for x: int in range(0, 14):
				assert_float(image.get_pixel(over + x, y).a).is_equal(0.0)
	# A door's pieces: itself, its posts' joins, and the bar it is in a wall going north and south.
	var door: Dictionary = DataRegistry.get_item(&"plank_door")
	assert_array(PlacedArt.pieces(door, 0, PlacedArt.EAST)).is_equal([[&"plank_door", false], [&"plank_door_over_e", false]])
	assert_array(PlacedArt.pieces(door, 0, PlacedArt.NORTH)).is_equal([[&"plank_door_ns", false]])
	# A wall with nothing over it but a wall south of it shows that wall's top.
	var clay: Dictionary = DataRegistry.get_item(&"clay_wall")
	assert_array(PlacedArt.pieces(clay, 0, PlacedArt.SOUTH)).is_equal([[&"clay_wall", false], [&"clay_wall_s", false]])
	assert_array(PlacedArt.pieces(clay, 0, PlacedArt.NORTH)).is_equal([[&"clay_wall", false], [&"clay_wall_over_n", false]])
	# The chest and the fire are one picture each, whatever stands beside them and at any hour.
	for id: StringName in [&"field_chest", &"watch_fire"]:
		var item: Dictionary = DataRegistry.get_item(id)
		assert_array(PlacedArt.pieces(item, 0, PlacedArt.NORTH | PlacedArt.EAST, true)).is_equal([[id, false]])
