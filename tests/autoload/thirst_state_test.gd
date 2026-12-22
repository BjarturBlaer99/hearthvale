extends GdUnitTestSuite
## Thirst, water, searching, lean shops and the night after a day without food, in the game's
## state (the wasteland pivot, N4). What the area and the HUD make of them is
## tests/world/thirst_world_test.gd's.

var _thirst_news: Array = []


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	_thirst_news.clear()
	EventBus.thirst_changed.connect(_on_thirst)


func after_test() -> void:
	EventBus.thirst_changed.disconnect(_on_thirst)
	GameState.clear()


func _on_thirst(current: float, maximum: float) -> void:
	_thirst_news.append([current, maximum])


func test_a_new_game_has_drunk_and_the_day_and_work_dry_him() -> void:
	assert_float(GameState.thirst).is_equal(100.0)
	assert_float(GameState.max_thirst()).is_equal(100.0)
	# An hour of the clock: a day is 20 hours in 14 minutes, so an hour is 42 seconds.
	var hour: float = 14.0 * 60.0 / 20.0
	GameState.advance_time(hour)
	assert_float(GameState.thirst).is_equal_approx(97.5, 0.01)
	GameState.spend_energy(100.0)
	assert_float(GameState.thirst).is_equal_approx(82.5, 0.01)
	# A clock set by hand (a test, a scenario) dries nothing: only time that passes does.
	GameState.set_time(900.0)
	assert_float(GameState.thirst).is_equal_approx(82.5, 0.01)
	# The news comes when the bar moves by a whole point, not at every drop.
	_thirst_news.clear()
	GameState.set_thirst(82.4)
	GameState.set_thirst(82.3)
	assert_array(_thirst_news).override_failure_message("no news of a tenth of a point").is_empty()
	GameState.set_thirst(81.0)
	assert_array(_thirst_news).is_equal([[81.0, 100.0]])
	GameState.set_thirst(-5.0)
	assert_float(GameState.thirst).is_equal(0.0)
	GameState.set_thirst(500.0)
	assert_float(GameState.thirst).is_equal(100.0)


func test_thirsty_work_costs_more_and_never_a_heart() -> void:
	var swing: float = GameState.energy_cost(EnergyRules.SWING)
	assert_float(swing).is_equal(0.5)
	GameState.set_thirst(29.0)
	assert_float(GameState.thirst_factor()).is_equal(1.25)
	assert_float(GameState.energy_cost(EnergyRules.SWING)).is_equal(swing * 1.25)
	for action: String in EnergyRules.COSTS:
		if action == EnergyRules.SPRINT:
			continue
		assert_float(GameState.energy_cost(action)).override_failure_message("%s costs a quarter more" % action).is_equal_approx(GameState.energy_rules().cost(action) * 1.25, 0.0001)
	GameState.set_thirst(0.0)
	assert_float(GameState.energy_cost(EnergyRules.SWING)).override_failure_message("parched, half as much again").is_equal(swing * 1.5)
	# Parched through a whole day's clock, work and a night: every heart is still there.
	var hearts: int = GameState.health
	GameState.advance_time(14.0 * 60.0)
	GameState.spend_energy(250.0)
	GameState.start_next_day()
	GameState.advance_time(300.0)
	assert_int(GameState.health).override_failure_message("thirst never costs a heart").is_equal(hearts)
	assert_int(GameState.hearts_max).is_equal(3)
	assert_float(GameState.thirst).is_equal(0.0)
	assert_bool(GameState.is_exhausted()).override_failure_message("and an empty thirst bar is no collapse").is_false()


