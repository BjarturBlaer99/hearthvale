extends GdUnitTestSuite
## The scavenged weapons as rules (the wasteland pivot, N9), pure: a melee weapon's own `length`
## (grip to point: its reach in every attack), its `effort` (times each attack's energy) and its
## `slot` (a column of its own on the item bar), read from data; which blade he swings; the
## reach of each attack with each; and the numbers the plan set, beside the swords' and the bow's.

const FACINGS: Array[Vector2] = [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]
const TARGET: float = 6.0
## id: [damage, knockback, cooldown, length (0: the attack's own, 20), effort]
const MELEE: Dictionary = {
	&"wooden_sword": [2, 40.0, 0.3, 0.0, 1.0], &"iron_sword": [3, 44.0, 0.3, 0.0, 1.0],
	&"plough_blade": [4, 52.0, 0.38, 18.0, 2.0], &"harrow_pike": [3, 40.0, 0.36, 28.0, 1.5],
}
## id: [damage, knockback, cooldown, draw, speed, ammunition]
const RANGED: Dictionary = {
	&"bow": [2, 24.0, 0.45, 0.15, 180.0, "arrow"], &"spring_bow": [3, 30.0, 0.6, 0.25, 220.0, "shard_arrow"],
}

var _items: Array


func before_test() -> void:
	_items = DataRegistry.entries(&"items")


# --- The numbers ----------------------------------------------------------------------------

func test_each_melee_weapons_numbers_are_the_plans() -> void:
	for id: StringName in MELEE:
		var stats: Dictionary = CombatRules.weapon_stats(DataRegistry.get_item(id))
		var row: Array = MELEE[id]
		assert_int(int(stats["damage"])).override_failure_message("%s: damage" % id).is_equal(int(row[0]))
		assert_float(float(stats["knockback"])).override_failure_message("%s: knockback" % id).is_equal(float(row[1]))
		assert_float(float(stats["cooldown"])).override_failure_message("%s: cooldown" % id).is_equal_approx(float(row[2]), 0.0001)
		assert_float(float(stats["length"])).override_failure_message("%s: length" % id).is_equal(float(row[3]))
		assert_float(float(stats["effort"])).override_failure_message("%s: effort" % id).is_equal(float(row[4]))
		assert_array(CombatRules.weapon_problems(DataRegistry.get_item(id))).override_failure_message("%s is sound" % id).is_empty()


func test_each_ranged_weapons_numbers_are_the_plans() -> void:
	for id: StringName in RANGED:
		var item: Dictionary = DataRegistry.get_item(id)
		var stats: Dictionary = item["stats"]
		var row: Array = RANGED[id]
		assert_str(str(item["type"])).is_equal("weapon_ranged")
		assert_int(int(stats["damage"])).override_failure_message("%s: damage" % id).is_equal(int(row[0]))
		assert_float(float(stats["knockback"])).override_failure_message("%s: knockback" % id).is_equal(float(row[1]))
		assert_float(BowShot.time_of(stats)).override_failure_message("%s: the shot's time" % id).is_equal_approx(float(row[2]), 0.0001)
		assert_float(BowShot.draw_of(stats)).override_failure_message("%s: the draw" % id).is_equal_approx(float(row[3]), 0.0001)
		assert_float(float(stats["speed"])).override_failure_message("%s: the arrow's speed" % id).is_equal(float(row[4]))
		assert_str(Inventory.ammo_for(item)).override_failure_message("%s: what it shoots" % id).is_equal(str(row[5]))
		assert_float(BowShot.loose_at(stats)).override_failure_message("%s: the loose, a share of the shot" % id).is_equal_approx(float(row[3]) / float(row[2]), 0.0001)
	assert_str(String(HeldBows.held_of(DataRegistry.get_item(&"spring_bow")))).is_equal("spring_bow")
	assert_str(String(HeldBows.held_of(DataRegistry.get_item(&"bow")))).override_failure_message("the plain Bow is in his own frames").is_equal("")


