class_name PlayerController
extends CharacterBody2D
## The hero in an area: reads input, steps the grid-checked PlayerMotor, swings the sword and
## takes hits, and draws the sprite (docs/TECH_DESIGN.md §4). Position comes from the motor,
## not from physics. The HurtBox child is where the hero can be hit; the Sword child is the
## swing's HitBox. PlayerAnimator picks the sprite's frame: walking, blinking, swinging the
## sword, working with a tool (work(): the tool in his hands is the HeldTool child), holding up
## an item just taken (hold_up), or fallen.

const HOP_TIME: float = 0.22
const HOP_HEIGHT: float = 4.0
## How long the knees stay bent after landing from a hop.
const LAND_TIME: float = 0.12
## Invincibility blinks: visible for half of each period.
const BLINK_PERIOD: float = 0.12
const HURT_TINT: Color = Color(1.0, 0.55, 0.55)
## Seconds between puffs of dust while sprinting.
const DUST_EVERY: float = 0.16
## How long an item just taken is held overhead (moving or swinging ends it sooner).
const HOLD_TIME: float = 1.1
## Where a held item's picture is drawn, from the hero's feet: resting on the top of his hold
## pose (his raised paws and ears: the tabby cat since 2026-11-29, was -37).
const HOLD_OFFSET: Vector2 = Vector2(-8.0, -38.0)
## Work by hand (tool polish, D7): how long he reaches before him, and how long he then holds up
## what he took (a crop, an egg). Moving ends either at once.
const REACH_TIME: float = 0.15
const HAND_UP_TIME: float = 0.6
## How long the shield is shown jolted after a blow stopped on it (attacks-shield-bow plan,
## step C). For show only.
const BLOCK_HIT_TIME: float = 0.2

var motor: PlayerMotor
## Whether input moves the hero (off while talking, going through a door, or down).
var controls_enabled: bool = true
## The way a held key is not obeyed, until it is let go (`ArrivalHold`): the area sets it as he
## comes through a door, to the way back through it. Zero: every key is obeyed.
var held_back: Vector2 = Vector2.ZERO

var _animator: PlayerAnimator = PlayerAnimator.new()
## Which of the sword's attacks the button makes (the combo, the charge).
var _attacks: AttackInput = AttackInput.new()
var _last_position: Vector2 = Vector2.ZERO
var _hop_left: float = 0.0
var _land_left: float = 0.0
var _attack_was_held: bool = false
var _shake_left: float = 0.0
var _shake_time: float = 0.0
var _shake_strength: float = 0.0
var _dust_left: float = 0.0
var _hold_left: float = 0.0
var _reach_left: float = 0.0
var _hold_icon: StringName = &""
var _falling: bool = false
var _fall_left: float = 0.0
var _fall_time: float = 1.0
var _lying: bool = false
## The stroke of work under way (ToolStroke's kind; "" for a swing or none) and its item.
var _work_stroke: StringName = &""
var _work_item: StringName = &""
## Made in _ready(), so a hero who is never put in a scene leaves nothing behind.
var _held: HeldTool
## The sword's picture in his paw (the sword plan, step 1), beside the Sword HitBox.
var _sword_sprite: SwordSprite
## A scavenged bow's picture over his own bow while he shoots with it (N9), on his sprite.
var _bow: BowOverlay
## The ranged weapon the shot under way is made with (the area sets it as the shot starts).
var shot_with: StringName = &""
## Seconds left of the shield shown jolted.
var _block_hit_left: float = 0.0
## Tells the engine's physics interpolation when the motor was put somewhere (arriving, a
## respawn, a pit), so he and the camera are drawn there at once (the polish plan's step C).
var _jumps: JumpWatch = JumpWatch.new()

@onready var hurt_box: HurtBox = $HurtBox
@onready var sword: Sword = $Sword
@onready var _sprite: Sprite2D = $Sprite
@onready var _shadow: Node2D = $Shadow
@onready var _camera: Camera2D = $Camera2D


