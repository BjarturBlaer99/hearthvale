extends GdUnitTestSuite
## How what he sets down is drawn since N7 (the wasteland pivot: building in the zones): the
## plain standing things of one row of the map by one node, every shadow by one node, what lies
## by a node a row; a node of its own only for what gives light, grows or is used. And one more
## thing set down is the work of its cell and its neighbours: what is shown after any run of
## changes is what a fresh load of the area shows.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const SOUTH: String = "res://world/areas/south_field/south_field.tscn"
const FARM: String = "res://world/areas/homestead/homestead.tscn"
const AREA: StringName = &"south_field"
const START: Vector2i = Vector2i(3, 3)
const WAYS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	Quests.refresh()
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	GameState.clear()


func test_a_row_of_plain_things_is_one_node_and_every_shadow_one_node() -> void:
	GameState.add_item(&"clay_wall", 8)
	GameState.add_item(&"fence", 4)
	var field: AreaController = _field()
	var before: int = field.interactables.get_child_count()
	assert_object(field.placed.shadows).is_not_null()
	assert_object(field.placed.shadows.get_parent()).override_failure_message("the shadows' node is the area's").is_same(field)
	assert_int(field.placed.shadows.shadow_count()).is_equal(0)
	assert_object(field.placed.row_node(2)).override_failure_message("no row node until something stands in the row").is_null()
	for x: int in [1, 2, 3, 4, 5]:
		assert_bool(GameState.set_down(AREA, Vector2i(x, 2), &"clay_wall")).is_true()
	assert_int(field.interactables.get_child_count()).override_failure_message("five walls in a row: one node").is_equal(before + 1)
	var row: PlacedRow = field.placed.row_node(2)
	assert_object(row.get_parent()).is_same(field.interactables)
	assert_that(row.position).override_failure_message("at the top of its row, sorted among those who walk").is_equal(Vector2(0, 32))
	assert_int(field.placed.standing_count()).is_equal(5)
	assert_int(field.placed.standing_nodes().size()).override_failure_message("no node for a wall").is_equal(0)
	assert_int(field.placed.shadows.shadow_count()).is_equal(5)
	assert_int(field.placed.shadows.count_in_row(2)).is_equal(5)
	assert_int(row.own_shadows.size()).override_failure_message("below the first row the shadows are carried").is_equal(0)
	# Every piece of the row is its: each wall's block, and its joins.
	assert_array(row.pieces_at(1)).is_equal([[&"clay_wall", false], [&"clay_wall_over_e", false]])
	assert_array(row.pieces_at(3)).is_equal([[&"clay_wall", false], [&"clay_wall_over_e", true], [&"clay_wall_over_e", false]])
	assert_array(row.pieces_at(7)).is_empty()
	# A second row is a second node; a fence in a row with walls shares the row's.
	for x: int in [1, 2]:
		GameState.set_down(AREA, Vector2i(x, 4), &"fence")
	GameState.set_down(AREA, Vector2i(9, 2), &"fence")
	assert_int(field.interactables.get_child_count()).is_equal(before + 2)
	assert_int(field.placed.shadows.shadow_count()).is_equal(8)
	assert_array(field.placed.row_node(2).pieces_at(9)).is_equal([[&"fence", false]])
	# The wall above a wall changes how the lower one is drawn: its row is drawn again.
	GameState.set_down(AREA, Vector2i(3, 1), &"clay_wall")
	assert_array(field.placed.pieces_at(Vector2i(3, 2))).is_equal([[&"clay_wall", false], [&"clay_wall_over_e", true], [&"clay_wall_over_e", false], [&"clay_wall_over_n", false]])
	# Taken up, a row with nothing left has no node, and no shadows.
	for x: int in [1, 2]:
		assert_that(GameState.take_up(AREA, Vector2i(x, 4), Placement.STANDING)).is_equal(&"fence")
	assert_object(field.placed.row_node(4)).is_null()
	assert_int(field.placed.shadows.count_in_row(4)).is_equal(0)
	assert_int(field.interactables.get_child_count()).is_equal(before + 2)


func test_what_gives_light_or_is_used_keeps_a_node_and_hands_over_its_shadow() -> void:
	for item: Array in [[&"lamp_post", 1], [&"field_chest", 1], [&"watch_fire", 1], [&"oak_sapling", 1], [&"clay_wall", 1]]:
		GameState.add_item(item[0], item[1])
	var field: AreaController = _field()
	var before: int = field.interactables.get_child_count()
	var things: Array = [[&"lamp_post", Vector2i(1, 2)], [&"field_chest", Vector2i(2, 2)], [&"watch_fire", Vector2i(4, 2)], [&"oak_sapling", Vector2i(5, 2)]]
	for thing: Array in things:
		assert_bool(GameState.set_down(AREA, thing[1], thing[0])).is_true()
		var node: PlacedThing = field.placed.standing_node(thing[1])
		assert_object(node).override_failure_message("%s has a node" % thing[0]).is_not_null()
		assert_that(node.item_id).is_equal(thing[0])
		assert_that(node.cell()).is_equal(thing[1])
		assert_bool(node.shadow_carried).override_failure_message("%s: its shadow is the one node's" % thing[0]).is_true()
	assert_int(field.interactables.get_child_count()).is_equal(before + 4)
	assert_object(field.placed.row_node(2)).override_failure_message("no plain thing in the row: no row node").is_null()
	assert_int(field.placed.shadows.count_in_row(2)).is_equal(4)
	GameState.set_down(AREA, Vector2i(3, 2), &"clay_wall")
	assert_int(field.placed.shadows.count_in_row(2)).is_equal(5)
	assert_int(field.interactables.get_child_count()).is_equal(before + 5)
	# A sapling grown into a tree has the tree's shadow, not a thing's.
	for morning: int in 4:
		GameState.start_next_day()
	assert_bool(field.placed.has_tree(Vector2i(5, 2))).is_true()
	assert_int(field.placed.shadows.count_in_row(2)).override_failure_message("the tree's shadow is the scenery's").is_equal(4)
	# Taken up, each node and its shadow are gone.
	for thing: Array in things:
		assert_that(GameState.take_up(AREA, thing[1], Placement.STANDING)).is_equal(thing[0])
		assert_object(field.placed.standing_node(thing[1])).is_null()
	assert_int(field.placed.shadows.count_in_row(2)).is_equal(1)


func test_in_the_first_row_a_thing_draws_its_own_shadow() -> void:
	# The shadows' node is drawn before everything below the first row of cells: a thing in
	# that row keeps its own, as every thing did.
	GameState.add_item(&"fence", 2)
	GameState.add_item(&"lamp_post", 1)
	GameState.update_player(&"homestead", Vector2i(30, 13))
	var farm: AreaController = _load(FARM)
	var land: Land = GameState.homestead().land
	land.set_down(Vector2i(20, 0), Placement.STANDING, &"fence")
	land.set_down(Vector2i(21, 0), Placement.STANDING, &"lamp_post")
	EventBus.homestead_changed.emit()
	var row: PlacedRow = farm.placed.row_node(0)
	assert_object(row).is_not_null()
	assert_array(Array(row.own_shadows)).is_equal([20])
	assert_int(farm.placed.shadows.count_in_row(0)).is_equal(0)
	assert_bool(farm.placed.standing_node(Vector2i(21, 0)).shadow_carried).is_false()


func test_what_lies_is_drawn_a_row_at_a_time_under_everyone() -> void:
	GameState.add_item(&"dirt_path", 5)
	GameState.add_item(&"flower_bed_red", 1)
	var field: AreaController = _field()
	var before: int = field.placed.get_child_count()
	for x: int in [1, 2, 3]:
		GameState.set_down(AREA, Vector2i(x, 2), &"dirt_path")
	GameState.set_down(AREA, Vector2i(1, 3), &"flower_bed_red")
	assert_int(field.placed.get_child_count()).override_failure_message("two rows of lying things: two nodes").is_equal(before + 2)
	var row: PlacedRow = field.placed.lying_row_node(2)
	assert_object(row.get_parent()).override_failure_message("lying things are the placed layer's, under everyone").is_same(field.placed)
	assert_array(row.pieces_at(2)).is_equal([[&"dirt_path", false]])
	assert_that(field.placed.lies_at(Vector2i(1, 3))).is_equal(&"flower_bed_red")
	assert_bool(field.terrain.is_occupied(Vector2i(2, 2))).is_false()
	# A path's rim runs where no path lies beside it: three in a row have eight sides open.
	assert_int(field.placed.rims().size()).override_failure_message("the path's open sides; a flower bed has its own edge").is_equal(8)
	GameState.take_up(AREA, Vector2i(2, 2), Placement.LYING)
	assert_int(field.placed.rims().size()).override_failure_message("two paths apart: four sides each").is_equal(8)
	assert_int(field.interactables.get_children().filter(func(child: Node) -> bool: return child is PlacedRow).size()).override_failure_message("nothing lying is among those who walk").is_equal(0)