func test_shard_arrows_are_ammunition_that_stacks_to_sixty() -> void:
	var shards: Dictionary = DataRegistry.get_item(&"shard_arrow")
	assert_str(str(shards["type"])).is_equal("ammo")
	assert_str(str(shards["name"])).is_equal("Shard Arrows")
	assert_int(int(shards["max_stack"])).is_equal(int(DataRegistry.get_item(&"arrow")["max_stack"]))
	assert_int(int(shards["max_stack"])).is_equal(60)
	assert_bool(Inventory.is_equippable(shards)).override_failure_message("ammunition is never in hand").is_false()


func test_a_scavenged_weapon_is_a_step_up_and_a_step_down() -> void:
	var iron: Dictionary = CombatRules.weapon_stats(DataRegistry.get_item(&"iron_sword"))
	var plough: Dictionary = CombatRules.weapon_stats(DataRegistry.get_item(&"plough_blade"))
	var pike: Dictionary = CombatRules.weapon_stats(DataRegistry.get_item(&"harrow_pike"))
	# The Plough Blade hits harder than the Iron Sword, and is shorter, slower and more work.
	assert_int(int(plough["damage"])).is_greater(int(iron["damage"]))
	assert_float(float(plough["length"])).is_less(CombatRules.SWORD_LENGTH)
	assert_float(float(plough["cooldown"])).is_greater(float(iron["cooldown"]))
	assert_float(float(plough["effort"])).is_greater(float(iron["effort"]))
	# The Harrow Pike reaches further than any sword, hits as the Iron Sword does, and pushes less.
	assert_float(float(pike["length"])).is_greater(CombatRules.SWORD_LENGTH)
	assert_int(int(pike["damage"])).is_equal(int(iron["damage"]))
	assert_float(float(pike["knockback"])).is_less(float(iron["knockback"]))
	assert_float(float(pike["cooldown"])).is_greater(float(iron["cooldown"]))
	assert_float(float(pike["effort"])).is_between(1.01, float(plough["effort"]) - 0.01)


# --- Read from data -------------------------------------------------------------------------

func test_a_weapon_with_no_length_or_effort_is_a_sword_as_it_was() -> void:
	var stats: Dictionary = CombatRules.weapon_stats({"type": "weapon_melee", "stats": {"damage": 2}})
	assert_float(float(stats["length"])).override_failure_message("0: the attack's own reach").is_equal(0.0)
	assert_float(float(stats["effort"])).is_equal(1.0)
	var rules: AttackRules = AttackRules.new()
	for attack: StringName in AttackRules.ATTACKS:
		var with: Dictionary = rules.stats(attack, stats)
		assert_float(float(with["reach"])).override_failure_message("%s: a sword's 20" % attack).is_equal(CombatRules.SWORD_LENGTH)
		assert_float(float(with["effort"])).is_equal(1.0)


func test_a_weapons_own_length_is_its_reach_in_every_attack() -> void:
	var rules: AttackRules = GameState.attack_rules()
	for id: StringName in [&"plough_blade", &"harrow_pike"]:
		var weapon: Dictionary = CombatRules.weapon_stats(DataRegistry.get_item(id))
		for attack: StringName in AttackRules.ATTACKS:
			var with: Dictionary = rules.stats(attack, weapon)
			var sword: Dictionary = rules.stats(attack, CombatRules.weapon_stats(DataRegistry.get_item(&"iron_sword")))
			assert_float(float(with["reach"])).override_failure_message("%s, %s: its own length" % [id, attack]).is_equal(float(MELEE[id][3]))
			assert_float(float(with["effort"])).is_equal(float(MELEE[id][4]))
			# Everything else of the attack is the attack's, as with a sword.
			for key: String in ["arc", "time", "cost", "lunge", "lunge_share"]:
				if key == "time" and not rules.entry(attack).has("time"):
					continue
				assert_that(with[key]).override_failure_message("%s, %s: its %s is the attack's" % [id, attack, key]).is_equal(sword[key])
			assert_int(int(with["damage"])).is_equal(int(MELEE[id][0]) + int(rules.entry(attack).get("damage_added", 0)))
	# A slash's time is the weapon's cooldown, and a slash's push the weapon's.
	var plough: Dictionary = rules.stats(AttackRules.SLASH, CombatRules.weapon_stats(DataRegistry.get_item(&"plough_blade")))
	assert_float(float(plough["time"])).is_equal_approx(0.38, 0.0001)
	assert_float(float(plough["knockback"])).is_equal(52.0)
	var heavy: Dictionary = rules.stats(AttackRules.HEAVY, CombatRules.weapon_stats(DataRegistry.get_item(&"plough_blade")))
	assert_int(int(heavy["damage"])).override_failure_message("4, + 1").is_equal(5)
	assert_float(float(heavy["knockback"])).override_failure_message("x1.5 of its 52").is_equal_approx(78.0, 0.0001)