func _ready() -> void:
	_held = HeldTool.new()
	add_child(_held)
	_sword_sprite = SwordSprite.new()
	add_child(_sword_sprite)
	_bow = BowOverlay.new()
	_sprite.add_child(_bow)
	hurt_box.hit_taken.connect(_on_hit_taken)
	EventBus.shake.connect(shake)


## Called by the area once its terrain is known.
func setup(terrain: TerrainQuery, start_cell: Vector2i, bounds: Rect2i) -> void:
	motor = PlayerMotor.new(terrain)
	_attacks = AttackInput.new(GameState.attack_rules())
	sword.terrain = terrain
	motor.place(start_cell)
	motor.dropped.connect(_on_dropped)
	set_camera_bounds(bounds)
	_last_position = motor.position
	sync_from_motor()


## Turns the hero to face `direction` without moving (arriving through a door).
func face(direction: Vector2) -> void:
	motor.facing = direction
	sync_from_motor()


## Which way the hero faces, as the sprite shows it: one of the four neighbour offsets.
func facing_direction() -> Vector2i:
	match _animator.facing:
		PlayerAnimator.Facing.UP:
			return Vector2i.UP
		PlayerAnimator.Facing.SIDE:
			return Vector2i.RIGHT if _animator.flip_h else Vector2i.LEFT
	return Vector2i.DOWN


## The cell in front of the hero: who they talk to.
func front_cell() -> Vector2i:
	return motor.cell + facing_direction()


## The way the hero is pushing: the held direction when it's straight (not diagonal), they're
## on foot and facing it; zero otherwise.
func pushing_toward() -> Vector2i:
	if motor == null or motor.state_name != PlayerMotor.GROUND:
		return Vector2i.ZERO
	var held: Vector2i = Vector2i(roundi(motor.held.x), roundi(motor.held.y))
	if absi(held.x) + absi(held.y) != 1 or held != facing_direction():
		return Vector2i.ZERO
	return held


## The strongest sword the hero holds (an item entry from data), or empty: the sword's slot.
static func best_sword() -> Dictionary:
	return CombatRules.best_melee_weapon(GameState.inventory, DataRegistry.entries(&"items"))


## The blade he swings now (N9): the melee weapon in hand, if one is (a scavenged blade chosen on
## the item bar), else his best sword, else the strongest blade he carries. Empty with none.
static func blade() -> Dictionary:
	return CombatRules.blade_in_hand(GameState.inventory, DataRegistry.entries(&"items"), GameState.equipped)


## The sword's button is pressed (Space, or the left click with the sword in hand): one of the
## sword's attacks with the blade he swings now (blade(): a scavenged blade in hand, else his
## best sword), the way he faces (AttackInput chooses: a
## slash; a heavy blow pressed again as a slash follows through or just after; a lunge while
## sprinting; the spin comes of holding, in _physics_process). Needs a sword and free hands.
## Returns whether an attack started, or a heavy blow now waits for the slash to end.
func swing() -> bool:
	if not controls_enabled or motor == null:
		return false
	if blade().is_empty():
		return false
	var progress: float = (motor.state as PlayerAttackState).progress() if motor.is_attacking() else 0.0
	var running: bool = motor.sprinting and motor.held != Vector2.ZERO
	var choice: StringName = _attacks.press(_stroke_now(), progress, running, _attack_button_held())
	if choice == AttackInput.QUEUED:
		return true
	if choice == &"":
		return false
	return _start_attack(choice)


