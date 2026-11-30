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

const SLASH: StringName = &"slash"
const HEAVY: StringName = &"heavy"
const SPIN: StringName = &"spin"
const LUNGE: StringName = &"lunge"
const ATTACKS: Array[StringName] = [SLASH, HEAVY, SPIN, LUNGE]

## The game's own numbers, for anything the data leaves out (a test checks they match the file).
const DEFAULTS: Dictionary = {
	"combo": {"from": 0.6, "after": 0.15},
	"charge": {"after_slash": 0.6},
	"attacks": {
		"slash": {"arc": 120.0, "reach": 28.0, "damage_added": 0, "knockback_scale": 1.0, "cost": "swing"},
		"heavy": {"arc": 60.0, "reach": 30.0, "damage_added": 1, "knockback_scale": 1.5, "time": 0.42, "cost": "heavy"},
		"spin": {"arc": 360.0, "reach": 26.0, "damage_added": 0, "knockback": 48.0, "time": 0.5, "cost": "spin"},
		"lunge": {"arc": 40.0, "reach": 36.0, "damage_added": 1, "knockback": 56.0, "time": 0.38, "cost": "lunge", "lunge": 14.0, "lunge_share": 0.4},
	},
}

## How far through a slash a second press starts to count for a heavy blow (0 to 1).
var combo_from: float
## How long after a slash ends a press still makes a heavy blow (s).
var combo_after: float
## How long the button must stay held after a slash ends before he is charged (s).
var charge_after: float

var _attacks: Dictionary = {}


func _init(rules: Dictionary = {}) -> void:
	var combo: Dictionary = _part(rules, "combo")
	combo_from = clampf(float(combo["from"]), 0.0, 1.0)
	combo_after = maxf(float(combo["after"]), 0.0)
	charge_after = maxf(float(_part(rules, "charge")["after_slash"]), 0.0)
	var given: Variant = rules.get("attacks", {})
	for attack: StringName in ATTACKS:
		var entry: Dictionary = (DEFAULTS["attacks"][String(attack)] as Dictionary).duplicate()
		if typeof(given) == TYPE_DICTIONARY and typeof((given as Dictionary).get(String(attack))) == TYPE_DICTIONARY:
			entry.merge(given[String(attack)], true)
		_attacks[attack] = entry


## What `attack` is with a sword of `weapon` stats (CombatRules.weapon_stats()): { "arc"
## (degrees), "reach" (px from his feet), "damage", "knockback" (px), "time" (s), "cost" (an
## EnergyRules cost), "lunge" (px carried), "lunge_share" (of the time spent carried) }.
func stats(attack: StringName, weapon: Dictionary) -> Dictionary:
	var entry: Dictionary = _attacks.get(attack, _attacks[SLASH])
	var sword_knockback: float = float(weapon.get("knockback", 0.0))
	return {
		"arc": float(entry.get("arc", CombatRules.SWORD_ARC_DEGREES)),
		"reach": float(entry.get("reach", CombatRules.SWORD_REACH)),
		"damage": int(weapon.get("damage", 1)) + int(entry.get("damage_added", 0)),
		"knockback": float(entry["knockback"]) if entry.has("knockback") else sword_knockback * float(entry.get("knockback_scale", 1.0)),
		"time": float(entry["time"]) if entry.has("time") else float(weapon.get("cooldown", 0.3)),
		"cost": str(entry.get("cost", EnergyRules.SWING)),
		"lunge": float(entry.get("lunge", 0.0)),
		"lunge_share": clampf(float(entry.get("lunge_share", 0.0)), 0.0, 1.0),
	}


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
		if not costs.has(str(e.get("cost", ""))):
			out.append("'%s' needs 'cost', one of the energy rules' costs (%s)." % [attack, ", ".join(costs)])
	return out


static func _part(rules: Dictionary, key: String) -> Dictionary:
	var out: Dictionary = (DEFAULTS[key] as Dictionary).duplicate()
	var given: Variant = rules.get(key)
	if typeof(given) == TYPE_DICTIONARY:
		out.merge(given, true)
	return out


static func _is_number(value: Variant) -> bool:
	return typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT
