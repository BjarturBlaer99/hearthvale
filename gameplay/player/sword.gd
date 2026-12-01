class_name Sword
extends HitBox
## The hero's sword: an arc-shaped HitBox in front of the hero, switched on for one swing.
## Its damage and knockback come from the weapon's data, and its arc and reach from the attack
## (AttackRules: the slash, the heavy blow, the spin, the lunge; attacks-shield-bow plan, step
## A). Says where the blade is (blade_pose()): the slash sweeping across the arc, the heavy
## blow brought down from over his head, the spin a full circle, the lunge straight out; and,
## while he charges a spin, the blade held back. The blade itself is a picture since the sword
## plan's step 1 (2026-12-01): SwordSprite shows it there (SwordArt, the weapon's own picture).
## This node draws in code only what goes with it: the faint trail, the sweep at the reach, and
## the glint at the point once he is charged.

## Blade colours by the weapon's picture; anything else swings WOOD. (The blade is SwordArt's
## picture since the sword plan's step 1: the colour is kept for whoever asks which sword.)
const BLADES: Dictionary = {&"sword": Color(0.84, 0.66, 0.42), &"iron_sword": Color(0.86, 0.88, 0.92)}
const WOOD: Color = Color(0.84, 0.66, 0.42)
const TRAIL: Color = Color(1.0, 1.0, 1.0, 0.35)
## Where the hand is, relative to the hero's feet: at his belt and hands (PixelLab art plan,
## phase A: the wanderer's hands are four rows above his soles; it was -6 on the pack's hero,
## -11 on the tall one). Only the drawing uses it; the arc that hits is measured from his feet,
## as it always was.
const HAND: Vector2 = Vector2(0.0, -8.0)
## The drawn blade grows with the reach (13 px at the old 20, 18 at 28), so a longer reach shows.
const BLADE_LENGTH: float = CombatRules.SWORD_REACH * 0.65
## The blade's length is this share of the attack's reach.
const BLADE_SHARE: float = 0.65
## The heavy blow: the blade is up over his head until this far through, then comes down.
const HEAVY_RAISED_UNTIL: float = 0.35
## The lunge: the blade is drawn back until this far through, then thrust out.
const LUNGE_BACK_UNTIL: float = 0.15
## The glint on a charged blade.
const GLINT: Color = Color(1.0, 1.0, 0.86)
## How faint the sweep at the reach is: the ground the swing covers, drawn round his feet.
const SWEEP: Color = Color(1.0, 1.0, 1.0, 0.22)

## How far through the swing, 0 to 1 (the hero's controller sets it every frame).
var progress: float = 0.0
## Which attack is being swung (AttackRules).
var attack: StringName = AttackRules.SLASH
## Whether he is charging a spin (the blade held back), and whether he is charged.
var charging: bool = false
var charged: bool = false
## The colour of the blade being swung.
var blade: Color = WOOD
## The weapon's picture (ItemIcons): which of SwordArt's swords is drawn.
var picture: StringName = &"sword"
## The area's ground (the hero's controller sets it): a blow stops at a wall or a closed door,
## as an arrow does. Without it (a bare test) nothing stands in the way.
var terrain: TerrainQuery


func _init() -> void:
	team = &"hero"
	kind = &"sword"
	radius = CombatRules.SWORD_REACH
	arc_degrees = CombatRules.SWORD_ARC_DEGREES
	once_per_activation = true
	active = false


## Starts a swing toward `direction` with the weapon's stats (or an attack's, AttackRules.stats():
## its "arc" and "reach" too); `picture` is the weapon's picture (ItemIcons), which decides the
## blade's colour, and `kind` is which attack it is.
func swing(direction: Vector2, stats: Dictionary, picture: StringName = &"sword", kind: StringName = AttackRules.SLASH) -> void:
	blade = BLADES.get(picture, WOOD)
	self.picture = picture
	damage = int(stats.get("damage", 1))
	knockback = float(stats.get("knockback", 0.0))
	radius = float(stats.get("reach", CombatRules.SWORD_REACH))
	arc_degrees = float(stats.get("arc", CombatRules.SWORD_ARC_DEGREES))
	attack = kind
	charging = false
	charged = false
	progress = 0.0
	activate(direction)
	queue_redraw()


## Shows the blade held back while he charges a spin toward `direction`, with a glint once
## `is_charged`. It hits nothing.
func show_charge(direction: Vector2, picture: StringName, is_charged: bool) -> void:
	blade = BLADES.get(picture, WOOD)
	self.picture = picture
	facing = direction
	charging = true
	charged = is_charged
	queue_redraw()


func end_charge() -> void:
	charging = false
	charged = false
	queue_redraw()


## In the arc, and nothing between his feet and the target that stops a blow: a wall, a closed
## door, or higher ground (TerrainQuery.stops_blow; 2026-11-25).
func touches(hurt_box: HurtBox) -> bool:
	if not super(hurt_box):
		return false
	if terrain == null:
		return true
	# Measured in the area's own cells: from his feet to the target, whatever the area's offset.
	var feet: Vector2 = (get_parent() as Node2D).position if get_parent() is Node2D else global_position
	var target: Vector2 = feet + (hurt_box.global_position - global_position)
	var level: int = terrain.standing_level(GridBody.cell_of(feet))
	return CombatRules.clear_between(feet, target, func(cell: Vector2i) -> bool: return terrain.stops_blow(cell, level))


func end_swing() -> void:
	deactivate()
	queue_redraw()