## Starts `attack` (AttackRules) with the blade he swings now: its time (longer when tired), its
## energy, and the blade's arc and reach. Returns whether it started.
func _start_attack(attack: StringName) -> bool:
	var weapon: Dictionary = blade()
	if weapon.is_empty():
		return false
	var stats: Dictionary = GameState.attack_rules().stats(attack, CombatRules.weapon_stats(weapon))
	var direction: Vector2i = facing_direction()
	# Tired, he is slower to be ready again; and every attack costs a little energy.
	var energy: EnergyRules = GameState.energy_rules()
	var time: float = float(stats["time"]) * energy.cooldown_factor(GameState.energy)
	if not motor.attack(direction, time, -1.0, attack, float(stats["lunge"]), float(stats["lunge_share"])):
		return false
	_work_stroke = &""
	# A heavy blade is more work to swing: the weapon's `effort` times the attack's cost (N9).
	GameState.spend_energy(GameState.energy_cost(str(stats["cost"])) * float(stats.get("effort", 1.0)))
	sword.swing(Vector2(direction), stats, ItemIcons.name_for(StringName(str(weapon.get("id", "")))), attack)
	EventBus.sound.emit(&"sword")
	sync_from_motor()
	return true


## Which of the sword's attacks is under way, or "" if none (attacks-shield-bow plan, step A).
func attack_kind() -> StringName:
	return motor.attack_kind() if motor != null and _work_stroke == &"" else &""


## Whether he is charging a spin, and whether he is charged enough to let it go.
func is_charging() -> bool:
	return motor != null and motor.is_charging()


func is_charged() -> bool:
	return is_charging() and _attacks.is_charged()


## What the hero is doing, as AttackInput sees it.
func _stroke_now() -> StringName:
	if motor.state_name == PlayerMotor.GROUND:
		return &""
	if motor.is_charging():
		return AttackInput.CHARGE
	if motor.is_attacking() and _work_stroke == &"" and motor.attack_kind() != &"":
		return motor.attack_kind()
	return AttackInput.BUSY


## Whether a button that swings the sword is down: Space, or the left click.
func _attack_button_held() -> bool:
	return Input.is_action_pressed(&"attack") or Input.is_action_pressed(&"use_hand")


## Lets AttackInput follow the button after the motor has stepped: the heavy blow waiting for a
## slash to end, a charge begun, a spin let go, or a charge let go too soon.
func _follow_attacks(delta: float) -> void:
	if not controls_enabled:
		if motor.is_charging():
			motor.end_charge()
		_attacks.reset()
		return
	var action: StringName = _attacks.step(delta, _stroke_now(), _attack_button_held())
	match action:
		AttackInput.CHARGE:
			if blade().is_empty() or not motor.charge():
				_attacks.reset()
		AttackInput.CANCEL:
			motor.end_charge()
		AttackRules.HEAVY, AttackRules.SPIN:
			if not _start_attack(action):
				motor.end_charge()


## Shows the stroke the motor has just begun as work of `kind` (a ToolStroke kind) with
## `item_id` in his hands, in place of a swing: the area calls it once the motor's attack has
## started. For show only: how long it lasts is the motor's.
func work(item_id: StringName, kind: StringName) -> void:
	if motor == null or not motor.is_attacking():
		return
	_work_item = item_id
	_work_stroke = kind
	sync_from_motor()


## The kind of stroke of work under way (ToolStroke), or "" (a swing, or none).
func work_stroke() -> StringName:
	return _work_stroke


## The tool in his hands (shown only while he works).
func held_tool() -> HeldTool:
	return _held


## The sword's picture in his paw (shown while he swings or charges).
func sword_sprite() -> SwordSprite:
	return _sword_sprite


## A scavenged bow's picture over him (shown while he shoots with one that has a picture: N9).
func bow_overlay() -> BowOverlay:
	return _bow


## Moves the node to the motor's position and redraws (after anything outside the
## physics step moves the hero). If the motor was placed since (place()), he and the camera
## are drawn there at once, not slid there across a physics step.
func sync_from_motor() -> void:
	_jumps.follow(self, motor)
	_update_sword()
	_update_visuals()


## How many times he has been drawn at once where he was put (for tests).
func interpolation_resets() -> int:
	return _jumps.resets


