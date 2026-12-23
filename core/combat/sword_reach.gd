class_name SwordReach
extends RefCounted
## The sword's reach is the drawn blade (the sword plan, step 2, 2026-12-01; the user's D4 to D6).
## Pure: where the paw holds the sword in each attack, facing and body frame (attacks.json's
## `grip`, measured from the hero's frames, in px from his feet, the side facing left), where the
## point is at an angle, and whether a target's circle is hit. Both the Sword (the HitBox) and its
## picture (SwordSprite) read it, so what is drawn and what hits come from one source.
##
## - A slash, a heavy blow or a lunge hits a slice of a circle centred on its STRIKE frame's grip
##   (the middle picture: the slash, the blow, the thrust), as long as the sword from grip to
##   point (the attack's `reach`: 20, the picture's SwordArt.LENGTH), across the attack's arc, for
##   the whole stroke (D7, as before). The picture is drawn from each frame's own grip, so in the
##   strike frame its point lies on the slice's edge.
## - The spin turns round `from` (the middle of him, at his belt) with the paw `out` px along the
##   blade: its grip at an angle is `from` + `out` that way, and it hits the circle round `from`
##   of `out` + the sword's length.
## - Facing right, the side's grips are mirrored. The wall check is not here: a blow is still
##   stopped by what stands between his feet and the target (CombatRules.clear_between).

const DOWN: StringName = &"down"
const UP: StringName = &"up"
const SIDE: StringName = &"side"
const FACINGS: Array[StringName] = [DOWN, UP, SIDE]
## Which of an attack's body frames is its strike (AttackRules' attacks have three: the wind-up
## or raise, the strike, the follow-through).
const STRIKE: int = 1

var _rules: AttackRules


func _init(rules: AttackRules = null) -> void:
	_rules = rules if rules != null else AttackRules.new()


## Which of the grips' rows a facing reads: down, up, or the side (left or right).
static func facing_key(facing: Vector2) -> StringName:
	if absf(facing.x) > absf(facing.y):
		return SIDE
	return UP if facing.y < 0.0 else DOWN


## The paw holding the sword in `attack`'s body frame `step` (0, 1 or 2; STRIKE by default),
## facing `facing`, from his feet. The spin's is the middle it turns round (blade_grip() gives
## the paw at an angle).
func grip(attack: StringName, facing: Vector2, step: int = STRIKE) -> Vector2:
	if attack == AttackRules.SPIN:
		return spin_centre()
	var rows: Dictionary = _rules.entry(attack).get("grip", {})
	var given: Variant = rows.get(String(facing_key(facing)), [0, 0])
	var point: Vector2 = Vector2.ZERO
	if typeof(given) == TYPE_ARRAY and not (given as Array).is_empty() and typeof((given as Array)[0]) == TYPE_ARRAY:
		var frames: Array = given
		point = _point(frames[clampi(step, 0, frames.size() - 1)])
	else:
		point = _point(given)
	return _mirrored(point, facing)


## Where the paw is with the blade pointing at `angle` (radians): the frame's grip, or for the
## spin the paw `out` along the blade from the middle of him.
func blade_grip(attack: StringName, facing: Vector2, step: int, angle: float) -> Vector2:
	if attack == AttackRules.SPIN:
		return spin_centre() + Vector2.RIGHT.rotated(angle) * spin_out()
	return grip(attack, facing, step)


## The paw while he charges a spin (the blade held low and back), facing `facing`.
func charge_grip(facing: Vector2) -> Vector2:
	var rows: Dictionary = _rules.charge_grip
	return _mirrored(_point(rows.get(String(facing_key(facing)), [0, 0])), facing)


## The middle of him the spin turns round, from his feet.
func spin_centre() -> Vector2:
	return _point(_rules.entry(AttackRules.SPIN).get("grip", {}).get("from", [0, 0]))


## How far out along the blade the paw is in the spin (px from spin_centre()).
func spin_out() -> float:
	return float(_rules.entry(AttackRules.SPIN).get("grip", {}).get("out", 0.0))


## The sword's length from grip to point in `attack` (its `reach`), or `blade` if the weapon
## names a length of its own (above 0: the wasteland pivot's scavenged blades, N9).
func length(attack: StringName, blade: float = 0.0) -> float:
	return blade if blade > 0.0 else float(_rules.entry(attack).get("reach", CombatRules.SWORD_LENGTH))


## The attack's arc, in degrees.
func arc(attack: StringName) -> float:
	return float(_rules.entry(attack).get("arc", CombatRules.SWORD_ARC_DEGREES))


## Where the hit's slice is centred, from his feet: the strike frame's grip, or the spin's middle.
func centre(attack: StringName, facing: Vector2) -> Vector2:
	return spin_centre() if attack == AttackRules.SPIN else grip(attack, facing, STRIKE)


## The hit's radius from centre(): the sword's length (`blade`, if the weapon names its own),
## and for the spin the paw's way out too.
func radius(attack: StringName, blade: float = 0.0) -> float:
	return length(attack, blade) + (spin_out() if attack == AttackRules.SPIN else 0.0)


## Where the point is with the blade at `angle` (radians) in body frame `step`.
func tip(attack: StringName, facing: Vector2, angle: float, step: int = STRIKE, blade: float = 0.0) -> Vector2:
	return blade_grip(attack, facing, step, angle) + Vector2.RIGHT.rotated(angle) * length(attack, blade)


## Whether a target circle at `target` (from his feet) of `target_radius` is touched by the
## attack's slice, facing `facing`, with a blade of `blade` px (0: the attack's own reach).
func hits(attack: StringName, facing: Vector2, target: Vector2, target_radius: float, blade: float = 0.0) -> bool:
	return CombatRules.in_arc(centre(attack, facing), facing.normalized(), deg_to_rad(arc(attack)), radius(attack, blade), target, target_radius)


static func _mirrored(point: Vector2, facing: Vector2) -> Vector2:
	return Vector2(-point.x, point.y) if facing_key(facing) == SIDE and facing.x > 0.0 else point


static func _point(value: Variant) -> Vector2:
	if typeof(value) == TYPE_ARRAY and (value as Array).size() >= 2:
		return Vector2(float(value[0]), float(value[1]))
	return Vector2.ZERO
