class_name AttackInput
extends RefCounted
## Which attack the sword's button makes, over time (attacks-shield-bow plan, step A). Pure, so
## the combo and the charge are tested without a window: PlayerController tells it of every
## press (press()) and, each physics frame after the motor has stepped, what the hero is doing
## and whether the button is held (step()). Each answers with what to start now:
## - press(): SLASH, HEAVY (pressed again soon after a slash ended), LUNGE (sprinting), QUEUED
##   (pressed while a slash follows through: the heavy blow waits for it to end) or "" (nothing).
## - step(): HEAVY (the queued blow, as the slash ends), CHARGE (the button still held as a slash
##   ends: he begins to charge), SPIN (let go once charged), CANCEL (let go too soon) or "".
##
## `stroke` is what the hero is doing: "" on his feet, an attack's name while it lasts, CHARGE
## while he charges, BUSY for anything else (a tool, a shot, a knockback, lying down).

const CHARGE: StringName = &"charge"
const CANCEL: StringName = &"cancel"
const QUEUED: StringName = &"queued"
const BUSY: StringName = &"busy"

var rules: AttackRules
## The heavy blow waiting for the slash to end, or "".
var buffered: StringName = &""
## Whether he is charging, and how long the button has been held since he began.
var charging: bool = false
var charge_held: float = 0.0

## The button held without a break since the press that began the slash under way.
var _held_through: bool = false
## Seconds since a slash ended on his feet (INF: none to follow up).
var _since_slash: float = INF
## The stroke seen on the last step.
var _last: StringName = &""


func _init(attack_rules: AttackRules = null) -> void:
	rules = attack_rules if attack_rules != null else AttackRules.new()


## The button is pressed while the hero is doing `stroke`, `progress` (0 to 1) through it;
## `sprinting` is whether he is running; `held` whether the button is down now (a press made in
## code, a test's swing(), is not).
func press(stroke: StringName, progress: float, sprinting: bool, held: bool) -> StringName:
	if stroke == &"":
		if _since_slash <= rules.combo_after:
			_since_slash = INF
			return AttackRules.HEAVY
		if sprinting:
			_since_slash = INF
			return AttackRules.LUNGE
		_held_through = held
		return AttackRules.SLASH
	if stroke == AttackRules.SLASH and progress >= rules.combo_from and buffered == &"":
		buffered = AttackRules.HEAVY
		return QUEUED
	return &""


## `delta` seconds have passed; the hero is doing `stroke` and the button is `held` (or not).
func step(delta: float, stroke: StringName, held: bool) -> StringName:
	if not held:
		_held_through = false
	var out: StringName = &""
	if _last == AttackRules.SLASH and stroke != AttackRules.SLASH:
		if stroke == &"":
			if buffered == AttackRules.HEAVY:
				out = AttackRules.HEAVY
				_since_slash = INF
			elif _held_through:
				out = CHARGE
				charging = true
				charge_held = 0.0
				_since_slash = INF
			else:
				_since_slash = 0.0
		buffered = &""
		_held_through = false
	elif charging:
		if stroke != CHARGE and _last == CHARGE:
			# Something ended the charge (a hit, a door): nothing comes of it.
			charging = false
		elif held:
			charge_held += delta
		else:
			charging = false
			out = AttackRules.SPIN if is_charged_at(charge_held) else CANCEL
	elif stroke == &"":
		_since_slash += delta
	else:
		_since_slash = INF
	_last = stroke if out == &"" else _last_after(out, stroke)
	return out


## Whether he is charged enough to spin.
func is_charged() -> bool:
	return charging and is_charged_at(charge_held)


func is_charged_at(held_for: float) -> bool:
	return held_for >= rules.charge_after


## Forgets everything (a conversation, a door, a fall).
func reset() -> void:
	buffered = &""
	charging = false
	charge_held = 0.0
	_held_through = false
	_since_slash = INF
	_last = &""


## The stroke the hero is in once `out` has been started from `stroke`.
func _last_after(out: StringName, stroke: StringName) -> StringName:
	match out:
		CHARGE:
			return CHARGE
		CANCEL:
			return &""
	return out if AttackRules.ATTACKS.has(out) else stroke