func _physics_process(delta: float) -> void:
	if motor == null:
		return
	# Swing on the press, not while held (tracked here so Input.action_press drives it in tests).
	var attack_held: bool = Input.is_action_pressed(&"attack")
	if attack_held and not _attack_was_held and controls_enabled:
		swing()
	_attack_was_held = attack_held
	var keys: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var input: Vector2 = ArrivalHold.allowed(keys, held_back) if controls_enabled else Vector2.ZERO
	held_back = ArrivalHold.after(keys, held_back)
	# The energy rules (GDD §5): sprint needs energy and spends it while he runs; tired, he is
	# slower.
	var energy: EnergyRules = GameState.energy_rules()
	motor.sprinting = controls_enabled and Input.is_action_pressed(&"sprint") and energy.can_sprint(GameState.energy)
	motor.speed_scale = energy.move_factor(GameState.energy)
	_follow_block()
	var before: Vector2 = motor.position
	motor.step(input, delta)
	_follow_attacks(delta)
	_block_hit_left = maxf(0.0, _block_hit_left - delta)
	if motor.sprinting and motor.position != before and motor.state_name == PlayerMotor.GROUND:
		# Thirsty, a run costs more, as all work does (the wasteland pivot, N4).
		GameState.spend_energy(energy.cost(EnergyRules.SPRINT) * GameState.thirst_factor() * delta)
	_kick_up_dust(motor.position != before, delta)
	var was_in_the_air: bool = _hop_left > 0.0
	_hop_left = maxf(0.0, _hop_left - delta)
	# Coming down from a ledge hop, the knees bend for a moment.
	_land_left = LAND_TIME if was_in_the_air and _hop_left <= 0.0 else maxf(0.0, _land_left - delta)
	_animator.tick(delta)
	_fall_left = maxf(0.0, _fall_left - delta)
	if _reach_left > 0.0:
		_reach_left = maxf(0.0, _reach_left - delta)
		if _reach_left <= 0.0:
			# The reach is over: what he took is up in his hands now.
			queue_redraw()
	if _hold_left > 0.0:
		_hold_left -= delta
		if _hold_left <= 0.0:
			_end_hold()
	sync_from_motor()


## Shows the hero holding picture `icon` (ItemIcons) overhead for a moment: an item just taken.
## For show only: moving or swinging ends it.
func hold_up(icon: StringName) -> void:
	_hold_icon = icon
	_hold_left = HOLD_TIME
	_reach_left = 0.0
	queue_redraw()
	if motor != null:
		sync_from_motor()


## He reaches down before him for a moment (tool polish, D7: a crop cleared, an animal petted,
## hay put in the silo). For show only: he is free to move, and moving ends it.
func reach() -> void:
	_end_hold()
	_reach_left = REACH_TIME
	if motor != null:
		sync_from_motor()


## He reaches before him, then holds `icon` (ItemIcons) up over his head for HAND_UP_TIME: what
## his hands just took (a crop, an egg, wool). For show only: moving ends it.
func hand_up(icon: StringName) -> void:
	_hold_icon = icon
	_reach_left = REACH_TIME
	_hold_left = REACH_TIME + HAND_UP_TIME
	queue_redraw()
	if motor != null:
		sync_from_motor()


func is_reaching() -> bool:
	return _reach_left > 0.0


## The hero drops out of sight (into a pit) over `seconds`, and stays gone until end_fall().
## For show only: the area takes the heart and puts the hero back.
func fall_in(seconds: float) -> void:
	_falling = true
	_fall_time = maxf(seconds, 0.01)
	_fall_left = _fall_time
	_end_hold()


func end_fall() -> void:
	_falling = false
	if motor != null:
		sync_from_motor()


func is_falling() -> bool:
	return _falling


func is_holding_up() -> bool:
	return _hold_left > 0.0


## The frame the sprite shows (for tests, and for the hero's reflection): its region of the
## sheet, the sheet itself, and whether it is drawn the other way round.
func shown_region() -> Rect2:
	return _sprite.region_rect


func sheet() -> Texture2D:
	return _sprite.texture


func shown_flipped() -> bool:
	return _sprite.flip_h


