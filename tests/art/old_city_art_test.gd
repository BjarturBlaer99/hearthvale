extends GdUnitTestSuite
## The old city (step 1, 2026-12-28; docs/progress/old-city-plan.md): Hearthvale's houses, road,
## props and rooms redrawn as an old brick city's, each in the place of what it replaced, a working
## choice until the user says otherwise. What a later picture must keep to: a flat roof's nine
## pieces join into one parapet, the farm's own buildings keep their looks in copies no map uses,
## the road's cobbles are quiet, iron railings run on from cell to cell, a lamp's glass is where
## its light is, and a house's room is papered where the farm's are plaster.

const Steps := preload("res://tests/support/area_steps.gd")
const T: int = GreyboxTiles.TILE_SIZE
const CITY_ROOFS: Array[String] = ["roof", "roof_blue", "roof_thatch"]
const OUTDOORS: Array[StringName] = [&"village", &"homestead", &"south_field", &"north_fields", &"old_wood", &"willowmere", &"ploughlands"]

var _area: AreaController


func before_test() -> void:
	GameState.new_game()


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	GameState.new_game()


func test_a_flat_roofs_nine_pieces_join_into_one_parapet() -> void:
	# Where two pieces meet, what runs along the edge runs on: the parapet's lines at the front and
	# the back are the same rows in a corner and in the middle, and down each side the same columns.
	var atlas: Image = _atlas()
	for style: String in CITY_ROOFS:
		for part: String in ["_top", "_eave"]:
			for row: int in T:
				# At the front the coping, the wall below it and the cornice (its row of teeth, 14,
				# is on and off by turns); at the back the coping, before the side walls turn off it.
				if part == "_eave" and (row < 10 or row == 14):
					continue
				if part == "_top" and row > 1:
					continue
				var left: Color = _pixel(atlas, style + part + "_l", 15, row)
				var middle: Color = _pixel(atlas, style + part, 0, row)
				var end: Color = _pixel(atlas, style + part, 15, row)
				var right: Color = _pixel(atlas, style + part + "_r", 0, row)
				assert_float(_apart(left, middle)).override_failure_message("%s%s, row %d: the left corner runs on" % [style, part, row]).is_less(0.12)
				assert_float(_apart(end, right)).override_failure_message("%s%s, row %d: the right corner runs on" % [style, part, row]).is_less(0.12)
		for side: String in ["_l", "_r"]:
			var edge: int = 0 if side == "_l" else 15
			for step: int in 3:
				var column: int = edge + (step if side == "_l" else -step)
				var above: Color = _pixel(atlas, style + "_top" + side, column, 15)
				var middle: Color = _pixel(atlas, style + side, column, 0)
				var foot: Color = _pixel(atlas, style + side, column, 15)
				var below: Color = _pixel(atlas, style + "_eave" + side, column, 0)
				assert_float(_apart(above, middle)).override_failure_message("%s%s, column %d: the side wall runs down" % [style, side, column]).is_less(0.12)
				assert_float(_apart(foot, below)).override_failure_message("%s%s, column %d: the side wall runs to the front" % [style, side, column]).is_less(0.12)


func test_the_three_roofs_are_told_apart() -> void:
	var atlas: Image = _atlas()
	for a: int in CITY_ROOFS.size():
		for b: int in range(a + 1, CITY_ROOFS.size()):
			assert_float(_apart(_mean(atlas, CITY_ROOFS[a]), _mean(atlas, CITY_ROOFS[b]))).override_failure_message("%s and %s" % [CITY_ROOFS[a], CITY_ROOFS[b]]).is_greater(0.08)


func test_the_brick_is_brick_and_quiet() -> void:
	# A wall of it stands behind people: red, dusty, and no brick far from its neighbours.
	var atlas: Image = _atlas()
	var mean: Color = _mean(atlas, "wall_upper")
	assert_float(mean.r).override_failure_message("red over green").is_greater(mean.g + 0.10)
	assert_float(mean.g).override_failure_message("brick, not orange").is_less(mean.b + 0.14)
	assert_float(mean.s).override_failure_message("dusty").is_less(0.62)
	var spread: float = 0.0
	for y: int in range(4, 14):
		for x: int in T:
			spread += _apart(_pixel(atlas, "wall_upper", x, y), mean)
	assert_float(spread / (10 * T)).override_failure_message("quiet").is_less(0.16)
	# The farm's own wall is the pale stone it was.
	assert_float(_mean(atlas, "farm_wall").get_luminance()).is_greater(mean.get_luminance() + 0.2)


