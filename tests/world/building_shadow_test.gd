extends GdUnitTestSuite
## A building's shadow follows its picture (the polish plan's G7): the silo is round in its
## square of four cells, and cast the square's flat shadow beside a small hut. A building whose
## picture fills its cells casts what it always cast, pixel for pixel.

const CAST: int = int(BuildingArt.CAST)


func test_a_building_that_fills_its_cells_casts_the_shadow_it_always_cast() -> void:
	for id: StringName in [&"coop", &"barn", &"shed"]:
		var building: Dictionary = DataRegistry.get_building(id)
		for big: bool in [false, true]:
			var size: Vector2i = Buildings.size_of(building) * GreyboxTiles.TILE_SIZE
			var shade: Dictionary = BuildingArt.shadow_of(building, big)
			assert_that(_pixels(shade["far"])).override_failure_message("%s (big %s): the faint shade" % [id, big]).is_equal(_band(size, CAST))
			assert_that(_pixels(shade["near"])).override_failure_message("%s (big %s): the darker one" % [id, big]).is_equal(_band(size, CAST / 2))


func test_the_silo_casts_its_own_shape_not_its_cells() -> void:
	var silo: Dictionary = DataRegistry.get_building(&"silo")
	var size: Vector2i = Buildings.size_of(silo) * GreyboxTiles.TILE_SIZE
	var drawn: PackedByteArray = BuildingArt.picture_mask(silo)
	var shade: Dictionary = BuildingArt.shadow_of(silo)
	var far: Dictionary = _pixels(shade["far"])
	var near: Dictionary = _pixels(shade["near"])
	assert_int(far.size()).override_failure_message("it casts a shadow").is_greater(0)
	for pixel: Vector2i in far:
		var on_picture: bool = pixel.x < size.x and pixel.y < size.y and drawn[pixel.y * size.x + pixel.x] == 1
		assert_bool(on_picture).override_failure_message("%s: no shade on the silo itself" % pixel).is_false()
		assert_int(_from_picture(drawn, size, pixel)).override_failure_message("%s: within its reach of the picture" % pixel).is_between(1, CAST)
	for pixel: Vector2i in near:
		assert_bool(far.has(pixel)).is_true()
		assert_int(_from_picture(drawn, size, pixel)).is_between(1, CAST / 2)
	# Its cells' square cast a shadow its picture doesn't reach: the far corner of it is clear.
	var square: Dictionary = _band(size, CAST)
	assert_int(far.size()).override_failure_message("smaller than its square's").is_less(square.size())
	assert_bool(far.has(size + Vector2i(CAST - 1, CAST - 1))).override_failure_message("the square's far corner").is_false()
	# And it shades the grass inside its own cells where the round hut leaves it clear.
	var inside: int = 0
	for pixel: Vector2i in far:
		inside += 1 if pixel.x < size.x and pixel.y < size.y else 0
	assert_int(inside).is_greater(0)


## The pixels of `rects`, as a set.
func _pixels(rects: Array) -> Dictionary:
	var out: Dictionary = {}
	for rect: Rect2 in rects:
		for y: int in range(int(rect.position.y), int(rect.end.y)):
			for x: int in range(int(rect.position.x), int(rect.end.x)):
				assert_bool(out.has(Vector2i(x, y))).override_failure_message("rects of one shade never overlap").is_false()
				out[Vector2i(x, y)] = true
	return out


## The shadow BuildingArt.draw_shadow() casts from a square of `size`, `reach` px out: the band
## south, the band east and the corner between.
func _band(size: Vector2i, reach: int) -> Dictionary:
	var out: Dictionary = {}
	for y: int in range(0, size.y + reach):
		for x: int in range(0, size.x + reach):
			if x >= size.x or y >= size.y:
				out[Vector2i(x, y)] = true
	return out


## How far `pixel` lies from the nearest drawn pixel north-west of it, in steps right, down or
## both (0 on the picture, 999 for none).
func _from_picture(drawn: PackedByteArray, size: Vector2i, pixel: Vector2i) -> int:
	var best: int = 999
	for y: int in range(0, mini(pixel.y + 1, size.y)):
		for x: int in range(0, mini(pixel.x + 1, size.x)):
			if drawn[y * size.x + x] == 1:
				best = mini(best, maxi(pixel.x - x, pixel.y - y))
	return best
