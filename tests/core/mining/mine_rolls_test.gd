extends GdUnitTestSuite
## The day's roll for a floor of the mine (MineRolls, pure): which rocks hold ore and which
## plain rock's place is the ladder's, where no rock stands (since 2026-12-03), one he can walk
## to. The same all day and after a load; another one tomorrow, on another floor, and in
## another game; never two things in one place.

const ORES: Dictionary = {&"copper_ore": 5}
const DEEP: Dictionary = {&"gold_ore": 2, &"crystal": 1, &"coal": 2}


## Sixteen rocks in a block, like a floor's.
func _cells(count: int = 16) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for index: int in count:
		@warning_ignore("integer_division")
		out.append(Vector2i(2 + index % 6, 3 + index / 6))
	return out


func _count(kinds: Dictionary, kind: StringName) -> int:
	var found: int = 0
	for cell: Vector2i in kinds:
		if kinds[cell] == kind:
			found += 1
	return found


func test_a_roll_gives_every_rock_a_kind_and_exactly_the_ore_asked_for() -> void:
	var roll: Dictionary = MineRolls.roll(77, 3, 2, _cells(), ORES, true)
	var kinds: Dictionary = roll["kinds"]
	assert_int(kinds.size()).override_failure_message("every rock but the ladder's place holds something").is_equal(15)
	for cell: Vector2i in _cells():
		assert_bool(kinds.has(cell)).override_failure_message("%s" % cell).is_equal(cell != roll["ladder"])
	assert_int(_count(kinds, &"copper_ore")).is_equal(5)
	assert_int(_count(kinds, MineRules.STONE)).is_equal(10)
	var deep: Dictionary = MineRolls.roll(77, 3, 8, _cells(14), DEEP, true)["kinds"]
	assert_int(_count(deep, &"gold_ore")).is_equal(2)
	assert_int(_count(deep, &"crystal")).is_equal(1)
	assert_int(_count(deep, &"coal")).is_equal(2)
	assert_int(_count(deep, MineRules.STONE)).is_equal(8)
	# With no ladder (the last floor), every place has its rock.
	var last: Dictionary = MineRolls.roll(77, 3, 10, _cells(), ORES, false)["kinds"]
	assert_int(last.size()).is_equal(16)
	assert_int(_count(last, MineRules.STONE)).is_equal(11)


func test_the_ladder_takes_a_plain_rock_s_place_and_only_where_there_is_one() -> void:
	for day: int in range(1, 60):
		var roll: Dictionary = MineRolls.roll(5, day, 1, _cells(), ORES, true)
		var ladder: Vector2i = roll["ladder"]
		assert_bool(_cells().has(ladder)).override_failure_message("day %d: in one of the rocks' places" % day).is_true()
		assert_bool(roll["kinds"].has(ladder)).override_failure_message("day %d: no rock stands over it" % day).is_false()
		# Where it is changes no ore: the same roll with no ladder has the same ore.
		var without: Dictionary = MineRolls.roll(5, day, 1, _cells(), ORES, false)
		assert_that(without["kinds"][ladder]).override_failure_message("day %d: never in ore's place" % day).is_equal(MineRules.STONE)
		for cell: Vector2i in roll["kinds"]:
			assert_that(roll["kinds"][cell]).override_failure_message("day %d: %s" % [day, cell]).is_equal(without["kinds"][cell])
	# The last floor has none.
	assert_that(MineRolls.roll(5, 1, 9, _cells(), ORES, false)["ladder"]).is_equal(MineRolls.NO_CELL)
	# With no rocks there is nowhere to hide it, and nothing to hold.
	var bare: Dictionary = MineRolls.roll(5, 1, 1, [], ORES, true)
	assert_that(bare["ladder"]).is_equal(MineRolls.NO_CELL)
	assert_dict(bare["kinds"]).is_empty()


func test_the_roll_is_the_same_all_day_whatever_order_the_rocks_are_given_in() -> void:
	var cells: Array[Vector2i] = _cells()
	var first: Dictionary = MineRolls.roll(1234, 6, 4, cells, DEEP, true)
	assert_dict(MineRolls.roll(1234, 6, 4, cells, DEEP, true)).override_failure_message("asked twice").is_equal(first)
	var turned: Array[Vector2i] = cells.duplicate()
	turned.reverse()
	assert_dict(MineRolls.roll(1234, 6, 4, turned, DEEP, true)).override_failure_message("the rocks named backwards").is_equal(first)
	assert_array(cells).override_failure_message("the list handed in is left as it was").is_equal(_cells())


func test_another_day_another_floor_and_another_game_roll_differently() -> void:
	var cells: Array[Vector2i] = _cells()
	var today: Dictionary = MineRolls.roll(1234, 6, 4, cells, ORES, true)
	var changed: Dictionary = {"day": 0, "floor": 0, "game": 0}
	for step: int in range(1, 9):
		if MineRolls.roll(1234, 6 + step, 4, cells, ORES, true) != today:
			changed["day"] += 1
		if MineRolls.roll(1234, 6, 4 + step, cells, ORES, true) != today:
			changed["floor"] += 1
		if MineRolls.roll(1234 + step, 6, 4, cells, ORES, true) != today:
			changed["game"] += 1
	for what: String in changed:
		assert_int(changed[what]).override_failure_message("another %s is another roll (of eight tried)" % what).is_greater(6)


