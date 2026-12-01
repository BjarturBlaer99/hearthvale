extends GdUnitTestSuite
## The ground's edge sheet (the farm-look plan, phase A; PixelLab's since the PixelLab art plan's
## phase D, cut from the corner tiles of its two pro tilesets): pictures in the places EdgeAtlas
## names. A sheet edited or brought anew must keep to this: every fringe piece is the grass of its
## height with the few dark marks of its edge and lies along the sides it stands for, every bank
## piece is a dark rim, earth and foam along its sides, as deep as the water takes it to be (since
## the polish plan's step D: PixelLab's own bank in its four colours), and a cliff's face is a
## whole strip.

const SHEET: String = "res://world/tiles/ground_edges.png"
const T: int = GreyboxTiles.TILE_SIZE
## How far into a cell a corner piece may reach, and how far a bank may lie over the water.
const CORNER_REACH: int = 8
const BANK_REACH: int = 6
## How far the lava's rim may lie over the lava.
const RIM_REACH: int = 4
## The bank's colours (the polish plan's D1, cut again from PixelLab's own bank, D2): its dark rim
## against the land, two earth browns and the foam, on the master palette as it stands.
const BANK_COLOURS: Array[String] = ["702d1f", "a1572c", "7b5033", "efeada"]
## The most colours a fringe piece has: the grass's plain colour and grain, and its edge's marks.
const FRINGE_COLOURS: int = 5


func test_the_sheet_is_the_size_edge_atlas_lays_out() -> void:
	var sheet: Image = _sheet()
	assert_that(sheet.get_size()).is_equal(EdgeAtlas.SIZE)
	for sides: int in range(1, 16):
		assert_bool(Rect2(Vector2.ZERO, Vector2(EdgeAtlas.SIZE)).encloses(EdgeAtlas.fringe(sides, EdgeAtlas.HEIGHTS - 1))).is_true()
		assert_bool(Rect2(Vector2.ZERO, Vector2(EdgeAtlas.SIZE)).encloses(EdgeAtlas.bank(sides))).is_true()
	assert_that(EdgeAtlas.fringe(1, 0)).override_failure_message("north alone is the first piece").is_equal(Rect2(0, 0, T, T))
	assert_that(EdgeAtlas.fringe(15, 2)).is_equal(Rect2(14 * T, 2 * T, T, T))
	assert_that(EdgeAtlas.fringe_corner(0, 0)).override_failure_message("the corners follow the sides").is_equal(Rect2(15 * T, 0, T, T))
	assert_that(EdgeAtlas.bank_corner(3)).is_equal(Rect2(18 * T, EdgeAtlas.BANK_ROW * T, T, T))
	# A drop shows the foot of the face: its lowest rows.
	var low: Rect2 = EdgeAtlas.face(false, 4)
	assert_that(low.size).is_equal(Vector2(T, 4))
	assert_float(low.end.y).is_equal(float(EdgeAtlas.FACE_ROW * T + EdgeAtlas.FACE_ROWS))
	assert_that(EdgeAtlas.face(false, 99).size).override_failure_message("never more than the strip").is_equal(Vector2(T, EdgeAtlas.FACE_ROWS))
	assert_float(EdgeAtlas.face(true, 8).position.x).override_failure_message("cut stone stands beside earth").is_equal(float(T))


func test_every_fringe_piece_is_the_grass_of_its_height_along_its_sides() -> void:
	var sheet: Image = _sheet()
	for height: int in EdgeAtlas.HEIGHTS:
		var grass: Color = GreyboxTiles.GROUND_COLORS[height]
		for sides: int in range(1, 16):
			var at: Vector2i = Vector2i(EdgeAtlas.fringe(sides, height).position)
			var counts: Dictionary = _counts(sheet, at)
			assert_int(counts.size()).override_failure_message("height %d, sides %d: the grass and its marks, no more" % [height, sides]).is_between(1, FRINGE_COLOURS)
			# (A lane's thin fringe is more mark than grass, so it need not be the commonest.)
			assert_bool(counts.has(grass.to_html(false))).override_failure_message("height %d, sides %d: the grass of its tile" % [height, sides]).is_true()
			for side: Vector2i in EdgeAtlas.SIDES:
				var named: bool = sides & int(EdgeAtlas.SIDES[side]) != 0
				assert_bool(_painted_at(sheet, at + _middle_of(side))).override_failure_message("height %d, sides %d: side %s" % [height, sides, side]).is_equal(named)
		for corner: int in EdgeAtlas.CORNERS.size():
			var at: Vector2i = Vector2i(EdgeAtlas.fringe_corner(corner, height).position)
			assert_int(_painted_outside_corner(sheet, at, corner)).override_failure_message("height %d: corner %d keeps to its corner" % [height, corner]).is_equal(0)
			assert_bool(_painted_at(sheet, at + _corner_pixel(corner))).override_failure_message("height %d: corner %d is painted" % [height, corner]).is_true()


