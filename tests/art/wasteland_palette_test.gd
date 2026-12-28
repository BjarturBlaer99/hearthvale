extends GdUnitTestSuite
## The dust look (the wasteland pivot's N2, 2026-12-16; docs/progress/N2-plan.md): look B of N1's
## stills put into the game, a working choice until the user says otherwise. What it must keep to,
## so a picture brought later doesn't undo it: the master palette's blocks in their order, the
## ground dry and warm at every height, the road greyer than the ground, the water low and murky,
## what grows still green (the tended field is the one rich thing on the screen), the hero still
## a grey cat in a blue cape, and the HUD's own colours kept as they were.

const PALETTE: String = "res://art/palettes/hearthvale.gpl"
const ATLAS: String = "res://world/tiles/greybox_tiles.png"
const T: int = GreyboxTiles.TILE_SIZE
## The blocks of the palette in order, by the first word of the comment line that begins each,
## and how many colours each holds. The first six are the colours remapped as one by N2.
const BLOCKS: Array = [
	["PixelLab", 48], ["phase B", 24], ["phase C", 32], ["phase D", 32], ["phase E", 32],
	["cat hero", 7], ["lava", 12], ["wasteland", 62], ["ruins", 1], ["scavenge", 6], ["creatures", 9], ["camp", 2], ["old city", 15], ["hud", 11],
]
## What the HUD draws in code (the hearts, the energy bar, the item bar's slots) kept its colours
## through the remap: they stand under "# hud:" as they were before it.
const HUD_KEPT: Array[String] = ["54c93c", "fee6b2", "ef300e", "444453", "162929", "fef0b9", "fd8451", "80615a", "a4a797", "575030", "cbcfba"]


func test_the_palette_keeps_its_blocks_and_adds_two() -> void:
	var blocks: Array = _blocks()
	assert_int(blocks.size()).override_failure_message("the palette's blocks").is_equal(BLOCKS.size())
	var seen: Dictionary = {}
	for i: int in BLOCKS.size():
		var block: Dictionary = blocks[i]
		assert_bool(str(block["head"]).contains(str(BLOCKS[i][0]))).override_failure_message("block %d is %s: %s" % [i, BLOCKS[i][0], block["head"]]).is_true()
		assert_int((block["colours"] as Array).size()).override_failure_message("%s: its colours" % BLOCKS[i][0]).is_equal(int(BLOCKS[i][1]))
		for hex: String in block["colours"]:
			assert_bool(seen.has(hex)).override_failure_message("%s stands once" % hex).is_false()
			seen[hex] = true
	assert_int(seen.size()).is_equal(293)
	var kept: Array = blocks[BLOCKS.size() - 1]["colours"]
	assert_int(kept.size()).is_equal(HUD_KEPT.size())
	for hex: String in HUD_KEPT:
		assert_bool(kept.has(hex)).override_failure_message("%s, the HUD's, is kept as it was" % hex).is_true()


func test_the_remapped_colours_are_dustier_than_a_vivid_palette() -> void:
	# The first 187 colours were remapped as one: none of them is as rich as the vibrant palette's
	# richest were, and on the whole they are pale and warm.
	var blocks: Array = _blocks()
	var rich: int = 0
	var total: int = 0
	var warmth: float = 0.0
	for i: int in 7:
		for hex: String in blocks[i]["colours"]:
			var colour: Color = Color.html(hex)
			total += 1
			rich += 1 if colour.s > 0.85 and colour.v > 0.5 else 0
			warmth += colour.r - colour.b
	assert_int(total).is_equal(187)
	assert_int(rich).override_failure_message("few colours are vivid: %d of %d" % [rich, total]).is_less(12)
	assert_float(warmth / total).override_failure_message("warm on the whole").is_greater(0.05)


func test_the_ground_is_dry_and_warm_at_every_height() -> void:
	var atlas: Image = _atlas()
	for height: int in GreyboxTiles.GROUND_COLORS.size():
		var ground: Color = GreyboxTiles.GROUND_COLORS[height]
		assert_bool(ground.r > ground.g and ground.g > ground.b).override_failure_message("height %d is earth, not grass: %s" % [height, ground.to_html(false)]).is_true()
		assert_float(ground.s).override_failure_message("height %d is dusty, not vivid" % height).is_less(0.55)
		assert_str(_plain(atlas, Vector2i(height, 0)).to_html(false)).override_failure_message("height %d: the tile's plain colour" % height).is_equal(ground.to_html(false))
	# The old road is greyer and darker than the ground it crosses, so it still reads as the way.
	var road: Color = _plain(atlas, Vector2i(0, 2))
	var earth: Color = GreyboxTiles.GROUND_COLORS[0]
	assert_str(road.to_html(false)).is_equal(GreyboxTiles.PATH_COLOR.to_html(false))
	assert_float(road.s).override_failure_message("the road is greyer than the ground").is_less(earth.s)
	assert_float(road.get_luminance()).override_failure_message("and darker").is_less(earth.get_luminance() - 0.1)


