extends GdUnitTestSuite
## Digging with the shovel (the wasteland pivot, N6), in the world: the top comes off the cell
## he faces where it is open ground of the map's zone. The cell is dug for good, stays flat
## ground, and gives what the save's own roll says, lying there to be walked onto. Everywhere
## else the shovel says why not, in a few words, and costs nothing.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const SOUTH: String = "res://world/areas/south_field/south_field.tscn"
const WOOD: String = "res://world/areas/old_wood/old_wood.tscn"
const FARM: String = "res://world/areas/homestead/homestead.tscn"
const AREA: StringName = &"south_field"
const TEST_SLOT: int = 996
const FRAME: float = 1.0 / 60.0
const SIDES: Array[Vector2i] = [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]
## Open ground of the south field's zone with zone cells all round it, and the cell below it.
const CELL: Vector2i = Vector2i(2, 2)
const BELOW: Vector2i = Vector2i(2, 3)

var _area: Node
var _heard: Array[StringName] = []
var _changed: Array[StringName] = []


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	Quests.refresh()
	GameState.mine().number = 424242
	GameState.add_item(&"shovel")
	GameState.equip(&"shovel")
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = TEST_SLOT
	_heard.clear()
	_changed.clear()
	EventBus.sound.connect(_on_sound)
	EventBus.land_changed.connect(_on_land_changed)


func after_test() -> void:
	EventBus.sound.disconnect(_on_sound)
	EventBus.land_changed.disconnect(_on_land_changed)
	if is_instance_valid(_area):
		_area.free()
	_area = null
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	GameState.clear()


func test_the_shovel_and_the_clay_are_data() -> void:
	var shovel: Dictionary = DataRegistry.get_item(&"shovel")
	assert_str(str(shovel["name"])).is_equal("Shovel")
	assert_str(str(shovel["type"])).is_equal("tool")
	assert_str(ToolUse.kind_of(shovel)).is_equal(ToolUse.DIG)
	assert_bool(ToolUse.KINDS.has(ToolUse.DIG)).is_true()
	assert_float(ToolUse.time_of(shovel)).is_equal(0.4)
	assert_bool(Inventory.EQUIPPABLE_TYPES.has(str(shovel["type"]))).override_failure_message("it goes on the item bar").is_true()
	assert_that(ItemIcons.name_for(&"shovel")).is_equal(&"shovel")
	assert_int(ItemIcons.FRAMES[&"shovel"]).is_equal(92)
	assert_int(ItemIcons.FRAMES[&"clay"]).override_failure_message("the two newest icons are the last").is_equal(93)
	var clay: Dictionary = DataRegistry.get_item(&"clay")
	assert_str(str(clay["name"])).is_equal("Clay")
	assert_str(str(clay["type"])).is_equal("material")
	assert_int(Inventory.capacity(clay)).is_equal(100)
	# In his hands: six frames at the end of the sheet, as the hoe's are laid.
	assert_bool(HeldTools.has_item(&"shovel")).is_true()
	var names: Array[String] = HeldTools.frame_names()
	assert_int(names.size()).is_equal(99)
	assert_array(names.slice(93)).is_equal(["shovel_down_raise", "shovel_down_strike", "shovel_up_raise", "shovel_up_strike", "shovel_side_raise", "shovel_side_strike"])
	assert_int(HeldTools.frame_of(&"shovel", "side", ToolStroke.STRIKE)).is_equal(98)
	assert_int(HeldTools.frame_of(&"hoe", "down", ToolStroke.RAISE)).override_failure_message("the older frames keep their places").is_equal(0)
	# What it costs: energy, by data, and no skill eases it.
	assert_float(GameState.energy_rules().cost(EnergyRules.DIG)).is_equal(3.0)
	assert_bool(EnergyRules.COSTS.has(EnergyRules.DIG)).is_true()
	for skill: StringName in [Skills.FARMING, Skills.MINING, Skills.COMBAT, Skills.COOKING]:
		GameState.skill_points[skill] = 999
	assert_float(GameState.energy_cost(EnergyRules.DIG)).override_failure_message("no skill eases digging").is_equal(3.0)
	assert_array(Array(DataRegistry.errors)).is_empty()


