extends GdUnitTestSuite
## The three animal icons after the custard in items.png (icons, an axe and the item bar, step I1),
## for Farmer Oda's list. Since the PixelLab art plan's phase C (2026-11-28) they are PixelLab's: a
## buff hen, a cream sheep and a brown-and-white cow, each drawn in the master palette's colours,
## whole in its 16x16 frame, with its white silhouette in the flash row beneath, as every icon has.

const ArtSheets: GDScript = preload("res://tests/support/art_sheets.gd")

const SIZE: int = 16
const ANIMALS: Array[StringName] = [&"hen", &"sheep", &"cow"]


func test_the_three_follow_the_custard_in_their_order() -> void:
	var frames: Array = ArtSheets.frames("items")
	var at: int = frames.find("custard") + 1
	assert_array(frames.slice(at, at + 3)).is_equal(["hen", "sheep", "cow"])
	assert_int(int(ItemIcons.FRAMES[&"hen"])).is_equal(at)
	assert_int(int(ItemIcons.FRAMES[&"cow"])).is_equal(at + 2)


func test_each_is_drawn_in_the_master_palette() -> void:
	var items: Image = _items()
	var palette: Dictionary = _master_palette()
	for icon: StringName in ANIMALS:
		var at: int = int(ItemIcons.FRAMES[icon]) * SIZE
		for y: int in SIZE:
			for x: int in SIZE:
				var colour: Color = items.get_pixel(at + x, y)
				if colour.a > 0.5:
					assert_bool(palette.has(colour.to_html(false))).override_failure_message("%s (%d, %d): %s is the master palette's" % [icon, x, y, colour.to_html(false)]).is_true()


func test_each_is_whole_with_its_white_silhouette_beneath() -> void:
	var items: Image = _items()
	for icon: StringName in ANIMALS:
		var at: int = int(ItemIcons.FRAMES[icon]) * SIZE
		var frame: Image = items.get_region(Rect2i(at, 0, SIZE, SIZE))
		var used: Rect2i = frame.get_used_rect()
		assert_int(used.size.x).override_failure_message("%s has a picture" % icon).is_greater(10)
		assert_int(used.size.y).override_failure_message("%s has a picture" % icon).is_greater(10)
		for y: int in SIZE:
			for x: int in SIZE:
				var seen: bool = items.get_pixel(at + x, y).a > 0.5
				var flash: Color = items.get_pixel(at + x, SIZE + y)
				assert_bool(flash.a > 0.5).override_failure_message("%s's flash (%d, %d)" % [icon, x, y]).is_equal(seen)
				if seen:
					assert_bool(flash.is_equal_approx(Color.WHITE)).is_true()


func test_each_reads_as_its_animal() -> void:
	var items: Image = _items()
	# The sheep is mostly its cream wool; the cow has white patches and brown ones; the hen is buff.
	assert_float(_share(items, &"sheep", func(c: Color) -> bool: return c.v > 0.7)).override_failure_message("the sheep is mostly light wool").is_greater(0.4)
	assert_int(_count(items, &"cow", func(c: Color) -> bool: return c.v > 0.8 and c.s < 0.2)).override_failure_message("the cow has white patches").is_greater(9)
	assert_int(_count(items, &"cow", func(c: Color) -> bool: return c.r > c.b + 0.12 and c.v > 0.2 and c.v < 0.6)).override_failure_message("the cow has brown ones").is_greater(9)
	assert_float(_share(items, &"hen", func(c: Color) -> bool: return c.v > 0.7)).override_failure_message("the hen is a light buff").is_greater(0.25)


func _count(items: Image, icon: StringName, test: Callable) -> int:
	var at: int = int(ItemIcons.FRAMES[icon]) * SIZE
	var count: int = 0
	for y: int in SIZE:
		for x: int in SIZE:
			var colour: Color = items.get_pixel(at + x, y)
			if colour.a > 0.5 and test.call(colour):
				count += 1
	return count


func _share(items: Image, icon: StringName, test: Callable) -> float:
	return float(_count(items, icon, test)) / float(maxi(1, _count(items, icon, func(_c: Color) -> bool: return true)))


## The master palette's colours (art/palettes/hearthvale.gpl), as html.
func _master_palette() -> Dictionary:
	var out: Dictionary = {}
	for line: String in FileAccess.get_file_as_string("res://art/palettes/hearthvale.gpl").split("\n"):
		var parts: PackedStringArray = line.strip_edges().replace("\t", " ").split(" ", false)
		if parts.size() < 3 or not parts[0].is_valid_int():
			continue
		out[Color8(int(parts[0]), int(parts[1]), int(parts[2])).to_html(false)] = true
	return out


func _items() -> Image:
	var items: Image = ArtSheets.image(ArtSheets.sheet("items"))
	items.convert(Image.FORMAT_RGBA8)
	return items