func test_every_bank_piece_is_earth_and_foam_along_its_sides() -> void:
	var sheet: Image = _sheet()
	var palette: Dictionary = _master_palette()
	for colour: String in BANK_COLOURS:
		assert_bool(palette.has(colour)).override_failure_message("%s is the master palette's" % colour).is_true()
	for sides: int in range(1, 16):
		var at: Vector2i = Vector2i(EdgeAtlas.bank(sides).position)
		var counts: Dictionary = _counts(sheet, at)
		assert_int(counts.size()).override_failure_message("sides %d: D2's colours, no more" % sides).is_between(2, BANK_COLOURS.size())
		for colour: String in counts:
			assert_bool(BANK_COLOURS.has(colour)).override_failure_message("sides %d: %s is a colour of the bank" % [sides, colour]).is_true()
		for y: int in T:
			for x: int in T:
				var depth: int = T
				var past: int = T
				for side: Vector2i in EdgeAtlas.SIDES:
					if sides & int(EdgeAtlas.SIDES[side]):
						var here: int = _depth_from(side, Vector2i(x, y))
						depth = mini(depth, here)
						past = mini(past, here - int(_bank_depth(side)))
				var pixel: Color = sheet.get_pixel(at.x + x, at.y + y)
				if depth == 0:
					assert_str(pixel.to_html(false) if pixel.a > 0.0 else "clear").override_failure_message("sides %d: (%d, %d) is the bank's dark rim" % [sides, x, y]).is_equal(BANK_COLOURS[0])
				elif depth >= BANK_REACH or past > 2:
					assert_bool(pixel.a > 0.0).override_failure_message("sides %d: (%d, %d) is open water" % [sides, x, y]).is_false()
	# Each side's earth is as deep as the water's surface takes it to be, all along it.
	for side: Vector2i in EdgeAtlas.SIDES:
		var at: Vector2i = Vector2i(EdgeAtlas.bank(int(EdgeAtlas.SIDES[side])).position)
		for along: int in T:
			var earth: int = 0
			for depth: int in T:
				var pixel: Color = sheet.get_pixelv(at + _pixel_at(side, depth, along))
				if pixel.a <= 0.0 or pixel.to_html(false) == BANK_COLOURS[3]:
					break
				earth += 1
			assert_int(earth).override_failure_message("side %s, %d along: its earth" % [side, along]).is_equal(int(_bank_depth(side)))
	for corner: int in EdgeAtlas.CORNERS.size():
		var at: Vector2i = Vector2i(EdgeAtlas.bank_corner(corner).position)
		assert_int(_painted_outside_corner(sheet, at, corner)).is_equal(0)
		assert_bool(_painted_at(sheet, at + _corner_pixel(corner))).is_true()
		for colour: String in _counts(sheet, at):
			assert_bool(BANK_COLOURS.has(colour)).override_failure_message("corner %d: %s is a colour of the bank" % [corner, colour]).is_true()
	# The water's foam laps on from where the bank's picture ends.
	assert_float(WaterSurface.BANK).is_between(3.0, float(BANK_REACH))
	assert_float(WaterSurface.BANK_SIDE).is_less_equal(WaterSurface.BANK)
	assert_float(WaterSurface.BANK_SOUTH).is_less_equal(WaterSurface.BANK_SIDE)


## The lava's rim (the lava cavern plan, step 1): cut from PixelLab's lava tileset, dark rock
## against the land with a glowing line toward the lava, on the master palette, along the sides
## it stands for and never deeper than RIM_REACH; its corners keep to their corner.
func test_every_rim_piece_is_dark_rock_and_a_glowing_edge_along_its_sides() -> void:
	var sheet: Image = _sheet()
	var palette: Dictionary = _master_palette()
	assert_that(EdgeAtlas.rim(1)).is_equal(Rect2(0, EdgeAtlas.RIM_ROW * T, T, T))
	assert_that(EdgeAtlas.rim_corner(3)).is_equal(Rect2(18 * T, EdgeAtlas.RIM_ROW * T, T, T))
	for sides: int in range(1, 16):
		var at: Vector2i = Vector2i(EdgeAtlas.rim(sides).position)
		var glowing: int = 0
		for colour: String in _counts(sheet, at):
			assert_bool(palette.has(colour)).override_failure_message("sides %d: %s is the master palette's" % [sides, colour]).is_true()
			var c: Color = Color(colour)
			if c.r > 0.35 and c.r > c.g * 2.0:
				glowing += 1
		assert_int(glowing).override_failure_message("sides %d: a glowing line" % sides).is_greater(0)
		for y: int in T:
			for x: int in T:
				var depth: int = T
				for side: Vector2i in EdgeAtlas.SIDES:
					if sides & int(EdgeAtlas.SIDES[side]):
						depth = mini(depth, _depth_from(side, Vector2i(x, y)))
				var painted: bool = _painted_at(sheet, at + Vector2i(x, y))
				if depth == 0:
					assert_bool(painted).override_failure_message("sides %d: (%d, %d) is the rim" % [sides, x, y]).is_true()
				elif depth >= RIM_REACH:
					assert_bool(painted).override_failure_message("sides %d: (%d, %d) is open lava" % [sides, x, y]).is_false()
		for side: Vector2i in EdgeAtlas.SIDES:
			assert_bool(_painted_at(sheet, at + _middle_of(side))).override_failure_message("sides %d: side %s" % [sides, side]).is_equal(sides & int(EdgeAtlas.SIDES[side]) != 0)
	for corner: int in EdgeAtlas.CORNERS.size():
		var at: Vector2i = Vector2i(EdgeAtlas.rim_corner(corner).position)
		assert_int(_painted_outside_corner(sheet, at, corner)).is_equal(0)
		assert_bool(_painted_at(sheet, at + _corner_pixel(corner))).is_true()
		for colour: String in _counts(sheet, at):
			assert_bool(palette.has(colour)).is_true()