func test_a_length_an_effort_and_a_slot_must_make_sense() -> void:
	assert_array(CombatRules.weapon_problems({"type": "weapon_melee", "stats": {"damage": 2}})).is_empty()
	assert_array(CombatRules.weapon_problems({"type": "weapon_melee"})).is_empty()
	for bad: Variant in [0, -4, "long", true]:
		assert_int(CombatRules.weapon_problems({"stats": {"length": bad}}).size()).override_failure_message("length %s" % str(bad)).is_equal(1)
		assert_int(CombatRules.weapon_problems({"stats": {"effort": bad}}).size()).override_failure_message("effort %s" % str(bad)).is_equal(1)
	assert_str(CombatRules.weapon_problems({"stats": {"length": 0}})[0]).contains("'length'")
	assert_str(CombatRules.weapon_problems({"stats": {"effort": 0}})[0]).contains("'effort'")
	assert_int(CombatRules.weapon_problems({"stats": {"slot": "sword"}}).size()).is_equal(1)
	assert_str(CombatRules.weapon_problems({"stats": {"slot": "sword"}})[0]).contains("'slot'")
	assert_array(CombatRules.weapon_problems({"stats": {"slot": "own", "length": 18, "effort": 1.5}})).is_empty()
	assert_int(CombatRules.weapon_problems({"stats": {"slot": "x", "length": 0, "effort": -1}}).size()).override_failure_message("each said").is_equal(3)
	# A nonsense number never reaches play as a negative reach.
	assert_float(float(CombatRules.weapon_stats({"stats": {"length": -5, "effort": -2}})["length"])).is_equal(0.0)
	assert_float(float(CombatRules.weapon_stats({"stats": {"length": -5, "effort": -2}})["effort"])).is_equal(0.0)


func test_the_registry_reports_a_weapon_that_makes_no_sense() -> void:
	var registry: Node = auto_free((load("res://autoload/data_registry.gd") as GDScript).new())
	var errors: PackedStringArray = registry.call(&"load_all", "res://tests/fixtures/bad_weapons")
	var said: String = "\n".join(errors)
	assert_str(said).contains("item 'no_blade': a weapon's 'length' must be a number above 0")
	assert_str(said).contains("item 'no_blade': a weapon's 'effort' must be a number above 0")
	assert_str(said).contains("item 'odd_slot': a weapon's 'slot' is 'own'")
	assert_bool(said.contains("'good_blade'")).override_failure_message("a sound one is not reported").is_false()
	var own: PackedStringArray = registry.call(&"load_all")
	assert_array(own).override_failure_message("the game's own data is sound").is_empty()


# --- Which blade he swings ------------------------------------------------------------------

func test_a_blade_with_a_slot_of_its_own_is_no_sword() -> void:
	assert_bool(Inventory.has_own_slot(DataRegistry.get_item(&"plough_blade"))).is_true()
	assert_bool(Inventory.has_own_slot(DataRegistry.get_item(&"harrow_pike"))).is_true()
	assert_bool(Inventory.has_own_slot(DataRegistry.get_item(&"iron_sword"))).is_false()
	assert_bool(Inventory.has_own_slot(DataRegistry.get_item(&"wooden_sword"))).is_false()
	assert_bool(Inventory.has_own_slot(DataRegistry.get_item(&"spring_bow"))).override_failure_message("only a melee weapon").is_false()
	assert_bool(Inventory.has_own_slot({"type": "tool", "stats": {"slot": "own"}})).is_false()
	assert_bool(Inventory.has_own_slot({"type": "weapon_melee", "stats": {"slot": "sword"}})).is_false()
	assert_bool(Inventory.is_equippable(DataRegistry.get_item(&"plough_blade"))).override_failure_message("it sits on the item button").is_true()
	assert_bool(Inventory.is_equippable(DataRegistry.get_item(&"iron_sword"))).override_failure_message("a sword never does").is_false()
	assert_bool(Inventory.is_equippable(DataRegistry.get_item(&"spring_bow"))).is_true()
	assert_bool(HandBar.is_sword(DataRegistry.get_item(&"plough_blade"))).is_false()
	assert_bool(HandBar.is_sword(DataRegistry.get_item(&"iron_sword"))).is_true()
	assert_str(HandBar.column_of(DataRegistry.get_item(&"harrow_pike"))).is_equal("harrow_pike")
	assert_str(HandBar.column_of(DataRegistry.get_item(&"wooden_sword"))).is_equal(HandBar.SWORD)


