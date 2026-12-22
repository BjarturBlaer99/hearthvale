extends GdUnitTestSuite
## A bar of 300 (the user's word, 2026-12-03: "double the energy"; it was 150 from 2026-12-01,
## 100 before). A new game and a night's sleep give the whole of it, a collapse wakes him with
## half, 150, and every cost and threshold is as it was. A save keeps energy as a number, not a
## share: one written with a smaller bar loads as it was, under the new top, and the save's
## version is unchanged.

const TEST_SLOT: int = 988


func before_test() -> void:
	GameState.clear()


func after_test() -> void:
	GameState.clear()
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	SaveSystem.erase_slot(TEST_SLOT)


func test_a_new_game_starts_with_a_full_bar_of_300() -> void:
	GameState.new_game()
	assert_float(GameState.max_energy()).is_equal(300.0)
	assert_float(GameState.energy).is_equal(300.0)


func test_a_nights_sleep_gives_the_whole_300() -> void:
	GameState.new_game()
	GameState.set_energy(12.0)
	# He has eaten today: a night without food gives back three quarters (N4; thirst_state_test.gd).
	GameState.ate_today = true
	GameState.set_time(float(GameState.day_clock().in_day("23:00")))
	GameState.sleep()
	assert_int(GameState.day).is_equal(2)
	assert_float(GameState.energy).is_equal(300.0)


func test_a_collapse_wakes_him_at_150() -> void:
	GameState.new_game()
	GameState.set_energy(0.0)
	GameState.collapse()
	assert_int(GameState.day).is_equal(2)
	assert_float(GameState.energy).override_failure_message("half of 300").is_equal(150.0)


func test_only_the_top_changed() -> void:
	var rules: EnergyRules = GameState.energy_rules()
	assert_float(rules.low_below).override_failure_message("tired under 25, as before").is_equal(25.0)
	assert_float(rules.no_sprint_below).override_failure_message("no running under 10, as before").is_equal(10.0)
	var costs: Dictionary = {
		EnergyRules.SPRINT: 0.25, EnergyRules.SWING: 0.5, EnergyRules.SHOT: 0.5, EnergyRules.HOE: 2.0,
		EnergyRules.WATER: 1.0, EnergyRules.MINE: 2.0, EnergyRules.CHOP: 0.5, EnergyRules.HEAVY: 1.0,
		EnergyRules.SPIN: 2.0, EnergyRules.LUNGE: 1.5, EnergyRules.BLOCK: 2.0, EnergyRules.DIG: 3.0,
	}
	assert_int(costs.size()).is_equal(EnergyRules.COSTS.size())
	for action: String in costs:
		assert_float(rules.cost(action)).override_failure_message(action).is_equal(float(costs[action]))


func test_food_fills_the_bar_no_further_than_300() -> void:
	GameState.new_game()
	GameState.set_energy(290.0)
	GameState.add_item(&"pumpkin_pie", 1)
	assert_bool(GameState.eat(&"pumpkin_pie")).is_true()
	assert_float(GameState.energy).is_equal(300.0)


func test_a_save_from_a_smaller_bar_loads_as_it_was() -> void:
	GameState.new_game()
	var old: Dictionary = GameState.to_dict()
	for energy: float in [150.0, 100.0, 64.5]:
		old["energy"] = energy
		GameState.from_dict(old)
		assert_float(GameState.energy).override_failure_message("%s is kept, not stretched" % energy).is_equal(energy)
	# And through a file on disk, as the game writes it.
	SaveSystem.current_slot = TEST_SLOT
	GameState.set_energy(300.0)
	assert_int(SaveSystem.save_to_slot(TEST_SLOT)).is_equal(OK)
	GameState.new_game()
	GameState.set_energy(3.0)
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
	assert_float(GameState.energy).is_equal(300.0)
	assert_int(GameState.SAVE_VERSION).override_failure_message("energy is a number, not a share: no new version").is_equal(7)