func test_the_farms_buildings_keep_their_looks_in_copies() -> void:
	# What he sets down on his land is laid of the farm's own tiles only: none of the village's
	# house tiles, which are an old city's now.
	assert_int(GreyboxTiles.FARM_ROOF_KINDS.size()).is_equal(18)
	var farms: Array[String] = GreyboxTiles.FARM_KINDS + GreyboxTiles.FARM_ROOF_KINDS + GreyboxTiles.BUILDING_KINDS \
		+ GreyboxTiles.SILO_KINDS + GreyboxTiles.ROOF_B_KINDS
	for id: StringName in DataRegistry.ids(&"buildings"):
		var building: Dictionary = DataRegistry.get_building(id)
		for big: bool in [false, true]:
			var look: Array = Buildings.look_of(building, big)
			for kind: String in _kinds(Buildings.tiles_of(look)):
				assert_bool(farms.has(kind)).override_failure_message("%s is laid of the farm's own: %s" % [id, kind]).is_true()
			for kind: String in _kinds(Buildings.decor_of(look)):
				assert_str(kind).override_failure_message("%s: its chimney" % id).is_equal(GreyboxTiles.FARM_CHIMNEY)
	# Each copy has a cell of its own, painted, and is a tile the game knows.
	var atlas: Image = _atlas()
	var seen: Dictionary = {}
	for kind: String in GreyboxTiles.FARM_KINDS + GreyboxTiles.FARM_ROOF_KINDS:
		var at: Vector2i = GreyboxTiles.coords(kind)
		assert_bool(GreyboxTiles.is_known_kind(kind)).override_failure_message(kind).is_true()
		assert_int(at.y).override_failure_message(kind).is_between(GreyboxTiles.ROW_FARM, GreyboxTiles.ROWS - 1)
		assert_bool(seen.has(at)).override_failure_message("%s has a cell of its own" % kind).is_false()
		seen[at] = true
		var painted: int = 0
		for y: int in T:
			for x: int in T:
				painted += 1 if _pixel(atlas, kind, x, y).a > 0.0 else 0
		assert_int(painted).override_failure_message("%s is painted" % kind).is_greater(40)
	# The clay is still clay and the slate still slate beside the city's flat roofs.
	var clay: Color = _mean(atlas, "roof_clay")
	assert_float(clay.r).override_failure_message("clay, brighter than the city's rusted sheet").is_greater(_mean(atlas, "roof").r + 0.15)
	assert_float(clay.r - clay.b).override_failure_message("clay").is_greater(0.25)
	var slate: Color = _mean(atlas, "roof_slate")
	assert_float(absf(slate.r - slate.b)).override_failure_message("slate").is_less(0.12)
	assert_str(GreyboxTiles.chimney_on("roof_clay_top_l")).is_equal(GreyboxTiles.FARM_CHIMNEY)
	assert_str(GreyboxTiles.chimney_on("roof_slate_eave")).is_equal(GreyboxTiles.FARM_CHIMNEY)


func test_no_map_is_laid_of_the_farms_copies() -> void:
	for id: StringName in OUTDOORS:
		var scene: Node = auto_free((load("res://world/areas/%s/%s.tscn" % [id, id]) as PackedScene).instantiate())
		for name: String in ["Height", "Decor"]:
			var layer: TileMapLayer = scene.get_node(name) as TileMapLayer
			var laid: Array = layer.get_used_cells().filter(func(cell: Vector2i) -> bool: return layer.get_cell_atlas_coords(cell).y >= GreyboxTiles.ROW_FARM)
			assert_array(laid).override_failure_message("%s, %s" % [id, name]).is_empty()


func test_the_old_roofs_ridges_rise_over_the_farms_roofs_only() -> void:
	var picture: Image = _image(ReliefAtlas.TEXTURE_PATH)
	for style: String in ReliefAtlas.FARM_ROOF_STYLES:
		for part: String in ReliefAtlas.RIDGE_PARTS:
			var place: Rect2i = Rect2i(ReliefAtlas.ridge(style, part))
			assert_bool(Rect2i(Vector2i.ZERO, ReliefAtlas.SIZE).encloses(place)).is_true()
			var painted: int = 0
			for y: int in place.size.y:
				for x: int in place.size.x:
					painted += 1 if picture.get_pixel(place.position.x + x, place.position.y + y).a > 0.0 else 0
			assert_int(painted).override_failure_message("%s %s" % [style, part]).is_greater(20)
	for part: String in ReliefAtlas.RIDGE_PARTS:
		var clay: Image = picture.get_region(Rect2i(ReliefAtlas.ridge("roof_clay", part)))
		var slate: Image = picture.get_region(Rect2i(ReliefAtlas.ridge("roof_slate", part)))
		assert_bool(clay.get_data() == slate.get_data()).override_failure_message("%s: clay's ridge is not slate's" % part).is_false()


