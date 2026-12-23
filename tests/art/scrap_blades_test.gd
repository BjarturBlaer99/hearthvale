extends GdUnitTestSuite
## The scavenged weapons' pictures (the wasteland pivot, N9): gameplay/art/scrap_blades.png, the
## Plough Blade and the Harrow Pike turned by script to 32 angles each as the swords are, in
## frames of 64x64 with the grip at (32, 32), every frame's point its blade's own length from the
## grip within a pixel (the length the data makes the reach); gameplay/art/held_bows.png, the
## Spring Bow laid over the plain bow in the hero's own nine bow frames; and the four icons at
## the end of the items' sheet. The sheets' sizes, flash rows and palette are art_sheets_test's.

const ArtSheets: GDScript = preload("res://tests/support/art_sheets.gd")

## What reaches behind the grip: the Plough Blade's grip and pommel, the Harrow Pike's pole.
const BEHIND: Dictionary = {&"plough_blade": 5.5, &"harrow_pike": 7.5}
const ASIDE: Dictionary = {&"plough_blade": 7.0, &"harrow_pike": 5.0}


func test_the_sheet_is_both_blades_at_every_angle_in_order() -> void:
	var entry: Dictionary = ArtSheets.sheet("scrap_blades")
	var frames: Array = entry["frames"]
	assert_int(frames.size()).is_equal(SwordArt.ANGLES * SwordArt.SCAVENGED.size())
	assert_that(Vector2i(int(entry["frame"][0]), int(entry["frame"][1]))).is_equal(SwordArt.BIG_SIZE)
	assert_that(Vector2i(int(entry["pivot"][0]), int(entry["pivot"][1]))).is_equal(SwordArt.BIG_GRIP)
	assert_bool(entry["flash_row"]).is_true()
	assert_that(SwordArt.BIG_SHEET.get_size()).is_equal(Vector2(SwordArt.BIG_SIZE.x * frames.size(), SwordArt.BIG_SIZE.y * 2))
	assert_array(SwordArt.SCAVENGED).is_equal([&"plough_blade", &"harrow_pike"])
	for index: int in SwordArt.ANGLES:
		var angle: float = SwordArt.angle_of(index)
		assert_str(str(frames[SwordArt.frame_of(&"plough_blade", angle)])).is_equal("plough_%d" % index)
		assert_str(str(frames[SwordArt.frame_of(&"harrow_pike", angle)])).is_equal("pike_%d" % index)
	# Each picture's own sheet, frame and grip; the swords' are as they were.
	for picture: StringName in SwordArt.SCAVENGED:
		assert_bool(SwordArt.is_big(picture)).is_true()
		assert_object(SwordArt.sheet_of(picture)).is_same(SwordArt.BIG_SHEET)
		assert_that(SwordArt.size_of(picture)).is_equal(Vector2i(64, 64))
		assert_that(SwordArt.grip_of(picture)).is_equal(Vector2i(32, 32))
	for picture: StringName in [&"sword", &"iron_sword", &"anything_else"]:
		assert_bool(SwordArt.is_big(picture)).is_false()
		assert_object(SwordArt.sheet_of(picture)).is_same(SwordArt.SHEET)
		assert_that(SwordArt.size_of(picture)).is_equal(SwordArt.SIZE)
		assert_that(SwordArt.grip_of(picture)).is_equal(SwordArt.GRIP)
	assert_that(SwordArt.region_for(&"harrow_pike", 37)).is_equal(Rect2(37 * 64, 0, 64, 64))
	assert_that(SwordArt.region_for(&"iron_sword", 37)).is_equal(SwordArt.region_of(37))
	assert_int(SwordArt.frame_of(&"harrow_pike", PI / 2.0)).override_failure_message("the pike pointing down").is_equal(32 + 8)
	assert_int(SwordArt.frame_of(&"plough_blade", PI)).override_failure_message("the blade pointing left").is_equal(16)


func test_every_frame_is_in_the_palette_and_holds_its_grip() -> void:
	var palette: Dictionary = _palette()
	var image: Image = _image("scrap_blades")
	var size: Vector2i = SwordArt.BIG_SIZE
	for frame: int in SwordArt.ANGLES * SwordArt.SCAVENGED.size():
		var painted: int = 0
		for y: int in size.y:
			for x: int in size.x:
				var colour: Color = image.get_pixel(frame * size.x + x, y)
				if colour.a <= 0.0:
					continue
				painted += 1
				if not palette.has(colour.to_html(false)):
					assert_bool(false).override_failure_message("frame %d (%d, %d): %s is the palette's" % [frame, x, y, colour.to_html(false)]).is_true()
					return
		assert_int(painted).override_failure_message("frame %d has a blade" % frame).is_greater(80)
		var grip: Color = image.get_pixel(frame * size.x + SwordArt.BIG_GRIP.x, SwordArt.BIG_GRIP.y)
		assert_float(grip.a).override_failure_message("frame %d: its grip is painted" % frame).is_equal(1.0)