## The hero drops where he stands, out of energy (the fallen picture; for show). He doesn't
## get up here: the area takes him home.
func lie_down() -> void:
	_lying = true
	if motor != null:
		sync_from_motor()


func is_lying() -> bool:
	return _lying


func _end_hold() -> void:
	_hold_left = 0.0
	queue_redraw()


func _draw() -> void:
	if _hold_left > 0.0 and _reach_left <= 0.0:
		ItemIcons.draw(self, _hold_icon, HOLD_OFFSET)


## The shield (attacks-shield-bow plan, step C): held up while the block key is down, he carries
## a shield, he is free to act and on his feet; lowered when the key is let go.
func _follow_block() -> void:
	var held: bool = controls_enabled and Input.is_action_pressed(&"block") and GameState.has_shield()
	if held and motor.state_name == PlayerMotor.GROUND:
		motor.block()
	elif not held and motor.is_blocking():
		motor.end_block()


## Whether he holds the shield up.
func is_blocking() -> bool:
	return motor != null and motor.is_blocking()


## Whether the shield is shown jolted by a blow just stopped on it.
func is_block_jolted() -> bool:
	return _block_hit_left > 0.0


## A HitBox of the other team touched the hero: knockback and invincibility from the motor,
## and the damage off the hearts, unless the hero can't be hurt right now. A blow from the front
## while he holds the shield up is stopped on it (BlockRules): no hearts, no energy drained, a
## little of its push, and the energy rules' `block`.
func _on_hit_taken(hit: Hit) -> void:
	if motor == null or motor.guard_left > 0.0:
		return
	if motor.is_blocking() and GameState.block_rules().blocks(hit.source - global_position, Vector2(facing_direction())):
		if motor.take_blocked(GameState.block_rules().kept_push(hit.push), GameState.block_rules().guard):
			GameState.spend_energy(GameState.energy_cost(EnergyRules.BLOCK))
			EventBus.sound.emit(&"clink")
			# Whatever struck it is told (a Cragboar's rush meets it as a wall).
			EventBus.blow_blocked.emit(hit.source)
			_block_hit_left = BLOCK_HIT_TIME
			if get_parent() != null:
				Burst.spawn(get_parent(), position + Vector2(facing_direction()) * 7.0 + Vector2(0.0, -8.0), &"spark")
			sync_from_motor()
		return
	if motor.take_hit(hit.push):
		GameState.damage(hit.damage)
		# A Bogwisp's touch drains him too: energy as well as hearts, never energy for hearts.
		if hit.energy > 0.0:
			GameState.spend_energy(hit.energy)
		EventBus.sound.emit(&"hurt")
		EventBus.hit_stop.emit(0.08)
		EventBus.shake.emit(2.0, 0.18)
		sync_from_motor()


## Shakes the camera up to `strength` px for `seconds` (the strongest shake wins).
func shake(strength: float, seconds: float) -> void:
	if seconds <= 0.0:
		return
	_shake_strength = maxf(strength, _shake_strength if _shake_left > 0.0 else 0.0)
	_shake_left = maxf(seconds, _shake_left)
	_shake_time = _shake_left


func is_shaking() -> bool:
	return _shake_left > 0.0


func _process(delta: float) -> void:
	if _shake_left <= 0.0:
		return
	_shake_left = maxf(0.0, _shake_left - delta)
	var amount: float = _shake_strength * (_shake_left / maxf(_shake_time, 0.001))
	_camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * amount if _shake_left > 0.0 else Vector2.ZERO


## The sword's arc is live only while the motor is swinging; it draws behind the hero when the
## blade points up, away from the viewer (Sword.points_up()).
func _update_sword() -> void:
	if motor.is_charging():
		# The slash that began it is over: its arc hits nothing more.
		if sword.active:
			sword.end_swing()
		sword.show_charge(motor.facing, ItemIcons.name_for(StringName(str(blade().get("id", "")))), _attacks.is_charged())
		_put_sword_behind(sword.points_up())
		_show_sword_sprite()
		return
	elif sword.charging:
		sword.end_charge()
	if not motor.is_attacking():
		if sword.active:
			sword.end_swing()
		_show_sword_sprite()
		return
	sword.progress = (motor.state as PlayerAttackState).progress()
	_put_sword_behind(sword.points_up())
	sword.queue_redraw()
	_show_sword_sprite()


