extends GdUnitTestSuite
## A rise's edges (the polish plan's G10): out of doors, open ground standing above its
## neighbour is lit just inside its north and west edges and shaded inside its east one, as the
## walls' tops are; a dungeon's floor and anything solid are left as they were.

const T: int = 16

var _shading: HeightShading


func after_test() -> void:
	if is_instance_valid(_shading):
		_shading.free()
	_shading = null


## A field with a rise three cells square in it, and a solid cell on the rise.
func _grid() -> HeightGrid:
	return HeightGrid.from_rows(PackedStringArray([
		"0 0 0 0 0",
		"0 1 1 1 0",
		"0 1 1 1s 0",
		"0 1 1 1 0",
		"0 0 0 0 0",
	]))


func test_which_sides_of_a_cell_are_the_top_of_a_rise() -> void:
	var grid: HeightGrid = _grid()
	assert_int(HeightShading.rise_sides(grid, Vector2i(1, 1))).override_failure_message("north-west corner").is_equal(1 | 8)
	assert_int(HeightShading.rise_sides(grid, Vector2i(3, 1))).override_failure_message("north-east corner").is_equal(1 | 2)
	assert_int(HeightShading.rise_sides(grid, Vector2i(2, 2))).override_failure_message("the middle").is_equal(0)
	assert_int(HeightShading.rise_sides(grid, Vector2i(1, 3))).override_failure_message("the south side is the cliff's").is_equal(8)
	assert_int(HeightShading.rise_sides(grid, Vector2i(0, 0))).override_failure_message("the low ground").is_equal(0)


func test_the_lips_lie_inside_the_dark_edges_and_never_cross() -> void:
	for sides: int in range(16):
		if sides & 4:
			continue
		var lips: Array[Array] = HeightShading.rise_edges(sides)
		var seen: Dictionary = {}
		for lip: Array in lips:
			var rect: Rect2 = lip[0]
			assert_bool(Rect2(0, 0, T, T).encloses(rect)).override_failure_message("sides %d: in the cell" % sides).is_true()
			for y: int in range(int(rect.position.y), int(rect.end.y)):
				for x: int in range(int(rect.position.x), int(rect.end.x)):
					assert_bool(seen.has(Vector2i(x, y))).override_failure_message("sides %d: (%d, %d) once" % [sides, x, y]).is_false()
					seen[Vector2i(x, y)] = true
					# The dark edges: the north row, the west and east columns.
					assert_bool(sides & 1 != 0 and y == 0).override_failure_message("sides %d: off the north edge" % sides).is_false()
					assert_bool(sides & 8 != 0 and x == 0).is_false()
					assert_bool(sides & 2 != 0 and x == T - 1).is_false()
		var light: int = lips.filter(func(lip: Array) -> bool: return lip[1] == HeightShading.RISE_LIGHT).size()
		var shade: int = lips.filter(func(lip: Array) -> bool: return lip[1] == HeightShading.RISE_SHADE).size()
		assert_int(light).override_failure_message("sides %d: lit on the north and west" % sides).is_equal(int(sides & 1 != 0) + int(sides & 8 != 0))
		assert_int(shade).override_failure_message("sides %d: shaded on the east" % sides).is_equal(int(sides & 2 != 0))
	assert_float(HeightShading.RISE_LIGHT.v).override_failure_message("light").is_greater(0.8)
	assert_float(HeightShading.RISE_SHADE.v).override_failure_message("shade").is_less(0.3)


func test_out_of_doors_a_rise_is_edged_and_a_dungeon_is_not() -> void:
	var grid: HeightGrid = _grid()
	_shading = HeightShading.new()
	_shading.show_grid(grid)
	var lips: Array = _lips(_shading.commands())
	# North-west corner: two lights; north-east: a light and a shade; along the north: a light;
	# west and east of the middle row: a light and a shade (but the solid cell); the south row's
	# ends again.
	var expected: Array = []
	for cell: Vector2i in [Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(1, 2), Vector2i(1, 3), Vector2i(3, 3)]:
		for lip: Array in HeightShading.rise_edges(HeightShading.rise_sides(grid, cell)):
			expected.append([Rect2(Vector2(cell * T) + (lip[0] as Rect2).position, (lip[0] as Rect2).size), lip[1]])
	assert_array(lips).contains_exactly_in_any_order(expected)
	assert_bool(lips.any(func(lip: Array) -> bool: return Rect2(Vector2(3, 2) * T, Vector2(T, T)).intersects(lip[0]))).override_failure_message("the solid cell is the walls' to edge").is_false()
	_shading.free()
	_shading = HeightShading.new()
	_shading.stone_faces = true
	_shading.show_grid(grid)
	assert_array(_lips(_shading.commands())).override_failure_message("a dungeon's floor").is_empty()


## The fills of `commands` that are a rise's lips: [rect, colour].
func _lips(commands: Array) -> Array:
	var out: Array = []
	for command: Array in commands:
		if command[0] == HeightShading.FILL and (command[2] == HeightShading.RISE_LIGHT or command[2] == HeightShading.RISE_SHADE):
			out.append([command[1], command[2]])
	return out
