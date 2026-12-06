extends GdUnitTestSuite
## No trees on the maps (the user's word, 2026-12-06: "remove all trees";
## docs/progress/no-trees-plan.md): no area's map has a tree tile on its Decor layer, so no
## area stands a tree when it loads, the Old Wood included. A sapling planted on the homestead
## still grows into a tree that `Scenery` stands, the one kind of tree left in the game.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const FARM: String = "res://world/areas/homestead/homestead.tscn"
const AREAS_DIR: String = "res://world/areas"
## The areas that had trees until 2026-12-06.
const HAD_TREES: Array[StringName] = [&"village", &"north_fields", &"old_wood", &"willowmere", &"south_field", &"homestead"]
## Open grass east of the farmhouse.
const YARD: Vector2i = Vector2i(33, 12)
const TEST_SLOT: int = 951

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	Quests.refresh()
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = TEST_SLOT


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	GameState.clear()


func test_no_map_has_a_tree_tile() -> void:
	var tree_places: Dictionary = {}
	for kind: String in ["prop_tree"] + Array(GreyboxTiles.TREE_KINDS) + Array(GreyboxTiles.CANOPY_KINDS):
		tree_places[GreyboxTiles.coords(kind)] = kind
	var looked: int = 0
	for area_id: String in DirAccess.get_directories_at(AREAS_DIR):
		var path: String = WorldPaths.scene_for(StringName(area_id))
		if not ResourceLoader.exists(path):
			continue
		var scene: Node = (load(path) as PackedScene).instantiate()
		var decor: TileMapLayer = scene.get_node_or_null(^"Decor")
		if decor != null:
			looked += 1
			for cell: Vector2i in decor.get_used_cells():
				var place: Vector2i = decor.get_cell_atlas_coords(cell)
				assert_bool(tree_places.has(place)).override_failure_message("%s has a %s at %s" % [area_id, tree_places.get(place, ""), cell]).is_false()
		scene.free()
	assert_int(looked).override_failure_message("every area with a map was looked at").is_greater_equal(HAD_TREES.size())


func test_no_area_stands_a_tree_as_it_loads() -> void:
	for area_id: StringName in HAD_TREES:
		_area = Steps.load_area(WorldPaths.scene_for(area_id), _area)
		var area: AreaController = _area
		assert_int(area.scenery.by_cell.size()).override_failure_message("%s stands no tree" % area_id).is_equal(0)
		assert_array(area.scenery.cherry_feet()).override_failure_message("%s has no cherry tree to lay petals round" % area_id).is_empty()


func test_a_sapling_on_the_homestead_still_grows_into_a_tree() -> void:
	GameState.add_item(&"oak_sapling", 1)
	assert_bool(GameState.set_down(&"homestead", YARD, &"oak_sapling")).is_true()
	for morning: int in Placement.mornings_of(DataRegistry.get_item(&"oak_sapling")):
		GameState.start_next_day()
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	_area = Steps.load_area(FARM, _area)
	var farm: AreaController = _area
	assert_bool(farm.placed.has_tree(YARD)).is_true()
	assert_array(farm.scenery.by_cell.keys()).override_failure_message("the one tree on the land is the one he planted").contains_exactly([YARD])
	assert_str(str(farm.scenery.by_cell[YARD].get_meta(&"kind"))).is_equal("oak")
	assert_bool(farm.terrain.is_occupied(YARD)).override_failure_message("it blocks its own cell").is_true()
