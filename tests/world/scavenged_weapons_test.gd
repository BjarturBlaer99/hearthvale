extends GdUnitTestSuite
## The scavenged weapons in play (the wasteland pivot, N9), frame by frame through the hero's own
## physics step: which blade a press swings; each blade's reach, which is its drawn length; each
## of the sword's four attacks with each blade (its damage, its push, its time and what it costs
## him); the picture in his paw and the hit as one; the Spring Bow drawn, loosed and seen over his
## own bow; the item bar; the workbench's four lines; and that the swords and the Bow are as
## they were.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const VILLAGE: String = "res://world/areas/village/village.tscn"
const FIELD: String = "res://world/areas/north_fields/north_fields.tscn"
const HOME: String = "res://world/areas/home/home.tscn"
const ENEMY: String = "res://gameplay/enemies/enemy.tscn"
const FRAME: float = 1.0 / 60.0
const FACINGS: Array[Vector2] = [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]
const MOVES: Dictionary = {Vector2.DOWN: &"move_down", Vector2.UP: &"move_up", Vector2.LEFT: &"move_left", Vector2.RIGHT: &"move_right"}
const KEYS: Array[StringName] = [&"attack", &"use_hand", &"sprint", &"move_left", &"move_right", &"move_up", &"move_down"]
## Open ground of the village with four cells clear every way (blade_reach_test's).
const STAND: Vector2i = Vector2i(40, 6)
## Each blade: its picture's length, its damage, its push, its slash's time, its effort.
const BLADES: Dictionary = {
	&"plough_blade": {"length": 18.0, "damage": 4, "push": 52.0, "time": 0.38, "effort": 2.0},
	&"harrow_pike": {"length": 28.0, "damage": 3, "push": 40.0, "time": 0.36, "effort": 1.5},
}

var _area: Node
var _hits: int = 0


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	Quests.refresh()


func after_test() -> void:
	for key: StringName in KEYS:
		Input.action_release(key)
	if is_instance_valid(_area):
		_area.free()
	_area = null
	GameState.clear()


# --- Which blade a press swings -------------------------------------------------------------

func test_the_blade_in_hand_is_swung_by_the_swords_key_the_left_click_and_the_item_key() -> void:
	for item: Array in [[&"wooden_sword", 1], [&"plough_blade", 1], [&"harrow_pike", 1], [&"bow", 1], [&"arrow", 3]]:
		GameState.add_item(item[0], item[1])
	var village: AreaController = _village()
	var sword: Sword = village.player.sword
	_stand(village, Vector2.DOWN)
	GameState.equip(&"plough_blade")
	assert_bool(village.player.swing()).override_failure_message("the sword's key").is_true()
	assert_that(sword.picture).is_equal(&"plough_blade")
	assert_float(sword.radius).override_failure_message("its own length from his paw").is_equal(18.0)
	assert_that(village.player.sword_sprite().shown).is_equal(&"plough_blade")
	_tick(village, 0.7)
	assert_bool(village.use_hand()).override_failure_message("the left click").is_true()
	assert_that(sword.picture).is_equal(&"plough_blade")
	assert_bool(sword.active).is_true()
	_tick(village, 0.7)
	assert_bool(village.use_item()).override_failure_message("the item's key").is_true()
	assert_that(sword.picture).is_equal(&"plough_blade")
	assert_str(village.player.attack_kind()).is_equal(String(AttackRules.SLASH))
	_tick(village, 0.7)
	# The other blade chosen on the bar.
	assert_bool(village.choose_slot(_slot_of(&"harrow_pike"))).is_true()
	assert_str(String(GameState.equipped)).is_equal("harrow_pike")
	assert_bool(village.use_hand()).is_true()
	assert_that(sword.picture).is_equal(&"harrow_pike")
	assert_float(sword.radius).is_equal(28.0)
	_tick(village, 0.7)
	# The bow in hand: the sword's key swings the sword, as it always did.
	GameState.equip(&"bow")
	assert_bool(village.player.swing()).is_true()
	assert_that(sword.picture).override_failure_message("the Wooden Sword").is_equal(&"sword")
	assert_float(sword.radius).is_equal(20.0)
	_tick(village, 0.7)
	# And the sword in hand: the sword.
	assert_bool(village.choose_slot(0)).is_true()
	assert_str(String(GameState.equipped)).is_equal("")
	assert_bool(village.use_hand()).is_true()
	assert_that(sword.picture).is_equal(&"sword")
	assert_that(village.player.sword_sprite().shown).is_equal(&"sword")
	assert_object(village.player.sword_sprite().texture).is_same(SwordArt.SHEET)


func test_with_no_sword_he_swings_the_strongest_blade_he_carries() -> void:
	GameState.add_item(&"harrow_pike")
	GameState.add_item(&"plough_blade")
	GameState.equipped = &""
	var village: AreaController = _village()
	_stand(village, Vector2.DOWN)
	assert_bool(village.player.swing()).is_true()
	assert_that(village.player.sword.picture).override_failure_message("the Plough Blade's 4 before the Pike's 3").is_equal(&"plough_blade")
	_tick(village, 0.7)
	assert_bool(village.use_hand()).override_failure_message("nothing in hand: the click is the blade's").is_true()
	assert_that(village.player.sword.picture).is_equal(&"plough_blade")
	_tick(village, 0.7)
	# Held through its slash, the blade is charged for a spin, sword or no sword.
	Input.action_press(&"attack")
	_tick(village, 0.5)
	assert_bool(village.player.is_charging()).override_failure_message("no sword at all, and the blade still charges").is_true()
	assert_that(village.player.sword.picture).is_equal(&"plough_blade")
	Input.action_release(&"attack")
	_tick(village, 0.7)
	assert_bool(village.player.is_charging()).is_false()
	GameState.equip(&"harrow_pike")
	assert_bool(village.player.swing()).is_true()
	assert_that(village.player.sword.picture).is_equal(&"harrow_pike")
	_tick(village, 0.7)
	# The last blade gone: nothing to swing.
	GameState.add_item(&"harrow_pike", -1)
	GameState.add_item(&"plough_blade", -1)
	assert_bool(village.player.swing()).is_false()
	assert_str(village.player.attack_kind()).is_equal("")