func test_the_cobbles_are_quiet_and_the_roads_own_colour() -> void:
	# HeightShading and the edges' picture count on the road's plain colour.
	var atlas: Image = _atlas()
	var place: Vector2i = GreyboxTiles.coords("path", 0) * T
	var plain: int = 0
	var loud: int = 0
	for y: int in T:
		for x: int in T:
			var pixel: Color = atlas.get_pixel(place.x + x, place.y + y)
			plain += 1 if pixel.is_equal_approx(GreyboxTiles.PATH_COLOR) else 0
			loud += 1 if _apart(pixel, GreyboxTiles.PATH_COLOR) > 0.16 else 0
	assert_int(plain).override_failure_message("the road's own colour lies under the setts").is_greater(60)
	assert_int(loud).override_failure_message("no sett shouts").is_less(12)
	assert_int(plain).override_failure_message("there are setts").is_less(T * T - 40)


func test_railings_run_on_from_cell_to_cell() -> void:
	# A piece that joins east or west has its rail at that edge, on the same row as the next one's.
	var atlas: Image = _atlas()
	var rows: Array = []
	for bits: int in GreyboxTiles.FENCE_KINDS.size():
		var kind: String = GreyboxTiles.fence_kind(bits)
		for side: Array in [[2, 15], [8, 0]]:
			var edge: Array = range(T).filter(func(y: int) -> bool: return _pixel(atlas, kind, side[1], y).a > 0.0)
			if bits & int(side[0]):
				assert_bool(edge.is_empty()).override_failure_message("%s reaches column %d" % [kind, side[1]]).is_false()
				rows.append(edge)
	assert_array(rows).is_not_empty()
	for edge: Array in rows:
		assert_array(edge).override_failure_message("every rail on the same rows").is_equal(rows[0])


func test_a_street_lamps_glass_is_where_its_light_is() -> void:
	var atlas: Image = _atlas()
	var light: Vector2 = (Ambience.TILE_LIGHTS[GreyboxTiles.LAMP_LIT] as Array)[0]
	var dimmest: float = 1.0
	var dead: float = 0.0
	for y: int in range(int(light.y), int(light.y) + 2):
		for x: int in range(int(light.x) - 1, int(light.x) + 1):
			dimmest = minf(dimmest, _lit(_pixel(atlas, GreyboxTiles.LAMP_LIT, x, y)))
			dead = maxf(dead, _lit(_pixel(atlas, GreyboxTiles.LAMP_DEAD, x, y)))
	assert_float(dimmest).override_failure_message("lit glass all round the light").is_greater(0.5)
	assert_float(dead).override_failure_message("a dead lamp has none").is_less(0.5)


func test_a_house_is_papered_and_the_farms_rooms_are_plaster() -> void:
	for id: StringName in [&"home", &"shop", &"elder_house", &"weaver_house"]:
		_area = Steps.load_area("res://world/areas/%s/%s.tscn" % [id, id], _area)
		assert_bool(_area.relief.plain).override_failure_message("%s is papered" % id).is_false()
	for id: StringName in [&"coop", &"barn", &"shed"]:
		_area = Steps.load_area("res://world/areas/%s/%s.tscn" % [id, id], _area)
		assert_bool(_area.relief.plain).override_failure_message("%s is plaster" % id).is_true()
	var picture: Image = _image(ReliefAtlas.TEXTURE_PATH)
	for part: String in ReliefAtlas.BACK_WALL_PARTS:
		var paper: Rect2i = Rect2i(ReliefAtlas.back_wall(part))
		var plaster: Rect2i = Rect2i(ReliefAtlas.back_wall(part, true))
		assert_bool(paper.intersects(plaster)).is_false()
		if part == "post":
			continue
		var greener: int = 0
		for y: int in range(6, 18):
			for x: int in range(12, 16):
				var a: Color = picture.get_pixel(paper.position.x + x, paper.position.y + y)
				greener += 1 if a.g > a.b * 1.1 else 0
		assert_int(greener).override_failure_message("%s: green paper" % part).is_greater(20)


func _atlas() -> Image:
	return _image(GreyboxTiles.TEXTURE_PATH)


func _image(path: String) -> Image:
	var image: Image = (load(path) as Texture2D).get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


func _pixel(atlas: Image, kind: String, x: int, y: int) -> Color:
	var place: Vector2i = GreyboxTiles.coords(kind) * T
	return atlas.get_pixel(place.x + x, place.y + y)


## The mean colour of a tile's painted pixels.
func _mean(atlas: Image, kind: String) -> Color:
	var sum: Vector3 = Vector3.ZERO
	var count: int = 0
	for y: int in T:
		for x: int in T:
			var pixel: Color = _pixel(atlas, kind, x, y)
			if pixel.a > 0.0:
				sum += Vector3(pixel.r, pixel.g, pixel.b)
				count += 1
	sum /= maxi(count, 1)
	return Color(sum.x, sum.y, sum.z)


func _apart(a: Color, b: Color) -> float:
	return Vector3(a.r, a.g, a.b).distance_to(Vector3(b.r, b.g, b.b))


## How bright a pixel is, nothing where nothing is painted.
func _lit(pixel: Color) -> float:
	return pixel.get_luminance() * pixel.a


func _kinds(laid: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for kind: Variant in laid.values():
		out.append(str(kind))
	return out
