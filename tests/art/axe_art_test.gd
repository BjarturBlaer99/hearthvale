extends GdUnitTestSuite
## The axe's pictures (icons, an axe and the item bar, step A1): three icons at the end of
## items.png and eighteen frames at the end of held_tools.png. The icons are PixelLab's since the
## PixelLab art plan's phase C (2026-11-28): the plain axe drawn in the master palette, the copper
## and iron axes the plain one with its iron in the metals' colours (the same shape, its wood and
## outline unchanged), as the pickaxes, hoes and cans are. The held frames are PixelLab's since its
## phase F (2026-11-28): the axe held up (drawn by PixelLab) or the icon's axe turned, laid at the
## hero's hands, in the master palette; the copper and iron ones the plain one with its grey iron
## in the metals' colours, as the icons are.

const ArtSheets: GDScript = preload("res://tests/support/art_sheets.gd")

const ICON: int = 16
const AXES: Array[StringName] = [&"axe", &"copper_axe", &"iron_axe"]
const POSES: Array[String] = ["down_raise", "down_strike", "up_raise", "up_strike", "side_raise", "side_strike"]


func test_the_icons_are_the_three_after_the_cow_in_their_order() -> void:
	# The Wooden Shield's icon came after them (attacks-shield-bow plan, step C).
	var frames: Array = ArtSheets.frames("items")
	var first: int = frames.find("cow") + 1
	assert_array(frames.slice(first, first + 3)).is_equal(["axe", "copper_axe", "iron_axe"])
	for index: int in AXES.size():
		assert_int(int(ItemIcons.FRAMES[AXES[index]])).is_equal(first + index)


func test_the_held_frames_are_the_eighteen_after_the_iron_tools_in_their_order() -> void:
	# The Ember tools' eighteen came after them (the lava cavern plan, step 2: ember_art_test).
	var names: Array[String] = HeldTools.frame_names()
	var expected: Array = []
	for axe: StringName in AXES:
		for pose: String in POSES:
			expected.append("%s_%s" % [axe, pose])
	var first: int = names.find("iron_watering_can_side_dip") + 1
	assert_array(names.slice(first, first + 18)).is_equal(expected)
	for axe: StringName in AXES:
		assert_bool(HeldTools.has_item(axe)).is_true()
		for facing: String in HeldTools.FACINGS:
			for pose: StringName in [ToolStroke.RAISE, ToolStroke.STRIKE]:
				assert_int(HeldTools.frame_of(axe, facing, pose)).is_equal(names.find("%s_%s_%s" % [axe, facing, pose]))


func test_the_icons_are_drawn_in_the_master_palette() -> void:
	var items: Image = _sheet("items")
	var master: Dictionary = _palette("res://art/palettes/hearthvale.gpl")
	for axe: StringName in AXES:
		_assert_in(items, Rect2i(int(ItemIcons.FRAMES[axe]) * ICON, 0, ICON, ICON), master, "%s's icon" % axe)


func test_the_copper_and_iron_icons_are_the_plain_one_with_its_iron_recoloured() -> void:
	var items: Image = _sheet("items")
	var plain: Rect2i = Rect2i(int(ItemIcons.FRAMES[&"axe"]) * ICON, 0, ICON, ICON)
	for metal: StringName in [&"copper_axe", &"iron_axe"]:
		var at: int = int(ItemIcons.FRAMES[metal]) * ICON
		var changed: int = 0
		for y: int in ICON:
			for x: int in ICON:
				var was: Color = items.get_pixel(plain.position.x + x, y)
				var now: Color = items.get_pixel(at + x, y)
				assert_bool(now.a > 0.5).override_failure_message("%s (%d, %d) has the plain one's shape" % [metal, x, y]).is_equal(was.a > 0.5)
				if was.a <= 0.5 or now.is_equal_approx(was):
					continue
				changed += 1
				assert_float(was.s).override_failure_message("%s (%d, %d): only the plain one's iron changes (a warm grey since the dust look)" % [metal, x, y]).is_less(0.5)
		assert_int(changed).override_failure_message("%s's blade is in its metal" % metal).is_greater(5)


func test_every_held_axe_is_drawn_in_the_master_palette() -> void:
	var held: Image = _sheet("held_tools")
	var master: Dictionary = _palette("res://art/palettes/hearthvale.gpl")
	var names: Array[String] = HeldTools.frame_names()
	for axe: StringName in AXES:
		for pose: String in POSES:
			var frame: int = names.find("%s_%s" % [axe, pose])
			_assert_in(held, Rect2i(frame * HeldTools.SIZE.x, 0, HeldTools.SIZE.x, HeldTools.SIZE.y), master, "%s %s" % [axe, pose])


func test_the_copper_and_iron_held_axes_are_the_plain_one_with_its_iron_recoloured() -> void:
	var held: Image = _sheet("held_tools")
	var names: Array[String] = HeldTools.frame_names()
	for metal: StringName in [&"copper_axe", &"iron_axe"]:
		for pose: String in POSES:
			var plain: int = names.find("axe_%s" % pose) * HeldTools.SIZE.x
			var tier: int = names.find("%s_%s" % [metal, pose]) * HeldTools.SIZE.x
			var changed: int = 0
			for y: int in HeldTools.SIZE.y:
				for x: int in HeldTools.SIZE.x:
					var was: Color = held.get_pixel(plain + x, y)
					var now: Color = held.get_pixel(tier + x, y)
					assert_bool(now.a > 0.5).override_failure_message("%s %s (%d, %d) has the plain one's shape" % [metal, pose, x, y]).is_equal(was.a > 0.5)
					if was.a <= 0.5 or now.is_equal_approx(was):
						continue
					changed += 1
					assert_float(was.s).override_failure_message("%s %s (%d, %d): only the plain one's iron changes (a warm grey since the dust look)" % [metal, pose, x, y]).is_less(0.5)
			assert_int(changed).override_failure_message("%s %s: its blade is in its metal" % [metal, pose]).is_greater(2)


func _assert_in(image: Image, rect: Rect2i, allowed: Dictionary, what: String) -> void:
	for y: int in rect.size.y:
		for x: int in rect.size.x:
			var colour: Color = image.get_pixel(rect.position.x + x, rect.position.y + y)
			if colour.a <= 0.0:
				continue
			assert_float(colour.a).override_failure_message("%s (%d, %d) is opaque" % [what, x, y]).is_equal(1.0)
			assert_bool(allowed.has(colour.to_html(false))).override_failure_message("%s: %s is the palette's or its pickaxe's" % [what, colour.to_html(false)]).is_true()
	assert_int(_painted(image, rect)).override_failure_message("%s shows" % what).is_greater(20)


func _painted(image: Image, rect: Rect2i) -> int:
	var count: int = 0
	for y: int in rect.size.y:
		for x: int in rect.size.x:
			if image.get_pixel(rect.position.x + x, rect.position.y + y).a > 0.0:
				count += 1
	return count


## A palette's colours, as html.
func _palette(path: String) -> Dictionary:
	var out: Dictionary = {}
	var text: String = FileAccess.get_file_as_string(path)
	for line: String in text.split("\n"):
		var parts: PackedStringArray = line.strip_edges().replace("\t", " ").split(" ", false)
		if parts.size() < 3 or not parts[0].is_valid_int():
			continue
		out[Color8(int(parts[0]), int(parts[1]), int(parts[2])).to_html(false)] = true
	return out


func _sheet(file: String) -> Image:
	var image: Image = ArtSheets.image(ArtSheets.sheet(file))
	image.convert(Image.FORMAT_RGBA8)
	return image