func test_one_change_is_the_work_of_its_cell_and_what_is_shown_is_what_a_fresh_load_shows() -> void:
	var things: Array[StringName] = [&"clay_wall", &"plate_wall", &"plank_door", &"fence", &"gate", &"hedge", &"lamp_post", &"watch_fire", &"field_chest", &"dirt_path", &"stone_path", &"flower_bed_red"]
	for id: StringName in things:
		GameState.add_item(id, 30)
	var field: AreaController = _field()
	var land: Land = GameState.land_of(AREA)
	var cells: Array[Vector2i] = []
	for y: int in range(1, 5):
		for x: int in range(1, 12):
			var at: Vector2i = Vector2i(x, y)
			if field.zone.has(at) and field.debris_at(at) == null and at != START:
				cells.append(at)
	assert_int(cells.size()).is_greater(30)
	# A run of changes, the same every time: set down, taken up, moved.
	var dice: RandomNumberGenerator = RandomNumberGenerator.new()
	dice.seed = 20261222
	for step: int in 260:
		var at: Vector2i = cells[dice.randi() % cells.size()]
		var roll: int = dice.randi() % 10
		if roll < 6:
			GameState.set_down(AREA, at, things[dice.randi() % things.size()])
		elif roll < 9:
			GameState.take_up(AREA, at, Placement.STANDING if dice.randi() % 2 == 0 else Placement.LYING)
		else:
			GameState.move_placed(AREA, at, cells[dice.randi() % cells.size()], Placement.STANDING)
		if step == 130:
			# In step all along: the cells filled are those the land says block.
			_filled_as_the_land_says(field, land, cells)
	assert_int(land.placed_count()).override_failure_message("the run left things standing and lying").is_greater(20)
	_filled_as_the_land_says(field, land, cells)
	var shown: Dictionary = _shown(field, cells)
	# One more thing is one cell's work: only the rows round it are drawn again.
	var seen: int = land.serial()
	var free: Vector2i = Vector2i(-1, -1)
	for at: Vector2i in cells:
		if land.standing_at(at) == &"":
			free = at
			break
	GameState.add_item(&"clay_wall", 1)
	assert_bool(GameState.set_down(AREA, free, &"clay_wall")).is_true()
	assert_array(land.touched_since(seen)).is_equal([free])
	assert_that(field.placed.stands_at(free)).is_equal(&"clay_wall")
	assert_that(GameState.take_up(AREA, free, Placement.STANDING)).is_equal(&"clay_wall")
	assert_dict(_shown(field, cells)).override_failure_message("set down and taken up again: as it was").is_equal(shown)
	# A fresh load of the area, which looks at every cell, shows the same.
	field = _field()
	assert_dict(_shown(field, cells)).override_failure_message("cell by cell is what the whole shows").is_equal(shown)
	_filled_as_the_land_says(field, land, cells)


func test_a_morning_and_a_load_are_looked_at_whole() -> void:
	GameState.add_item(&"oak_sapling", 1)
	GameState.add_item(&"clay_wall", 2)
	var field: AreaController = _field()
	GameState.set_down(AREA, Vector2i(2, 2), &"oak_sapling")
	GameState.set_down(AREA, Vector2i(4, 2), &"clay_wall")
	var node: PlacedThing = field.placed.standing_node(Vector2i(2, 2))
	assert_int(node.age).is_equal(0)
	GameState.start_next_day()
	assert_int(field.placed.standing_node(Vector2i(2, 2)).age).override_failure_message("a morning older, and shown so").is_equal(1)
	assert_that(field.placed.stands_at(Vector2i(4, 2))).is_equal(&"clay_wall")
	# A land loaded in place of this one: what stood and is gone is gone from the screen.
	GameState.land_of(AREA).load_saved({"cleared": [], "standing": {"5,2": {"item": "clay_wall"}}})
	EventBus.land_changed.emit(AREA)
	assert_that(field.placed.stands_at(Vector2i(4, 2))).is_equal(&"")
	assert_object(field.placed.standing_node(Vector2i(2, 2))).is_null()
	assert_bool(field.terrain.is_occupied(Vector2i(4, 2))).is_false()
	assert_that(field.placed.stands_at(Vector2i(5, 2))).is_equal(&"clay_wall")
	assert_bool(field.terrain.is_occupied(Vector2i(5, 2))).is_true()
	assert_int(field.placed.shadows.shadow_count()).is_equal(1)


## What the area shows in each of `cells`: what stands and lies, its pieces, whether it has a
## node, whether the cell is filled; and each row's shadows.
func _shown(area: AreaController, cells: Array[Vector2i]) -> Dictionary:
	var out: Dictionary = {}
	for at: Vector2i in cells:
		out[at] = [area.placed.stands_at(at), area.placed.lies_at(at), area.placed.pieces_at(at), area.placed.standing_node(at) != null,
			area.terrain.is_occupied(at), area.placed.blocks_at(at)]
	for y: int in range(0, 6):
		out["shadows %d" % y] = area.placed.shadows.count_in_row(y)
		out["row %d" % y] = area.placed.row_node(y) != null
		out["lying row %d" % y] = area.placed.lying_row_node(y) != null
	out["standing"] = area.placed.standing_count()
	out["nodes"] = area.placed.standing_nodes().size()
	out["rims"] = area.placed.rims().size()
	return out


func _filled_as_the_land_says(area: AreaController, land: Land, cells: Array[Vector2i]) -> void:
	for at: Vector2i in cells:
		var id: StringName = land.standing_at(at)
		var blocks: bool = id != &"" and Placement.blocks(DataRegistry.get_item(id))
		assert_bool(area.terrain.is_occupied(at)).override_failure_message("%s: %s" % [at, id]).is_equal(blocks)
		assert_that(area.placed.stands_at(at)).is_equal(id)
		assert_that(area.placed.lies_at(at)).is_equal(land.lying_at(at))


func _field() -> AreaController:
	GameState.update_player(AREA, START)
	return _load(SOUTH)


func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	return _area