func test_a_night_takes_a_little_and_a_drink_gives_it_back() -> void:
	GameState.start_next_day()
	assert_float(GameState.thirst).is_equal(90.0)
	GameState.set_thirst(40.0)
	GameState.add_item(GameState.SWEET_WATER, 2)
	assert_str(GameState.drink()).is_equal(ThirstRules.DRANK_WORDS)
	assert_float(GameState.thirst).is_equal(75.0)
	assert_int(GameState.item_count(GameState.SWEET_WATER)).is_equal(1)
	assert_bool(GameState.ate_today).override_failure_message("a drink is no meal").is_false()
	GameState.set_thirst(100.0)
	assert_str(GameState.drink()).is_equal(ThirstRules.NOT_THIRSTY_WORDS)
	assert_int(GameState.item_count(GameState.SWEET_WATER)).override_failure_message("none is wasted on a full bar").is_equal(1)
	GameState.set_thirst(50.0)
	GameState.add_item(GameState.SWEET_WATER, -1)
	assert_str(GameState.drink()).is_equal(ThirstRules.NO_WATER_WORDS)
	GameState.add_item(GameState.DITCH_WATER, 2)
	assert_str(GameState.drink()).override_failure_message("ditch water is never drunk").is_equal(ThirstRules.FOUL_WORDS)
	assert_bool(GameState.eat(GameState.DITCH_WATER)).is_false()
	assert_int(GameState.item_count(GameState.DITCH_WATER)).is_equal(2)
	assert_float(GameState.thirst).is_equal(50.0)


func test_food_that_is_wet_quenches_a_little_and_counts_as_a_meal() -> void:
	GameState.set_thirst(50.0)
	GameState.set_energy(100.0)
	GameState.add_item(&"milk", 1)
	assert_bool(GameState.eat(&"milk")).is_true()
	assert_float(GameState.thirst).is_equal(70.0)
	assert_bool(GameState.ate_today).is_true()
	# With energy and hearts full, a thirsty hero may still drink his milk; with all three full, not.
	GameState.set_energy(GameState.max_energy())
	GameState.add_item(&"milk", 1)
	assert_bool(GameState.eat(&"milk")).is_true()
	GameState.set_thirst(100.0)
	GameState.add_item(&"milk", 1)
	assert_bool(GameState.eat(&"milk")).override_failure_message("nothing it would help").is_false()
	GameState.add_item(&"bread", 1)
	GameState.set_thirst(10.0)
	assert_bool(GameState.eat(&"bread")).override_failure_message("dry bread is no help to thirst alone").is_false()


func test_a_well_fills_him_and_his_flask() -> void:
	GameState.set_thirst(20.0)
	var first: Dictionary = GameState.use_water(ThirstRules.CLEAN)
	assert_dict(first).override_failure_message("without a flask he only drinks").is_equal({"words": ThirstRules.WELL_DRANK_WORDS, "done": true})
	assert_float(GameState.thirst).is_equal(100.0)
	assert_int(GameState.item_count(GameState.SWEET_WATER)).is_equal(0)
	assert_dict(GameState.use_water(ThirstRules.CLEAN)).is_equal({"words": ThirstRules.WELL_NO_THIRST_WORDS, "done": false})
	GameState.add_item(GameState.FLASK, 1)
	assert_bool(GameState.has_flask()).is_true()
	assert_dict(GameState.use_water(ThirstRules.CLEAN)).is_equal({"words": ThirstRules.WELL_FILLED_WORDS, "done": true})
	assert_int(GameState.item_count(GameState.SWEET_WATER)).is_equal(4)
	assert_dict(GameState.use_water(ThirstRules.CLEAN)).is_equal({"words": ThirstRules.WELL_NOTHING_WORDS, "done": false})
	GameState.set_thirst(60.0)
	GameState.add_item(GameState.SWEET_WATER, -3)
	GameState.add_item(GameState.DITCH_WATER, 3)
	assert_dict(GameState.use_water(ThirstRules.CLEAN)).is_equal({"words": ThirstRules.WELL_BOTH_WORDS, "done": true})
	assert_int(GameState.item_count(GameState.SWEET_WATER)).is_equal(4)
	assert_int(GameState.item_count(GameState.DITCH_WATER)).override_failure_message("the ditch water is poured out").is_equal(0)
	assert_float(GameState.thirst).is_equal(100.0)


