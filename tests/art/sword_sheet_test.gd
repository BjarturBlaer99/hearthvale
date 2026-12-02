extends GdUnitTestSuite
## The sword's picture (the sword plan, step 1, 2026-12-01): gameplay/art/sword.png, PixelLab's
## Wooden Sword and Iron Sword turned by script to 32 angles each. Every frame is in the master
## palette, holds its grip, and points along its own angle, its point SwordArt.LENGTH (20 px) from
## the grip, within a pixel (the plan's section 6: the length step 2 makes the reach). The sheet's
## size and white flash row are art_sheets_test's, as for every sheet of gameplay/art/.

const ArtSheets: GDScript = preload("res://tests/support/art_sheets.gd")


func test_the_sheet_is_both_swords_at_every_angle_in_order() -> void:
	var entry: Dictionary = ArtSheets.sheet("sword")
	var frames: Array = entry["frames"]
	assert_int(frames.size()).is_equal(SwordArt.ANGLES * SwordArt.SWORDS.size())
	assert_that(Vector2i(int(entry["frame"][0]), int(entry["frame"][1]))).is_equal(SwordArt.SIZE)
	assert_that(Vector2i(int(entry["pivot"][0]), int(entry["pivot"][1]))).is_equal(SwordArt.GRIP)
	assert_bool(entry["flash_row"]).is_true()
	for index: int in SwordArt.ANGLES:
		var angle: float = SwordArt.angle_of(index)
		assert_str(str(frames[SwordArt.frame_of(&"sword", angle)])).is_equal("wood_%d" % index)
		assert_str(str(frames[SwordArt.frame_of(&"iron_sword", angle)])).is_equal("iron_%d" % index)
	assert_int(SwordArt.frame_of(&"anything_else", 0.0)).override_failure_message("anything else is the wooden one").is_equal(0)


func test_the_nearest_angle_is_chosen_clockwise_from_the_right() -> void:
	assert_int(SwordArt.angle_index(0.0)).is_equal(0)
	assert_int(SwordArt.angle_index(PI / 2.0)).override_failure_message("down").is_equal(8)
	assert_int(SwordArt.angle_index(PI)).override_failure_message("left").is_equal(16)
	assert_int(SwordArt.angle_index(-PI / 2.0)).override_failure_message("up").is_equal(24)
	assert_int(SwordArt.angle_index(deg_to_rad(5.0))).is_equal(0)
	assert_int(SwordArt.angle_index(deg_to_rad(6.0))).is_equal(1)
	assert_int(SwordArt.angle_index(deg_to_rad(-6.0))).is_equal(31)
	assert_int(SwordArt.angle_index(TAU + 0.01)).is_equal(0)


func test_every_frame_is_in_the_master_palette_and_holds_its_grip() -> void:
	var palette: Dictionary = _palette()
	var image: Image = _image()
	for frame: int in SwordArt.ANGLES * SwordArt.SWORDS.size():
		var painted: int = 0
		for y: int in SwordArt.SIZE.y:
			for x: int in SwordArt.SIZE.x:
				var colour: Color = image.get_pixel(frame * SwordArt.SIZE.x + x, y)
				if colour.a <= 0.0:
					continue
				painted += 1
				if not palette.has(colour.to_html(false)):
					assert_bool(false).override_failure_message("frame %d (%d, %d): %s is the master palette's" % [frame, x, y, colour.to_html(false)]).is_true()
					return
		assert_int(painted).override_failure_message("frame %d has a sword" % frame).is_greater(60)
		var grip: Color = image.get_pixel(frame * SwordArt.SIZE.x + SwordArt.GRIP.x, SwordArt.GRIP.y)
		assert_float(grip.a).override_failure_message("frame %d: its grip is painted" % frame).is_equal(1.0)


func test_every_frames_point_is_the_swords_length_from_the_grip_along_its_angle() -> void:
	var image: Image = _image()
	for frame: int in SwordArt.ANGLES * SwordArt.SWORDS.size():
		var along: Vector2 = Vector2.RIGHT.rotated(SwordArt.angle_of(frame % SwordArt.ANGLES))
		var furthest: float = -INF
		var behind: float = INF
		var aside: float = 0.0
		for y: int in SwordArt.SIZE.y:
			for x: int in SwordArt.SIZE.x:
				if image.get_pixel(frame * SwordArt.SIZE.x + x, y).a <= 0.0:
					continue
				var from_grip: Vector2 = Vector2(x, y) - Vector2(SwordArt.GRIP)
				furthest = maxf(furthest, from_grip.dot(along))
				behind = minf(behind, from_grip.dot(along))
				aside = maxf(aside, absf(from_grip.dot(along.orthogonal())))
		assert_float(furthest).override_failure_message("frame %d: its point %.2f px from the grip" % [frame, furthest]).is_between(SwordArt.LENGTH - 1.0, SwordArt.LENGTH + 1.0)
		assert_float(behind).override_failure_message("frame %d: the pommel just behind the grip" % frame).is_between(-4.0, 0.0)
		assert_float(aside).override_failure_message("frame %d: the guard is the widest, no more" % frame).is_less_equal(7.0)


func _image() -> Image:
	var image: Image = ArtSheets.image(ArtSheets.sheet("sword"))
	image.convert(Image.FORMAT_RGBA8)
	return image


func _palette() -> Dictionary:
	var palette: Dictionary = {}
	for line: String in FileAccess.get_file_as_string("res://art/palettes/hearthvale.gpl").split("\n"):
		var parts: PackedStringArray = line.strip_edges().replace("\t", " ").split(" ", false)
		if parts.size() >= 3 and parts[0].is_valid_int():
			palette[Color8(int(parts[0]), int(parts[1]), int(parts[2])).to_html(false)] = true
	return palette