## The sword's picture where the Sword says the blade is, or none.
func _show_sword_sprite() -> void:
	if _sword_sprite != null:
		_sword_sprite.follow(sword)


## Draws the blade behind the hero (pointing up, away from the viewer) or over him.
func _put_sword_behind(behind: bool) -> void:
	if behind != (sword.get_index() < _sprite.get_index()):
		move_child(sword, _sprite.get_index() if behind else -1)
	# The sword's picture just over the Sword's own drawing (its trail), on the same side of him.
	if _sword_sprite != null and _sword_sprite.get_index() != sword.get_index() + 1:
		move_child(_sword_sprite, sword.get_index() + (1 if _sword_sprite.get_index() > sword.get_index() else 0))


func _update_visuals() -> void:
	var moved: float = motor.position.distance_to(_last_position)
	_last_position = motor.position
	if (_hold_left > 0.0 or _reach_left > 0.0) and (moved > 0.0 or motor.is_attacking()):
		_end_hold()
		_reach_left = 0.0
	_animator.sprinting = motor.sprinting and moved > 0.0
	_animator.update(motor.facing, moved)
	if motor.state_name == PlayerMotor.DEAD or _lying:
		_animator.pose = PlayerAnimator.Pose.FALLEN
	elif motor.is_attacking() and _work_stroke != &"":
		_animator.pose = PlayerAnimator.Pose.WORK
		_animator.work_pose = ToolStroke.hero_pose(ToolStroke.pose(_work_stroke, (motor.state as PlayerAttackState).progress()))
	elif motor.is_attacking():
		_animator.pose = PlayerAnimator.Pose.ATTACK
		_animator.attack_kind = motor.attack_kind()
		_animator.attack_progress = (motor.state as PlayerAttackState).progress()
		_animator.attack_blow = (motor.state as PlayerAttackState).blow
	elif motor.is_charging():
		_animator.pose = PlayerAnimator.Pose.CHARGE
	elif motor.is_blocking():
		_animator.pose = PlayerAnimator.Pose.BLOCK_HIT if _block_hit_left > 0.0 else PlayerAnimator.Pose.BLOCK
	elif motor.state_name == PlayerMotor.HURT:
		_animator.pose = PlayerAnimator.Pose.HURT
	elif _reach_left > 0.0:
		_animator.pose = PlayerAnimator.Pose.WORK
		_animator.work_pose = ToolStroke.REACH
	elif _hold_left > 0.0:
		_animator.pose = PlayerAnimator.Pose.HOLD
	elif _land_left > 0.0:
		_animator.pose = PlayerAnimator.Pose.LAND
	else:
		_animator.pose = PlayerAnimator.Pose.NONE
	_sprite.region_rect = _animator.region()
	var lift: float = sin(_hop_left / HOP_TIME * PI) * HOP_HEIGHT if _hop_left > 0.0 else 0.0
	# Falling into a pit, the hero shrinks toward their feet and is gone.
	var shrink: float = _fall_left / _fall_time if _falling else 1.0
	_sprite.scale = Vector2(shrink, shrink)
	_sprite.position = Vector2(-PlayerAnimator.FEET.x, -PlayerAnimator.FEET.y + _animator.bob() - roundi(lift)) * shrink
	_shadow.visible = not _falling
	_sprite.flip_h = _animator.shows_flipped()
	_sprite.modulate = HURT_TINT if motor.state_name == PlayerMotor.HURT else Color.WHITE
	var blinking: bool = motor.is_invincible() and motor.state_name != PlayerMotor.DEAD
	_sprite.visible = not blinking or fmod(motor.invincible_left, BLINK_PERIOD) < BLINK_PERIOD / 2.0
	_update_held()
	_update_bow()