func test_foul_water_only_fills_the_flask() -> void:
	GameState.set_thirst(20.0)
	assert_dict(GameState.use_water(ThirstRules.FOUL)).is_equal({"words": ThirstRules.DITCH_NO_FLASK_WORDS, "done": false})
	assert_float(GameState.thirst).override_failure_message("he never drinks it").is_equal(20.0)
	GameState.add_item(GameState.FLASK, 1)
	GameState.add_item(GameState.SWEET_WATER, 1)
	assert_dict(GameState.use_water(ThirstRules.FOUL)).is_equal({"words": ThirstRules.DITCH_FILLED_WORDS, "done": true})
	assert_int(GameState.item_count(GameState.DITCH_WATER)).is_equal(3)
	assert_int(GameState.item_count(GameState.SWEET_WATER)).is_equal(1)
	assert_dict(GameState.use_water(ThirstRules.FOUL)).is_equal({"words": ThirstRules.DITCH_FULL_WORDS, "done": false})
	assert_float(GameState.thirst).is_equal(20.0)
	# The stacks hold no more than the flask does.
	assert_int(int(DataRegistry.get_item(GameState.SWEET_WATER)["max_stack"])).is_equal(GameState.thirst_rules().flask)
	assert_int(int(DataRegistry.get_item(GameState.DITCH_WATER)["max_stack"])).is_equal(GameState.thirst_rules().flask)


func test_boiling_is_a_recipe_of_the_hearth_and_no_dish() -> void:
	# The hearth's own conversation is tried in tests/world/thirst_world_test.gd.
	var recipe: Dictionary = DataRegistry.get_recipe(&"boiled_water")
	assert_bool(Cooking.is_plain(recipe)).is_true()
	assert_bool(Cooking.is_taught(recipe)).override_failure_message("known from the first day").is_false()
	assert_bool(Cooking.is_dish(DataRegistry.entries(&"recipes"), "sweet_water")).override_failure_message("boiled water is no dish: a better cook gets no more from it").is_false()
	assert_bool(Cooking.is_dish(DataRegistry.entries(&"recipes"), "bread")).is_true()
	assert_bool(Cooking.can_cook(recipe, {"ditch_water": 1})).is_true()
	assert_bool(Cooking.can_cook(recipe, {"sweet_water": 3})).is_false()
	var hearth: Dictionary = Cooking.dialogue([recipe], {"sweet_water": DataRegistry.get_item(&"sweet_water"), "ditch_water": DataRegistry.get_item(&"ditch_water")})
	var boil: Dictionary = hearth["nodes"][Cooking.ASK]["options"][0]
	assert_str(str(boil["text"])).is_equal("Sweet Water (1 Ditch Water)")
	for effect: Dictionary in boil["effects"]:
		assert_str(str(effect["type"])).override_failure_message("boiling water is no practice at cooking").is_not_equal("practise")
	assert_float(GameState.food_energy(GameState.SWEET_WATER)).is_equal(0.0)


func test_water_is_poured_out_not_dropped_and_the_flask_is_kept() -> void:
	GameState.add_item(GameState.FLASK, 1)
	GameState.add_item(GameState.DITCH_WATER, 3)
	assert_str(PackList.why_not_drop(DataRegistry.get_item(GameState.FLASK))).is_equal(PackList.CANT_DROP)
	assert_int(GameState.drop_item(GameState.FLASK, &"village", Vector2i(10, 10))).is_equal(0)
	assert_str(PackList.drop_question(DataRegistry.get_item(GameState.DITCH_WATER), 3)).is_equal("Pour out Ditch Water x3?")
	assert_int(GameState.drop_item(GameState.DITCH_WATER, &"village", Vector2i(10, 10))).is_equal(3)
	assert_int(GameState.item_count(GameState.DITCH_WATER)).is_equal(0)
	assert_bool(GameState.get_flag(LeftItems.lying_flag(&"village", Vector2i(10, 10), GameState.DITCH_WATER), 0) == 0).override_failure_message("nothing lies where it was poured").is_true()
	# Neither water goes in a chest, nor the flask.
	for id: StringName in [GameState.FLASK, GameState.SWEET_WATER, GameState.DITCH_WATER]:
		assert_bool(Store.KEPT_OUT.has(str(DataRegistry.get_item(id)["type"]))).override_failure_message("%s stays out of a chest" % id).is_true()
	# And none of them is ever in hand: the bar is for what is held.
	for id: StringName in [GameState.FLASK, GameState.SWEET_WATER, GameState.DITCH_WATER, &"scrap", &"wire", &"glass"]:
		assert_bool(Inventory.EQUIPPABLE_TYPES.has(str(DataRegistry.get_item(id)["type"]))).override_failure_message("%s is not for the item bar" % id).is_false()


