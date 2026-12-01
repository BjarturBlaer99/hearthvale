extends GdUnitTestSuite
## The HUD in the world's colours (the polish plan's D6, the user's "Approve as recommended"):
## the boxes' frame and the clock's dial (ui/art/ui_parts.png) and the HUD's colours in code are
## brightened by the vibrant plan's change, as the world was. The colours in code match the art,
## as the other colours in code are held: the frame's golds are the picture's own, and the
## hearts, the energy bar and the item bar's slots are colours of the master palette.

const UI_SHEET: String = "res://ui/art/ui_parts.png"


func test_the_golds_in_code_are_the_frames_own() -> void:
	var sheet: Dictionary = _colours_of(UI_SHEET)
	for named: Array in [["PanelFrame.GOLD", PanelFrame.GOLD], ["PanelFrame.GOLD_LIGHT", PanelFrame.GOLD_LIGHT],
			["EnergyBar.FRAME", EnergyBar.FRAME], ["ItemBar.LIT_EDGE", ItemBar.LIT_EDGE], ["ItemBar.MORE", ItemBar.MORE]]:
		assert_bool(sheet.has((named[1] as Color).to_html(false))).override_failure_message("%s (%s) is a colour of ui_parts.png" % [named[0], (named[1] as Color).to_html(false)]).is_true()
	assert_that(PanelFrame.RULE).override_failure_message("the rule is the gold, see-through").is_equal(Color(PanelFrame.GOLD, PanelFrame.RULE.a))
	# The frame's gold from before the vibrant plan is gone from it, and from the code.
	assert_bool(sheet.has("dda121")).override_failure_message("the frame is brightened").is_false()
	assert_str(PanelFrame.GOLD.to_html(false)).is_not_equal("dda121")


func test_the_hearts_the_energy_bar_and_the_slots_are_the_master_palettes() -> void:
	var palette: Dictionary = _palette()
	var colours: Array = [
		["HeartsBar.FULL", HeartsBar.FULL], ["HeartsBar.SHINE", HeartsBar.SHINE], ["HeartsBar.EMPTY", HeartsBar.EMPTY],
		["HeartsBar.OUTLINE", HeartsBar.OUTLINE], ["HeartsBar.PIECE", HeartsBar.PIECE], ["HeartsBar.PIECE_EMPTY", HeartsBar.PIECE_EMPTY],
		["EnergyBar.FULL_COLOR", EnergyBar.FULL_COLOR], ["EnergyBar.MID_COLOR", EnergyBar.MID_COLOR],
		["EnergyBar.LOW_COLOR", EnergyBar.LOW_COLOR], ["EnergyBar.BACK", EnergyBar.BACK],
		["ItemBar.BACK", ItemBar.BACK], ["ItemBar.EDGE", ItemBar.EDGE], ["ItemBar.LIT_BACK", ItemBar.LIT_BACK],
	]
	for mark: String in EnergyBar.BOLT_COLORS:
		colours.append(["EnergyBar.BOLT_COLORS[%s]" % mark, EnergyBar.BOLT_COLORS[mark]])
	for named: Array in colours:
		var html: String = (named[1] as Color).to_html(false)
		assert_bool(palette.has(html)).override_failure_message("%s (%s) is a colour of the master palette" % [named[0], html]).is_true()


func _colours_of(path: String) -> Dictionary:
	var image: Image = (load(path) as Texture2D).get_image()
	image.convert(Image.FORMAT_RGBA8)
	var out: Dictionary = {}
	for y: int in image.get_height():
		for x: int in image.get_width():
			var pixel: Color = image.get_pixel(x, y)
			if pixel.a > 0.0:
				out[pixel.to_html(false)] = true
	return out


func _palette() -> Dictionary:
	var out: Dictionary = {}
	for line: String in FileAccess.get_file_as_string("res://art/palettes/hearthvale.gpl").split("\n"):
		var parts: PackedStringArray = line.strip_edges().replace("\t", " ").split(" ", false)
		if parts.size() >= 3 and parts[0].is_valid_int():
			out[Color8(int(parts[0]), int(parts[1]), int(parts[2])).to_html(false)] = true
	return out
