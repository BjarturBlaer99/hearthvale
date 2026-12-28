extends GdUnitTestSuite
## Scavenge (the wasteland pivot, N4): what searching a thing the old world left gives, rolled
## from the save's own number, the day and the place, and when it can be searched again.

const TRUNK: Dictionary = {
	"id": "trunk", "name": "old trunk", "picks": 2, "returns": 0,
	"table": [{"item": "bread", "count": 1, "weight": 3}, {"item": "scrap", "count": [1, 2], "weight": 4}, {"item": "coin", "count": [3, 8], "weight": 3}],
}
const HEAP: Dictionary = {
	"id": "heap", "name": "scrap heap", "picks": 2, "returns": 3,
	"table": [{"item": "scrap", "count": [1, 3], "weight": 5}, {"item": "wire", "weight": 2}],
}


func test_a_place_is_named_by_its_area_and_cell() -> void:
	assert_str(Scavenge.place(&"south_field", Vector2i(17, 8))).is_equal("south_field/17,8")
	assert_str(Scavenge.name_of(TRUNK)).is_equal("old trunk")
	assert_int(Scavenge.picks(TRUNK)).is_equal(2)
	assert_int(Scavenge.picks({})).is_equal(1)
	assert_int(Scavenge.returns(TRUNK)).is_equal(Scavenge.NEVER)
	assert_int(Scavenge.returns(HEAP)).is_equal(3)


func test_the_same_save_day_and_place_find_the_same_things() -> void:
	var first: Array[Dictionary] = Scavenge.roll(4242, 3, "village/5,13", TRUNK)
	assert_array(Scavenge.roll(4242, 3, "village/5,13", TRUNK)).is_equal(first)
	assert_bool(first.is_empty()).is_false()
	# Across many saves, days and places the rolls differ, and each is within its table.
	var seen: Dictionary = {}
	for number: int in 40:
		for day: int in range(1, 6):
			var found: Array[Dictionary] = Scavenge.roll(number, day, "village/%d,13" % number, TRUNK)
			assert_int(found.size()).is_between(1, 2)
			seen[JSON.stringify(found)] = true
			for one: Dictionary in found:
				var entry: Dictionary = _entry(TRUNK, str(one["item"]))
				assert_bool(entry.is_empty()).override_failure_message("%s is in the table" % one["item"]).is_false()
				var bounds: Vector2i = Scavenge.count_bounds(entry)
				# The same thing drawn twice is one find of both together.
				assert_int(int(one["count"])).is_between(bounds.x, bounds.y * Scavenge.picks(TRUNK))
	assert_int(seen.size()).override_failure_message("many different finds").is_greater(10)
	assert_bool(Scavenge.seed_for(1, 2, "a/1,1") == Scavenge.seed_for(2, 1, "a/1,2")).is_false()
	assert_bool(Scavenge.seed_for(7, 2, "a/1,1") == Scavenge.seed_for(7, 3, "a/1,1")).override_failure_message("another day rolls anew").is_false()
	assert_bool(Scavenge.seed_for(7, 2, "a/1,1") == Scavenge.seed_for(7, 2, "b/1,1")).override_failure_message("another place rolls its own").is_false()
	assert_bool(Scavenge.seed_for(7, 2, "a/1,1") == Scavenge.seed_for(8, 2, "a/1,1")).override_failure_message("another save rolls its own").is_false()


func test_the_seed_is_a_fixed_formula() -> void:
	# Held as numbers so a change of engine or of the formula shows: a save finds the same things.
	assert_int(Scavenge.seed_for(0, 0, "")).is_equal(0)
	assert_int(Scavenge.seed_for(1, 0, "")).is_equal(Scavenge.FNV_PRIME)
	assert_int(Scavenge.seed_for(1, 0, "a")).is_equal((Scavenge.FNV_PRIME ^ 97) * Scavenge.FNV_PRIME)


func test_a_kind_with_no_table_gives_nothing() -> void:
	assert_array(Scavenge.roll(1, 1, "a/1,1", {})).is_empty()
	assert_array(Scavenge.roll(1, 1, "a/1,1", {"table": []})).is_empty()