func test_a_night_without_food_gives_back_only_part_of_his_energy() -> void:
	GameState.set_energy(40.0)
	assert_bool(GameState.ate_today).is_false()
	GameState.sleep()
	assert_float(GameState.energy).override_failure_message("three quarters of the bar").is_equal(225.0)
	assert_bool(GameState.slept_hungry).is_true()
	assert_int(GameState.health).override_failure_message("hearts are whole all the same").is_equal(GameState.max_health())
	# Having eaten, the whole bar; and each day asks anew.
	GameState.add_item(&"bread", 1)
	assert_bool(GameState.eat(&"bread")).is_true()
	assert_bool(GameState.ate_today).is_true()
	GameState.set_energy(10.0)
	GameState.sleep()
	assert_float(GameState.energy).is_equal(GameState.max_energy())
	assert_bool(GameState.slept_hungry).is_false()
	assert_bool(GameState.ate_today).override_failure_message("a new day, not yet eaten").is_false()
	GameState.sleep()
	assert_float(GameState.energy).is_equal(225.0)
	# A collapse is as it was: half a bar, whatever he ate.
	GameState.collapse()
	assert_float(GameState.energy).is_equal(150.0)
	assert_float(GameState.energy_rules().unfed_share).is_equal(0.75)
	assert_float(GameState.energy_rules().slept_energy(true)).is_equal(300.0)
	assert_float(GameState.energy_rules().slept_energy(false)).is_equal(225.0)


func test_a_search_gives_what_the_save_the_day_and_the_place_roll() -> void:
	GameState.mine().number = 4242
	var kind: Dictionary = DataRegistry.get_searchable(&"trunk")
	var due: Array[Dictionary] = Scavenge.roll(4242, 1, "village/5,13", kind)
	assert_bool(GameState.is_searched(&"village", Vector2i(5, 13), &"trunk")).is_false()
	var places: Array = []
	EventBus.place_searched.connect(func(place: String) -> void: places.append(place))
	var found: Array[Dictionary] = GameState.search(&"village", Vector2i(5, 13), &"trunk")
	assert_array(found).is_equal(due)
	assert_array(places).is_equal(["village/5,13"])
	for one: Dictionary in found:
		assert_int(GameState.item_count(StringName(str(one["item"])))).override_failure_message("%s is in the pack" % one["item"]).is_equal(int(one["count"]))
	assert_bool(GameState.is_searched(&"village", Vector2i(5, 13), &"trunk")).is_true()
	assert_array(GameState.search(&"village", Vector2i(5, 13), &"trunk")).override_failure_message("searched once").is_empty()
	for day: int in 12:
		GameState.start_next_day()
	assert_bool(GameState.is_searched(&"village", Vector2i(5, 13), &"trunk")).override_failure_message("a trunk never fills again").is_true()


func test_a_scrap_heap_fills_again_after_three_days() -> void:
	GameState.mine().number = 7
	assert_bool(GameState.search(&"village", Vector2i(12, 12), &"heap").is_empty()).is_false()
	GameState.start_next_day()
	GameState.start_next_day()
	assert_bool(GameState.is_searched(&"village", Vector2i(12, 12), &"heap")).is_true()
	GameState.start_next_day()
	assert_bool(GameState.is_searched(&"village", Vector2i(12, 12), &"heap")).is_false()
	var scrap: int = GameState.item_count(&"scrap") + GameState.item_count(&"wire") + GameState.item_count(&"glass") + GameState.item_count(&"stone") + GameState.item_count(&"wood")
	assert_bool(GameState.search(&"village", Vector2i(12, 12), &"heap").is_empty()).is_false()
	assert_int(GameState.item_count(&"scrap") + GameState.item_count(&"wire") + GameState.item_count(&"glass") + GameState.item_count(&"stone") + GameState.item_count(&"wood")).is_greater(scrap)


