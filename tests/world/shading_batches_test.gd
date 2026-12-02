extends GdUnitTestSuite
## The ground's shading drawn in batches (the polish plan, step B1): on every map it is drawn
## in a few runs of one kind, and the order drawn keeps every pair of commands of different
## kinds that may touch in the order they were put together, so the picture is the same pixel
## for pixel (two draws that touch no pixel in common can be drawn in either order).

const AREAS_DIR: String = "res://world/areas"


static func _area_scenes() -> PackedStringArray:
	var out: PackedStringArray = []
	for dir: String in DirAccess.get_directories_at(AREAS_DIR):
		var path: String = "%s/%s/%s.tscn" % [AREAS_DIR, dir, dir]
		if ResourceLoader.exists(path):
			out.append(path)
	return out


## The shading of the map at `path`, as its area puts it together.
static func _shading_of(path: String) -> HeightShading:
	var area: Node = (load(path) as PackedScene).instantiate()
	var layer: TileMapLayer = area.get_node("Height") as TileMapLayer
	var shading: HeightShading = HeightShading.new()
	shading.stone_faces = path.contains("keep") or path.contains("crypt") or path.contains("cellar") or path.contains("cistern")
	shading.show_grid(HeightGridBuilder.from_layer(layer), layer)
	area.free()
	return shading


## How many runs of one kind `commands` is drawn in.
static func _runs(commands: Array) -> int:
	var runs: int = 0
	var last: int = -1
	for command: Array in commands:
		if command[0] != last:
			runs += 1
			last = command[0]
	return runs


func test_every_map_is_drawn_in_the_same_order_where_draws_touch() -> void:
	for path: String in _area_scenes():
		var shading: HeightShading = _shading_of(path)
		var put: Array = shading.commands()
		var order: PackedInt32Array = HeightShading.batched_order(put)
		assert_int(order.size()).override_failure_message(path).is_equal(put.size())
		# Where each command is drawn.
		var at: PackedInt32Array = []
		at.resize(put.size())
		at.fill(-1)
		for place: int in order.size():
			assert_int(at[order[place]]).override_failure_message("%s: each drawn once" % path).is_equal(-1)
			at[order[place]] = place
		var last_of_kind: Array[int] = [-1, -1, -1]
		for i: int in put.size():
			# Each kind in its own order.
			assert_bool(at[i] > last_of_kind[put[i][0]]).override_failure_message("%s: %d out of its kind's order" % [path, i]).is_true()
			last_of_kind[put[i][0]] = at[i]
		# Every pair of different kinds that may touch, in the order put together: the pairs
		# found through the rows of the map they reach.
		var reaches: Array[Rect2] = []
		var by_row: Dictionary[int, PackedInt32Array] = {}
		for i: int in put.size():
			var reach: Rect2 = HeightShading.reach_of(put[i])
			reaches.append(reach)
			for row: int in range(floori(reach.position.y / 16.0), floori(reach.end.y / 16.0) + 1):
				var there: PackedInt32Array = by_row.get(row, PackedInt32Array())
				there.append(i)
				by_row[row] = there
		var broken: int = 0
		var pairs: int = 0
		for row: int in by_row:
			var there: PackedInt32Array = by_row[row]
			for a: int in there.size():
				for b: int in range(a + 1, there.size()):
					var i: int = there[a]
					var j: int = there[b]
					if put[i][0] == put[j][0] or not reaches[i].intersects(reaches[j]):
						continue
					pairs += 1
					if (i < j) != (at[i] < at[j]):
						broken += 1
		assert_int(broken).override_failure_message("%s: draws that touch, drawn out of order (of %d)" % [path, pairs]).is_equal(0)
		shading.free()


func test_the_shading_is_drawn_in_a_few_runs() -> void:
	for path: String in _area_scenes():
		var shading: HeightShading = _shading_of(path)
		var runs: int = _runs(shading.drawn())
		assert_int(runs).override_failure_message("%s: %d runs, put together in %d" % [path, runs, _runs(shading.commands())]).is_less_equal(12)
		shading.free()


func test_drawn_the_old_way_it_is_the_order_put_together() -> void:
	var shading: HeightShading = _shading_of("res://world/areas/keep/keep.tscn")
	assert_int(_runs(shading.commands())).is_greater(100)
	shading.grouped = false
	assert_bool(shading.drawn() == shading.commands()).is_true()
	shading.free()