func test_a_blade_held_charges_and_spins_as_the_sword_does() -> void:
	GameState.add_item(&"wooden_sword")
	GameState.add_item(&"harrow_pike")
	GameState.equip(&"harrow_pike")
	var village: AreaController = _village()
	var dummy: TrainingDummy = _before_the_dummy(village, Vector2i.UP, Vector2.UP)
	Input.action_press(&"use_hand")
	assert_bool(village.use_hand()).is_true()
	_tick(village, 0.4)
	assert_bool(village.player.is_charging()).override_failure_message("still held as the pike's slash ends").is_true()
	assert_that(village.player.sword.picture).override_failure_message("the pike held back").is_equal(&"harrow_pike")
	assert_that(village.player.sword_sprite().shown).is_equal(&"harrow_pike")
	assert_float(float(village.player.sword.blade_pose()["length"])).override_failure_message("held back, it is still 28 long").is_equal(28.0)
	_tick(village, 0.62)
	assert_bool(village.player.is_charged()).is_true()
	Input.action_release(&"use_hand")
	_tick(village, FRAME)
	assert_str(village.player.attack_kind()).is_equal(String(AttackRules.SPIN))
	assert_float(village.player.sword.radius).override_failure_message("8 from his middle and its 28").is_equal(36.0)
	_tick(village, 0.55)
	assert_int(dummy.hits).override_failure_message("the spin finds the dummy behind him").is_equal(1)


# --- The reach is the drawn blade -----------------------------------------------------------

func test_each_blade_reaches_as_far_as_it_is_drawn() -> void:
	# How many cells off a slash finds a slime, facing each way: the Wooden Sword's 20 px (as
	# blade_reach_test has it), the Plough Blade's 18 and the Harrow Pike's 28.
	var furthest: Dictionary = {
		&"wooden_sword": {Vector2.DOWN: 1, Vector2.UP: 2, Vector2.LEFT: 1, Vector2.RIGHT: 1},
		&"plough_blade": {Vector2.DOWN: 1, Vector2.UP: 2, Vector2.LEFT: 1, Vector2.RIGHT: 1},
		&"harrow_pike": {Vector2.DOWN: 1, Vector2.UP: 2, Vector2.LEFT: 2, Vector2.RIGHT: 2},
	}
	GameState.add_item(&"wooden_sword")
	GameState.add_item(&"plough_blade")
	GameState.add_item(&"harrow_pike")
	var village: AreaController = _village()
	for id: StringName in furthest:
		GameState.equip(&"" if id == &"wooden_sword" else id)
		for facing: Vector2 in FACINGS:
			var reached: int = 0
			for cells: int in [1, 2, 3]:
				_stand(village, facing)
				if _strike_at(village, facing * 16.0 * cells) == 1:
					reached = cells
			assert_int(reached).override_failure_message("%s facing %s reaches %d cells" % [id, facing, reached]).is_equal(int(furthest[id][facing]))


func test_the_picture_and_the_hit_are_one_with_each_blade() -> void:
	GameState.add_item(&"wooden_sword")
	GameState.add_item(&"plough_blade")
	GameState.add_item(&"harrow_pike")
	var village: AreaController = _village()
	for id: StringName in BLADES:
		GameState.equip(id)
		for facing: Vector2 in FACINGS:
			_stand(village, facing)
			village.player.swing()
			_follow(village, id, AttackRules.SLASH, facing)
			_tick(village, 0.5)
			# The heavy blow: pressed again as the slash follows through.
			_stand(village, facing)
			village.player.swing()
			_tick(village, 0.27)
			village.player.swing()
			_tick(village, 0.13)
			_follow(village, id, AttackRules.HEAVY, facing)
			_tick(village, 0.6)
			# The spin: held, charged, let go.
			_stand(village, facing)
			Input.action_press(&"attack")
			_tick(village, 0.42)
			_tick(village, 0.62)
			var reach: SwordReach = village.player.sword.reach_rules
			assert_that(village.player.sword_sprite().position).override_failure_message("%s charged facing %s" % [id, facing]).is_equal(reach.charge_grip(facing))
			assert_that(village.player.sword_sprite().shown).is_equal(id)
			Input.action_release(&"attack")
			_tick(village, FRAME)
			_follow(village, id, AttackRules.SPIN, facing)
			_tick(village, 0.6)
			# The lunge.
			_stand(village, facing)
			var key: StringName = MOVES[facing]
			Input.action_press(&"sprint")
			Input.action_press(key)
			_tick(village, FRAME * 4)
			village.player.swing()
			Input.action_release(key)
			Input.action_release(&"sprint")
			_follow(village, id, AttackRules.LUNGE, facing)
			_tick(village, 0.6)


# --- Each attack with each blade ------------------------------------------------------------

