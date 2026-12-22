extends GdUnitTestSuite
## The great hulks' pictures (the wasteland pivot's N8; docs/progress/N8-plan.md): seven frames of
## one sheet and the Great Plough, each on the master palette with no half-clear pixels, standing
## on the last rows of its frame; and HulkArt, which says where each is drawn and which cells it
## stands on.

const ArtSheets: GDScript = preload("res://tests/support/art_sheets.gd")
const PALETTE: String = "res://art/palettes/hearthvale.gpl"


func test_the_sheet_holds_seven_hulks_each_standing_on_its_frames_foot() -> void:
	var sheet: Image = Image.load_from_file(ProjectSettings.globalize_path(HulkArt.SHEET_PATH))
	assert_that(sheet.get_size()).is_equal(Vector2i(HulkArt.FRAME.x * HulkArt.FRAMES.size(), HulkArt.FRAME.y))
	assert_int(HulkArt.FRAMES.size()).is_equal(7)
	var palette: Dictionary = _palette()
	for look: StringName in HulkArt.FRAMES:
		var region: Rect2i = Rect2i(HulkArt.region(look))
		var box: Rect2i = _painted(sheet, region, palette, String(look))
		assert_int(box.end.y - 1).override_failure_message("%s stands on row 46 of its frame" % look).is_equal(46)
		assert_int(box.size.y).override_failure_message("%s is taller than the hero, who is 22 px" % look).is_greater(22)
		assert_int(box.size.x).override_failure_message("%s is wider than a cell" % look).is_greater(16)
		# It is centred over its foot within a few pixels, so it stands where its cells are.
		var middle: float = box.position.x + box.size.x / 2.0
		assert_float(absf(middle - HulkArt.FRAME.x / 2.0)).override_failure_message("%s is centred in its frame" % look).is_less(3.0)
		# Its foot is no wider than the cells it fills and one cell more: he walks close by it.
		assert_int(box.size.x).override_failure_message("%s: its picture is no wider than its foot and a cell" % look).is_less_equal(HulkArt.footprint(look).x * 16 + 16)


func test_the_great_plough_is_one_picture_eight_cells_wide() -> void:
	var plough: Image = Image.load_from_file(ProjectSettings.globalize_path(HulkArt.PLOUGH_PATH))
	assert_that(plough.get_size()).is_equal(HulkArt.PLOUGH_SIZE)
	var box: Rect2i = _painted(plough, Rect2i(Vector2i.ZERO, HulkArt.PLOUGH_SIZE), _palette(), "great_plough")
	assert_int(box.end.y - 1).override_failure_message("it stands on the picture's foot").is_greater_equal(HulkArt.PLOUGH_SIZE.y - 2)
	assert_int(box.size.x).override_failure_message("as long as its eight cells").is_between(112, 128)
	assert_int(box.size.y).override_failure_message("three times the hero's height").is_greater(60)


func test_the_list_of_art_names_both_pictures() -> void:
	var sheet: Dictionary = ArtSheets.sheet("hulks")
	assert_str(str(sheet["path"])).is_equal(HulkArt.SHEET_PATH)
	assert_that(Vector2i(int(sheet["frame"][0]), int(sheet["frame"][1]))).is_equal(HulkArt.FRAME)
	var frames: Array = sheet["frames"]
	assert_int(frames.size()).is_equal(HulkArt.FRAMES.size())
	for look: StringName in HulkArt.FRAMES:
		assert_int(frames.find(String(look))).override_failure_message(String(look)).is_equal(int(HulkArt.FRAMES[look]))
	assert_bool(bool(sheet["flash_row"])).override_failure_message("nothing hits a hulk: no flash row").is_false()
	var plough: Dictionary = ArtSheets.sheet("great_plough")
	assert_str(str(plough["path"])).is_equal(HulkArt.PLOUGH_PATH)
	assert_that(Vector2i(int(plough["size"][0]), int(plough["size"][1]))).is_equal(HulkArt.PLOUGH_SIZE)
	for path: String in [HulkArt.SHEET_PATH, HulkArt.PLOUGH_PATH]:
		assert_bool(ResourceLoader.exists(path)).override_failure_message("%s is imported" % path).is_true()


