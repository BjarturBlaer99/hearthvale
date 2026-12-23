class_name AttackRules
extends RefCounted
## The hero's four ways with a sword (attacks-shield-bow plan, step A; the user's "Heavy, spin,
## lunge", 2026-11-29), read from data (data/rules/attacks.json). Pure: it says what each attack
## is for a given sword; AttackInput says which one a press, a hold or a sprint makes.
##
## - SLASH: today's swing, on a press.
## - HEAVY: an overhead blow, pressed again while a slash follows through (from `combo_from` of
##   it) or within `combo_after` seconds after it ends.
## - SPIN: the button kept held after a slash; `charge_after` seconds more and he is charged,
##   and letting go spins him round.
## - LUNGE: a press while sprinting; he is carried `lunge` px the way he runs.
## Each attack's damage is the sword's plus `damage_added`; its knockback is `knockback` if the
## data names one, else the sword's times `knockback_scale`; its time is `time`, or the sword's
## own cooldown if the data leaves it out. Its energy is the energy rules' cost named `cost`.
## Its `reach` is the sword's length from the grip, and `grip` where the paw holds it in each of
## its pictures (the sword plan, step 2): SwordReach reads them.

const SLASH: StringName = &"slash"
const HEAVY: StringName = &"heavy"
const SPIN: StringName = &"spin"
const LUNGE: StringName = &"lunge"
const ATTACKS: Array[StringName] = [SLASH, HEAVY, SPIN, LUNGE]

## The game's own numbers, for anything the data leaves out (a test checks they match the file).
const DEFAULTS: Dictionary = {
	"combo": {"from": 0.6, "after": 0.15},
	"charge": {"after_slash": 0.6, "grip": {"down": [6, -9], "up": [-6, -7], "side": [-1, -6]}},
	"attacks": {
		"slash": {"arc": 120.0, "reach": 20.0, "damage_added": 0, "knockback_scale": 1.0, "cost": "swing",
			"grip": {"down": [[5, -8], [5, -8], [5, -9]], "up": [[-9, -15], [0, -12], [0, -12]], "side": [[-1, -7], [-1, -7], [-1, -7]]}},
		"heavy": {"arc": 60.0, "reach": 20.0, "damage_added": 1, "knockback_scale": 1.5, "time": 0.42, "cost": "heavy",
			"grip": {"down": [[5, -9], [5, -9], [5, -8]], "up": [[0, -18], [0, -14], [0, -11]], "side": [[-10, -19], [-12, -11], [-11, -8]]}},
		"spin": {"arc": 360.0, "reach": 20.0, "damage_added": 0, "knockback": 48.0, "time": 0.5, "cost": "spin",
			"grip": {"from": [0, -8], "out": 8}},
		"lunge": {"arc": 40.0, "reach": 20.0, "damage_added": 1, "knockback": 56.0, "time": 0.38, "cost": "lunge", "lunge": 14.0, "lunge_share": 0.4,
			"grip": {"down": [[5, -9], [4, -7], [5, -9]], "up": [[0, -10], [0, -14], [0, -11]], "side": [[-10, -8], [-11, -11], [-7, -7]]}},
	},
}

## How far through a slash a second press starts to count for a heavy blow (0 to 1).
var combo_from: float
## How long after a slash ends a press still makes a heavy blow (s).
var combo_after: float
## How long the button must stay held after a slash ends before he is charged (s).
var charge_after: float
## Where the paw holds the sword while he charges: { "down", "up", "side" } (SwordReach reads it).
var charge_grip: Dictionary

var _attacks: Dictionary = {}