func _draw() -> void:
	if charging and not active:
		_draw_charge()
		return
	if not active:
		return
	match attack:
		AttackRules.HEAVY:
			_draw_heavy()
		AttackRules.SPIN:
			_draw_spin()
		AttackRules.LUNGE:
			_draw_lunge()
		_:
			_draw_slash()


## Whether the blade points up, away from the viewer, so it is drawn behind the hero: a swing
## facing up, the spin as it passes over his back, and the blade held back while he charges
## facing down.
func points_up() -> bool:
	if charging and not active:
		return facing.y > 0.0
	if active and attack == AttackRules.SPIN:
		return Vector2.RIGHT.rotated(facing.angle() + TAU * progress).y < -0.3
	if active and attack == AttackRules.HEAVY and progress < HEAVY_RAISED_UNTIL:
		# Raised over his head: behind it, unless he faces aside.
		return not is_zero_approx(facing.y)
	return facing.y < 0.0


## The length of the blade being swung (a longer reach shows).
func blade_length() -> float:
	return radius * BLADE_SHARE


## Where the blade is drawn now: `root` (its grip, from his feet), `along` (the way it points)
## and `length` (as the code drew it until the sword plan's step 1: the trail's measure), or
## empty when no blade is out. SwordSprite lays the picture's grip on `root`.
func blade_pose() -> Dictionary:
	if charging and not active:
		return {"root": HAND, "along": (-facing + facing.orthogonal() * 0.6).normalized(), "length": BLADE_LENGTH * 0.85}
	if not active:
		return {}
	var length: float = blade_length()
	match attack:
		AttackRules.HEAVY:
			var over: Vector2 = HAND + Vector2(0.0, -6.0)
			var raised: Vector2 = (Vector2.UP * 2.0 - facing).normalized()
			if progress < HEAVY_RAISED_UNTIL:
				# Raised: pointing up and a little back.
				return {"root": over, "along": raised, "length": length * 0.7}
			var t: float = clampf((progress - HEAVY_RAISED_UNTIL) / 0.25, 0.0, 1.0)
			return {"root": over.lerp(HAND, t), "along": raised.lerp(facing, t).normalized(), "length": length * lerpf(0.7, 1.0, t)}
		AttackRules.SPIN:
			return {"root": HAND, "along": Vector2.RIGHT.rotated(facing.angle() + TAU * progress), "length": length}
		AttackRules.LUNGE:
			var back: bool = progress < LUNGE_BACK_UNTIL
			return {"root": HAND - facing * (4.0 if back else 0.0), "along": facing, "length": length * (0.55 if back else 1.0)}
		_:
			var half: float = deg_to_rad(arc_degrees) / 2.0
			return {"root": HAND, "along": Vector2.RIGHT.rotated(facing.angle() - half + 2.0 * half * progress), "length": length}


func _draw_slash() -> void:
	var length: float = blade_length()
	var half: float = deg_to_rad(arc_degrees) / 2.0
	var start: float = facing.angle() - half
	var angle: float = start + 2.0 * half * progress
	if angle - start > 0.05:
		draw_arc(HAND, length - 2.0, start, angle, 12, TRAIL, 3.0)
		# The ground the blow covers: a faint sweep at the reach, round his feet.
		draw_arc(Vector2.ZERO, radius - 1.0, start, angle, 16, SWEEP, 2.0)


## Up over his head, then brought down before him across its narrow arc: its trail once it comes
## down.
func _draw_heavy() -> void:
	if progress < HEAVY_RAISED_UNTIL:
		return
	var pose: Dictionary = blade_pose()
	var t: float = clampf((progress - HEAVY_RAISED_UNTIL) / 0.25, 0.0, 1.0)
	var half: float = deg_to_rad(arc_degrees) / 2.0
	var root: Vector2 = pose["root"]
	draw_line(root, root + (pose["along"] as Vector2) * blade_length(), TRAIL, 4.0)
	draw_arc(Vector2.ZERO, radius - 1.0, facing.angle() - half, facing.angle() + half, 10, SWEEP, 2.0 + 2.0 * t)


## Round him once, from the way he faces: its trail.
func _draw_spin() -> void:
	var length: float = blade_length()
	var start: float = facing.angle()
	var angle: float = start + TAU * progress
	if angle - start > 0.05:
		var trail_from: float = maxf(start, angle - PI)
		draw_arc(HAND, length - 2.0, trail_from, angle, 16, TRAIL, 3.0)
		draw_arc(Vector2.ZERO, radius - 1.0, start, angle, 24, SWEEP, 2.0)


## Drawn back, then thrust straight out along the way he faces: the lines of its thrust.
func _draw_lunge() -> void:
	if progress < LUNGE_BACK_UNTIL:
		return
	var across: Vector2 = facing.orthogonal() * 2.0
	for side: float in [-1.0, 1.0]:
		draw_line(HAND + across * side, HAND + across * side + facing * blade_length() * 0.8, TRAIL, 1.0)


## Held low and back at his side (the picture): a glint at the picture's point once he is
## charged.
func _draw_charge() -> void:
	if not charged:
		return
	var along: Vector2 = blade_pose()["along"]
	var tip: Vector2 = HAND + Vector2.RIGHT.rotated(SwordArt.angle_of(SwordArt.angle_index(along.angle()))) * SwordArt.LENGTH
	draw_line(tip + Vector2(-2.5, 0.0), tip + Vector2(2.5, 0.0), GLINT, 1.0)
	draw_line(tip + Vector2(0.0, -2.5), tip + Vector2(0.0, 2.5), GLINT, 1.0)
	draw_circle(tip, 1.0, GLINT)