func test_hulk_art_says_where_each_look_is_drawn() -> void:
	var looks: Array[StringName] = HulkArt.looks()
	assert_int(looks.size()).is_equal(8)
	assert_that(looks[7]).override_failure_message("the Great Plough last").is_equal(HulkArt.PLOUGH)
	assert_that(looks[0]).is_equal(&"digging_wheel")
	for look: StringName in looks:
		assert_bool(HulkArt.is_look(look)).is_true()
		assert_bool(HulkArt.FOOTPRINT.has(look)).override_failure_message("%s has a foot" % look).is_true()
	assert_str(HulkArt.texture_path(&"crane")).is_equal(HulkArt.SHEET_PATH)
	assert_str(HulkArt.texture_path(HulkArt.PLOUGH)).is_equal(HulkArt.PLOUGH_PATH)
	assert_that(HulkArt.region(&"digging_wheel")).is_equal(Rect2(0, 0, 48, 48))
	assert_that(HulkArt.region(&"crane")).is_equal(Rect2(144, 0, 48, 48))
	assert_that(HulkArt.region(&"stack_boiler")).is_equal(Rect2(288, 0, 48, 48))
	assert_that(HulkArt.region(HulkArt.PLOUGH)).is_equal(Rect2(0, 0, 128, 72))
	# Centred over its foot, standing on the last row of the foot's bottom cell.
	assert_that(HulkArt.footprint(&"tank")).is_equal(Vector2i(2, 1))
	assert_that(HulkArt.draw_offset(&"tank")).override_failure_message("48 wide over two cells").is_equal(Vector2(-8, -32))
	assert_that(HulkArt.footprint(&"digging_wheel")).is_equal(Vector2i(3, 1))
	assert_that(HulkArt.draw_offset(&"digging_wheel")).override_failure_message("48 wide over three cells").is_equal(Vector2(0, -32))
	assert_that(HulkArt.footprint(HulkArt.PLOUGH)).is_equal(Vector2i(8, 2))
	assert_that(HulkArt.draw_offset(HulkArt.PLOUGH)).override_failure_message("128 wide over eight cells, 72 tall").is_equal(Vector2(0, -56))


func test_hulk_art_says_which_cells_a_look_stands_on() -> void:
	assert_array(HulkArt.cells(&"tank", Vector2i(71, 38))).is_equal([Vector2i(71, 38), Vector2i(72, 38)])
	assert_array(HulkArt.cells(&"digging_wheel", Vector2i(36, 37))).is_equal([Vector2i(36, 37), Vector2i(37, 37), Vector2i(38, 37)])
	var plough: Array[Vector2i] = HulkArt.cells(HulkArt.PLOUGH, Vector2i(63, 22))
	assert_int(plough.size()).is_equal(16)
	assert_that(plough[0]).override_failure_message("the bottom row first, from the left").is_equal(Vector2i(63, 22))
	assert_that(plough[7]).is_equal(Vector2i(70, 22))
	assert_that(plough[8]).override_failure_message("then the row behind it").is_equal(Vector2i(63, 21))
	assert_that(plough[15]).is_equal(Vector2i(70, 21))
	# A look nobody knows is one cell and no look.
	assert_bool(HulkArt.is_look(&"cart")).is_false()
	assert_that(HulkArt.footprint(&"cart")).is_equal(Vector2i.ONE)
	assert_array(HulkArt.cells(&"cart", Vector2i(3, 4))).is_equal([Vector2i(3, 4)])


func test_a_hulk_stands_on_the_cell_its_node_is_put_at() -> void:
	var hulk: Hulk = auto_free(Hulk.new())
	hulk.look = &"crane"
	hulk.position = Vector2(35 * 16, 40 * 16)
	assert_that(hulk.cell()).is_equal(Vector2i(35, 40))
	assert_array(hulk.cells()).is_equal([Vector2i(35, 40), Vector2i(36, 40)])
	hulk.look = HulkArt.PLOUGH
	hulk.position = Vector2(63 * 16, 22 * 16)
	assert_int(hulk.cells().size()).is_equal(16)


## The box of what is painted in `region` of `image`; every painted pixel is whole and on the
## master palette, and none is the green of something growing.
func _painted(image: Image, region: Rect2i, palette: Dictionary, what: String) -> Rect2i:
	var low: Vector2i = region.end
	var high: Vector2i = region.position
	var painted: int = 0
	var green: int = 0
	for y: int in range(region.position.y, region.end.y):
		for x: int in range(region.position.x, region.end.x):
			var pixel: Color = image.get_pixel(x, y)
			if pixel.a == 0.0:
				continue
			if pixel.a != 1.0:
				assert_bool(false).override_failure_message("%s: no half-clear pixels (%d, %d)" % [what, x, y]).is_true()
				return Rect2i()
			if not palette.has(pixel.to_html(false)):
				assert_bool(false).override_failure_message("%s: (%d, %d) %s is on the master palette" % [what, x, y, pixel.to_html(false)]).is_true()
				return Rect2i()
			painted += 1
			green += 1 if pixel.g > pixel.r * 1.15 and pixel.g > pixel.b * 1.15 else 0
			low = Vector2i(mini(low.x, x), mini(low.y, y))
			high = Vector2i(maxi(high.x, x), maxi(high.y, y))
	assert_int(painted).override_failure_message("%s is painted" % what).is_greater(300)
	assert_int(green).override_failure_message("%s: dead iron, nothing growing on it" % what).is_equal(0)
	return Rect2i(low - region.position, high - low + Vector2i.ONE)


func _palette() -> Dictionary:
	var out: Dictionary = {}
	for line: String in FileAccess.get_file_as_string(PALETTE).split("\n"):
		var parts: PackedStringArray = line.strip_edges().split("\t")
		if parts.size() == 2 and parts[1].length() == 6:
			out[parts[1]] = true
	return out