func _init(rules: Dictionary = {}) -> void:
	var combo: Dictionary = _part(rules, "combo")
	combo_from = clampf(float(combo["from"]), 0.0, 1.0)
	combo_after = maxf(float(combo["after"]), 0.0)
	var charge: Dictionary = _part(rules, "charge")
	charge_after = maxf(float(charge["after_slash"]), 0.0)
	charge_grip = charge.get("grip", {}) if typeof(charge.get("grip")) == TYPE_DICTIONARY else {}
	var given: Variant = rules.get("attacks", {})
	for attack: StringName in ATTACKS:
		var entry: Dictionary = (DEFAULTS["attacks"][String(attack)] as Dictionary).duplicate()
		if typeof(given) == TYPE_DICTIONARY and typeof((given as Dictionary).get(String(attack))) == TYPE_DICTIONARY:
			entry.merge(given[String(attack)], true)
		_attacks[attack] = entry


## What `attack` is with a sword of `weapon` stats (CombatRules.weapon_stats()): { "arc"
## (degrees), "reach" (the sword's length from the grip, px: the sword plan's step 2; the
## weapon's own `length` if it names one, N9; where the grip is, and so where the hit is
## centred, is SwordReach's), "damage", "knockback" (px), "time" (s), "cost" (an EnergyRules
## cost), "effort" (what that cost is multiplied by: the weapon's, 1 for a sword), "lunge" (px
## carried), "lunge_share" (of the time spent carried) }.
func stats(attack: StringName, weapon: Dictionary) -> Dictionary:
	var entry: Dictionary = _attacks.get(attack, _attacks[SLASH])
	var sword_knockback: float = float(weapon.get("knockback", 0.0))
	# A weapon that names its own length is that long in every attack (N9); a sword is as long
	# as the attack says.
	var blade: float = float(weapon.get("length", 0.0))
	return {
		"arc": float(entry.get("arc", CombatRules.SWORD_ARC_DEGREES)),
		"reach": blade if blade > 0.0 else float(entry.get("reach", CombatRules.SWORD_LENGTH)),
		"effort": float(weapon.get("effort", 1.0)),
		"damage": int(weapon.get("damage", 1)) + int(entry.get("damage_added", 0)),
		"knockback": float(entry["knockback"]) if entry.has("knockback") else sword_knockback * float(entry.get("knockback_scale", 1.0)),
		"time": float(entry["time"]) if entry.has("time") else float(weapon.get("cooldown", 0.3)),
		"cost": str(entry.get("cost", EnergyRules.SWING)),
		"lunge": float(entry.get("lunge", 0.0)),
		"lunge_share": clampf(float(entry.get("lunge_share", 0.0)), 0.0, 1.0),
	}


## The attack's entry as read (the data over DEFAULTS): its numbers and its "grip".
func entry(attack: StringName) -> Dictionary:
	return _attacks.get(attack, _attacks[SLASH])


## Where the sword is held and what it reaches, from these rules (the sword plan, step 2). A new
## one each call (it holds these rules: kept here, the two would hold each other).
func sword_reach() -> SwordReach:
	return SwordReach.new(self)


