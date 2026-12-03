extends GdUnitTestSuite
## Dropping from the Tab menu's Pack list (the drop-and-double plan, 2026-12-03): choosing a line
## asks "Drop Turnip x23?", Yes or No; yes lays the whole stack at his feet as a LeftItem, kept
## in the flags through leaving and a save, and taken back as any pickup. Quest things, keys,
## coins and kits are never dropped. The can's water goes with the last can. What was in hand
## leaves its slot on the bar empty. Uses a save slot of its own.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const VILLAGE: String = "res://world/areas/village/village.tscn"
const FIELD: String = "res://world/areas/south_field/south_field.tscn"
const TEST_SLOT: int = 966
const SPOT: Vector2i = Vector2i(20, 22)

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	Quests.refresh()
	GameState.set_time(600.0)
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = TEST_SLOT


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	GameState.clear()


func test_yes_by_keys_lays_the_whole_stack_at_his_feet() -> void:
	GameState.add_item(&"stone", 6)
	GameState.add_item(&"turnip", 23)
	var village: AreaController = _village()
	var menu: ItemMenu = _pack(village)
	menu.move_cursor(1)
	assert_that(menu.selected_id()).is_equal(&"turnip")
	menu._unhandled_input(_action(&"ui_accept"))
	assert_bool(menu.is_asking()).is_true()
	assert_str(menu.question_text()).is_equal("Drop Turnip x23?")
	assert_array(Array(menu.shown_lines())).is_equal(["Drop Turnip x23?", "  Yes", "> No"])
	assert_that(menu.shown_icons()[0]).is_equal(ItemIcons.name_for(&"turnip"))
	assert_str(menu.help_text()).is_equal(ItemMenu.ASK_HELP)
	# Up to "Yes", and Enter.
	menu._unhandled_input(_action(&"move_up"))
	assert_int(menu.answer).is_equal(ItemMenu.YES)
	menu._unhandled_input(_action(&"ui_accept"))
	assert_int(GameState.item_count(&"turnip")).is_equal(0)
	assert_int(GameState.item_count(&"stone")).override_failure_message("only that stack").is_equal(6)
	var left: LeftItem = _left(village, &"turnip")
	assert_object(left).override_failure_message("it lies at his feet").is_not_null()
	assert_that(left.cell()).is_equal(SPOT)
	assert_int(left.count).is_equal(23)
	assert_array(Array(village.hud.notice_lines())).contains(["You set down Turnip x23."])
	# The list stays open, without the turnips.
	assert_bool(menu.is_open()).is_true()
	assert_bool(menu.is_asking()).is_false()
	assert_array(Array(menu.shown_lines())).is_equal(["> Stone x6"])


func test_by_the_mouse_a_click_asks_and_a_click_on_yes_drops() -> void:
	GameState.add_item(&"wooden_sword")
	GameState.add_item(&"pickaxe")
	var village: AreaController = _village()
	var menu: ItemMenu = _pack(village)
	await await_idle_frame()
	var list: Label = menu.get_node(^"Panel/List")
	menu._unhandled_input(_click(list, 1))
	assert_bool(menu.is_asking()).is_true()
	assert_str(menu.question_text()).is_equal("Drop the Pickaxe?")
	# Pointing at "Yes" (the line under the question) lights it; a click on the question does nothing.
	menu._unhandled_input(_point(list, 1))
	assert_int(menu.answer).is_equal(ItemMenu.YES)
	menu._unhandled_input(_point(list, 0))
	assert_int(menu.answer).is_equal(ItemMenu.YES)
	menu._unhandled_input(_click(list, 1))
	assert_int(GameState.item_count(&"pickaxe")).is_equal(0)
	assert_object(_left(village, &"pickaxe")).is_not_null()
	assert_array(Array(village.hud.notice_lines())).contains(["You set down the Pickaxe."])
	# A click on "No" drops nothing.
	menu._unhandled_input(_click(list, 0))
	assert_str(menu.question_text()).is_equal("Drop the Wooden Sword?")
	menu._unhandled_input(_click(list, 2))
	assert_bool(menu.is_asking()).is_false()
	assert_int(GameState.item_count(&"wooden_sword")).is_equal(1)


func test_quest_things_keys_coins_and_kits_are_never_dropped() -> void:
	for id: StringName in [&"coin", &"small_key", &"weavers_shuttle", &"well_kit"]:
		GameState.add_item(id, 3 if id == &"coin" else 1)
	var pack: Array = GameState.inventory.duplicate(true)
	var village: AreaController = _village()
	var menu: ItemMenu = _pack(village)
	for line: int in menu.items.size():
		menu.selected = line
		assert_that(menu.confirm()).is_equal(&"")
		assert_bool(menu.is_asking()).override_failure_message("%s: nothing asked" % menu.selected_id()).is_false()
		assert_str(menu.help_text()).is_equal(PackList.CANT_DROP)
		assert_int(GameState.drop_item(menu.selected_id(), &"village", SPOT)).is_equal(0)
	# Moving on, the help is as it was.
	menu.move_cursor(1)
	assert_str(menu.help_text()).is_equal(ItemMenu.HELP[ItemMenu.PACK])
	assert_array(GameState.inventory).is_equal(pack)
	assert_array(LeftItems.lying_in(GameState.flags, &"village")).is_empty()