## A scavenged bow over his own (N9): shown through a shot made with a ranged weapon whose stats
## name a picture (HeldBows), in the pose the animator shows. The plain Bow shows none.
func _update_bow() -> void:
	if _bow == null:
		return
	var frame: int = -1
	if motor.is_attacking() and _work_stroke == &"" and motor.attack_kind() == BowShot.KIND and not _falling:
		var shot: PlayerAttackState = motor.state as PlayerAttackState
		frame = HeldBows.frame_of(HeldBows.held_of(DataRegistry.get_item(shot_with)), _animator.row(), BowShot.pose(shot.progress(), shot.blow))
	_bow.show_frame(frame, _animator.shows_flipped())


## The tool in his hands: shown while a stroke of work lasts, in the pose ToolStroke gives, under
## the hero when he faces up and over him otherwise. A stroke over, the work is forgotten.
func _update_held() -> void:
	if not motor.is_attacking():
		_work_stroke = &""
		_work_item = &""
	var frame: int = -1
	if _work_stroke != &"" and _animator.pose == PlayerAnimator.Pose.WORK and not _falling:
		var progress: float = (motor.state as PlayerAttackState).progress()
		if ToolStroke.holds(_work_stroke, progress):
			frame = HeldTools.frame_of(_work_item, HeldTools.FACINGS[int(_animator.facing)], ToolStroke.pose(_work_stroke, progress))
	if _held == null:
		return
	_held.show_frame(frame, _animator.shows_flipped())
	var behind: bool = _animator.facing == PlayerAnimator.Facing.UP
	if behind != (_held.get_index() < _sprite.get_index()):
		move_child(_held, _sprite.get_index() if behind else -1)


## Shows everything `times` bigger than life: 1 outdoors, 2 in houses and dungeons, whose rooms
## are small. Whole numbers only, so every pixel stays square. Set it before the bounds.
func set_camera_zoom(times: int) -> void:
	_camera.zoom = Vector2(maxi(times, 1), maxi(times, 1))


func camera_zoom() -> int:
	return roundi(_camera.zoom.x)


## How much of the area the camera shows at once (area pixels).
func camera_view() -> Vector2i:
	return Vector2i(get_viewport_rect().size / _camera.zoom)


## Keeps the camera inside `bounds` (area pixels: the whole area, or a dungeon room). Bounds
## smaller than what the camera shows (a house, a room) sit in the middle of it, on the clear
## colour.
func set_camera_bounds(bounds: Rect2i) -> void:
	var view: Vector2i = camera_view()
	var limits: Rect2i = bounds
	for axis: int in 2:
		if bounds.size[axis] < view[axis]:
			@warning_ignore("integer_division")
			limits.position[axis] = bounds.position[axis] - (view[axis] - bounds.size[axis]) / 2
			limits.size[axis] = view[axis]
	if limits == camera_limits():
		return
	_camera.limit_left = limits.position.x
	_camera.limit_top = limits.position.y
	_camera.limit_right = limits.end.x
	_camera.limit_bottom = limits.end.y
	# A new room is a cut, not a slide across a physics step.
	if _camera.is_inside_tree():
		_camera.reset_physics_interpolation()


## Where the camera may look (for tests): its limits as a rectangle.
func camera_limits() -> Rect2i:
	return Rect2i(_camera.limit_left, _camera.limit_top, _camera.limit_right - _camera.limit_left, _camera.limit_bottom - _camera.limit_top)


func _on_dropped(_levels: int) -> void:
	_hop_left = HOP_TIME


## Running feet kick up a little dust every DUST_EVERY seconds.
func _kick_up_dust(moved: bool, delta: float) -> void:
	if not (moved and motor.sprinting and motor.state_name == PlayerMotor.GROUND):
		_dust_left = 0.0
		return
	_dust_left -= delta
	if _dust_left <= 0.0 and get_parent() != null:
		_dust_left = DUST_EVERY
		Burst.spawn(get_parent(), position, &"dust", 0.6)