func test_a_search_with_a_full_pack_loses_nothing() -> void:
	GameState.mine().number = 11
	var due: Array[Dictionary] = Scavenge.roll(11, 1, "south_field/17,8", DataRegistry.get_searchable(&"husk"))
	var first: StringName = StringName(str(due[0]["item"]))
	GameState.add_item(first, int(DataRegistry.get_item(first)["max_stack"]))
	GameState.update_player(&"south_field", Vector2i(17, 9))
	var found: Array[Dictionary] = GameState.search(&"south_field", Vector2i(17, 8), &"husk")
	assert_array(found).is_equal(due)
	assert_int(GameState.item_count(first)).is_equal(int(DataRegistry.get_item(first)["max_stack"]))
	var lying: int = 0
	for flag: Variant in GameState.flags:
		if str(flag).contains(String(first)) and LeftItems.count_of(GameState.flags[flag]) > 0:
			lying += LeftItems.count_of(GameState.flags[flag])
	assert_int(lying).override_failure_message("what the pack couldn't take lies at his feet").is_equal(int(due[0]["count"]))


func test_what_was_found_is_said_in_words_with_the_moneys_own_name() -> void:
	assert_str(GameState.found_words([{"item": "bread", "count": 1}, {"item": "scrap", "count": 2}, {"item": "coin", "count": 5}])).is_equal("Bread, Scrap x2, 5 chits")
	assert_str(GameState.found_words([{"item": "coin", "count": 1}])).is_equal("1 chit")
	assert_str(str(DataRegistry.get_item(GameState.COIN)["name"])).override_failure_message("the id stays; the name shown is the chit").is_equal("Chit")


func test_tildas_shelves_empty_and_fill_again_each_morning() -> void:
	GameState.add_item(GameState.COIN, 200)
	var bread: Dictionary = _ware(&"bread")
	assert_int(int(bread["daily"])).is_equal(2)
	assert_int(GameState.left_today(bread)).is_equal(2)
	assert_str(GameState.buy(bread)).is_equal("")
	assert_int(GameState.left_today(bread)).is_equal(1)
	assert_str(GameState.buy(bread)).is_equal("")
	assert_str(GameState.buy(bread)).is_equal(Shop.SOLD_OUT)
	assert_int(GameState.item_count(&"bread")).is_equal(2)
	assert_int(GameState.item_count(GameState.COIN)).override_failure_message("a deal refused costs nothing").is_equal(200 - 12)
	assert_int(GameState.left_today(_ware(&"arrow"))).override_failure_message("each ware has its own count").is_equal(2)
	# Each seed has the shop's own limit; an animal has none.
	var seeds: Dictionary = _ware(&"turnip_seeds")
	assert_int(int(seeds["daily"])).is_equal(6)
	for i: int in 6:
		assert_str(GameState.buy(seeds)).is_equal("")
	assert_str(GameState.buy(seeds)).is_equal(Shop.SOLD_OUT)
	assert_int(GameState.left_today(_ware(&"carrot_seeds"))).is_equal(6)
	for ware: Dictionary in Shop.wares(DataRegistry.get_shop(&"oda"), DataRegistry.entries(&"crops")):
		assert_int(GameState.left_today(ware)).override_failure_message("Oda's animals have no limit").is_equal(Shop.ENDLESS)
	# The morning fills the shelves.
	GameState.start_next_day()
	assert_int(GameState.left_today(bread)).is_equal(2)
	assert_str(GameState.buy(bread)).is_equal("")
	# The prices are as they were: only how much there is changed.
	assert_int(int(bread["price"])).is_equal(6)
	assert_int(int(seeds["price"])).is_equal(5)


func _ware(item: StringName) -> Dictionary:
	for ware: Dictionary in Shop.wares(DataRegistry.get_shop(&"tilda"), DataRegistry.entries(&"crops")):
		if StringName(str(ware.get("item", ""))) == item:
			return ware
	return {}