## What is wrong with `rules` as attack rules, in words: nothing, if they can be used. `costs`
## is what the energy rules can charge (EnergyRules.COSTS).
static func problems(rules: Dictionary, costs: Array[String] = EnergyRules.COSTS) -> PackedStringArray:
	var out: PackedStringArray = []
	var combo: Variant = rules.get("combo")
	if typeof(combo) != TYPE_DICTIONARY:
		out.append("'combo' must be an object: 'from' (a share of the slash) and 'after' (seconds).")
	else:
		if not _is_number((combo as Dictionary).get("from")) or float(combo["from"]) < 0.0 or float(combo["from"]) > 1.0:
			out.append("'combo' needs 'from', a share of the slash from 0 to 1.")
		if not _is_number((combo as Dictionary).get("after")) or float(combo["after"]) < 0.0:
			out.append("'combo' needs 'after', seconds of 0 or more.")
	var charge: Variant = rules.get("charge")
	if typeof(charge) != TYPE_DICTIONARY or not _is_number((charge as Dictionary).get("after_slash")) or float(charge["after_slash"]) < 0.0:
		out.append("'charge' needs 'after_slash', seconds of 0 or more.")
	if typeof(charge) != TYPE_DICTIONARY or not _grips_fit((charge as Dictionary).get("grip"), false):
		out.append("'charge' needs 'grip': 'down', 'up' and 'side', each a point [x, y] from his feet.")
	var attacks: Variant = rules.get("attacks")
	if typeof(attacks) != TYPE_DICTIONARY:
		out.append("'attacks' must be an object with %s." % ", ".join(ATTACKS))
		return out
	for attack: StringName in ATTACKS:
		var entry: Variant = (attacks as Dictionary).get(String(attack))
		if typeof(entry) != TYPE_DICTIONARY:
			out.append("'attacks' needs '%s'." % attack)
			continue
		var e: Dictionary = entry
		if not _is_number(e.get("arc")) or float(e["arc"]) <= 0.0 or float(e["arc"]) > 360.0:
			out.append("'%s' needs 'arc', degrees above 0 and at most 360." % attack)
		if not _is_number(e.get("reach")) or float(e["reach"]) <= 0.0:
			out.append("'%s' needs 'reach', px above 0." % attack)
		if not _is_number(e.get("damage_added")):
			out.append("'%s' needs 'damage_added', a whole number." % attack)
		if not e.has("knockback") and not e.has("knockback_scale"):
			out.append("'%s' needs 'knockback' (px) or 'knockback_scale' (times the sword's)." % attack)
		for key: String in ["knockback", "knockback_scale", "lunge"]:
			if e.has(key) and (not _is_number(e[key]) or float(e[key]) < 0.0):
				out.append("'%s' '%s' must be a number of 0 or more." % [attack, key])
		if e.has("time") and (not _is_number(e["time"]) or float(e["time"]) <= 0.0):
			out.append("'%s' 'time' must be seconds above 0 (or left out for the sword's own)." % attack)
		if e.has("lunge_share") and (not _is_number(e["lunge_share"]) or float(e["lunge_share"]) < 0.0 or float(e["lunge_share"]) > 1.0):
			out.append("'%s' 'lunge_share' must be a share from 0 to 1." % attack)
		if attack == SPIN:
			var spin: Variant = e.get("grip")
			if typeof(spin) != TYPE_DICTIONARY or not _is_point((spin as Dictionary).get("from")) 					or not _is_number((spin as Dictionary).get("out")) or float(spin["out"]) < 0.0:
				out.append("'spin' needs 'grip': 'from', a point [x, y] from his feet, and 'out', px of 0 or more.")
		elif not _grips_fit(e.get("grip"), true):
			out.append("'%s' needs 'grip': 'down', 'up' and 'side', each a point [x, y] from his feet or a list of them, one a frame." % attack)
		if not costs.has(str(e.get("cost", ""))):
			out.append("'%s' needs 'cost', one of the energy rules' costs (%s)." % [attack, ", ".join(costs)])
	return out


static func _part(rules: Dictionary, key: String) -> Dictionary:
	var out: Dictionary = (DEFAULTS[key] as Dictionary).duplicate()
	var given: Variant = rules.get(key)
	if typeof(given) == TYPE_DICTIONARY:
		out.merge(given, true)
	return out


## Whether `grips` has a point for down, up and the side (or, `frames` allowing, a list of points).
static func _grips_fit(grips: Variant, frames: bool) -> bool:
	if typeof(grips) != TYPE_DICTIONARY:
		return false
	for facing: String in ["down", "up", "side"]:
		var given: Variant = (grips as Dictionary).get(facing)
		if _is_point(given):
			continue
		if not frames or typeof(given) != TYPE_ARRAY or (given as Array).is_empty():
			return false
		for point: Variant in given:
			if not _is_point(point):
				return false
	return true


static func _is_point(value: Variant) -> bool:
	return typeof(value) == TYPE_ARRAY and (value as Array).size() == 2 and _is_number(value[0]) and _is_number(value[1])


static func _is_number(value: Variant) -> bool:
	return typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT
