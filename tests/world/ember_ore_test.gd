extends GdUnitTestSuite
## Ember Ore and what it makes (the lava cavern plan, step 2): the Ember Hollow's rocks of Ember
## Ore, which want the Iron Pickaxe (a lesser one is told so and spends nothing); the Ember Bar,
## smelted overnight from three ore and a coal; the Ember Pickaxe, Hoe and Watering Can, made
## from the iron ones once an Ember Bar is found, each in its tool's slot on the item bar; what
## they do (one blow on Ember Ore, four cells a stroke); and Tilda buying the ore and the bar.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const HOME: String = "res://world/areas/home/home.tscn"
const FARM: String = "res://world/areas/homestead/homestead.tscn"
const SHOP: String = "res://world/areas/shop/shop.tscn"
const FRAME: float = 1.0 / 60.0
const SIDES: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
## The field's north-west corner on the homestead: its clear corner is worked here.
const PLOT: Vector2i = Vector2i(22, 17)
const EMBER_FLOOR: int = 10

var _area: Node
var _heard: Array[StringName] = []


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	Quests.refresh()
	GameState.mine().number = 20261202
	GameState.set_time(GameState.day_clock().in_day("12:00"))
	_heard.clear()
	EventBus.sound.connect(_on_sound)


func after_test() -> void:
	EventBus.sound.disconnect(_on_sound)
	if is_instance_valid(_area):
		_area.free()
	_area = null
	GameState.clear()


func test_the_five_things_are_items_as_the_plan_says() -> void:
	assert_array(Array(DataRegistry.errors)).is_empty()
	var ore: Dictionary = DataRegistry.get_item(&"ember_ore")
	assert_str(str(ore["type"])).is_equal("material")
	assert_int(Inventory.capacity(ore)).is_equal(60)
	var bar: Dictionary = DataRegistry.get_item(&"ember_bar")
	assert_str(str(bar["type"])).is_equal("material")
	assert_int(Inventory.capacity(bar)).is_equal(40)
	assert_int(ToolUse.fewer_blows(DataRegistry.get_item(&"ember_pickaxe"))).is_equal(3)
	assert_int(ToolUse.reach(DataRegistry.get_item(&"ember_hoe"))).is_equal(4)
	assert_int(ToolUse.reach(DataRegistry.get_item(&"ember_watering_can"))).is_equal(4)
	for id: StringName in [&"ember_ore", &"ember_bar", &"ember_pickaxe", &"ember_hoe", &"ember_watering_can"]:
		assert_that(ItemIcons.name_for(id)).override_failure_message("%s has its own icon" % id).is_equal(id)
	for id: StringName in [&"ember_pickaxe", &"ember_hoe", &"ember_watering_can"]:
		assert_bool(HeldTools.has_item(id)).override_failure_message("%s is drawn in his hands" % id).is_true()
		assert_bool(Inventory.is_equippable(DataRegistry.get_item(id))).is_true()


func test_floor_ten_holds_three_ember_ore_today_and_only_floor_ten() -> void:
	var floor: AreaController = _floor(EMBER_FLOOR)
	var count: int = 0
	for rock: Rock in floor.rocks():
		if rock.kind == &"ember_ore":
			count += 1
			assert_int(rock.blows_left).override_failure_message("four blows of the plain pickaxe").is_equal(4)
			assert_int(Rock.FRAMES[&"ember_ore"]).is_equal(11)
	assert_int(count).is_equal(3)
	for kind: StringName in [&"gold_ore", &"coal"]:
		assert_bool(_kinds(floor).values().has(kind)).override_failure_message("gold and coal are there too").is_true()


func test_a_lesser_pickaxe_is_told_it_wants_a_better_one_and_spends_nothing() -> void:
	GameState.add_item(&"wooden_sword")
	for pick: StringName in [&"pickaxe", &"copper_pickaxe"]:
		GameState.add_item(pick)
	var floor: AreaController = _floor(EMBER_FLOOR)
	var ember: Rock = _rock_of(floor, &"ember_ore")
	_face(floor, ember)
	for pick: StringName in [&"pickaxe", &"copper_pickaxe"]:
		GameState.equip(pick)
		_heard.clear()
		assert_bool(floor.use_item()).override_failure_message("%s: no blow" % pick).is_false()
		assert_str(floor.hud.message_text()).is_equal(ToolUse.PICK_WEAK)
		assert_array(_heard).contains([&"nope"])
		assert_int(ember.blows_left).override_failure_message("%s leaves it whole" % pick).is_equal(4)
		assert_float(GameState.energy).override_failure_message("%s spends nothing" % pick).is_equal(GameState.max_energy())
		assert_bool(floor.player.motor.is_attacking()).is_false()
	# The other rocks of the floor are any pickaxe's, as on every floor.
	var gold: Rock = _rock_of(floor, &"gold_ore")
	_face(floor, gold)
	assert_bool(floor.use_item()).override_failure_message("the copper pickaxe strikes gold").is_true()


