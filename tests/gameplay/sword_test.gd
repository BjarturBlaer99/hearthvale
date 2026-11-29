extends GdUnitTestSuite
## The Sword HitBox takes each attack's arc and reach (attacks-shield-bow plan, step A), draws
## the blade the attack's way, and says when the blade points up and is drawn behind him.

var _sword: Sword


func before_test() -> void:
	_sword = auto_free(Sword.new())


func test_a_swing_takes_the_attacks_arc_and_reach() -> void:
	var weapon: Dictionary = {"damage": 2, "knockback": 40.0, "cooldown": 0.3}
	_sword.swing(Vector2.RIGHT, AttackRules.new().stats(AttackRules.SPIN, weapon), &"sword", AttackRules.SPIN)
	assert_float(_sword.arc_degrees).is_equal(360.0)
	assert_float(_sword.radius).is_equal(26.0)
	assert_float(_sword.knockback).is_equal(48.0)
	assert_bool(_sword.active).is_true()
	_sword.swing(Vector2.RIGHT, CombatRules.weapon_stats({"stats": weapon}))
	assert_float(_sword.arc_degrees).override_failure_message("a sword's own stats: the slash").is_equal(CombatRules.SWORD_ARC_DEGREES)
	assert_float(_sword.radius).is_equal(CombatRules.SWORD_REACH)
	assert_str(_sword.attack).is_equal(String(AttackRules.SLASH))
	assert_float(_sword.blade_length()).is_equal_approx(Sword.BLADE_LENGTH, 0.001)


func test_the_blade_is_behind_him_when_it_points_up() -> void:
	_sword.swing(Vector2.UP, {}, &"sword", AttackRules.SLASH)
	assert_bool(_sword.points_up()).override_failure_message("a slash facing up").is_true()
	_sword.swing(Vector2.DOWN, {}, &"sword", AttackRules.SLASH)
	assert_bool(_sword.points_up()).is_false()
	_sword.swing(Vector2.DOWN, {}, &"sword", AttackRules.HEAVY)
	_sword.progress = 0.1
	assert_bool(_sword.points_up()).override_failure_message("the heavy blow raised over his head").is_true()
	_sword.progress = 0.8
	assert_bool(_sword.points_up()).override_failure_message("brought down before him").is_false()
	_sword.swing(Vector2.DOWN, {}, &"sword", AttackRules.SPIN)
	_sword.progress = 0.0
	assert_bool(_sword.points_up()).is_false()
	_sword.progress = 0.5
	assert_bool(_sword.points_up()).override_failure_message("half way round, over his back").is_true()
	_sword.end_swing()
	_sword.show_charge(Vector2.DOWN, &"sword", false)
	assert_bool(_sword.points_up()).override_failure_message("held back while he charges facing down").is_true()
	assert_bool(_sword.active).override_failure_message("a charge hits nothing").is_false()
	_sword.end_charge()
	assert_bool(_sword.charging).is_false()