func test_every_frames_point_is_its_blades_length_from_the_grip_along_its_angle() -> void:
	var image: Image = _image("scrap_blades")
	var size: Vector2i = SwordArt.BIG_SIZE
	for frame: int in SwordArt.ANGLES * SwordArt.SCAVENGED.size():
		var picture: StringName = SwordArt.SCAVENGED[frame / SwordArt.ANGLES]
		var length: float = SwordArt.length_of(picture)
		var along: Vector2 = Vector2.RIGHT.rotated(SwordArt.angle_of(frame % SwordArt.ANGLES))
		var furthest: float = -INF
		var behind: float = INF
		var aside: float = 0.0
		for y: int in size.y:
			for x: int in size.x:
				if image.get_pixel(frame * size.x + x, y).a <= 0.0:
					continue
				var from_grip: Vector2 = Vector2(x, y) - Vector2(SwordArt.BIG_GRIP)
				furthest = maxf(furthest, from_grip.dot(along))
				behind = minf(behind, from_grip.dot(along))
				aside = maxf(aside, absf(from_grip.dot(along.orthogonal())))
		assert_float(furthest).override_failure_message("%s frame %d: its point %.2f px from the grip" % [picture, frame, furthest]).is_between(length - 1.0, length + 1.0)
		assert_float(behind).override_failure_message("%s frame %d: %.2f px behind the grip" % [picture, frame, behind]).is_between(-float(BEHIND[picture]), -2.0)
		assert_float(aside).override_failure_message("%s frame %d: %.2f px wide of its line" % [picture, frame, aside]).is_less_equal(float(ASIDE[picture]))
	assert_float(SwordArt.length_of(&"plough_blade")).is_equal(18.0)
	assert_float(SwordArt.length_of(&"harrow_pike")).is_equal(28.0)


func test_the_two_blades_are_not_one_picture_and_neither_is_a_sword() -> void:
	var image: Image = _image("scrap_blades")
	var size: Vector2i = SwordArt.BIG_SIZE
	var colours: Array[Dictionary] = [{}, {}]
	for blade: int in 2:
		for x: int in size.x:
			for y: int in size.y:
				var colour: Color = image.get_pixel((blade * SwordArt.ANGLES + 24) * size.x + x, y)
				if colour.a > 0.0:
					colours[blade][colour.to_html(false)] = true
	assert_int(colours[0].size()).override_failure_message("the Plough Blade pointing up is drawn in several colours").is_greater(5)
	assert_int(colours[1].size()).is_greater(5)
	assert_bool(colours[0].keys() == colours[1].keys()).is_false()
	# The pike's pole is pale wood behind its binding; the plough blade has none of it.
	var pole: Color = image.get_pixel((SwordArt.ANGLES + 24) * size.x + 32, 36)
	assert_float(pole.a).is_equal(1.0)
	assert_float(pole.get_luminance()).override_failure_message("the pole is pale").is_greater(0.5)


func test_the_spring_bow_lies_over_the_bow_in_each_of_his_nine_bow_frames() -> void:
	var entry: Dictionary = ArtSheets.sheet("held_bows")
	assert_that(Vector2i(int(entry["frame"][0]), int(entry["frame"][1]))).is_equal(PlayerAnimator.FRAME_SIZE)
	assert_that(Vector2i(int(entry["pivot"][0]), int(entry["pivot"][1]))).is_equal(PlayerAnimator.FEET)
	assert_array(entry["frames"]).is_equal(Array(HeldBows.frame_names()))
	assert_int(HeldBows.frame_names().size()).is_equal(9)
	assert_str(HeldBows.frame_names()[0]).is_equal("spring_bow_down_draw")
	assert_str(HeldBows.frame_names()[5]).is_equal("spring_bow_up_loose")
	assert_str(HeldBows.frame_names()[7]).is_equal("spring_bow_side_full")
	var bows: Image = _image("held_bows")
	var hero: Image = _image("player_sheet")
	var size: Vector2i = PlayerAnimator.FRAME_SIZE
	var columns: Array[int] = [PlayerAnimator.BOW_DRAW, PlayerAnimator.BOW_FULL, PlayerAnimator.BOW_LOOSE]
	var seen: Dictionary = {}
	for row: int in 3:
		for pose: int in 3:
			var frame: int = HeldBows.frame_of(&"spring_bow", row, HeldBows.POSES[pose])
			assert_int(frame).is_equal(row * 3 + pose)
			assert_that(HeldBows.region_of(frame)).is_equal(Rect2(frame * size.x, 0, size.x, size.y))
			var painted: int = 0
			var shape: String = ""
			for y: int in size.y:
				for x: int in size.x:
					var colour: Color = bows.get_pixel(frame * size.x + x, y)
					if colour.a <= 0.0:
						continue
					painted += 1
					shape += "%d,%d;" % [x, y]
					var under: Color = hero.get_pixel(columns[pose] * size.x + x, row * size.y + y)
					assert_float(under.a).override_failure_message("frame %d (%d, %d): on his own bow, not beside him" % [frame, x, y]).is_equal(1.0)
					assert_bool(colour.is_equal_approx(under)).override_failure_message("frame %d (%d, %d): another colour than the plain bow's" % [frame, x, y]).is_false()
			assert_int(painted).override_failure_message("frame %d: a bow" % frame).is_between(6, 40)
			seen[shape] = true
	assert_int(seen.size()).override_failure_message("nine poses, nine shapes").is_equal(9)