func test_the_iron_pickaxe_breaks_ember_ore_in_two_blows_and_the_ore_lies_there() -> void:
	GameState.add_item(&"wooden_sword")
	GameState.add_item(&"iron_pickaxe")
	GameState.equip(&"iron_pickaxe")
	var floor: AreaController = _floor(EMBER_FLOOR)
	floor.roll_extra_ore = func() -> float: return 1.0
	var ember: Rock = _rock_of(floor, &"ember_ore")
	_face(floor, ember)
	var points: float = float(GameState.skill_points.get(Skills.MINING, 0))
	assert_bool(floor.use_item()).is_true()
	assert_bool(ember.broken).is_false()
	_finish(floor)
	assert_bool(floor.use_item()).is_true()
	assert_bool(ember.broken).override_failure_message("two blows of the Iron Pickaxe").is_true()
	_finish(floor)
	assert_float(GameState.energy).override_failure_message("two blows' energy").is_equal(GameState.max_energy() - 4.0)
	assert_float(float(GameState.skill_points.get(Skills.MINING, 0)) - points).override_failure_message("a rock of ore is a point of Mining").is_equal(1.0)
	var drop: ItemDrop = _drop_at(floor, ember.cell())
	assert_object(drop).override_failure_message("the ore lies where the rock stood").is_not_null()
	assert_that(drop.item_id).is_equal(&"ember_ore")
	assert_int(drop.count).is_equal(1)
	floor.player.motor.place(ember.cell())
	floor.player.sync_from_motor()
	assert_int(floor.collect_pickups()).is_equal(1)
	assert_int(GameState.item_count(&"ember_ore")).is_equal(1)
	assert_bool(GameState.is_rock_broken(floor.area_id, ember.cell())).is_true()


func test_the_ember_pickaxe_breaks_ember_ore_in_one_blow() -> void:
	GameState.add_item(&"ember_pickaxe")
	GameState.equip(&"ember_pickaxe")
	var floor: AreaController = _floor(EMBER_FLOOR)
	var ember: Rock = _rock_of(floor, &"ember_ore")
	_face(floor, ember)
	assert_bool(floor.use_item()).is_true()
	assert_bool(ember.broken).override_failure_message("one blow").is_true()
	_finish(floor)
	assert_float(GameState.energy).is_equal(GameState.max_energy() - 2.0)


func test_the_furnace_makes_ember_bars_overnight() -> void:
	GameState.add_item(&"ember_ore", 7)
	GameState.add_item(&"coal", 3)
	GameState.set_flag(Crafting.furnished_flag(&"furnace"), true)
	var home: AreaController = _load(HOME)
	Steps.stand_before(home, "Furnace")
	assert_bool(home.interact()).is_true()
	assert_str(home.hud.dialogue.shown_text()).is_equal(Furnace.COLD_WORDS)
	var line: int = -1
	var options: PackedStringArray = home.hud.dialogue.shown_options()
	for index: int in options.size():
		if options[index].contains("Ember Bar"):
			line = index
	assert_int(line).override_failure_message("the Ember Bar is on the furnace's list: %s" % [options]).is_equal(3)
	home.hud.dialogue.move_cursor(line)
	home.hud.dialogue.confirm()
	home.hud.dialogue.confirm()
	assert_bool(home.is_talking()).is_false()
	assert_int(GameState.furnace().count).override_failure_message("seven ore and three coal: two bars").is_equal(2)
	assert_that(GameState.furnace().item).is_equal(&"ember_bar")
	assert_int(GameState.item_count(&"ember_ore")).is_equal(1)
	assert_int(GameState.item_count(&"coal")).is_equal(1)
	assert_bool(GameState.furnace().is_burning(GameState.day)).override_failure_message("not today").is_true()
	GameState.start_next_day()
	Steps.stand_before(home, "Furnace")
	assert_bool(home.interact()).is_true()
	assert_array(Array(home.hud.dialogue.shown_options())).is_equal([Furnace.TAKE_WORDS, Furnace.LEAVE_WORDS])
	home.hud.dialogue.confirm()
	assert_int(GameState.item_count(&"ember_bar")).is_equal(2)
	assert_bool(GameState.furnace().is_empty()).is_true()