func test_the_swords_slot_is_his_best_sword_whatever_blade_he_carries() -> void:
	var both: Array = _stacks([&"wooden_sword", &"plough_blade", &"harrow_pike"])
	assert_str(_id(CombatRules.best_melee_weapon(both, _items))).override_failure_message("the Plough Blade's 4 is no sword's").is_equal("wooden_sword")
	assert_str(_id(CombatRules.best_melee_weapon(_stacks([&"wooden_sword", &"iron_sword", &"plough_blade"]), _items))).is_equal("iron_sword")
	assert_bool(CombatRules.best_melee_weapon(_stacks([&"plough_blade", &"harrow_pike"]), _items).is_empty()).override_failure_message("no sword: the sword's slot is empty").is_true()


func test_the_blade_he_swings_is_the_one_in_hand_else_his_sword() -> void:
	var all: Array = _stacks([&"wooden_sword", &"iron_sword", &"plough_blade", &"harrow_pike", &"bow"])
	assert_str(_id(CombatRules.blade_in_hand(all, _items, &"plough_blade"))).is_equal("plough_blade")
	assert_str(_id(CombatRules.blade_in_hand(all, _items, &"harrow_pike"))).is_equal("harrow_pike")
	assert_str(_id(CombatRules.blade_in_hand(all, _items, &""))).override_failure_message("the sword in hand").is_equal("iron_sword")
	assert_str(_id(CombatRules.blade_in_hand(all, _items, &"bow"))).override_failure_message("the bow in hand: the sword's key swings the sword").is_equal("iron_sword")
	assert_str(_id(CombatRules.blade_in_hand(all, _items, &"no_such_thing"))).is_equal("iron_sword")
	# A blade on the button that he no longer carries is not swung.
	assert_str(_id(CombatRules.blade_in_hand(_stacks([&"wooden_sword"]), _items, &"plough_blade"))).is_equal("wooden_sword")
	assert_str(_id(CombatRules.blade_in_hand([{"id": "plough_blade", "count": 0}, {"id": "wooden_sword", "count": 1}], _items, &"plough_blade"))).is_equal("wooden_sword")
	# With no sword at all he swings the strongest blade he carries, whatever is in hand.
	var no_sword: Array = _stacks([&"harrow_pike", &"plough_blade", &"bow"])
	assert_str(_id(CombatRules.blade_in_hand(no_sword, _items, &""))).is_equal("plough_blade")
	assert_str(_id(CombatRules.blade_in_hand(no_sword, _items, &"bow"))).is_equal("plough_blade")
	assert_str(_id(CombatRules.blade_in_hand(no_sword, _items, &"harrow_pike"))).override_failure_message("the one in hand before the strongest").is_equal("harrow_pike")
	assert_bool(CombatRules.blade_in_hand(_stacks([&"bow"]), _items, &"bow").is_empty()).override_failure_message("no blade at all").is_true()
	assert_bool(CombatRules.blade_in_hand([], _items, &"").is_empty()).is_true()


# --- The item bar ---------------------------------------------------------------------------