func test_a_slash_with_each_blade_is_its_damage_its_push_its_time_and_its_effort() -> void:
	GameState.add_item(&"wooden_sword")
	for id: StringName in BLADES:
		GameState.add_item(id)
		GameState.equip(id)
		var village: AreaController = _village()
		var dummy: TrainingDummy = _before_the_dummy(village, Vector2i.LEFT, Vector2.RIGHT)
		var energy: float = GameState.energy
		assert_bool(village.player.swing()).is_true()
		assert_str(village.player.attack_kind()).is_equal(String(AttackRules.SLASH))
		assert_float(village.player.sword.arc_degrees).is_equal(120.0)
		assert_float(village.player.sword.radius).is_equal(float(BLADES[id]["length"]))
		assert_float(energy - GameState.energy).override_failure_message("%s: a slash's 0.5, times its effort" % id).is_equal_approx(0.5 * float(BLADES[id]["effort"]), 0.0001)
		assert_float((village.player.motor.state as PlayerAttackState).duration).override_failure_message("%s: its own time" % id).is_equal_approx(float(BLADES[id]["time"]), 0.0001)
		_tick(village, 0.32)
		assert_bool(village.player.motor.is_attacking()).override_failure_message("%s: a sword's slash would be over" % id).is_true()
		_tick(village, 0.08)
		assert_bool(village.player.motor.is_attacking()).is_false()
		assert_int(dummy.hits).is_equal(1)
		assert_int(dummy.last_hit.damage).override_failure_message("%s: its damage" % id).is_equal(int(BLADES[id]["damage"]))
		assert_float(dummy.last_hit.push.length()).override_failure_message("%s: its push" % id).is_equal_approx(float(BLADES[id]["push"]), 0.01)


func test_a_heavy_blow_with_each_blade() -> void:
	GameState.add_item(&"wooden_sword")
	for id: StringName in BLADES:
		GameState.add_item(id)
		GameState.equip(id)
		var village: AreaController = _village()
		var dummy: TrainingDummy = _before_the_dummy(village, Vector2i.LEFT, Vector2.RIGHT)
		var energy: float = GameState.energy
		village.player.swing()
		_tick(village, 0.27)
		assert_bool(village.player.swing()).override_failure_message("pressed as the slash follows through: it waits").is_true()
		_tick(village, 0.13)
		assert_str(village.player.attack_kind()).override_failure_message("%s: the heavy blow, as its slash ends" % id).is_equal(String(AttackRules.HEAVY))
		assert_float(village.player.sword.arc_degrees).is_equal(60.0)
		assert_float(village.player.sword.radius).is_equal(float(BLADES[id]["length"]))
		assert_float((village.player.motor.state as PlayerAttackState).duration).override_failure_message("the heavy blow's own 0.42, whatever the blade").is_equal_approx(0.42, 0.0001)
		_tick(village, 0.45)
		assert_int(dummy.hits).override_failure_message("the slash and the heavy blow").is_equal(2)
		assert_int(dummy.last_hit.damage).override_failure_message("%s: its damage, + 1" % id).is_equal(int(BLADES[id]["damage"]) + 1)
		assert_float(dummy.last_hit.push.length()).override_failure_message("%s: x1.5 of its push" % id).is_equal_approx(float(BLADES[id]["push"]) * 1.5, 0.01)
		assert_float(energy - GameState.energy).override_failure_message("%s: 0.5 and 1.0, times its effort" % id).is_equal_approx(1.5 * float(BLADES[id]["effort"]), 0.0001)


func test_a_spin_with_each_blade() -> void:
	GameState.add_item(&"wooden_sword")
	for id: StringName in BLADES:
		GameState.add_item(id)
		GameState.equip(id)
		var village: AreaController = _village()
		# The dummy behind him: a slash the way he faces misses it, the spin doesn't.
		var dummy: TrainingDummy = _before_the_dummy(village, Vector2i.UP, Vector2.UP)
		var energy: float = GameState.energy
		Input.action_press(&"attack")
		_tick(village, 0.42)
		assert_bool(village.player.is_charging()).is_true()
		assert_int(dummy.hits).is_equal(0)
		_tick(village, 0.62)
		assert_bool(village.player.is_charged()).is_true()
		Input.action_release(&"attack")
		_tick(village, FRAME)
		assert_str(village.player.attack_kind()).is_equal(String(AttackRules.SPIN))
		assert_float(village.player.sword.arc_degrees).is_equal(360.0)
		assert_float(village.player.sword.radius).override_failure_message("%s: 8 from his middle and its length" % id).is_equal(8.0 + float(BLADES[id]["length"]))
		_tick(village, 0.55)
		assert_int(dummy.hits).is_equal(1)
		assert_int(dummy.last_hit.damage).is_equal(int(BLADES[id]["damage"]))
		assert_float(dummy.last_hit.push.length()).override_failure_message("the spin's own 48").is_equal_approx(48.0, 0.01)
		assert_float(energy - GameState.energy).override_failure_message("%s: 0.5 and 2.0, times its effort" % id).is_equal_approx(2.5 * float(BLADES[id]["effort"]), 0.0001)


func test_a_lunge_with_each_blade() -> void:
	GameState.add_item(&"wooden_sword")
	for id: StringName in BLADES:
		GameState.add_item(id)
		GameState.equip(id)
		var village: AreaController = _village()
		var dummy: TrainingDummy = _before_the_dummy(village, Vector2i.LEFT * 2, Vector2.RIGHT)
		Input.action_press(&"sprint")
		Input.action_press(&"move_right")
		_tick(village, FRAME * 4)
		assert_bool(village.player.motor.sprinting).is_true()
		var energy: float = GameState.energy
		assert_bool(village.player.swing()).is_true()
		assert_str(village.player.attack_kind()).is_equal(String(AttackRules.LUNGE))
		assert_float(energy - GameState.energy).override_failure_message("%s: a lunge's 1.5, times its effort" % id).is_equal_approx(1.5 * float(BLADES[id]["effort"]), 0.0001)
		assert_float(village.player.sword.arc_degrees).is_equal(40.0)
		assert_float(village.player.sword.radius).is_equal(float(BLADES[id]["length"]))
		Input.action_release(&"move_right")
		Input.action_release(&"sprint")
		_tick(village, 0.4)
		assert_int(dummy.hits).is_equal(1)
		assert_int(dummy.last_hit.damage).override_failure_message("%s: its damage, + 1" % id).is_equal(int(BLADES[id]["damage"]) + 1)
		assert_float(dummy.last_hit.push.length()).override_failure_message("the lunge's own 56").is_equal_approx(56.0, 0.01)


func test_the_swords_cost_and_reach_what_they_did() -> void:
	GameState.add_item(&"wooden_sword")
	GameState.add_item(&"iron_sword")
	GameState.add_item(&"plough_blade")
	GameState.equipped = &""
	var village: AreaController = _village()
	var dummy: TrainingDummy = _before_the_dummy(village, Vector2i.LEFT, Vector2.RIGHT)
	var energy: float = GameState.energy
	assert_bool(village.player.swing()).is_true()
	assert_that(village.player.sword.picture).override_failure_message("the Iron Sword, the best sword, whatever blade he carries").is_equal(&"iron_sword")
	assert_float(village.player.sword.radius).is_equal(20.0)
	assert_float(energy - GameState.energy).override_failure_message("a sword's effort is 1").is_equal_approx(0.5, 0.0001)
	assert_float((village.player.motor.state as PlayerAttackState).duration).is_equal_approx(0.3, 0.0001)
	_tick(village, 0.32)
	assert_bool(village.player.motor.is_attacking()).is_false()
	assert_int(dummy.last_hit.damage).is_equal(3)
	assert_float(dummy.last_hit.push.length()).is_equal_approx(44.0, 0.01)


# --- The Spring Bow -------------------------------------------------------------------------

func test_the_spring_bow_is_drawn_longer_and_looses_a_shard_arrow() -> void:
	for item: Array in [[&"spring_bow", 1], [&"shard_arrow", 3], [&"bow", 1], [&"arrow", 5]]:
		GameState.add_item(item[0], item[1])
	GameState.equip(&"spring_bow")
	var field: AreaController = _field()
	var energy: float = GameState.energy
	assert_bool(field.use_item()).is_true()
	assert_str(String(field.player.motor.attack_kind())).is_equal(String(BowShot.KIND))
	assert_that(field.player.shot_with).is_equal(&"spring_bow")
	_step(field, 0.2)
	assert_object(field.last_projectile).override_failure_message("0.2 s: the plain Bow would have loosed; this one is still drawn").is_null()
	assert_int(GameState.item_count(&"shard_arrow")).is_equal(3)
	assert_float(GameState.energy).is_equal(energy)
	_step(field, 0.07)
	assert_object(field.last_projectile).override_failure_message("0.27 s: loosed").is_instanceof(Arrow)
	var arrow: Arrow = field.last_projectile
	assert_int(GameState.item_count(&"shard_arrow")).override_failure_message("one Shard Arrow spent").is_equal(2)
	assert_int(GameState.item_count(&"arrow")).override_failure_message("and none of the Bow's").is_equal(5)
	assert_float(energy - GameState.energy).override_failure_message("a shot costs what it did").is_equal_approx(GameState.energy_cost(EnergyRules.SHOT), 0.0001)
	assert_int(arrow.hit_box.damage).is_equal(3)
	assert_float(arrow.hit_box.knockback).is_equal(30.0)
	assert_float(arrow.speed).is_equal(220.0)
	assert_that(arrow.ammo).is_equal(&"shard_arrow")
	assert_that(arrow.direction).is_equal(Vector2.UP)
	assert_that(arrow.hit_box.team).is_equal(&"hero")
	assert_bool(field.player.motor.is_attacking()).override_failure_message("lowering the bow").is_true()
	_step(field, 0.3)
	assert_bool(field.player.motor.is_attacking()).override_failure_message("0.57 s: still lowering (the Bow's shot is 0.45 s)").is_true()
	_step(field, 0.05)
	assert_bool(field.player.motor.is_attacking()).override_failure_message("0.62 s: the shot is over").is_false()


func test_the_bow_shoots_as_it_did_and_never_a_shard_arrow() -> void:
	for item: Array in [[&"spring_bow", 1], [&"shard_arrow", 3], [&"bow", 1], [&"arrow", 5]]:
		GameState.add_item(item[0], item[1])
	GameState.equip(&"bow")
	var field: AreaController = _field()
	assert_bool(field.use_item()).is_true()
	assert_that(field.player.shot_with).is_equal(&"bow")
	Steps.to_the_loose(field)
	var arrow: Arrow = field.last_projectile
	assert_int(GameState.item_count(&"arrow")).is_equal(4)
	assert_int(GameState.item_count(&"shard_arrow")).is_equal(3)
	assert_int(arrow.hit_box.damage).is_equal(2)
	assert_float(arrow.speed).is_equal(180.0)
	assert_that(arrow.ammo).is_equal(&"arrow")
	assert_bool(Arrow.LOOKS.has(&"arrow")).override_failure_message("the plain arrow is drawn as it was").is_false()
	assert_bool(Arrow.LOOKS.has(&"shard_arrow")).is_true()


func test_a_hit_during_the_longer_draw_spoils_the_shot() -> void:
	GameState.add_item(&"spring_bow")
	GameState.add_item(&"shard_arrow", 2)
	GameState.equip(&"spring_bow")
	var field: AreaController = _field()
	var energy: float = GameState.energy
	assert_bool(field.use_item()).is_true()
	_step(field, 0.2)
	assert_bool(field.player.motor.take_hit(Vector2(0, 16))).is_true()
	_step(field, 0.6)
	assert_object(field.last_projectile).is_null()
	assert_int(GameState.item_count(&"shard_arrow")).override_failure_message("none spent").is_equal(2)
	assert_float(GameState.energy).is_equal(energy)
	field.player.sync_from_motor()
	assert_bool(field.player.bow_overlay().visible).override_failure_message("the bow is put away").is_false()