func test_a_bow_with_no_picture_shows_none() -> void:
	assert_int(HeldBows.frame_of(&"", 0, BowShot.DRAW)).is_equal(-1)
	assert_int(HeldBows.frame_of(&"bow", 0, BowShot.DRAW)).override_failure_message("the plain Bow is in his own frames").is_equal(-1)
	assert_int(HeldBows.frame_of(&"spring_bow", 3, BowShot.DRAW)).is_equal(-1)
	assert_int(HeldBows.frame_of(&"spring_bow", -1, BowShot.DRAW)).is_equal(-1)
	assert_int(HeldBows.frame_of(&"spring_bow", 0, &"aim")).is_equal(-1)
	assert_bool(HeldBows.has(&"spring_bow")).is_true()
	assert_bool(HeldBows.has(&"bow")).is_false()
	assert_str(String(HeldBows.held_of({"stats": {"held": "spring_bow"}}))).is_equal("spring_bow")
	assert_str(String(HeldBows.held_of({}))).is_equal("")
	assert_str(String(HeldBows.held_of({"stats": "none"}))).is_equal("")
	# Every ranged weapon in the data that names a picture has one.
	for item: Dictionary in DataRegistry.entries(&"items"):
		var held: StringName = HeldBows.held_of(item)
		if held != &"":
			assert_bool(HeldBows.has(held)).override_failure_message("%s names %s" % [item["id"], held]).is_true()


func test_the_four_icons_stand_at_the_end_of_the_items_sheet() -> void:
	var frames: Array = ArtSheets.frames("items")
	assert_int(frames.size()).is_equal(98)
	assert_array(frames.slice(94)).is_equal(["plough_blade", "harrow_pike", "spring_bow", "shard_arrow"])
	assert_str(str(frames[93])).override_failure_message("nothing before them moved").is_equal("clay")
	var image: Image = _image("items")
	var shapes: Dictionary = {}
	for id: StringName in [&"plough_blade", &"harrow_pike", &"spring_bow", &"shard_arrow", &"wooden_sword", &"iron_sword", &"bow", &"arrow"]:
		var icon: StringName = ItemIcons.name_for(id)
		var at: int = int(ItemIcons.FRAMES[icon])
		var painted: int = 0
		var shape: String = ""
		for y: int in 16:
			for x: int in 16:
				var colour: Color = image.get_pixel(at * 16 + x, y)
				if colour.a > 0.0:
					painted += 1
					shape += "%d,%d,%s;" % [x, y, colour.to_html(false)]
		assert_int(painted).override_failure_message("%s: an icon" % id).is_greater(30)
		assert_bool(shapes.has(shape)).override_failure_message("%s is its own picture" % id).is_false()
		shapes[shape] = true
	for id: StringName in [&"plough_blade", &"harrow_pike", &"spring_bow", &"shard_arrow"]:
		assert_str(String(ItemIcons.name_for(id))).override_failure_message("each names its own icon").is_equal(String(id))
		assert_int(int(ItemIcons.FRAMES[id])).is_greater_equal(94)


func _image(file: String) -> Image:
	var image: Image = ArtSheets.image(ArtSheets.sheet(file))
	image.convert(Image.FORMAT_RGBA8)
	return image


func _palette() -> Dictionary:
	var palette: Dictionary = {}
	for line: String in FileAccess.get_file_as_string("res://art/palettes/hearthvale.gpl").split("\n"):
		var parts: PackedStringArray = line.strip_edges().replace("\t", " ").split(" ", false)
		if parts.size() >= 3 and parts[0].is_valid_int():
			palette[Color8(int(parts[0]), int(parts[1]), int(parts[2])).to_html(false)] = true
	return palette
