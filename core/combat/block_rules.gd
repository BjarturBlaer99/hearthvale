class_name BlockRules
extends RefCounted
## The shield's block (attacks-shield-bow plan, step C; the user's "Stand, stop it", 2026-11-29),
## read from data (data/rules/shield.json). Pure: whether a blow is blocked and what is left of
## it. While he holds the block, a blow whose source is inside the `arc` he faces (measured from
## his feet, as the sword's is) costs him no hearts and no energy drained; it pushes him only
## `push_kept` as far, and for `guard` seconds no other blow lands. What a blocked blow costs in
## energy is the energy rules' `block`.

const DEFAULTS: Dictionary = {"arc": 120.0, "push_kept": 0.25, "guard": 0.3}

## Degrees, centred on the way he faces.
var arc: float
## The share of a blocked blow's push he still feels.
var push_kept: float
## Seconds after a blocked blow in which no blow lands.
var guard: float


func _init(rules: Dictionary = {}) -> void:
	arc = clampf(float(rules.get("arc", DEFAULTS["arc"])), 0.0, 360.0)
	push_kept = clampf(float(rules.get("push_kept", DEFAULTS["push_kept"])), 0.0, 1.0)
	guard = maxf(float(rules.get("guard", DEFAULTS["guard"])), 0.0)


## Whether a blow from `offset` (its source less his feet) is blocked by a shield held facing
## `facing`. A blow from right where he stands is in front of him, as the sword's arc counts it.
func blocks(offset: Vector2, facing: Vector2) -> bool:
	return CombatRules.in_arc(Vector2.ZERO, facing, deg_to_rad(arc), INF, offset, 0.0)


## The push he still feels from a blocked blow that would have pushed him `push`.
func kept_push(push: Vector2) -> Vector2:
	return push * push_kept


## What is wrong with `rules` as the shield's rules, in words: nothing, if they can be used.
static func problems(rules: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	if not _is_number(rules.get("arc")) or float(rules["arc"]) <= 0.0 or float(rules["arc"]) > 360.0:
		out.append("'arc' must be degrees above 0 and at most 360.")
	if not _is_number(rules.get("push_kept")) or float(rules["push_kept"]) < 0.0 or float(rules["push_kept"]) > 1.0:
		out.append("'push_kept' must be a share from 0 to 1.")
	if not _is_number(rules.get("guard")) or float(rules["guard"]) < 0.0:
		out.append("'guard' must be seconds of 0 or more.")
	return out


static func _is_number(value: Variant) -> bool:
	return typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT
