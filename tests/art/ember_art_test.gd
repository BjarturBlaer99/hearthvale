extends GdUnitTestSuite
## Ember Ore's and the Ember tools' pictures (the lava cavern plan, step 2): five icons at the end
## of items.png (the ore, the bar, then the pickaxe, the hoe and the can), the rock of Ember Ore
## at the end of rocks.png, and eighteen frames at the end of held_tools.png (the hoe, the
## pickaxe and the can in his hands). The ore, the bar and the rock are PixelLab's (E1 in
## art/pixellab/prompts.md); the tools are the plain ones with their grey iron in the ember
## metal's colours, as the copper and iron ones are: the same shape, their wood and outline
## unchanged. All in the master palette.

const ArtSheets: GDScript = preload("res://tests/support/art_sheets.gd")

const ICON: int = 16
const ICONS: Array[String] = ["ember_ore", "ember_bar", "ember_pickaxe", "ember_hoe", "ember_watering_can"]
const TOOLS: Dictionary = {&"ember_pickaxe": "pickaxe", &"ember_hoe": "hoe", &"ember_watering_can": "watering_can"}


func test_the_icons_are_the_five_after_the_shield_in_their_order() -> void:
	var frames: Array = ArtSheets.frames("items")
	var first: int = frames.find("wooden_shield") + 1
	# (The wasteland pivot's N4 added six icons after them.)
	assert_array(frames.slice(first, first + ICONS.size())).is_equal(ICONS)
	for index: int in ICONS.size():
		assert_int(int(ItemIcons.FRAMES[StringName(ICONS[index])])).is_equal(first + index)


func test_the_rock_is_the_last_after_the_great_boulder() -> void:
	var frames: Array = ArtSheets.frames("rocks")
	assert_str(str(frames.back())).is_equal("ember_ore")
	assert_str(str(frames[frames.size() - 2])).is_equal("great_boulder")
	assert_int(int(Rock.FRAMES[&"ember_ore"])).is_equal(frames.size() - 1)


## The Ember tools' eighteen frames were the sheet's last until the wasteland pivot's N6 laid
## the shovel's six after them.
func _first_held(names: Array[String]) -> int:
	return names.find("ember_hoe_down_raise")


func test_the_held_frames_are_the_last_eighteen_in_their_order() -> void:
	var names: Array[String] = HeldTools.frame_names()
	var expected: Array = []
	for tool: String in ["hoe", "pickaxe", "watering_can"]:
		var poses: Array = ["pour", "dip"] if tool == "watering_can" else ["raise", "strike"]
		for facing: String in HeldTools.FACINGS:
			for pose: String in poses:
				expected.append("ember_%s_%s_%s" % [tool, facing, pose])
	assert_array(names.slice(_first_held(names), _first_held(names) + 18)).is_equal(expected)
	assert_array(names.slice(_first_held(names) + 18)).override_failure_message("then the shovel's six (N6)").is_equal(
			["shovel_down_raise", "shovel_down_strike", "shovel_up_raise", "shovel_up_strike", "shovel_side_raise", "shovel_side_strike"])
	assert_array(ArtSheets.frames("held_tools")).is_equal(names)
	for item: StringName in TOOLS:
		assert_bool(HeldTools.has_item(item)).is_true()
		assert_int(HeldTools.frame_of(item, "side", ToolStroke.POUR if item == &"ember_watering_can" else ToolStroke.RAISE)) \
				.is_equal(names.find("ember_%s_side_%s" % [TOOLS[item], "pour" if item == &"ember_watering_can" else "raise"]))


func test_the_pictures_are_in_the_master_palette() -> void:
	var master: Dictionary = _palette("res://art/palettes/hearthvale.gpl")
	var items: Image = _sheet("items")
	for icon: String in ICONS:
		_assert_in(items, Rect2i(int(ItemIcons.FRAMES[StringName(icon)]) * ICON, 0, ICON, ICON), master, icon, 20)
	_assert_in(_sheet("rocks"), Rect2i(int(Rock.FRAMES[&"ember_ore"]) * ICON, 0, ICON, ICON), master, "the rock", 60)
	var held: Image = _sheet("held_tools")
	var names: Array[String] = HeldTools.frame_names()
	for index: int in range(_first_held(names), _first_held(names) + 18):
		_assert_in(held, Rect2i(index * HeldTools.SIZE.x, 0, HeldTools.SIZE.x, HeldTools.SIZE.y), master, names[index], 10)


func test_the_tools_are_the_plain_ones_with_their_iron_in_the_ember_metal() -> void:
	var items: Image = _sheet("items")
	for item: StringName in TOOLS:
		_assert_recoloured(items, int(ItemIcons.FRAMES[StringName(TOOLS[item])]) * ICON, int(ItemIcons.FRAMES[item]) * ICON, Vector2i(ICON, ICON), String(item), 5)
	var held: Image = _sheet("held_tools")
	var names: Array[String] = HeldTools.frame_names()
	for index: int in range(_first_held(names), _first_held(names) + 18):
		var plain: int = names.find(names[index].trim_prefix("ember_"))
		_assert_recoloured(held, plain * HeldTools.SIZE.x, index * HeldTools.SIZE.x, HeldTools.SIZE, names[index], 2)


func _assert_recoloured(image: Image, plain: int, tier: int, size: Vector2i, what: String, least: int) -> void:
	var changed: int = 0
	for y: int in size.y:
		for x: int in size.x:
			var was: Color = image.get_pixel(plain + x, y)
			var now: Color = image.get_pixel(tier + x, y)
			assert_bool(now.a > 0.5).override_failure_message("%s (%d, %d) has the plain one's shape" % [what, x, y]).is_equal(was.a > 0.5)
			if was.a <= 0.5 or now.is_equal_approx(was):
				continue
			changed += 1
			assert_float(was.s).override_failure_message("%s (%d, %d): only the plain one's iron changes (a warm grey since the dust look)" % [what, x, y]).is_less(0.5)
			assert_float(now.r).override_failure_message("%s (%d, %d): the ember metal is red to orange" % [what, x, y]).is_greater(now.b)
	assert_int(changed).override_failure_message("%s: its iron is in the ember metal" % what).is_greater(least)


func _assert_in(image: Image, rect: Rect2i, allowed: Dictionary, what: String, least: int) -> void:
	var painted: int = 0
	for y: int in rect.size.y:
		for x: int in rect.size.x:
			var colour: Color = image.get_pixel(rect.position.x + x, rect.position.y + y)
			if colour.a <= 0.0:
				continue
			painted += 1
			assert_float(colour.a).override_failure_message("%s (%d, %d) is opaque" % [what, x, y]).is_equal(1.0)
			assert_bool(allowed.has(colour.to_html(false))).override_failure_message("%s: %s is the palette's" % [what, colour.to_html(false)]).is_true()
	assert_int(painted).override_failure_message("%s shows" % what).is_greater(least)


## A palette's colours, as html.
func _palette(path: String) -> Dictionary:
	var out: Dictionary = {}
	for line: String in FileAccess.get_file_as_string(path).split("\n"):
		var parts: PackedStringArray = line.strip_edges().replace("\t", " ").split(" ", false)
		if parts.size() < 3 or not parts[0].is_valid_int():
			continue
		out[Color8(int(parts[0]), int(parts[1]), int(parts[2])).to_html(false)] = true
	return out


func _sheet(file: String) -> Image:
	var image: Image = ArtSheets.image(ArtSheets.sheet(file))
	image.convert(Image.FORMAT_RGBA8)
	return image
