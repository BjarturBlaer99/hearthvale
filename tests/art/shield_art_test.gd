extends GdUnitTestSuite
## The shield's pictures (attacks-shield-bow plan, step C): its icon after the axes in items.png
## (the Ember icons follow it since the lava cavern plan),
## PixelLab's, in the master palette with its white flash under it, and the item named to it;
## the block's two columns at the end of each row of the hero's sheet (the sheet tests check
## that every frame is painted and stands on his feet).

const ArtSheets: GDScript = preload("res://tests/support/art_sheets.gd")

const ICON: int = 16


func test_the_icon_is_the_one_after_the_axes_and_the_shield_shows_it() -> void:
	# The Ember icons came after it (the lava cavern plan, step 2: ember_art_test).
	var frames: Array = ArtSheets.frames("items")
	assert_str(str(frames[frames.find("iron_axe") + 1])).is_equal("wooden_shield")
	assert_int(int(ItemIcons.FRAMES[&"wooden_shield"])).is_equal(frames.find("wooden_shield"))
	assert_str(String(ItemIcons.name_for(&"wooden_shield"))).is_equal("wooden_shield")


func test_the_icon_is_in_the_master_palette_with_its_flash() -> void:
	var items: Image = (load("res://gameplay/art/items.png") as Texture2D).get_image()
	var master: Dictionary = {}
	for line: String in FileAccess.get_file_as_string("res://art/palettes/hearthvale.gpl").split("\n"):
		var parts: PackedStringArray = line.strip_edges().split("\t")
		if parts.size() == 2 and parts[1].length() == 6 and not line.begins_with("#"):
			master[parts[1].to_lower()] = true
	var at: int = int(ItemIcons.FRAMES[&"wooden_shield"]) * ICON
	var painted: int = 0
	for y: int in ICON:
		for x: int in ICON:
			var colour: Color = items.get_pixel(at + x, y)
			var flash: Color = items.get_pixel(at + x, ICON + y)
			assert_bool(flash.a > 0.5).override_failure_message("(%d, %d): the flash has the icon's shape" % [x, y]).is_equal(colour.a > 0.5)
			if colour.a <= 0.5:
				continue
			painted += 1
			assert_bool(master.has(colour.to_html(false))).override_failure_message("(%d, %d) %s in the master palette" % [x, y, colour.to_html(false)]).is_true()
			assert_bool(flash.is_equal_approx(Color.WHITE)).is_true()
	assert_int(painted).is_greater(100)