func test_the_shovel_is_made_at_the_workbench_once_scrap_is_found() -> void:
	GameState.clear()
	GameState.new_game()
	var recipe: Dictionary = DataRegistry.get_crafting(&"shovel")
	assert_str(Crafting.station_of(recipe)).is_equal(Crafting.WORKBENCH)
	assert_str(Crafting.tab_of(recipe)).is_equal(Crafting.TAB_MAKE)
	assert_bool(_makes().has("shovel")).override_failure_message("unknown until scrap is found").is_false()
	assert_str(GameState.craft(&"shovel")).is_equal(Crafting.UNKNOWN_WORDS)
	GameState.add_item(&"scrap", 3)
	assert_bool(_makes().has("shovel")).is_true()
	GameState.add_item(&"wood", 2)
	assert_str(GameState.craft(&"shovel")).override_failure_message("three scrap is one short").is_not_equal("")
	assert_int(GameState.item_count(&"shovel")).is_equal(0)
	GameState.add_item(&"scrap", 1)
	assert_str(GameState.craft(&"shovel")).is_equal("")
	assert_int(GameState.item_count(&"shovel")).is_equal(1)
	assert_int(GameState.item_count(&"scrap")).override_failure_message("four scrap").is_equal(0)
	assert_int(GameState.item_count(&"wood")).override_failure_message("and two wood").is_equal(0)
	# It is the last line of the Make tab but for the scavenged weapons (N9), whatever else he
	# knows: twenty-one with everything and the Plough Blade, which Scrap makes known with it,
	# and twenty-five once Engine Wire and Lamp Glass are found too.
	for id: StringName in [&"wool", &"cloth", &"copper_bar", &"iron_bar", &"ember_bar", &"coal", &"wood", &"copper_ore", &"crystal"]:
		GameState.add_item(id)
	for skill: StringName in [Skills.FARMING, Skills.MINING]:
		GameState.skill_points[skill] = 999
	assert_int(_makes().size()).is_equal(22)
	assert_str(_makes()[20]).is_equal("shovel")
	assert_str(_makes().back()).is_equal("plough_blade")
	GameState.add_item(&"wire")
	GameState.add_item(&"glass")
	assert_int(_makes().size()).is_equal(25)
	assert_array(_makes().slice(20)).is_equal(["shovel", "plough_blade", "harrow_pike", "spring_bow", "shard_arrows"])


func test_it_digs_the_open_ground_of_the_zone() -> void:
	var field: AreaController = _load(SOUTH)
	assert_bool(field.zone.has(CELL)).is_true()
	_stand(field, BELOW, Vector2.UP)
	assert_that(field.dig_ground(CELL)).is_equal(Digging.GROUND)
	assert_that(field.dig_use(CELL)["does"]).is_equal(Digging.DIG)
	assert_bool(field.faces_work(DataRegistry.get_item(&"shovel"))).is_true()
	assert_bool(field.use_item()).is_true()
	# Dug at once, for good; shown when the shovel comes down.
	assert_bool(GameState.is_dug(AREA, CELL)).is_true()
	assert_array(_changed).is_equal([AREA])
	assert_float(GameState.energy).override_failure_message("three energy a cell").is_equal(GameState.max_energy() - 3.0)
	assert_bool(field.player.motor.is_attacking()).override_failure_message("a stroke of work").is_true()
	assert_bool(field.dug.is_shown(CELL)).override_failure_message("not shown before the blow").is_false()
	assert_array(_heard).is_empty()
	assert_bool(field.player.held_tool().visible).override_failure_message("the shovel is in his hands").is_true()
	assert_int(field.player.held_tool().frame_index).is_equal(HeldTools.frame_of(&"shovel", "up", ToolStroke.RAISE))
	Steps.to_the_blow(field)
	assert_bool(field.dug.is_shown(CELL)).is_true()
	assert_array(_heard).contains_exactly([&"hoe"])
	assert_array(field.dug.shown_cells()).is_equal([CELL])
	_finish(field)
	# It is flat ground still: nothing stands there, and he walks across it.
	assert_bool(field.terrain.is_occupied(CELL)).is_false()
	assert_bool(field.grid.is_solid(CELL)).is_false()
	assert_int(field.grid.height_at(CELL)).is_equal(0)
	assert_bool(field.terrain.check_move(BELOW, CELL).is_allowed()).is_true()
	assert_bool(field.terrain.check_move(CELL, CELL + Vector2i.UP).is_allowed()).is_true()
	# Dug once: the shovel says so, and nothing is spent.
	_refuses(field, Digging.DONE_WORDS)
	assert_int(GameState.land_of(AREA).dug_count()).is_equal(1)
	# No skill rose.
	for skill: StringName in GameState.skill_points:
		assert_int(int(GameState.skill_points[skill])).override_failure_message("%s: digging is no practice" % skill).is_equal(0)
	# Its picture is one of two, and its rim is drawn where no dug earth lies beside it.
	assert_bool([&"dug", &"dug_b"].has(DugEarth.frame_for(CELL))).is_true()
	assert_int(field.dug.rim_sides(CELL).size()).is_equal(4)
	_stand(field, BELOW + Vector2i.RIGHT, Vector2.UP)
	assert_bool(field.use_item()).is_true()
	_finish(field)
	assert_array(field.dug.rim_sides(CELL)).override_failure_message("no rim between two dug cells").contains_exactly_in_any_order([Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT])
	assert_bool(FarmPlot.FRAMES.has(&"dug") and FarmPlot.FRAMES.has(&"dug_b")).is_true()
	assert_bool(_two_kinds(field)).override_failure_message("both pictures are used across the zone").is_true()


func test_the_left_click_digs_when_he_faces_ground_to_dig() -> void:
	var field: AreaController = _load(SOUTH)
	_stand(field, BELOW, Vector2.UP)
	assert_bool(field.use_hand()).is_true()
	assert_bool(GameState.is_dug(AREA, CELL)).is_true()
	_finish(field)
	# Facing ground that can't be dug, with a sword in the pack, the click is the sword's.
	GameState.add_item(&"wooden_sword")
	var energy: float = GameState.energy
	assert_bool(field.use_hand()).is_true()
	assert_str(String(field.player.motor.attack_kind())).override_failure_message("a slash, not a stroke of work").is_not_equal("")
	assert_float(GameState.energy).is_less(energy)
	assert_int(GameState.land_of(AREA).dug_count()).is_equal(1)


func test_each_refusal_says_why_and_costs_nothing() -> void:
	var field: AreaController = _load(SOUTH)
	# A road.
	_stand(field, Vector2i(17, 5), Vector2.RIGHT)
	assert_that(field.dig_ground(Vector2i(18, 5))).is_equal(Digging.ROAD)
	_refuses(field, "That is the road.")
	# A wall of the ruin, and off the map.
	_stand(field, Vector2i(16, 9), Vector2.UP)
	assert_bool(field.grid.is_solid(Vector2i(16, 8))).is_true()
	_refuses(field, "You can't dig there.")
	_stand(field, Vector2i(0, 5), Vector2.LEFT)
	_refuses(field, "You can't dig there.")
	# Ground the zone keeps clear: the map's edge, and the verge of the road.
	_stand(field, Vector2i(1, 5), Vector2.LEFT)
	assert_bool(field.zone.has(Vector2i(0, 5))).is_false()
	_refuses(field, "This ground is kept clear.")
	_stand(field, Vector2i(16, 5), Vector2.RIGHT)
	_refuses(field, "This ground is kept clear.")
	# Something standing on a zone cell: cleared first.
	var scrub: Node2D = null
	for thing: Node2D in field.debris():
		if thing is Breakable and (thing as Breakable).breakable_id == &"weeds":
			scrub = thing
			break
	var scrub_cell: Vector2i = scrub.call(&"cell")
	_stand(field, scrub_cell + Vector2i.DOWN, Vector2.UP)
	_refuses(field, "Clear this first.")
	# Rubble too, though its cell is solid while it stands.
	var rubble: Rock = null
	for thing: Node2D in field.debris():
		if thing is Rock and field.debris_at((thing as Rock).cell() + Vector2i.DOWN) == null and not field.terrain.is_occupied((thing as Rock).cell() + Vector2i.DOWN):
			rubble = thing
			break
	_stand(field, rubble.cell() + Vector2i.DOWN, Vector2.UP)
	_refuses(field, "Clear this first.")
	# A scrap heap is no ground to dig.
	_stand(field, Vector2i(4, 7), Vector2.UP)
	assert_object(field.interactables.get_node(^"SearchHeapB")).is_not_null()
	_refuses(field, "You can't dig there.")
	assert_int(GameState.land_of(AREA).dug_count()).is_equal(0)
	assert_float(GameState.energy).is_equal(GameState.max_energy())
	assert_array(_changed).is_empty()
	# Cleared, the scrub's cell is dug like any other.
	GameState.add_item(&"wooden_sword")
	_stand(field, scrub_cell + Vector2i.DOWN, Vector2.UP)
	field.player.swing()
	for i: int in 40:
		field.player.motor.step(Vector2.ZERO, FRAME)
		field.player.sync_from_motor()
		field.resolve_combat()
	assert_bool(GameState.is_debris_cleared(AREA, scrub_cell)).is_true()
	_finish(field)
	assert_bool(field.use_item()).is_true()
	assert_bool(GameState.is_dug(AREA, scrub_cell)).is_true()


func test_a_map_with_no_zone_is_not_for_digging() -> void:
	var farm: AreaController = _load(FARM)
	_stand(farm, Vector2i(34, 12), Vector2.RIGHT)
	_refuses(farm, "The ground here is not for digging.")
	assert_bool(farm.faces_work(DataRegistry.get_item(&"shovel"))).is_false()
	assert_bool(GameState.is_dug(&"homestead", Vector2i(35, 12))).is_false()
	assert_object(farm.dug).is_null()


func test_what_a_cell_gives_lies_there_to_be_walked_onto() -> void:
	var field: AreaController = _load(SOUTH)
	# Two of a thing, so the count that lies is the roll's own.
	var rich: Vector2i = _cell_that_gives(field, true, "clay", 2)
	var bare: Vector2i = _cell_that_gives(field, false)
	var found: Dictionary = GameState.dig_find(AREA, rich)
	assert_int(int(found["count"])).is_equal(2)
	var id: StringName = StringName(str(found["item"]))
	var before: int = GameState.item_count(id)
	field.hud.show_message("-")
	_dig(field, rich)
	assert_str(field.hud.message_text()).is_equal("You dig up %s." % GameState.found_words([found]))
	var drop: ItemDrop = _drop_at(field, rich)
	assert_object(drop).override_failure_message("%s lies in its cell" % id).is_not_null()
	assert_that(drop.item_id).is_equal(id)
	assert_int(drop.count).is_equal(int(found["count"]))
	assert_int(GameState.item_count(id)).override_failure_message("not in the pack until he walks onto it").is_equal(before)
	_finish(field)
	_put(field, rich)
	assert_int(field.collect_pickups()).is_equal(1)
	assert_int(GameState.item_count(id)).is_equal(before + int(found["count"]))
	# A cell that holds only earth leaves nothing, and says nothing.
	field.hud.show_message("-")
	_dig(field, bare)
	_finish(field)
	assert_str(field.hud.message_text()).is_equal("-")
	assert_object(_drop_at(field, bare)).is_null()
	assert_bool(GameState.is_dug(AREA, bare)).is_true()


