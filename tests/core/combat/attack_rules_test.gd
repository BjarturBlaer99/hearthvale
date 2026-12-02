extends GdUnitTestSuite
## AttackRules (attacks-shield-bow plan, step A; the user's "Heavy, spin, lunge", 2026-11-29):
## each attack's numbers for a sword, the data as the user approved it, and what is wrong with
## bad data.

const WOODEN: Dictionary = {"damage": 2, "knockback": 40.0, "cooldown": 0.3}
const IRON: Dictionary = {"damage": 3, "knockback": 44.0, "cooldown": 0.3}


func test_the_slash_is_the_sword_as_it_was() -> void:
	var stats: Dictionary = AttackRules.new().stats(AttackRules.SLASH, WOODEN)
	assert_float(stats["arc"]).is_equal(CombatRules.SWORD_ARC_DEGREES)
	assert_float(stats["reach"]).override_failure_message("the sword's length from the grip").is_equal(CombatRules.SWORD_LENGTH)
	assert_int(stats["damage"]).is_equal(2)
	assert_float(stats["knockback"]).is_equal(40.0)
	assert_float(stats["time"]).override_failure_message("the sword's own cooldown").is_equal(0.3)
	assert_str(stats["cost"]).is_equal(EnergyRules.SWING)
	assert_float(stats["lunge"]).is_equal(0.0)


func test_the_heavy_blow_is_narrow_slow_and_harder() -> void:
	var stats: Dictionary = AttackRules.new().stats(AttackRules.HEAVY, WOODEN)
	assert_float(stats["arc"]).is_equal(60.0)
	assert_float(stats["reach"]).override_failure_message("one sword, one length (D6)").is_equal(20.0)
	assert_int(stats["damage"]).override_failure_message("the sword's + 1").is_equal(3)
	assert_float(stats["knockback"]).override_failure_message("x1.5 the sword's").is_equal(60.0)
	assert_float(stats["time"]).is_equal(0.42)
	assert_str(stats["cost"]).is_equal(EnergyRules.HEAVY)
	assert_int(AttackRules.new().stats(AttackRules.HEAVY, IRON)["damage"]).is_equal(4)


func test_the_spin_goes_all_round_with_its_own_knockback() -> void:
	var stats: Dictionary = AttackRules.new().stats(AttackRules.SPIN, IRON)
	assert_float(stats["arc"]).is_equal(360.0)
	assert_float(stats["reach"]).is_equal(20.0)
	assert_int(stats["damage"]).override_failure_message("the sword's").is_equal(3)
	assert_float(stats["knockback"]).override_failure_message("48, whatever the sword").is_equal(48.0)
	assert_float(stats["time"]).is_equal(0.5)
	assert_str(stats["cost"]).is_equal(EnergyRules.SPIN)


func test_the_lunge_reaches_furthest_and_carries_him() -> void:
	var stats: Dictionary = AttackRules.new().stats(AttackRules.LUNGE, WOODEN)
	assert_float(stats["arc"]).is_equal(40.0)
	assert_float(stats["reach"]).is_equal(20.0)
	assert_int(stats["damage"]).is_equal(3)
	assert_float(stats["knockback"]).is_equal(56.0)
	assert_float(stats["time"]).is_equal(0.38)
	assert_float(stats["lunge"]).is_equal(14.0)
	assert_float(stats["lunge_share"]).is_equal(0.4)
	assert_str(stats["cost"]).is_equal(EnergyRules.LUNGE)


func test_the_windows_are_the_plans() -> void:
	var rules: AttackRules = AttackRules.new()
	assert_float(rules.combo_from).is_equal(0.6)
	assert_float(rules.combo_after).is_equal(0.15)
	assert_float(rules.charge_after).is_equal(0.6)


func test_the_games_data_is_the_defaults_and_has_no_problems() -> void:
	var data: Dictionary = DataRegistry.get_rules(DataRegistry.RULES_ATTACKS)
	assert_array(Array(AttackRules.problems(data))).is_empty()
	var from_data: AttackRules = AttackRules.new(data)
	var defaults: AttackRules = AttackRules.new()
	for attack: StringName in AttackRules.ATTACKS:
		for sword: Dictionary in [WOODEN, IRON]:
			assert_dict(from_data.stats(attack, sword)).override_failure_message(String(attack)).is_equal(defaults.stats(attack, sword))
	assert_float(from_data.combo_from).is_equal(defaults.combo_from)
	assert_float(from_data.combo_after).is_equal(defaults.combo_after)
	assert_float(from_data.charge_after).is_equal(defaults.charge_after)


func test_each_attacks_cost_is_in_the_energy_rules_and_eased_by_combat() -> void:
	var energy: EnergyRules = GameState.energy_rules()
	var combat: Dictionary = DataRegistry.get_rules(DataRegistry.RULES_SKILLS)["skills"]["combat"]
	var costs: Dictionary = {EnergyRules.SWING: 0.5, EnergyRules.HEAVY: 1.0, EnergyRules.SPIN: 2.0, EnergyRules.LUNGE: 1.5}
	for attack: StringName in AttackRules.ATTACKS:
		var cost: String = AttackRules.new().stats(attack, WOODEN)["cost"]
		assert_float(energy.cost(cost)).override_failure_message(cost).is_equal(float(costs[cost]))
		assert_bool((combat["eases"] as Array).has(cost)).override_failure_message("Combat eases %s" % cost).is_true()


func test_bad_data_is_named() -> void:
	assert_array(Array(AttackRules.problems({}))).is_not_empty()
	var data: Dictionary = (DataRegistry.get_rules(DataRegistry.RULES_ATTACKS) as Dictionary).duplicate(true)
	data["attacks"]["spin"]["arc"] = 400
	data["attacks"]["lunge"]["cost"] = "dance"
	data["attacks"]["heavy"].erase("knockback_scale")
	var problems: String = "\n".join(AttackRules.problems(data))
	assert_str(problems).contains("'spin' needs 'arc'")
	assert_str(problems).contains("'lunge' needs 'cost'")
	assert_str(problems).contains("'heavy' needs 'knockback'")
	data = (DataRegistry.get_rules(DataRegistry.RULES_ATTACKS) as Dictionary).duplicate(true)
	(data["attacks"] as Dictionary).erase("spin")
	assert_str("\n".join(AttackRules.problems(data))).contains("'attacks' needs 'spin'")