func test_searched_once_or_back_after_some_days() -> void:
	assert_bool(Scavenge.is_searched(TRUNK, 0, 5)).override_failure_message("never searched").is_false()
	assert_bool(Scavenge.is_searched(TRUNK, 2, 2)).is_true()
	assert_bool(Scavenge.is_searched(TRUNK, 2, 400)).override_failure_message("a trunk never fills again").is_true()
	assert_int(Scavenge.days_left(TRUNK, 2, 400)).is_equal(-1)
	assert_bool(Scavenge.is_searched(HEAP, 2, 2)).is_true()
	assert_bool(Scavenge.is_searched(HEAP, 2, 4)).is_true()
	assert_int(Scavenge.days_left(HEAP, 2, 4)).is_equal(1)
	assert_bool(Scavenge.is_searched(HEAP, 2, 5)).override_failure_message("a heap is back on the third day after").is_false()
	assert_int(Scavenge.days_left(HEAP, 2, 5)).is_equal(0)
	assert_int(Scavenge.days_left(HEAP, 0, 5)).is_equal(0)


func test_what_was_found_in_words() -> void:
	var names: Dictionary = {"bread": "Bread", "arrow": "Arrows"}
	assert_str(Scavenge.found_text([{"item": "bread", "count": 1}, {"item": "arrow", "count": 5}], names)).is_equal("Bread, Arrows x5")
	assert_str(Scavenge.found_text([{"item": "scrap", "count": 2}], names)).override_failure_message("an id with no name shows as it is").is_equal("scrap x2")
	assert_str(Scavenge.found_text([], names)).is_equal("")


func test_counts_are_a_number_or_least_and_most() -> void:
	assert_that(Scavenge.count_bounds({"count": 3})).is_equal(Vector2i(3, 3))
	assert_that(Scavenge.count_bounds({"count": [2, 5]})).is_equal(Vector2i(2, 5))
	assert_that(Scavenge.count_bounds({})).is_equal(Vector2i.ONE)
	assert_that(Scavenge.count_bounds({"count": [4, 1]})).override_failure_message("the most is never under the least").is_equal(Vector2i(4, 4))


func test_every_kind_in_the_game_can_be_used() -> void:
	var kinds: Array = DataRegistry.entries(&"searchables")
	assert_int(kinds.size()).is_equal(5)
	var ids: Array[String] = []
	for kind: Dictionary in kinds:
		ids.append(str(kind["id"]))
		assert_array(Scavenge.problems(kind, func(id: String) -> Dictionary: return DataRegistry.get_item(StringName(id)))).override_failure_message("%s: %s" % [kind["id"], Scavenge.problems(kind, func(id: String) -> Dictionary: return DataRegistry.get_item(StringName(id)))]).is_empty()
	ids.sort()
	assert_array(ids).is_equal(["heap", "hulk", "husk", "hut", "trunk"])
	# Only a scrap heap fills again (the plan: heaps after some days, the rest never).
	assert_int(Scavenge.returns(DataRegistry.get_searchable(&"heap"))).is_equal(3)
	for id: StringName in [&"trunk", &"husk", &"hut"]:
		assert_int(Scavenge.returns(DataRegistry.get_searchable(id))).override_failure_message("%s is searched once" % id).is_equal(Scavenge.NEVER)


func test_a_kind_that_cant_be_used_is_named() -> void:
	var known: Callable = func(id: String) -> Dictionary: return {"id": id} if ["bread", "scrap"].has(id) else {}
	assert_array(Scavenge.problems(HEAP, func(id: String) -> Dictionary: return {"id": id})).is_empty()
	assert_str("\n".join(Scavenge.problems({"name": "x", "table": [{"item": "gold_crown", "weight": 1}]}, known))).contains("unknown item id 'gold_crown'")
	assert_str("\n".join(Scavenge.problems({"name": "x", "table": []}, known))).contains("'table' must list")
	assert_str("\n".join(Scavenge.problems({"name": "x", "returns": -1, "table": [{"item": "bread", "weight": 1}]}, known))).contains("'returns'")
	assert_str("\n".join(Scavenge.problems({"name": "x", "picks": 0, "table": [{"item": "bread", "weight": 1}]}, known))).contains("'picks'")
	assert_str("\n".join(Scavenge.problems({"name": "x", "table": [{"item": "bread", "weight": 0}]}, known))).contains("'weight'")
	assert_str("\n".join(Scavenge.problems({"name": "x", "table": [{"item": "bread", "weight": 1, "count": [3, 1]}]}, known))).contains("'count'")
	assert_str("\n".join(Scavenge.problems({"table": [{"item": "bread", "weight": 1}]}, known))).contains("'name'")


func _entry(kind: Dictionary, item: String) -> Dictionary:
	for entry: Dictionary in kind["table"]:
		if str(entry["item"]) == item:
			return entry
	return {}