func test_a_full_pack_loses_nothing() -> void:
	var field: AreaController = _load(SOUTH)
	var rich: Vector2i = _cell_that_gives(field, true, "clay")
	var found: Dictionary = GameState.dig_find(AREA, rich)
	GameState.add_item(&"clay", 100)
	assert_bool(GameState.has_room_for(&"clay", int(found["count"]))).is_false()
	_dig(field, rich)
	_finish(field)
	var drop: ItemDrop = _drop_at(field, rich)
	assert_object(drop).is_not_null()
	_put(field, rich)
	assert_int(field.collect_pickups()).override_failure_message("no room: it stays lying").is_equal(0)
	assert_bool(drop.taken).is_false()
	assert_str(field.hud.message_text()).is_equal("Your pack holds no more clay.")
	assert_int(GameState.item_count(&"clay")).is_equal(100)
	# Leaving the map keeps it where it lies (the game's own rule for what lies on the ground).
	assert_int(field.keep_what_lies()).is_equal(1)
	field = _load(SOUTH)
	var lying: Array = LeftItems.lying_in(GameState.flags, AREA)
	assert_int(lying.size()).is_equal(1)
	assert_that(lying[0]["item"]).is_equal(&"clay")
	assert_that(lying[0]["cell"]).override_failure_message("in the cell it came up in").is_equal(rich)
	assert_int(int(lying[0]["count"])).is_equal(int(found["count"]))
	assert_bool(field.dug.is_shown(rich)).is_true()


func test_dug_stays_dug_through_a_visit_mornings_and_a_save() -> void:
	var field: AreaController = _load(SOUTH)
	_dig(field, CELL)
	_finish(field)
	field = _load(SOUTH)
	assert_bool(field.dug.is_shown(CELL)).override_failure_message("on the next visit").is_true()
	for morning: int in 6:
		GameState.start_next_day()
	field = _load(SOUTH)
	assert_bool(field.dug.is_shown(CELL)).override_failure_message("six mornings on").is_true()
	assert_int(SaveSystem.save_to_slot(TEST_SLOT)).is_equal(OK)
	GameState.clear()
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
	field = _load(SOUTH)
	assert_bool(field.dug.is_shown(CELL)).override_failure_message("through a save").is_true()
	assert_array(field.dug.shown_cells()).is_equal([CELL])
	GameState.equip(&"shovel")
	_stand(field, BELOW, Vector2.UP)
	_refuses(field, Digging.DONE_WORDS)
	# Another zone map has dug earth of its own.
	var wood: AreaController = _load(WOOD)
	assert_array(wood.dug.shown_cells()).is_empty()
	assert_bool(GameState.is_dug(&"old_wood", CELL)).is_false()
	var there: Vector2i = _cell_that_gives(wood, false)
	_dig(wood, there)
	_finish(wood)
	assert_array(wood.dug.shown_cells()).is_equal([there])
	assert_bool(GameState.is_dug(AREA, there) and there != CELL).is_false()


func test_dug_earth_has_no_ground_detail_or_tuft() -> void:
	var field: AreaController = _load(SOUTH)
	var decor: TileMapLayer = field.get_node(^"Decor")
	# A zone cell where the map grew something on the Decor layer.
	var tufted: Vector2i = Vector2i(-1, -1)
	for cell: Vector2i in field.zone.cells():
		# One that gives only earth: a thing lying there would hold the cell by itself.
		if decor.get_cell_source_id(cell) != -1 and field.debris_at(cell) == null and field.debris_at(cell + Vector2i.DOWN) == null \
				and GameState.dig_find(AREA, cell).is_empty():
			tufted = cell
			break
	assert_that(tufted).override_failure_message("the zone has a tuft somewhere").is_not_equal(Vector2i(-1, -1))
	_dig(field, tufted)
	_finish(field)
	assert_int(decor.get_cell_source_id(tufted)).override_failure_message("the tuft is turned under").is_equal(-1)
	assert_bool(GroundDetail.things_held(field).has(tufted)).override_failure_message("and no ground detail is laid on dug earth").is_true()
	# On the next visit too, when the stroke's clods are long gone and only the dug earth holds
	# the cell.
	field = _load(SOUTH)
	decor = field.get_node(^"Decor")
	assert_int(decor.get_cell_source_id(tufted)).override_failure_message("the tuft is not back on the next visit").is_equal(-1)
	assert_bool(GroundDetail.things_held(field).has(tufted)).override_failure_message("nor a ground detail").is_true()


