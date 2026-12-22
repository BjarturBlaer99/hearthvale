extends GdUnitTestSuite
## The charger's strip (`cragboar.png`). Since the wasteland pivot's N5 (2026-12-22) it shows the
## Ram Engine, PixelLab's small quarry engine on wheels, fitted by the N5 session's `n5_build.py`
## (until then the stone boar of the quarry charger plan's step 2). Every frame has a picture drawn
## in the master palette, stands with its lowest row on the pivot's row 23 and fits its 32 px frame;
## the side frames are longer and lower than the front (they face left, as `side` is PixelLab's
## west; the engine's side is 22 to 26 px long where the boar's was 30); the flash row is each
## frame's shape in white.

const ArtSheets: GDScript = preload("res://tests/support/art_sheets.gd")


func test_every_frame_is_painted_in_the_master_palette() -> void:
	var palette: Dictionary = _master_palette()
	var entry: Dictionary = ArtSheets.sheet("cragboar")
	var image: Image = _image(entry)
	for index: int in (entry["frames"] as Array).size():
		var painted: int = 0
		for y: int in 24:
			for x: int in 32:
				var colour: Color = image.get_pixel(index * 32 + x, y)
				if colour.a <= 0.0:
					continue
				painted += 1
				assert_bool(palette.has(colour.to_html(false))).override_failure_message("%s (%d, %d): %s is the master palette's" % [entry["frames"][index], x, y, colour.to_html(false)]).is_true()
		assert_int(painted).override_failure_message("%s has a picture" % entry["frames"][index]).is_greater(150)


func test_each_frame_stands_on_its_pivot() -> void:
	var entry: Dictionary = ArtSheets.sheet("cragboar")
	assert_int(int(entry["pivot"][0])).is_equal(16)
	assert_int(int(entry["pivot"][1])).is_equal(23)
	var image: Image = _image(entry)
	for index: int in (entry["frames"] as Array).size():
		var box: Rect2i = _box(image, index)
		assert_int(box.end.y - 1).override_failure_message("%s: its feet on row 23" % entry["frames"][index]).is_equal(23)
		# About the pivot's column: a front, a back or the daze within a few pixels of the middle.
		var middle: float = box.position.x + box.size.x / 2.0
		assert_float(middle).override_failure_message("%s: about the middle" % entry["frames"][index]).is_between(12.0, 20.0)


func test_the_side_frames_are_longer_than_the_front() -> void:
	var entry: Dictionary = ArtSheets.sheet("cragboar")
	var image: Image = _image(entry)
	var frames: Array = entry["frames"]
	var front: Rect2i = _box(image, frames.find("front"))
	for name: String in ["side", "side_step", "side_windup", "side_rush"]:
		var box: Rect2i = _box(image, frames.find(name))
		assert_int(box.size.x).override_failure_message("%s: longer than the front" % name).is_greater(front.size.x + 1)
		assert_int(box.size.y).override_failure_message("%s: lower than the front" % name).is_less(front.size.y)


func test_the_flash_row_is_each_frames_shape_in_white() -> void:
	var entry: Dictionary = ArtSheets.sheet("cragboar")
	var image: Image = _image(entry)
	for x: int in image.get_width():
		for y: int in 24:
			var shape: bool = image.get_pixel(x, y).a > 0.0
			var flash: Color = image.get_pixel(x, y + 24)
			assert_bool(flash.a > 0.0).override_failure_message("(%d, %d)" % [x, y]).is_equal(shape)
			if shape:
				assert_str(flash.to_html(false)).is_equal("ffffff")


func _image(entry: Dictionary) -> Image:
	var image: Image = ArtSheets.image(entry)
	image.convert(Image.FORMAT_RGBA8)
	return image


## The painted part of frame `index`, in the frame's own pixels.
func _box(image: Image, index: int) -> Rect2i:
	var lowest: Vector2i = Vector2i(32, 24)
	var highest: Vector2i = Vector2i(-1, -1)
	for y: int in 24:
		for x: int in 32:
			if image.get_pixel(index * 32 + x, y).a > 0.0:
				lowest = Vector2i(mini(lowest.x, x), mini(lowest.y, y))
				highest = Vector2i(maxi(highest.x, x), maxi(highest.y, y))
	return Rect2i(lowest, highest - lowest + Vector2i.ONE)


func _master_palette() -> Dictionary:
	var palette: Dictionary = {}
	for line: String in FileAccess.get_file_as_string("res://art/palettes/hearthvale.gpl").split("\n"):
		var parts: PackedStringArray = line.strip_edges().replace("\t", " ").split(" ", false)
		if parts.size() >= 3 and parts[0].is_valid_int():
			palette[Color8(int(parts[0]), int(parts[1]), int(parts[2])).to_html(false)] = true
	return palette