func test_each_scavenged_weapon_has_a_column_of_its_own_after_the_swords() -> void:
	var stacks: Array = _stacks([&"bow", &"plough_blade", &"wooden_sword", &"spring_bow", &"harrow_pike", &"shard_arrow"])
	var ids: Array[String] = []
	for entry: Dictionary in HandBar.entries(stacks, _items):
		ids.append(str(entry["id"]))
	assert_array(ids).override_failure_message("the sword, then each in the order picked up").is_equal(["wooden_sword", "bow", "plough_blade", "spring_bow", "harrow_pike"])
	assert_array(HandBar.default_bar(stacks, _items)).is_equal([HandBar.SWORD, "bow", "plough_blade", "spring_bow", "harrow_pike"])
	# A better sword takes the sword's column; the blades keep theirs.
	var bar: Array[String] = HandBar.default_bar(stacks, _items)
	var with_iron: Array = stacks + _stacks([&"iron_sword"])
	var settled: Array[String] = HandBar.settled(bar, with_iron, _items)
	assert_array(settled).is_equal(bar)
	var shown: Array[Dictionary] = HandBar.columns(settled, HandBar.entries(with_iron, _items))
	assert_str(str(shown[0]["id"])).is_equal("iron_sword")
	assert_str(str(shown[2]["id"])).is_equal("plough_blade")
	assert_str(str(shown[4]["id"])).is_equal("harrow_pike")


func test_a_blade_in_hand_is_on_the_item_button_and_the_sword_is_not() -> void:
	var stacks: Array = _stacks([&"wooden_sword", &"plough_blade", &"harrow_pike"])
	var held: Array[Dictionary] = HandBar.columns(HandBar.default_bar(stacks, _items), HandBar.entries(stacks, _items))
	assert_str(String(HandBar.equipped_for(held, 0))).override_failure_message("the sword: the item button is empty").is_equal("")
	assert_str(String(HandBar.equipped_for(held, 1))).is_equal("plough_blade")
	assert_str(String(HandBar.equipped_for(held, 2))).is_equal("harrow_pike")
	assert_int(HandBar.index_of(held, &"")).is_equal(0)
	assert_int(HandBar.index_of(held, &"plough_blade")).is_equal(1)
	assert_int(HandBar.index_of(held, &"harrow_pike")).is_equal(2)
	assert_int(HandBar.stepped(held, &"", 1)).is_equal(1)
	assert_int(HandBar.stepped(held, &"harrow_pike", 1)).override_failure_message("round to the sword").is_equal(0)
	# With no sword, the blades alone, nothing is in hand until one is chosen.
	var alone: Array = _stacks([&"plough_blade", &"harrow_pike"])
	var bar: Array[Dictionary] = HandBar.columns(HandBar.default_bar(alone, _items), HandBar.entries(alone, _items))
	assert_int(bar.size()).is_equal(2)
	assert_int(HandBar.index_of(bar, &"")).is_equal(HandBar.NONE)
	assert_int(HandBar.stepped(bar, &"", 1)).is_equal(0)


func test_a_blade_lost_leaves_its_column_empty_and_comes_back_there() -> void:
	var stacks: Array = _stacks([&"wooden_sword", &"plough_blade", &"bow"])
	var bar: Array[String] = HandBar.default_bar(stacks, _items)
	var without: Array = _stacks([&"wooden_sword", &"bow"])
	var settled: Array[String] = HandBar.settled(bar, without, _items)
	assert_array(settled).override_failure_message("the column stays and remembers it").is_equal([HandBar.SWORD, "plough_blade", "bow"])
	var shown: Array[Dictionary] = HandBar.columns(settled, HandBar.entries(without, _items))
	assert_bool(shown[1].is_empty()).is_true()
	assert_array(HandBar.settled(settled, stacks, _items)).is_equal(bar)
	assert_array(HandBar.moved(bar, 1, 0)).override_failure_message("it is arranged as anything is").is_equal(["plough_blade", HandBar.SWORD, "bow"])


# --- The reach is the drawn blade -----------------------------------------------------------

