extends GdUnitTestSuite
## AttackInput (attacks-shield-bow plan, step A): which attack the sword's button makes over
## time. A press makes a slash; pressed again as it follows through (it waits) or just after it
## ends, a heavy blow; held through the slash, a charge, and let go once charged, a spin; a press
## while sprinting, a lunge.

const FRAME: float = 1.0 / 60.0
const SLASH_TIME: float = 0.3

var _input: AttackInput


func before_test() -> void:
	_input = AttackInput.new(AttackRules.new())


func test_a_press_on_his_feet_is_a_slash() -> void:
	assert_str(_input.press(&"", 0.0, false, true)).is_equal(String(AttackRules.SLASH))


func test_a_press_while_sprinting_is_a_lunge() -> void:
	assert_str(_input.press(&"", 0.0, true, true)).is_equal(String(AttackRules.LUNGE))


func test_a_press_mid_slash_does_nothing_until_it_follows_through() -> void:
	_input.press(&"", 0.0, false, false)
	assert_str(_input.press(AttackRules.SLASH, 0.3, false, true)).override_failure_message("before the follow-through").is_equal("")
	assert_str(_input.press(AttackRules.SLASH, 0.6, false, true)).override_failure_message("from 0.6 of the slash").is_equal(String(AttackInput.QUEUED))
	assert_str(_input.buffered).is_equal(String(AttackRules.HEAVY))


func test_the_queued_heavy_blow_starts_as_the_slash_ends() -> void:
	_input.press(&"", 0.0, false, false)
	_input.step(FRAME, AttackRules.SLASH, false)
	_input.press(AttackRules.SLASH, 0.7, false, true)
	assert_str(_input.step(FRAME, AttackRules.SLASH, false)).is_equal("")
	assert_str(_input.step(FRAME, &"", false)).is_equal(String(AttackRules.HEAVY))
	assert_str(_input.buffered).is_equal("")


func test_a_press_soon_after_a_slash_is_a_heavy_blow_and_later_a_slash() -> void:
	_slash_and_let_go()
	_wait(0.1)
	assert_str(_input.press(&"", 0.0, false, true)).override_failure_message("0.1 s after").is_equal(String(AttackRules.HEAVY))
	# After the heavy blow (busy, then on his feet), a press is a slash again.
	_input.step(FRAME, AttackRules.HEAVY, false)
	_input.step(FRAME, &"", false)
	assert_str(_input.press(&"", 0.0, false, true)).is_equal(String(AttackRules.SLASH))
	_input.step(FRAME, AttackRules.SLASH, false)
	_input.step(FRAME, &"", false)
	_wait(0.2)
	assert_str(_input.press(&"", 0.0, false, true)).override_failure_message("0.2 s after: too late").is_equal(String(AttackRules.SLASH))


func test_a_heavy_blow_is_not_followed_by_another() -> void:
	_slash_and_let_go()
	assert_str(_input.press(&"", 0.0, false, true)).is_equal(String(AttackRules.HEAVY))
	_input.step(FRAME, AttackRules.HEAVY, false)
	assert_str(_input.press(AttackRules.HEAVY, 0.8, false, true)).override_failure_message("no combo from a heavy blow").is_equal("")


func test_holding_through_a_slash_begins_a_charge_and_letting_go_charged_spins() -> void:
	assert_str(_input.press(&"", 0.0, false, true)).is_equal(String(AttackRules.SLASH))
	for i: int in roundi(SLASH_TIME / FRAME):
		assert_str(_input.step(FRAME, AttackRules.SLASH, true)).is_equal("")
	assert_str(_input.step(FRAME, &"", true)).override_failure_message("the slash ends, still held").is_equal(String(AttackInput.CHARGE))
	assert_bool(_input.charging).is_true()
	for i: int in roundi(0.5 / FRAME):
		assert_str(_input.step(FRAME, AttackInput.CHARGE, true)).is_equal("")
	assert_bool(_input.is_charged()).override_failure_message("0.5 s: not yet").is_false()
	_hold_charge(0.12)
	assert_bool(_input.is_charged()).override_failure_message("0.6 s: charged").is_true()
	assert_str(_input.step(FRAME, AttackInput.CHARGE, false)).is_equal(String(AttackRules.SPIN))
	assert_bool(_input.charging).is_false()


func test_letting_go_too_soon_cancels_the_charge() -> void:
	_input.press(&"", 0.0, false, true)
	_input.step(FRAME, AttackRules.SLASH, true)
	assert_str(_input.step(FRAME, &"", true)).is_equal(String(AttackInput.CHARGE))
	_hold_charge(0.3)
	assert_str(_input.step(FRAME, AttackInput.CHARGE, false)).is_equal(String(AttackInput.CANCEL))
	assert_bool(_input.charging).is_false()


func test_letting_go_during_the_slash_means_no_charge() -> void:
	_input.press(&"", 0.0, false, true)
	_input.step(FRAME, AttackRules.SLASH, true)
	_input.step(FRAME, AttackRules.SLASH, false)
	_input.step(FRAME, AttackRules.SLASH, true)
	assert_str(_input.step(FRAME, &"", true)).override_failure_message("let go and pressed again: not held through").is_equal("")
	assert_bool(_input.charging).is_false()


func test_a_slash_from_code_never_charges() -> void:
	# swing() called with no button down (a test, a script): held is false at the press.
	_input.press(&"", 0.0, false, false)
	_input.step(FRAME, AttackRules.SLASH, true)
	assert_str(_input.step(FRAME, &"", true)).is_equal("")


func test_a_hit_ends_the_charge_and_a_slash_cut_short_leaves_no_combo() -> void:
	_input.press(&"", 0.0, false, true)
	_input.step(FRAME, AttackRules.SLASH, true)
	_input.step(FRAME, &"", true)
	_input.step(FRAME, AttackInput.CHARGE, true)
	assert_str(_input.step(FRAME, AttackInput.BUSY, true)).override_failure_message("knocked back").is_equal("")
	assert_bool(_input.charging).is_false()
	_input.step(FRAME, &"", false)
	_input.press(&"", 0.0, false, false)
	_input.step(FRAME, AttackRules.SLASH, false)
	_input.press(AttackRules.SLASH, 0.8, false, true)
	assert_str(_input.step(FRAME, AttackInput.BUSY, false)).override_failure_message("hit mid-slash: the queued blow is lost").is_equal("")
	assert_str(_input.buffered).is_equal("")
	_input.step(FRAME, &"", false)
	assert_str(_input.press(&"", 0.0, false, true)).is_equal(String(AttackRules.SLASH))


func test_a_tools_stroke_is_no_slash_to_follow_up() -> void:
	_input.step(FRAME, AttackInput.BUSY, false)
	_input.step(FRAME, &"", false)
	assert_str(_input.press(&"", 0.0, false, true)).is_equal(String(AttackRules.SLASH))
	assert_str(_input.press(AttackInput.BUSY, 0.9, false, true)).is_equal("")


func _slash_and_let_go() -> void:
	_input.press(&"", 0.0, false, false)
	for i: int in roundi(SLASH_TIME / FRAME):
		_input.step(FRAME, AttackRules.SLASH, false)
	assert_str(_input.step(FRAME, &"", false)).is_equal("")


func _wait(seconds: float) -> void:
	for i: int in roundi(seconds / FRAME):
		_input.step(FRAME, &"", false)


func _hold_charge(seconds: float) -> void:
	for i: int in roundi(seconds / FRAME):
		_input.step(FRAME, AttackInput.CHARGE, true)