func test_out_of_shard_arrows_it_says_so_and_the_click_goes_back_to_the_sword() -> void:
	GameState.add_item(&"wooden_sword")
	GameState.add_item(&"spring_bow")
	GameState.add_item(&"arrow", 9)
	GameState.equip(&"spring_bow")
	var field: AreaController = _field()
	assert_bool(GameState.is_out_of_ammo(&"spring_bow")).override_failure_message("the Bow's arrows are not its own").is_true()
	assert_bool(field.use_item()).is_false()
	assert_str(field.hud.message_text()).is_equal("Out of shard arrows.")
	assert_bool(field.use_hand()).override_failure_message("the left click swings the sword").is_true()
	assert_str(field.player.attack_kind()).is_equal(String(AttackRules.SLASH))
	assert_int(GameState.item_count(&"arrow")).is_equal(9)
	_tick(field, 0.6)
	GameState.add_item(&"shard_arrow", 1)
	assert_bool(field.use_hand()).is_true()
	assert_str(String(field.player.motor.attack_kind())).is_equal(String(BowShot.KIND))
	_tick(field, 0.8)
	assert_int(GameState.item_count(&"shard_arrow")).override_failure_message("the one arrow is shot").is_equal(0)
	# With no sword but a blade in the pack, the empty bow's click is the blade's.
	GameState.add_item(&"wooden_sword", -GameState.item_count(&"wooden_sword"))
	GameState.add_item(&"plough_blade")
	GameState.equip(&"spring_bow")
	assert_bool(field.use_hand()).override_failure_message("no sword, a blade: the click swings it").is_true()
	assert_str(field.player.attack_kind()).is_equal(String(AttackRules.SLASH))
	assert_that(field.player.sword.picture).is_equal(&"plough_blade")
	_tick(field, 0.6)
	# And with neither, the bow says why it does nothing.
	GameState.add_item(&"plough_blade", -1)
	GameState.equip(&"spring_bow")
	assert_bool(field.use_hand()).is_false()
	assert_str(field.hud.message_text()).is_equal("Out of shard arrows.")


func test_the_spring_bow_is_seen_over_his_own_bow_through_the_shot_in_every_facing() -> void:
	GameState.add_item(&"spring_bow")
	GameState.add_item(&"shard_arrow", 20)
	GameState.equip(&"spring_bow")
	var field: AreaController = _field()
	var overlay: BowOverlay = field.player.bow_overlay()
	assert_object(overlay.get_parent()).override_failure_message("on his own sprite: it moves, blinks and is tinted with him").is_instanceof(Sprite2D)
	assert_that(overlay.position).is_equal(Vector2.ZERO)
	assert_bool(overlay.centered).is_false()
	assert_bool(overlay.visible).override_failure_message("no shot, no bow").is_false()
	for facing: Vector2 in FACINGS:
		field.player.face(facing)
		assert_bool(field.use_item()).is_true()
		var poses: Dictionary = {}
		var ticks: int = 0
		while field.player.motor.is_attacking() and ticks < 60:
			field.player.sync_from_motor()
			var region: Rect2 = field.player.shown_region()
			var column: int = int(region.position.x) / PlayerAnimator.FRAME_SIZE.x
			var row: int = int(region.position.y) / PlayerAnimator.FRAME_SIZE.y
			var what: String = "facing %s, tick %d" % [facing, ticks]
			assert_bool(overlay.visible).override_failure_message(what).is_true()
			assert_int(column).override_failure_message("%s: one of his three bow frames" % what).is_between(PlayerAnimator.BOW_DRAW, PlayerAnimator.BOW_LOOSE)
			assert_int(overlay.frame_index).override_failure_message("%s: the same pose, the same facing" % what).is_equal(row * 3 + column - PlayerAnimator.BOW_DRAW)
			assert_that(overlay.region_rect).is_equal(HeldBows.region_of(overlay.frame_index))
			assert_bool(overlay.flip_h).override_failure_message("%s: mirrored as he is" % what).is_equal(field.player.shown_flipped())
			poses[column] = true
			field.player.motor.step(Vector2.ZERO, FRAME)
			ticks += 1
		field.player.sync_from_motor()
		assert_int(poses.size()).override_failure_message("facing %s: drawn, at full draw, loosed" % facing).is_equal(3)
		assert_bool(overlay.visible).override_failure_message("facing %s: put away as the shot ends" % facing).is_false()
		assert_int(overlay.frame_index).is_equal(-1)
	assert_object(overlay.texture).is_same(HeldBows.SHEET)


func test_the_plain_bow_shows_no_bow_over_him_and_a_blade_none_either() -> void:
	for item: Array in [[&"bow", 1], [&"arrow", 5], [&"spring_bow", 1], [&"shard_arrow", 5], [&"plough_blade", 1]]:
		GameState.add_item(item[0], item[1])
	var field: AreaController = _field()
	var overlay: BowOverlay = field.player.bow_overlay()
	# A shot with the Spring Bow first, so `shot_with` remembers it.
	GameState.equip(&"spring_bow")
	field.use_item()
	_step(field, 0.7)
	# A blade swung straight after it, while the Spring Bow is still the last thing shot with.
	GameState.equip(&"plough_blade")
	assert_bool(field.player.swing()).is_true()
	assert_that(field.player.shot_with).is_equal(&"spring_bow")
	var swung: int = 0
	while field.player.motor.is_attacking():
		field.player.sync_from_motor()
		assert_bool(overlay.visible).override_failure_message("a blade swung is no bow").is_false()
		field.player.motor.step(Vector2.ZERO, FRAME)
		swung += 1
	assert_int(swung).override_failure_message("the swing was looked at").is_greater(5)
	GameState.equip(&"bow")
	assert_bool(field.use_item()).is_true()
	var shot: int = 0
	while field.player.motor.is_attacking():
		field.player.sync_from_motor()
		assert_bool(overlay.visible).override_failure_message("the plain Bow is in his own frames").is_false()
		field.player.motor.step(Vector2.ZERO, FRAME)
		shot += 1
	assert_int(shot).override_failure_message("the shot was looked at").is_greater(5)