func test_over_many_days_every_rock_hides_the_ladder_and_holds_ore_some_time() -> void:
	var cells: Array[Vector2i] = _cells()
	var hid: Dictionary = {}
	var held: Dictionary = {}
	for day: int in range(1, 401):
		var roll: Dictionary = MineRolls.roll(99, day, 3, cells, ORES, true)
		hid[roll["ladder"]] = true
		for cell: Vector2i in roll["kinds"]:
			if roll["kinds"][cell] != MineRules.STONE:
				held[cell] = true
	assert_int(hid.size()).override_failure_message("no place is never the ladder's").is_equal(16)
	assert_int(held.size()).override_failure_message("no rock never holds ore").is_equal(16)


func test_with_more_ore_than_rocks_the_first_kinds_get_theirs_and_no_ladder_fits() -> void:
	var roll: Dictionary = MineRolls.roll(8, 2, 1, _cells(4), {&"gold_ore": 3, &"coal": 5}, true)
	var kinds: Dictionary = roll["kinds"]
	assert_int(kinds.size()).is_equal(4)
	assert_int(_count(kinds, &"gold_ore")).is_equal(3)
	assert_int(_count(kinds, &"coal")).is_equal(1)
	assert_that(roll["ladder"]).override_failure_message("no plain rock is left to hide it").is_equal(MineRolls.NO_CELL)
	# Exactly as much ore as rocks: the same.
	assert_that(MineRolls.roll(8, 2, 1, _cells(5), ORES, true)["ladder"]).is_equal(MineRolls.NO_CELL)
	# One rock over: its place is the ladder's, and no plain rock stands.
	var one_over: Dictionary = MineRolls.roll(8, 2, 1, _cells(6), ORES, true)
	assert_bool(_cells(6).has(one_over["ladder"])).is_true()
	assert_bool(one_over["kinds"].has(one_over["ladder"])).is_false()
	assert_int(_count(one_over["kinds"], MineRules.STONE)).is_equal(0)
	assert_int(one_over["kinds"].size()).is_equal(5)


func test_the_ladder_is_where_he_can_walk_to_it_and_the_ore_is_as_it_was() -> void:
	var cells: Array[Vector2i] = _cells()
	for day: int in range(1, 80):
		var any: Dictionary = MineRolls.roll(31, day, 3, cells, ORES, true)
		# Only two places are open: the ladder is the first of them in the day's order that is plain.
		var open: Array[Vector2i] = [cells[0], cells[15]]
		var roll: Dictionary = MineRolls.roll(31, day, 3, cells, ORES, true, MineRules.STONE, open)
		var plain_open: Array = []
		for cell: Vector2i in open:
			if any["kinds"].get(cell, MineRules.STONE) == MineRules.STONE:
				plain_open.append(cell)
		if plain_open.is_empty():
			assert_that(roll["ladder"]).override_failure_message("day %d: no open plain place, the first plain one" % day).is_equal(any["ladder"])
		else:
			assert_bool(plain_open.has(roll["ladder"])).override_failure_message("day %d: an open place" % day).is_true()
		# The ore is where it would be anyway.
		for cell: Vector2i in any["kinds"]:
			if any["kinds"][cell] != MineRules.STONE:
				assert_that(roll["kinds"][cell]).override_failure_message("day %d: %s" % [day, cell]).is_equal(any["kinds"][cell])
		assert_int(_count(roll["kinds"], &"copper_ore")).is_equal(5)
		assert_bool(roll["kinds"].has(roll["ladder"])).is_false()


func test_the_open_places_are_reached_with_no_rock_broken_and_wall_nothing_in() -> void:
	# A room of five by three inside walls, he arrives at (1, 1). Rocks at (3, 1), (3, 2) and
	# (3, 3) make a wall across: the two at its ends wall in the ground behind it, the middle
	# one only the rock at (4, 2), which is shut in; one at (1, 3) is in the open.
	var grid: HeightGrid = HeightGrid.from_rows(PackedStringArray([
		"0s 0s 0s 0s 0s 0s 0s",
		"0s 0 0 0 0 0 0s",
		"0s 0 0 0 0 0 0s",
		"0s 0 0 0 0 0 0s",
		"0s 0s 0s 0s 0s 0s 0s",
	]))
	var rocks: Array[Vector2i] = [Vector2i(3, 1), Vector2i(3, 2), Vector2i(3, 3), Vector2i(4, 2), Vector2i(1, 3)]
	var open: Array[Vector2i] = MineRolls.open_cells(grid, rocks, Vector2i(1, 1))
	assert_array(open).contains_exactly_in_any_order([Vector2i(3, 2), Vector2i(1, 3)])
	# Taken away, the wall opens the way to it.
	var open_wide: Array[Vector2i] = MineRolls.open_cells(grid, [Vector2i(4, 2), Vector2i(1, 3)] as Array[Vector2i], Vector2i(1, 1))
	assert_array(open_wide).contains_exactly_in_any_order([Vector2i(4, 2), Vector2i(1, 3)])