func test_the_water_is_low_and_murky_and_still_moves() -> void:
	var atlas: Image = _atlas()
	var frames: Array[Image] = []
	for frame: int in 4:
		var water: Color = _plain(atlas, Vector2i(frame, 11))
		assert_float(water.s).override_failure_message("frame %d: murky, not blue: %s" % [frame, water.to_html(false)]).is_less(0.3)
		assert_bool(water.g >= water.b).override_failure_message("frame %d: grey-green" % frame).is_true()
		frames.append(atlas.get_region(Rect2i(frame * T, 11 * T, T, T)))
	var moving: bool = false
	for frame: int in range(1, 4):
		moving = moving or frames[frame].get_data() != frames[0].get_data()
	assert_bool(moving).override_failure_message("the water's frames differ: it moves").is_true()


func test_what_grows_is_still_green() -> void:
	# The tended field is the one rich green thing on the screen: the crops and the trees a
	# sapling grows into were remapped gently and kept their greens.
	for path: String in ["res://gameplay/art/crops.png", "res://world/tiles/scenery.png"]:
		var sheet: Image = Image.load_from_file(ProjectSettings.globalize_path(path))
		var green: int = 0
		var painted: int = 0
		for y: int in sheet.get_height():
			for x: int in sheet.get_width():
				var pixel: Color = sheet.get_pixel(x, y)
				if pixel.a < 1.0 or pixel == Color.WHITE:
					continue
				painted += 1
				green += 1 if pixel.g > pixel.r * 1.08 and pixel.g > pixel.b * 1.2 and pixel.s > 0.3 else 0
		assert_float(green / float(maxi(painted, 1))).override_failure_message("%s: green still (%d of %d)" % [path, green, painted]).is_greater(0.2)


func test_the_hero_is_still_a_grey_cat_in_a_blue_cape() -> void:
	# Standing: his grey fur from the front (the first row's first frame), and the blue of his cape
	# from behind (the second row's), both still there after the remap.
	var sheet: Image = Image.load_from_file(ProjectSettings.globalize_path("res://gameplay/player/player_sheet.png"))
	var frame: Vector2i = PlayerAnimator.FRAME_SIZE
	var grey: int = 0
	var blue: int = 0
	for y: int in frame.y:
		for x: int in frame.x:
			var front: Color = sheet.get_pixel(x, y)
			if front.a == 1.0 and front.s < 0.3 and front.v > 0.35:
				grey += 1
			var back: Color = sheet.get_pixel(x, frame.y + y)
			if back.a == 1.0 and back.b > back.r * 1.15 and back.b > back.g:
				blue += 1
	assert_int(grey).override_failure_message("grey fur: %d" % grey).is_greater(50)
	assert_int(blue).override_failure_message("a blue cape: %d" % blue).is_greater(20)


func _atlas() -> Image:
	return Image.load_from_file(ProjectSettings.globalize_path(ATLAS))


## The colour most of the tile at `at` is painted in.
func _plain(atlas: Image, at: Vector2i) -> Color:
	var counts: Dictionary = {}
	for y: int in T:
		for x: int in T:
			var hex: String = atlas.get_pixel(at.x * T + x, at.y * T + y).to_html(false)
			counts[hex] = int(counts.get(hex, 0)) + 1
	var best: String = ""
	for hex: String in counts:
		if best.is_empty() or int(counts[hex]) > int(counts[best]):
			best = hex
	return Color.html(best)


## The palette's blocks in order: [{ "head": the comment line that begins it, "colours": [hex] }].
## A block begins at the last comment line before its colours.
func _blocks() -> Array:
	var blocks: Array = []
	var head: String = ""
	var fresh: bool = false
	for line: String in FileAccess.get_file_as_string(PALETTE).split("\n"):
		line = line.strip_edges()
		if line.begins_with("#"):
			head = line
			fresh = true
			continue
		var parts: PackedStringArray = line.replace("\t", " ").split(" ", false)
		if parts.size() < 3 or not parts[0].is_valid_int():
			continue
		if fresh or blocks.is_empty():
			blocks.append({"head": head, "colours": []})
			fresh = false
		(blocks[blocks.size() - 1]["colours"] as Array).append("%02x%02x%02x" % [int(parts[0]), int(parts[1]), int(parts[2])])
	return blocks