# --- The item bar ---------------------------------------------------------------------------

func test_each_weapon_has_its_slot_on_the_item_bar_and_is_chosen_there() -> void:
	for item: Array in [[&"wooden_sword", 1], [&"bow", 1], [&"arrow", 4], [&"plough_blade", 1], [&"spring_bow", 1], [&"shard_arrow", 7], [&"harrow_pike", 1]]:
		GameState.add_item(item[0], item[1])
	var village: AreaController = _village()
	village._process(FRAME)
	assert_array(_shown()).is_equal(["wooden_sword", "bow", "plough_blade", "spring_bow", "harrow_pike"])
	assert_array(Array(village.hud.item_bar.shown_ids()).map(func(id: StringName) -> String: return String(id))).override_failure_message("the bar on the screen").is_equal(["wooden_sword", "bow", "plough_blade", "spring_bow", "harrow_pike"])
	# The wheel steps through them, the blades and the bow alike.
	GameState.equip(&"")
	var seen: Array[String] = []
	for i: int in 5:
		assert_bool(village.step_hand(1)).is_true()
		seen.append(String(GameState.equipped))
	assert_array(seen).is_equal(["bow", "plough_blade", "spring_bow", "harrow_pike", ""])
	# A number key chooses a slot; the name in hand is the weapon's.
	assert_bool(village.choose_slot(2)).is_true()
	assert_str(String(GameState.equipped)).is_equal("plough_blade")
	village._process(FRAME)
	assert_int(village.hud.item_bar.lit_slot()).is_equal(2)
	assert_bool(village.choose_slot(2)).override_failure_message("in hand already").is_false()
	# A better sword takes the sword's slot, and the blade in hand stays in hand.
	GameState.add_item(&"iron_sword")
	village._process(FRAME)
	assert_array(_shown()).is_equal(["iron_sword", "bow", "plough_blade", "spring_bow", "harrow_pike"])
	assert_str(String(GameState.equipped)).is_equal("plough_blade")
	# The Spring Bow's slot counts its own arrows, the Bow's the Bow's.
	assert_str(HandBar.count_text(DataRegistry.get_item(&"spring_bow"), func(id: StringName) -> int: return GameState.item_count(id))).is_equal("7")
	assert_str(HandBar.count_text(DataRegistry.get_item(&"bow"), func(id: StringName) -> int: return GameState.item_count(id))).is_equal("4")
	assert_str(HandBar.count_text(DataRegistry.get_item(&"plough_blade"), func(id: StringName) -> int: return GameState.item_count(id))).override_failure_message("a blade has no count").is_equal("")
	# Arranged as anything is.
	assert_bool(GameState.move_on_bar(4, 1)).is_true()
	assert_array(_shown()).is_equal(["iron_sword", "harrow_pike", "plough_blade", "spring_bow", "bow"])


func test_a_blade_dropped_from_the_pack_leaves_his_hand_and_its_slot_waits() -> void:
	GameState.add_item(&"wooden_sword")
	GameState.add_item(&"bow")
	GameState.add_item(&"plough_blade")
	GameState.equip(&"plough_blade")
	var village: AreaController = _village()
	_stand(village, Vector2.DOWN)
	assert_int(village.drop_from_pack(&"plough_blade")).override_failure_message("a weapon can be dropped").is_equal(1)
	assert_int(GameState.item_count(&"plough_blade")).is_equal(0)
	assert_str(String(GameState.equipped)).override_failure_message("what is in hand is always something he carries").is_not_equal("plough_blade")
	assert_bool(village.player.swing()).is_true()
	assert_that(village.player.sword.picture).is_equal(&"sword")
	var held: Array[Dictionary] = GameState.hand_entries()
	assert_bool(HandBar.is_empty_column(held, 2)).override_failure_message("its slot is empty, or gone from the bar's end").is_true()
	# Taken back, it is in its slot again.
	_tick(village, 0.6)
	assert_bool(village.interact()).is_true()
	assert_int(GameState.item_count(&"plough_blade")).is_equal(1)
	assert_array(_shown()).is_equal(["wooden_sword", "bow", "plough_blade"])


# --- The workbench --------------------------------------------------------------------------

func test_the_workbench_learns_each_when_its_material_is_first_held() -> void:
	assert_array(_made_known()).override_failure_message("a new game knows none of them").is_empty()
	GameState.add_item(&"scrap")
	assert_array(_made_known()).is_equal(["plough_blade"])
	GameState.add_item(&"glass")
	assert_array(_made_known()).is_equal(["plough_blade", "shard_arrows"])
	GameState.add_item(&"wire")
	assert_array(_made_known()).override_failure_message("in the list's order").is_equal(["plough_blade", "harrow_pike", "spring_bow", "shard_arrows"])
	var make: Array[Dictionary] = Crafting.of_tab(GameState.known_crafts(Crafting.WORKBENCH), Crafting.TAB_MAKE)
	var ids: Array[String] = []
	for recipe: Dictionary in make:
		ids.append(str(recipe["id"]))
	assert_array(ids.slice(ids.size() - 5)).override_failure_message("after the shovel, at the end of Make").is_equal(["shovel", "plough_blade", "harrow_pike", "spring_bow", "shard_arrows"])