func test_the_ember_tools_are_known_once_an_ember_bar_is_found_and_end_the_make_tab() -> void:
	var make: Callable = func() -> Array:
		return Crafting.of_tab(GameState.known_crafts(Crafting.WORKBENCH), Crafting.TAB_MAKE).map(func(recipe: Dictionary) -> String: return str(recipe["id"]))
	for id: String in ["ember_hoe", "ember_watering_can", "ember_pickaxe"]:
		assert_bool((make.call() as Array).has(id)).override_failure_message("%s: no Ember Bar yet" % id).is_false()
	GameState.add_item(&"ember_ore", 3)
	assert_bool((make.call() as Array).has("ember_pickaxe")).override_failure_message("the ore is not the bar").is_false()
	GameState.add_item(&"ember_bar", 1)
	assert_array((make.call() as Array).slice(-3)).is_equal(["ember_hoe", "ember_watering_can", "ember_pickaxe"])
	# At the workbench, the last three lines of the "Make" tab.
	var home: AreaController = _load(HOME)
	Steps.stand_before(home, "Workbench")
	assert_bool(home.interact()).is_true()
	var menu: CraftMenu = home.hud.craft_menu
	assert_that(menu.tab).is_equal(Crafting.TAB_MAKE)
	var ids: Array = menu.entries().map(func(recipe: Dictionary) -> String: return str(recipe["id"]))
	assert_array(ids.slice(-3)).is_equal(["ember_hoe", "ember_watering_can", "ember_pickaxe"])


func test_a_tool_made_from_the_one_in_hand_takes_its_place_and_its_slot() -> void:
	GameState.add_item(&"wooden_sword")
	GameState.add_item(&"iron_hoe")
	GameState.add_item(&"iron_watering_can")
	GameState.add_item(&"iron_pickaxe")
	GameState.add_item(&"water", 5)
	GameState.add_item(&"ember_bar", 7)
	GameState.equip(&"iron_pickaxe")
	var slot_of: Callable = func(id: StringName) -> int:
		var entries: Array[Dictionary] = GameState.hand_entries()
		for index: int in entries.size():
			if StringName(str(entries[index].get("id", ""))) == id:
				return index
		return -1
	var pick_slot: int = slot_of.call(&"iron_pickaxe")
	var can_slot: int = slot_of.call(&"iron_watering_can")
	assert_int(pick_slot).is_greater_equal(0)
	assert_str(GameState.craft(&"ember_pickaxe")).is_empty()
	assert_int(GameState.item_count(&"iron_pickaxe")).override_failure_message("the iron one is gone").is_equal(0)
	assert_int(GameState.item_count(&"ember_bar")).is_equal(4)
	assert_that(GameState.equipped).override_failure_message("the new pickaxe is in his hand").is_equal(&"ember_pickaxe")
	assert_int(slot_of.call(&"ember_pickaxe")).override_failure_message("in the iron one's slot").is_equal(pick_slot)
	# One not in his hand stays out of it, in its tool's slot; the water goes on in the new can.
	assert_str(GameState.craft(&"ember_watering_can")).is_empty()
	assert_that(GameState.equipped).is_equal(&"ember_pickaxe")
	assert_int(slot_of.call(&"ember_watering_can")).is_equal(can_slot)
	assert_int(GameState.item_count(&"water")).is_equal(5)
	assert_str(GameState.craft(&"ember_hoe")).is_empty()
	assert_int(GameState.item_count(&"ember_bar")).is_equal(0)
	# Without the iron one before it, it can't be made.
	GameState.add_item(&"ember_bar", 3)
	assert_str(GameState.craft(&"ember_pickaxe")).is_equal(Crafting.LACKING_WORDS)


func test_the_ember_hoe_tills_four_cells_a_stroke() -> void:
	GameState.add_item(&"ember_hoe")
	GameState.equip(&"ember_hoe")
	var farm: AreaController = _load(FARM)
	_stand(farm, PLOT + Vector2i(0, 1), Vector2.RIGHT)
	assert_bool(farm.use_item()).is_true()
	for x: int in [1, 2, 3, 4]:
		assert_that(GameState.farm().state_of(Vector2i(x, 1))).override_failure_message("cell %d" % x).is_equal(Farm.TILLED)
	assert_that(GameState.farm().state_of(Vector2i(5, 1))).is_equal(Farm.BARE)
	assert_float(GameState.energy).override_failure_message("one stroke's energy for four").is_equal(GameState.max_energy() - 2.0)