func test_what_is_dropped_is_kept_through_leaving_and_a_save_and_taken_back() -> void:
	GameState.add_item(&"copper_ore", 12)
	var village: AreaController = _village()
	assert_int(village.drop_from_pack(&"copper_ore")).is_equal(12)
	GameState.go_to(&"south_field", &"north_road")
	var field: AreaController = _load(FIELD)
	assert_object(_left(field, &"copper_ore")).is_null()
	assert_int(SaveSystem.save_game()).is_equal(OK)
	GameState.clear()
	GameState.new_game()
	assert_int(SaveSystem.load_game()).is_equal(OK)
	GameState.update_player(&"village", SPOT)
	village = _load(VILLAGE)
	var left: LeftItem = _left(village, &"copper_ore")
	assert_object(left).is_not_null()
	assert_int(left.count).is_equal(12)
	# Standing on it, interact takes it back, whole, and it is gone for good.
	assert_bool(village.interact()).is_true()
	assert_int(GameState.item_count(&"copper_ore")).is_equal(12)
	assert_array(LeftItems.lying_in(GameState.flags, &"village")).is_empty()


func test_dropped_where_the_same_lies_it_is_one_pile() -> void:
	GameState.add_item(&"stone", 5)
	var village: AreaController = _village()
	village.drop_from_pack(&"stone")
	GameState.add_item(&"stone", 4)
	village.drop_from_pack(&"stone")
	assert_int(_left(village, &"stone").count).is_equal(9)
	var piles: int = 0
	for child: Node in village.interactables.get_children():
		if child is LeftItem and (child as LeftItem).item_id == &"stone":
			piles += 1
	assert_int(piles).is_equal(1)


func test_the_cans_water_is_poured_out_with_the_last_can() -> void:
	GameState.add_item(&"watering_can")
	GameState.add_item(&"copper_watering_can")
	GameState.add_item(&"water", 8)
	assert_int(GameState.drop_item(&"watering_can", &"village", SPOT)).is_equal(1)
	assert_int(GameState.item_count(&"water")).override_failure_message("the other can still holds it").is_equal(8)
	assert_int(GameState.drop_item(&"copper_watering_can", &"village", SPOT)).is_equal(1)
	assert_int(GameState.item_count(&"water")).override_failure_message("poured out with the last can").is_equal(0)
	var lying: Array = []
	for pile: Dictionary in LeftItems.lying_in(GameState.flags, &"village"):
		lying.append(String(pile["item"]))
	assert_array(lying).override_failure_message("no water lies on the ground").is_equal(["copper_watering_can", "watering_can"])


func test_what_was_in_hand_leaves_its_slot_empty_and_comes_back_to_it() -> void:
	for id: StringName in [&"wooden_sword", &"bow", &"hoe"]:
		GameState.add_item(id)
	GameState.add_item(&"arrow", 10)
	GameState.equip(&"bow")
	var slots_before: Array = _slot_ids()
	var village: AreaController = _village()
	village.drop_from_pack(&"bow")
	assert_that(GameState.equipped).override_failure_message("the hand is the sword again").is_equal(&"")
	var bow_slot: int = slots_before.find("bow")
	var slots: Array = _slot_ids()
	assert_str(str(slots[bow_slot])).override_failure_message("its slot stays empty").is_equal("")
	assert_str(str(slots[slots_before.find("hoe")])).is_equal("hoe")
	assert_int(GameState.item_count(&"arrow")).override_failure_message("arrows are a stack of their own").is_equal(10)
	assert_bool(village.interact()).is_true()
	assert_array(_slot_ids()).override_failure_message("taken back, in its own slot").is_equal(slots_before)


func test_with_every_sword_dropped_the_left_click_swings_nothing() -> void:
	GameState.add_item(&"wooden_sword")
	var village: AreaController = _village()
	village.drop_from_pack(&"wooden_sword")
	assert_bool(PlayerController.best_sword().is_empty()).is_true()
	assert_bool(village.player.swing()).is_false()
	assert_bool(village.player.motor.is_attacking()).is_false()


func test_twice_the_old_stacks_but_coins_keys_and_water() -> void:
	var limits: Dictionary = {"bread": 20, "wild_berries": 40, "copper_ore": 60, "wood": 100, "stone": 100,
		"dirt_path": 198, "arrow": 60, "bomb": 20, "turnip": 60, "coin": 999, "small_key": 9, "water": 10}
	for id: String in limits:
		assert_int(Inventory.capacity(DataRegistry.get_item(StringName(id)))).override_failure_message(id).is_equal(int(limits[id]))
	assert_int(Inventory.capacity(DataRegistry.get_item(&"pickaxe"))).override_failure_message("one of a tool").is_equal(1)
	# The pack takes a hundred stone and no more.
	assert_int(GameState.add_item(&"stone", 150)).is_equal(100)


func _village() -> AreaController:
	GameState.update_player(&"village", SPOT)
	return _load(VILLAGE)


func _pack(village: AreaController) -> ItemMenu:
	assert_bool(village.open_item_menu()).is_true()
	var menu: ItemMenu = village.hud.item_menu
	if menu.list != ItemMenu.PACK:
		menu.switch_list()
	return menu


func _left(area: AreaController, item_id: StringName) -> LeftItem:
	for child: Node in area.interactables.get_children():
		if child is LeftItem and (child as LeftItem).item_id == item_id and not (child as LeftItem).taken():
			return child
	return null


func _slot_ids() -> Array:
	var out: Array = []
	for entry: Dictionary in GameState.hand_entries():
		out.append(str(entry.get("id", "")))
	return out


func _action(action: StringName) -> InputEventAction:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = true
	return event


func _at(label: Label, line: int) -> Vector2:
	return label.get_global_transform_with_canvas() * Vector2(4.0, MenuInput.line_height(label) * (float(line) + 0.5))


func _click(label: Label, line: int) -> InputEventMouseButton:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = _at(label, line)
	event.global_position = event.position
	return event


func _point(label: Label, line: int) -> InputEventMouseMotion:
	var event: InputEventMouseMotion = InputEventMouseMotion.new()
	event.position = _at(label, line)
	event.global_position = event.position
	return event


func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	return _area