func test_each_is_made_from_scrap_and_what_it_needs_is_the_plans() -> void:
	var needs: Dictionary = {
		&"plough_blade": {&"scrap": 6, &"iron_bar": 2, &"wood": 1},
		&"harrow_pike": {&"scrap": 4, &"wire": 3, &"wood": 4, &"iron_bar": 1},
		&"spring_bow": {&"scrap": 5, &"wire": 4, &"wood": 2},
		&"shard_arrows": {&"glass": 1, &"wood": 1},
	}
	var makes: Dictionary = {&"plough_blade": [&"plough_blade", 1], &"harrow_pike": [&"harrow_pike", 1], &"spring_bow": [&"spring_bow", 1], &"shard_arrows": [&"shard_arrow", 6]}
	for id: StringName in needs:
		var recipe: Dictionary = DataRegistry.get_crafting(id)
		assert_str(Crafting.station_of(recipe)).is_equal(Crafting.WORKBENCH)
		var listed: Dictionary = {}
		for need: Dictionary in recipe["needs"]:
			listed[StringName(str(need["item"]))] = int(need["count"])
		assert_dict(listed).override_failure_message("%s: its needs" % id).is_equal(needs[id])
		assert_str(str(recipe["makes"]["item"])).is_equal(String(makes[id][0]))
		assert_int(int(recipe["makes"].get("count", 1))).is_equal(int(makes[id][1]))
		assert_bool(listed.has(&"coin")).override_failure_message("scavenged, not bought").is_false()
	# Made one at a time: short of something it says what, and with it all it takes exactly that.
	for item: Array in [[&"scrap", 15], [&"wire", 7], [&"wood", 9], [&"iron_bar", 2], [&"glass", 2]]:
		GameState.add_item(item[0], item[1])
	assert_str(GameState.craft(&"plough_blade")).is_equal("")
	assert_int(GameState.item_count(&"plough_blade")).is_equal(1)
	assert_int(GameState.item_count(&"iron_bar")).is_equal(0)
	assert_str(GameState.craft(&"harrow_pike")).override_failure_message("no iron bar left").is_equal(Crafting.LACKING_WORDS)
	assert_int(GameState.item_count(&"harrow_pike")).is_equal(0)
	assert_int(GameState.item_count(&"scrap")).override_failure_message("a refusal takes nothing").is_equal(9)
	GameState.add_item(&"iron_bar")
	assert_str(GameState.craft(&"harrow_pike")).is_equal("")
	assert_str(GameState.craft(&"spring_bow")).is_equal("")
	assert_str(GameState.craft(&"shard_arrows")).is_equal("")
	assert_str(GameState.craft(&"shard_arrows")).is_equal("")
	assert_int(GameState.item_count(&"shard_arrow")).override_failure_message("six to a making").is_equal(12)
	assert_str(GameState.craft(&"shard_arrows")).override_failure_message("no glass left").is_equal(Crafting.LACKING_WORDS)
	for id: StringName in [&"scrap", &"wire", &"iron_bar", &"glass"]:
		assert_int(GameState.item_count(id)).override_failure_message("%s is used up" % id).is_equal(0)
	assert_int(GameState.item_count(&"wood")).is_equal(0)
	# One of a weapon is all he carries: a second has no room.
	for item: Array in [[&"scrap", 6], [&"wood", 1], [&"iron_bar", 2]]:
		GameState.add_item(item[0], item[1])
	assert_str(GameState.craft(&"plough_blade")).is_equal(Crafting.NO_ROOM_WORDS)
	assert_int(GameState.item_count(&"scrap")).is_equal(6)


func test_the_workbenchs_list_shows_them_with_what_each_needs() -> void:
	for item: Array in [[&"scrap", 6], [&"wire", 1], [&"glass", 3], [&"wood", 5], [&"iron_bar", 1]]:
		GameState.add_item(item[0], item[1])
	_area = Steps.load_area(HOME, _area)
	var home: AreaController = _area
	assert_bool(home.open_craft()).is_true()
	var menu: CraftMenu = home.hud.craft_menu
	var names: Array[String] = []
	for recipe: Dictionary in menu.entries():
		names.append(str(recipe["id"]))
	var first: int = names.find("plough_blade")
	assert_array(names.slice(first)).is_equal(["plough_blade", "harrow_pike", "spring_bow", "shard_arrows"])
	menu.move_cursor(first)
	assert_array(Array(menu.need_lines())).is_equal(["Scrap 6 of 6", "Iron Bar 1 of 2", "Wood 1 of 1"])
	assert_bool(Array(menu.shown_lines()).has("> Plough Blade")).is_true()
	menu.move_cursor(1)
	assert_array(Array(menu.need_lines())).is_equal(["Scrap 4 of 4", "Engine Wire 1 of 3", "Wood 4 of 4", "Iron Bar 1 of 1"])
	assert_bool(Array(menu.shown_lines()).has("> Harrow Pike")).is_true()
	menu.move_cursor(1)
	assert_array(Array(menu.need_lines())).is_equal(["Scrap 5 of 5", "Engine Wire 1 of 4", "Wood 2 of 2"])
	assert_bool(Array(menu.shown_lines()).has("> Spring Bow")).is_true()
	menu.move_cursor(1)
	assert_array(Array(menu.need_lines())).is_equal(["Lamp Glass 1 of 1", "Wood 1 of 1"])
	assert_bool(Array(menu.shown_lines()).has("> Shard Arrows x6")).is_true()
	assert_bool(menu.confirm()).is_true()
	assert_int(GameState.item_count(&"shard_arrow")).is_equal(6)
	assert_int(GameState.item_count(&"glass")).is_equal(2)


# --- Helpers --------------------------------------------------------------------------------