func test_the_ember_can_waters_four_cells_with_one_pour() -> void:
	GameState.add_item(&"ember_watering_can")
	GameState.add_item(&"water", 10)
	GameState.equip(&"ember_watering_can")
	for x: int in 6:
		GameState.till_soil(Vector2i(x, 1))
	var farm: AreaController = _load(FARM)
	_stand(farm, PLOT + Vector2i(0, 1), Vector2.RIGHT)
	assert_bool(farm.use_item()).is_true()
	for x: int in [1, 2, 3, 4]:
		assert_bool(GameState.farm().is_watered(Vector2i(x, 1))).override_failure_message("cell %d" % x).is_true()
	assert_bool(GameState.farm().is_watered(Vector2i(5, 1))).is_false()
	assert_int(GameState.item_count(&"water")).override_failure_message("one pour for four").is_equal(9)


func test_tilda_buys_the_ore_for_twelve_and_the_bar_for_forty() -> void:
	var price: Dictionary = {}
	for bought: Dictionary in Shop.bought_things(DataRegistry.get_shop(&"tilda")):
		price[StringName(str(bought["item"]))] = int(bought["price"])
	assert_int(int(price.get(&"ember_ore", 0))).is_equal(12)
	assert_int(int(price.get(&"ember_bar", 0))).is_equal(40)
	assert_int(int(price[&"ember_bar"])).override_failure_message("a bar is worth more than its three ore").is_greater(3 * int(price[&"ember_ore"]))
	GameState.add_item(&"ember_ore", 2)
	GameState.add_item(&"ember_bar", 1)
	var shop: AreaController = _load(SHOP)
	assert_bool(shop.open_shop(&"tilda", Shop.SELL)).is_true()
	var counter: ShopMenu = shop.hud.shop_menu
	assert_array(Array(counter.shown_lines())).is_equal(["> Ember Ore x2: 12 coins each", "  Ember Bar x1: 40 coins each"])
	assert_bool(counter.confirm()).is_true()
	assert_int(GameState.item_count(&"coin")).is_equal(12)
	assert_int(GameState.item_count(&"ember_ore")).is_equal(1)
	counter.move_cursor(1)
	assert_bool(counter.confirm()).is_true()
	assert_int(GameState.item_count(&"coin")).is_equal(52)
	assert_int(GameState.item_count(&"ember_bar")).is_equal(0)


# --- Helpers -------------------------------------------------------------------------------

func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	(_area as AreaController).travel = func(_to: String) -> void: pass
	return _area


func _floor(number: int) -> AreaController:
	var area_id: StringName = GameState.mine_rules().area_of(number)
	GameState.go_to(area_id, MineRules.ARRIVAL)
	return _load(WorldPaths.scene_for(area_id))


func _stand(area: AreaController, cell: Vector2i, way: Vector2) -> void:
	area.player.motor.place(cell)
	area.player.face(way)


func _finish(area: AreaController) -> void:
	for i: int in 40:
		area.player.motor.step(Vector2.ZERO, FRAME)


func _open_beside(area: AreaController, cell: Vector2i) -> Array:
	for side: Vector2i in SIDES:
		var at: Vector2i = cell + side
		if area.grid.in_bounds(at) and not area.grid.is_solid(at) and not area.terrain.is_occupied(at) \
				and area.grid.height_at(at) == area.grid.height_at(cell):
			return [at, Vector2(-side)]
	return []


func _face(area: AreaController, rock: Rock) -> void:
	var where: Array = _open_beside(area, rock.cell())
	area.player.motor.place(where[0])
	area.player.face(where[1])


func _rock_of(area: AreaController, kind: StringName) -> Rock:
	for rock: Rock in area.rocks():
		if rock.kind == kind and not rock.broken and rock.cell() != area.ladder_cell() \
				and not _open_beside(area, rock.cell()).is_empty():
			return rock
	fail("no %s rock to get at" % kind)
	return null


func _kinds(area: AreaController) -> Dictionary:
	var out: Dictionary = {}
	for rock: Rock in area.rocks():
		out[rock.cell()] = rock.kind
	return out


func _drop_at(area: AreaController, cell: Vector2i) -> ItemDrop:
	for child: Node in area.interactables.get_children():
		if child is ItemDrop and not (child as ItemDrop).taken and GridBody.cell_of(child.position + Vector2(8, 8)) == cell:
			return child
	return null


func _on_sound(id: StringName) -> void:
	_heard.append(id)