## How deep the bank lies on `side` of a water cell (the side the land is on).
func _bank_depth(side: Vector2i) -> float:
	match side:
		Vector2i.UP:
			return WaterSurface.BANK
		Vector2i.DOWN:
			return WaterSurface.BANK_SOUTH
	return WaterSurface.BANK_SIDE


## The pixel of a cell `depth` in from its `side`, `along` it.
func _pixel_at(side: Vector2i, depth: int, along: int) -> Vector2i:
	match side:
		Vector2i.UP:
			return Vector2i(along, depth)
		Vector2i.DOWN:
			return Vector2i(along, T - 1 - depth)
		Vector2i.LEFT:
			return Vector2i(depth, along)
	return Vector2i(T - 1 - depth, along)


func _master_palette() -> Dictionary:
	var palette: Dictionary = {}
	for line: String in FileAccess.get_file_as_string("res://art/palettes/hearthvale.gpl").split("
"):
		var parts: PackedStringArray = line.strip_edges().replace("	", " ").split(" ", false)
		if parts.size() >= 3 and parts[0].is_valid_int():
			palette[Color8(int(parts[0]), int(parts[1]), int(parts[2])).to_html(false)] = true
	return palette


func test_a_cliffs_face_is_a_whole_strip_in_earth_and_in_stone() -> void:
	var sheet: Image = _sheet()
	var differ: int = 0
	for y: int in EdgeAtlas.FACE_ROWS:
		for x: int in T:
			var earth: Color = sheet.get_pixelv(Vector2i(EdgeAtlas.face(false, EdgeAtlas.FACE_ROWS).position) + Vector2i(x, y))
			var stone: Color = sheet.get_pixelv(Vector2i(EdgeAtlas.face(true, EdgeAtlas.FACE_ROWS).position) + Vector2i(x, y))
			assert_float(earth.a).override_failure_message("earth (%d, %d)" % [x, y]).is_equal(1.0)
			assert_float(stone.a).override_failure_message("stone (%d, %d)" % [x, y]).is_equal(1.0)
			differ += 0 if earth == stone else 1
	assert_int(differ).override_failure_message("cut stone is not earth").is_greater(T * EdgeAtlas.FACE_ROWS / 2)


func _sheet() -> Image:
	return Image.load_from_file(ProjectSettings.globalize_path(SHEET))


func _counts(image: Image, at: Vector2i) -> Dictionary:
	var counts: Dictionary = {}
	for y: int in T:
		for x: int in T:
			var pixel: Color = image.get_pixel(at.x + x, at.y + y)
			if pixel.a > 0.0:
				counts[pixel.to_html(false)] = int(counts.get(pixel.to_html(false), 0)) + 1
	return counts


func _painted_at(image: Image, at: Vector2i) -> bool:
	return image.get_pixelv(at).a > 0.0


## The middle of a cell's outer row on `side`.
func _middle_of(side: Vector2i) -> Vector2i:
	return Vector2i(8, 8) + side * 8 - Vector2i(maxi(side.x, 0), maxi(side.y, 0))


func _corner_pixel(corner: int) -> Vector2i:
	var way: Vector2i = EdgeAtlas.CORNERS[corner]
	return Vector2i(T - 1 if way.x > 0 else 0, T - 1 if way.y > 0 else 0)


## How many pixels of the piece at `at` are painted further than CORNER_REACH from `corner`.
func _painted_outside_corner(image: Image, at: Vector2i, corner: int) -> int:
	var from: Vector2i = _corner_pixel(corner)
	var count: int = 0
	for y: int in T:
		for x: int in T:
			if image.get_pixel(at.x + x, at.y + y).a > 0.0 and maxi(absi(x - from.x), absi(y - from.y)) >= CORNER_REACH:
				count += 1
	return count


## How far the pixel `at` of a cell lies in from its `side`.
func _depth_from(side: Vector2i, at: Vector2i) -> int:
	match side:
		Vector2i.UP:
			return at.y
		Vector2i.DOWN:
			return T - 1 - at.y
		Vector2i.LEFT:
			return at.x
	return T - 1 - at.x