func _refuses(area: AreaController, words: String) -> void:
	var energy: float = GameState.energy
	var dug: int = GameState.land_of(area.area_id).dug_count() if GameState.land_of(area.area_id) != null else 0
	_heard.clear()
	area.hud.show_message("-")
	assert_bool(area.use_item()).override_failure_message("refused: %s" % words).is_false()
	assert_str(area.hud.message_text()).is_equal(words)
	assert_array(_heard).contains_exactly([&"nope"])
	assert_float(GameState.energy).override_failure_message("%s: nothing is spent" % words).is_equal(energy)
	assert_bool(area.player.motor.is_attacking()).override_failure_message("he makes no stroke").is_false()
	if GameState.land_of(area.area_id) != null:
		assert_int(GameState.land_of(area.area_id).dug_count()).is_equal(dug)


## A zone cell of `field` with nothing on it that gives something (or only earth), and a free
## cell beside it to dig from.
func _cell_that_gives(field: AreaController, something: bool, item: String = "", count: int = 0) -> Vector2i:
	for cell: Vector2i in field.zone.cells():
		var found: Dictionary = GameState.dig_find(field.area_id, cell)
		if found.is_empty() == something or field.terrain.is_occupied(cell) or GameState.is_dug(field.area_id, cell):
			continue
		if item != "" and str(found.get("item", "")) != item:
			continue
		if count != 0 and int(found.get("count", 0)) != count:
			continue
		return cell
	fail("no such cell")
	return Vector2i.ZERO


func _two_kinds(field: AreaController) -> bool:
	var kinds: Dictionary = {}
	for cell: Vector2i in field.zone.cells():
		kinds[DugEarth.frame_for(cell)] = true
	return kinds.size() == 2


func _makes() -> Array[String]:
	var out: Array[String] = []
	for recipe: Dictionary in Crafting.of_tab(GameState.known_crafts(Crafting.WORKBENCH), Crafting.TAB_MAKE):
		out.append(str(recipe["id"]))
	return out


## Stands beside `cell` on a free cell, faces it and digs it.
func _dig(field: AreaController, cell: Vector2i) -> void:
	for side: Vector2i in SIDES:
		var from: Vector2i = cell + side
		if field.grid.in_bounds(from) and not field.grid.is_solid(from) and not field.terrain.is_occupied(from):
			_stand(field, from, Vector2(-side))
			assert_bool(field.use_item()).override_failure_message("digging %s" % cell).is_true()
			return
	fail("no free cell beside %s" % cell)


func _stand(field: AreaController, cell: Vector2i, facing: Vector2) -> void:
	field.player.motor.place(cell)
	field.player.face(facing)
	field.player.sync_from_motor()


func _finish(field: AreaController) -> void:
	for i: int in 40:
		field.player.motor.step(Vector2.ZERO, FRAME)
	field.player.sync_from_motor()


func _put(field: AreaController, cell: Vector2i) -> void:
	field.player.motor.place(cell)
	field.player.sync_from_motor()


func _drop_at(field: AreaController, cell: Vector2i) -> ItemDrop:
	for child: Node in field.interactables.get_children():
		if child is ItemDrop and not (child as ItemDrop).taken and GridBody.cell_of(child.position + Vector2(8, 8)) == cell:
			return child
	return null


func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	return _area


func _on_sound(id: StringName) -> void:
	_heard.append(id)


func _on_land_changed(area: StringName) -> void:
	_changed.append(area)