func test_the_point_lies_the_blades_own_length_from_the_paw_in_every_attack() -> void:
	var reach: SwordReach = GameState.attack_rules().sword_reach()
	for blade: float in [18.0, 28.0]:
		for attack: StringName in AttackRules.ATTACKS:
			assert_float(reach.length(attack, blade)).override_failure_message("%s with a blade of %d" % [attack, blade]).is_equal(blade)
			var out: float = reach.spin_out() if attack == AttackRules.SPIN else 0.0
			assert_float(reach.radius(attack, blade)).is_equal(blade + out)
			for facing: Vector2 in FACINGS:
				var centre: Vector2 = reach.centre(attack, facing)
				for angle: float in _angles(reach, attack, facing):
					var tip: Vector2 = reach.tip(attack, facing, angle, SwordReach.STRIKE, blade)
					var what: String = "%s facing %s at %.0f deg, a blade of %d" % [attack, facing, rad_to_deg(angle), blade]
					assert_float(tip.distance_to(centre)).override_failure_message(what).is_equal_approx(reach.radius(attack, blade), 0.0001)
					var along: Vector2 = Vector2.RIGHT.rotated(angle)
					assert_bool(reach.hits(attack, facing, tip + along * (TARGET - 0.5), TARGET, blade)).override_failure_message("%s: just inside the point" % what).is_true()
					assert_bool(reach.hits(attack, facing, tip + along * (TARGET + 0.5), TARGET, blade)).override_failure_message("%s: just past it" % what).is_false()
		# With no length of its own the attack's is used: a sword's 20.
		assert_float(reach.length(AttackRules.SLASH)).is_equal(CombatRules.SWORD_LENGTH)
		assert_float(reach.length(AttackRules.SLASH, 0.0)).is_equal(CombatRules.SWORD_LENGTH)


func test_the_pike_reaches_where_a_sword_does_not_and_the_plough_blade_falls_short() -> void:
	var reach: SwordReach = GameState.attack_rules().sword_reach()
	for facing: Vector2 in FACINGS:
		var centre: Vector2 = reach.centre(AttackRules.SLASH, facing)
		var at_24: Vector2 = centre + facing * (24.0 + TARGET)
		assert_bool(reach.hits(AttackRules.SLASH, facing, at_24, TARGET)).override_failure_message("a sword, 24 px out %s" % facing).is_false()
		assert_bool(reach.hits(AttackRules.SLASH, facing, at_24, TARGET, 28.0)).override_failure_message("the pike, 24 px out %s" % facing).is_true()
		var at_19: Vector2 = centre + facing * (19.0 + TARGET)
		assert_bool(reach.hits(AttackRules.SLASH, facing, at_19, TARGET)).override_failure_message("a sword, 19 px out %s" % facing).is_true()
		assert_bool(reach.hits(AttackRules.SLASH, facing, at_19, TARGET, 18.0)).override_failure_message("the plough blade, 19 px out %s" % facing).is_false()


func test_each_blades_picture_is_as_long_as_its_data_says() -> void:
	for id: StringName in SwordArt.SCAVENGED:
		var item: Dictionary = DataRegistry.get_item(id)
		assert_bool(item.is_empty()).override_failure_message("%s is an item" % id).is_false()
		assert_str(String(ItemIcons.name_for(id))).override_failure_message("its picture is named as it is").is_equal(String(id))
		assert_float(SwordArt.length_of(id)).override_failure_message("%s: the picture and the reach are one" % id).is_equal(float(CombatRules.weapon_stats(item)["length"]))
	assert_float(SwordArt.length_of(&"sword")).is_equal(CombatRules.SWORD_LENGTH)
	assert_float(SwordArt.length_of(&"iron_sword")).is_equal(CombatRules.SWORD_LENGTH)
	# Every melee weapon in the data that names a length has a picture that long.
	for item: Dictionary in _items:
		if str(item.get("type", "")) == Inventory.MELEE_TYPE and float(CombatRules.weapon_stats(item)["length"]) > 0.0:
			assert_bool(SwordArt.is_big(ItemIcons.name_for(StringName(str(item["id"]))))).override_failure_message("%s has a picture of its own" % item["id"]).is_true()


func _angles(reach: SwordReach, attack: StringName, facing: Vector2) -> Array[float]:
	var out: Array[float] = []
	var half: float = deg_to_rad(reach.arc(attack)) / 2.0
	for i: int in 9:
		out.append(facing.angle() - half + half * 2.0 * i / 8.0)
	return out


func _stacks(ids: Array) -> Array:
	var out: Array = []
	for id: StringName in ids:
		out.append({"id": String(id), "count": 1})
	return out


func _id(item: Dictionary) -> String:
	return str(item.get("id", ""))