## Steps the stroke of `attack` under way with the blade `id` to its end: at every tick the
## picture is that blade's, on its own sheet, its grip SwordReach's for the picture of him shown
## and its frame the blade's angle; in the strike's picture the grip is the hit's centre and the
## blade's own point lies on the hit's edge.
func _follow(village: AreaController, id: StringName, attack: StringName, facing: Vector2) -> void:
	var player: PlayerController = village.player
	var sword: Sword = player.sword
	var reach: SwordReach = sword.reach_rules
	var length: float = float(BLADES[id]["length"])
	assert_str(player.attack_kind()).override_failure_message("%s facing %s" % [id, facing]).is_equal(String(attack))
	assert_that(sword.centre).is_equal(reach.centre(attack, facing))
	assert_float(sword.radius).is_equal(reach.radius(attack, length))
	assert_float(sword.blade_length()).is_equal(length)
	var steps: Dictionary = {}
	var ticks: int = 0
	while player.motor.is_attacking() and ticks < 60:
		_tick(village, FRAME)
		ticks += 1
		if not player.motor.is_attacking():
			break
		var what: String = "%s, %s facing %s, tick %d" % [id, attack, facing, ticks]
		var step: int = PlayerAnimator.attack_step(attack, sword.progress)
		var angle: float = (sword.blade_pose()["along"] as Vector2).angle()
		var grip: Vector2 = reach.blade_grip(attack, facing, step, angle)
		var sprite: SwordSprite = player.sword_sprite()
		assert_bool(sprite.visible).override_failure_message(what).is_true()
		assert_that(sprite.position).override_failure_message("%s: the grip is the paw's" % what).is_equal(grip.round())
		assert_that(sprite.shown).is_equal(id)
		assert_object(sprite.texture).override_failure_message("%s: the scavenged blades' sheet" % what).is_same(SwordArt.BIG_SHEET)
		assert_that(sprite.offset).override_failure_message("%s: laid by its own grip" % what).is_equal(-Vector2(SwordArt.BIG_GRIP))
		assert_int(sprite.frame_index).override_failure_message("%s: the blade's angle" % what).is_equal(SwordArt.frame_of(id, angle))
		assert_that(sprite.region_rect).is_equal(SwordArt.region_for(id, sprite.frame_index))
		assert_float(float(sword.blade_pose()["length"])).is_equal(length)
		var tip: Vector2 = grip + Vector2.RIGHT.rotated(angle) * SwordArt.length_of(id)
		if attack == AttackRules.SPIN or step == SwordReach.STRIKE:
			assert_float(tip.distance_to(sword.centre)).override_failure_message("%s: the point on the hit's edge" % what).is_equal_approx(sword.radius, 0.001)
		if attack != AttackRules.SPIN and step == SwordReach.STRIKE:
			assert_that(sprite.position).override_failure_message("%s: drawn where the hit is centred" % what).is_equal(sword.centre)
		steps[step] = true
	if attack != AttackRules.SPIN:
		assert_int(steps.size()).override_failure_message("%s, %s facing %s: each of its pictures" % [id, attack, facing]).is_equal(3)


## Sets a slime down `offset` from the hero, slashes, and lets the stroke run: the hits it took.
func _strike_at(village: AreaController, offset: Vector2) -> int:
	var slime: Enemy = _slime(village, village.player.motor.position + offset)
	assert_bool(village.player.swing()).is_true()
	_tick(village, 0.45)
	slime.free()
	_tick(village, 0.25)
	return _hits


## A slime at `at` that stands still and hurts nothing; its hits are counted in _hits.
func _slime(village: AreaController, at: Vector2) -> Enemy:
	_hits = 0
	var slime: Enemy = (load(ENEMY) as PackedScene).instantiate()
	slime.enemy_id = &"slime"
	slime.position = at
	village.interactables.add_child(slime)
	slime.hit_box.active = false
	slime.hurt_box.hit_taken.connect(func(_hit: Hit) -> void: _hits += 1)
	return slime


func _village() -> AreaController:
	_area = Steps.load_area(VILLAGE, _area)
	return _area


func _field() -> AreaController:
	_area = Steps.load_area(FIELD, _area)
	var field: AreaController = _area
	field.player.motor.place(Vector2i(24, 19))
	field.player.face(Vector2.UP)
	return field


## On the open ground, facing `facing`, rested.
func _stand(village: AreaController, facing: Vector2) -> void:
	village.player.motor.place(STAND)
	village.player.face(facing)
	village.player.sync_from_motor()
	GameState.energy = GameState.max_energy()


## Puts the hero `offset` from the training dummy, facing `facing`; returns the dummy.
func _before_the_dummy(village: AreaController, offset: Vector2i, facing: Vector2) -> TrainingDummy:
	var dummy: TrainingDummy = village.interactables.get_node(^"TrainingDummy")
	village.player.motor.place(dummy.cell() + offset)
	village.player.face(facing)
	return dummy


## Plays `seconds` through the hero's own physics step (it reads the buttons held), and the
## area's hits.
func _tick(area: AreaController, seconds: float) -> void:
	for i: int in maxi(roundi(seconds / FRAME), 1):
		area.player._physics_process(FRAME)
		area.resolve_combat()


## Plays `seconds` through the motor alone (a shot's draw and loose).
func _step(area: AreaController, seconds: float) -> void:
	for i: int in roundi(seconds / FRAME):
		area.player.motor.step(Vector2.ZERO, FRAME)
	area.player.sync_from_motor()


func _shown() -> Array:
	var out: Array = []
	for entry: Dictionary in GameState.hand_entries():
		out.append(str(entry.get("id", "")))
	return out


func _slot_of(id: StringName) -> int:
	return _shown().find(String(id))


## The four new recipes the workbench knows now, in its list's order.
func _made_known() -> Array:
	var out: Array = []
	for recipe: Dictionary in Crafting.of_tab(GameState.known_crafts(Crafting.WORKBENCH), Crafting.TAB_MAKE):
		if str(recipe["id"]) in ["plough_blade", "harrow_pike", "spring_bow", "shard_arrows"]:
			out.append(str(recipe["id"]))
	return out
