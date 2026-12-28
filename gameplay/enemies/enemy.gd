class_name Enemy
extends Node2D
## An enemy in an area (docs/TECH_DESIGN.md §5), set up from data/enemies/<enemy_id>.json:
## an EnemyBrain moves a GridBody, and this node follows it and draws a placeholder for its
## behaviour. Its HurtBox takes the sword's hits; its HitBox (contact damage) hurts the hero
## on touch. Archers shoot Arrows. Beaten, it rolls its drop table, leaves the drop where it
## fell (at the foot of the ledge, if it stood on raised ground) and vanishes; it's back on the
## next visit (nothing is saved), unless it `stays_beaten` (a boss). Position = its feet: place
## it at a cell's centre. The area calls setup(). Bosses are the Boss subclass.

signal died(enemy: Enemy)

## A monster met at night shows in the dark: it is drawn in this tint whatever the hour's light.
const NIGHT_TINT: Color = Color(0.86, 0.62, 0.92)
const POOF_TIME: float = 0.35
## How long the game freezes when a blow lands on it.
const HIT_STOP: float = 0.05
const FLASH_TIME: float = 0.15
const SHADOW: Color = Color(0, 0, 0, 0.3)
## How long a Bogwisp takes to rise out of the water as night falls, and to fade as it ends.
const RISE_TIME: float = 0.8
## A Bogwisp's own light: how far it glows, its colour, and how see-through it is while it
## has no body. The colour matches its picture (PixelLab's marsh wisp, its pale core, `e5fdff`).
const WISP_GLOW: float = 20.0
const WISP_COLOR: Color = Color("eefbfa")
const WISP_UNLIT: float = 0.62
## Where a Bogwisp hangs, above the spot on the ground it is over.
const WISP_AT: Vector2 = Vector2(0, -10)
## How long the star of a blow that clinks off a Cragboar shows.
const CLINK_TIME: float = 0.15

@export var enemy_id: StringName
## Set once every enemy in the area with this same flag is beaten (a room cleared: a shutter
## waiting on the flag opens). Empty: none.
@export var clear_flag: StringName
## A boss: once its `clear_flag` is set (saved), it never comes back.
@export var stays_beaten: bool = false

var data: Dictionary = {}
## Whether it is met out of doors at night (the area says so before setup): it is set up from
## its data as the night makes it (NightRules), and tinted so the difference shows.
var night: bool = false
## Where it is met (the area says so before setup: its dungeon's id, or the area's own): a
## place the dungeons' rules name sets it up tougher (DungeonRules).
var place: StringName = &""
## Whether light reaches a point (area px): the area says how (LightRules, the lights that
## count for a Bogwisp). Only a Bogwisp asks; unset, nothing is lit.
var is_lit_at: Callable
## An enemy that is only there by night (its data's "appears") lies low by day: out of sight,
## touching nothing, not yet set up. The area wakes it if night falls while the hero is here.
var lying_low: bool = false
var brain: EnemyBrain
var body: GridBody
var terrain: TerrainQuery
## The hero's node; its position is the hero's feet.
var target: Node2D
## Gives the drop roll (0 to 1). Tests replace it to choose a drop.
var roll_drop: Callable
## What it dropped and the last arrow it shot (null if none).
var dropped: Node2D
var last_arrow: Arrow

var _rng: RandomNumberGenerator
var _flash_left: float = 0.0
var _poof_left: float = 0.0
var _clock: float = 0.0
var _rise_left: float = 0.0
var _fading: bool = false
var _clink_left: float = 0.0
## Whether the body moved in the last step (a Cragboar's walk shows its step pictures).
var _walking: bool = false
## Tells the engine's physics interpolation when its body was put somewhere (sent home), so it
## is drawn there at once (the polish plan's step C).
var jumps: JumpWatch = JumpWatch.new()

@onready var hurt_box: HurtBox = $HurtBox
@onready var hit_box: HitBox = $HitBox


## Reads its data and starts its brain. Returns false (and stays inert) for an unknown id, or
## for a boss already beaten (it leaves).
func setup(terrain_query: TerrainQuery, hero: Node2D, rng: RandomNumberGenerator) -> bool:
	if stays_beaten and clear_flag != &"" and GameState.get_flag(clear_flag) == true:
		visible = false
		queue_free()
		return false
	data = DataRegistry.get_enemy(enemy_id)
	if data.is_empty():
		push_warning("%s: no enemy '%s' in data/enemies." % [name, enemy_id])
		return false
	# (One that is only there by night is not made tougher by it: its numbers are its night's.)
	if night and not NightRules.is_of_the_night(data):
		data = NightRules.new(DataRegistry.get_rules(DataRegistry.RULES_NIGHT)).strengthen(data)
	# Whatever is met at night shows in the dark (N5: the night's own monsters too). A stray light
	# is its own light, and is seen as the rules of light say.
	if shows_in_the_dark():
		var unshaded: CanvasItemMaterial = CanvasItemMaterial.new()
		unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		material = unshaded
		modulate = NIGHT_TINT
	# In a dungeon (or a deep floor of the quarry) a monster is tougher, by the place's numbers.
	if place != &"":
		data = DungeonRules.new(DataRegistry.get_rules(DataRegistry.RULES_DUNGEON)).strengthen(data, place)
	terrain = terrain_query
	target = hero
	_rng = rng
	roll_drop = func() -> float: return _rng.randf()
	body = GridBody.new(terrain)
	body.place(GridBody.cell_of(position))
	brain = EnemyBrains.create(data, body, rng)
	if brain == null:
		push_warning("%s: unknown behaviour '%s'." % [name, data.get("behaviour", "")])
		return false
	brain.shot.connect(_on_shot)
	brain.state_changed.connect(_on_state_changed)
	if brain is ChargerBrain:
		(brain as ChargerBrain).crashed.connect(_on_crashed)
		if not EventBus.blow_blocked.is_connected(_on_blow_blocked):
			EventBus.blow_blocked.connect(_on_blow_blocked)
	hit_box.damage = int(data.get("contact_damage", 1))
	hit_box.knockback = float(data.get("knockback", 24.0))
	hit_box.energy = float(data.get("energy_drain", 0.0))
	hurt_box.hit_taken.connect(_on_hit_taken)
	jumps.follow(self, body)
	return true


func is_dead() -> bool:
	return brain != null and brain.is_dead()


## Whether it is drawn in the night's tint whatever the hour's light: met out of doors at night,
## and not a light of its own (`behaviour` "wisp").
func shows_in_the_dark() -> bool:
	return night and str(data.get("behaviour", "")) != "wisp"


## Whether this enemy is only there by night (its data's "appears").
func waits_for_night() -> bool:
	return NightRules.is_of_the_night(DataRegistry.get_enemy(enemy_id))


## By day: out of sight and touching nothing, until rise().
func lie_low() -> void:
	lying_low = true
	visible = false
	hit_box.deactivate()
	hurt_box.enabled = false


## Night has fallen: it rises where it was put, set up like any enemy as an area loads.
## Returns whether it did.
func rise(terrain_query: TerrainQuery, hero: Node2D, rng: RandomNumberGenerator) -> bool:
	if not lying_low:
		return false
	lying_low = false
	visible = true
	hit_box.active = true
	hurt_box.enabled = true
	if not setup(terrain_query, hero, rng):
		return false
	_rise_left = RISE_TIME
	queue_redraw()
	return true


## The night is over: a Bogwisp fades where it hangs and is gone, leaving nothing. Any other
## enemy stays as it is.
func fade() -> void:
	if brain is WispBrain and not brain.is_dead():
		(brain as WispBrain).fade()
		_fade_out()


## Whether it is fading away (not beaten: it leaves no drop).
func is_fading() -> bool:
	return brain is WispBrain and (brain as WispBrain).is_gone()


## What it gives off as light right now (an Ambience.glow), or {} for an enemy that gives none.
## A Bogwisp's light never blooms over the screen (`"bloom": false`, the shaders plan's Q6): it is
## seen exactly as the rules say, lit or not.
func glow_now() -> Dictionary:
	if not brain is WispBrain or brain.is_dead() or is_fading() or lying_low:
		return {}
	var wisp: WispBrain = brain
	var strength: float = 0.55 if wisp.is_flaring() or wisp.is_darting() else 0.30
	var made: Dictionary = Ambience.glow(position + WISP_AT, WISP_GLOW * (1.5 if wisp.is_flaring() else 1.0), WISP_COLOR, strength, true)
	made["bloom"] = false
	return made


func _fade_out() -> void:
	if _poof_left > 0.0:
		return
	hit_box.deactivate()
	hurt_box.enabled = false
	_poof_left = RISE_TIME
	_fading = true
	queue_redraw()


func _physics_process(delta: float) -> void:
	if brain == null:
		return
	_clock += delta
	if _poof_left > 0.0:
		_poof_left -= delta
		queue_redraw()
		if _poof_left <= 0.0:
			queue_free()
		return
	_flash_left = maxf(0.0, _flash_left - delta)
	_clink_left = maxf(0.0, _clink_left - delta)
	_rise_left = maxf(0.0, _rise_left - delta)
	step(delta)


## One frame of thinking and moving (the engine calls it through _physics_process; tests can
## call it directly).
func step(delta: float) -> void:
	if brain == null or brain.is_dead():
		return
	if brain is WispBrain:
		# A light with no body until light reaches it: the area's lights decide (LightRules).
		(brain as WispBrain).lit = is_lit_at.is_valid() and bool(is_lit_at.call(body.position + WISP_AT))
	var was: Vector2 = body.position
	brain.step(target.position if target != null else position, delta)
	_walking = body.position.distance_squared_to(was) > 0.0001
	jumps.follow(self, body)
	if brain is ChargerBrain and not brain.is_dead():
		# A Cragboar's touch rests while it skids or is dazed: striking it then is safe.
		hit_box.active = (brain as ChargerBrain).touch_hurts()
	queue_redraw()


func _on_hit_taken(hit: Hit) -> void:
	if not brain.take_hit(hit.damage, hit.push, hit.kind):
		# A blow off a Cragboar's stone hide: a clink and a spark, and nothing more.
		if brain is ChargerBrain and (brain as ChargerBrain).is_armoured() and hit.kind != &"contact":
			_clink(hit)
			return
		# A blow through a Bogwisp with no body: thin air, as with the Shade.
		if brain is WispBrain and not brain.is_dead() and not (brain as WispBrain).is_solid() and hit.kind != &"contact":
			EventBus.sound.emit(&"whiff")
		return
	_flash_left = FLASH_TIME
	Burst.spawn(get_parent(), position + Vector2(0, -6), &"spark")
	EventBus.hit_stop.emit(HIT_STOP)
	if brain.is_dead():
		_die()
	else:
		EventBus.sound.emit(&"hit")
	queue_redraw()


## A blow that clinks off a Cragboar's hide: the sound, and a spark where it struck.
func _clink(hit: Hit) -> void:
	_clink_left = CLINK_TIME
	EventBus.sound.emit(&"clink")
	var toward_blow: Vector2 = (hit.source - global_position).limit_length(6.0)
	Burst.spawn(get_parent(), position + Vector2(toward_blow.x, -6.0 + toward_blow.y * 0.5), &"spark")
	queue_redraw()


## A Cragboar ran into something, or onto the raised shield: stone chips at the place, a
## crash, a little shake.
func _on_crashed(at: Vector2) -> void:
	EventBus.sound.emit(&"charger_crash")
	EventBus.shake.emit(1.5, 0.15)
	if get_parent() != null:
		Burst.spawn(get_parent(), at + Vector2(0, -4), &"chips")


## The hero's shield took a blow from `at`: a Cragboar rushing there is dazed by it.
func _on_blow_blocked(at: Vector2) -> void:
	if not brain is ChargerBrain or brain.is_dead() or not is_inside_tree():
		return
	if at.distance_to(hit_box.global_position) <= 0.5:
		(brain as ChargerBrain).daze()


## The sound it makes when beaten.
func death_sound() -> StringName:
	return &"enemy_die"


func _die() -> void:
	EventBus.sound.emit(death_sound())
	hit_box.deactivate()
	hurt_box.enabled = false
	_poof_left = POOF_TIME
	dropped = _drop()
	died.emit(self)


## Rolls the drop table and leaves the drop in its cell. Returns it (null for nothing).
func _drop() -> Node2D:
	var drop: Dictionary = DropTable.roll(data.get("drops", []), roll_drop.call())
	var node: Node2D = null
	match str(drop.get("type", "")):
		"heart":
			node = HeartPickup.new()
		"item":
			var item: ItemDrop = ItemDrop.new()
			item.item_id = StringName(str(drop.get("item", "coin")))
			item.count = int(drop.get("count", 1))
			node = item
	if node != null:
		node.position = Vector2(drop_cell()) * GridBody.TILE
		get_parent().add_child(node)
	return node


## Where its drop lands: its cell, or, when it stands on raised ground (an archer on a
## walkway), the first lower open cell straight below it on screen: the drop falls off the
## ledge to where the hero can reach it. Over a pit (a bat), or over water or reeds (a
## Bogwisp), the nearest open floor beside it; with none near, where the hero stands.
func drop_cell() -> Vector2i:
	var at: Vector2i = body.cell
	if terrain.is_pit(at) or terrain.grid.is_solid(at):
		for reach: int in range(1, 4):
			for side: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
				var beside: Vector2i = at + side * reach
				if terrain.grid.in_bounds(beside) and not terrain.grid.is_solid(beside) \
						and not terrain.is_pit(beside) and not terrain.is_occupied(beside):
					return beside
		if terrain.grid.is_solid(at) and target != null:
			return GridBody.cell_of(target.position)
		return at
	var level: int = terrain.standing_level(at)
	for i: int in range(1, 5):
		var below: Vector2i = at + Vector2i(0, i)
		if not terrain.grid.in_bounds(below) or terrain.grid.is_solid(below):
			break
		if terrain.standing_level(below) < level:
			return below
	return at


## A Bogwisp's flare and dart are heard: the half second of warning, then the rush. So are a
## Cragboar's pawing, its rush and its daze.
func _on_state_changed(state: StringName) -> void:
	if brain is ChargerBrain:
		match state:
			ChargerBrain.WINDUP:
				EventBus.sound.emit(&"charger_paw")
			ChargerBrain.RUSH:
				EventBus.sound.emit(&"charger_rush")
			ChargerBrain.DAZED:
				EventBus.sound.emit(&"stun")
		return
	if state == WispBrain.FLARE:
		EventBus.sound.emit(&"wisp_flare")
	elif state == WispBrain.DART:
		EventBus.sound.emit(&"wisp_dart")


func _on_shot(direction: Vector2) -> void:
	var shot: Dictionary = data.get("shot", {})
	var arrow: Arrow = Arrow.new()
	arrow.setup(terrain, direction, int(shot.get("damage", 1)), float(shot.get("speed", 120.0)))
	arrow.position = body.position + direction * 6.0
	get_parent().add_child(arrow)
	last_arrow = arrow
	EventBus.sound.emit(&"arrow")


# --- Drawing (pixel art in gameplay/art/) ---------------------------------------

const SLIME_SHEET: Texture2D = preload("res://gameplay/art/slime.png")
const BAT_SHEET: Texture2D = preload("res://gameplay/art/bat.png")
const GOBLIN_SHEET: Texture2D = preload("res://gameplay/art/goblin.png")
const WISP_SHEET: Texture2D = preload("res://gameplay/art/wisp.png")
const CRAGBOAR_SHEET: Texture2D = preload("res://gameplay/art/cragboar.png")
## Frames in each sheet, in the order the tool paints them (a test checks).
const SLIME_FRAMES: Dictionary = {&"rest": 0, &"wide": 1, &"hop": 2}
const BAT_FRAMES: Dictionary = {&"rest": 0, &"up": 1, &"down": 2}
const GOBLIN_FRAMES: Dictionary = {&"front": 0, &"front_draw": 1, &"back": 2, &"side": 3, &"side_draw": 4}
const WISP_FRAMES: Dictionary = {&"a": 0, &"b": 1, &"flare": 2}
const CRAGBOAR_FRAMES: Dictionary = {
	&"front": 0, &"front_step": 1, &"front_windup": 2, &"front_rush": 3,
	&"back": 4, &"back_step": 5, &"back_windup": 6, &"back_rush": 7,
	&"side": 8, &"side_step": 9, &"side_windup": 10, &"side_rush": 11, &"dazed": 12,
}
## A Cragboar's frame (its side is 30 px long), its feet at (16, 23).
const CRAGBOAR_FRAME: Vector2i = Vector2i(32, 24)
## Seconds each picture of a Cragboar's walk shows, and of its rush.
const CRAGBOAR_STEP: float = 0.18
const CRAGBOAR_GALLOP: float = 0.08
const SMALL: Vector2i = Vector2i(16, 16)
const TALL: Vector2i = Vector2i(16, 24)
const TELL: Color = Color(1.0, 0.85, 0.2)


func _draw() -> void:
	if brain == null:
		return
	if _fading:
		# Fading with the night: the light thins out where it hangs, and nothing is left.
		_draw_wisp(clampf(_poof_left / RISE_TIME, 0.0, 1.0))
		return
	if _poof_left > 0.0:
		var spread: float = 1.0 - _poof_left / POOF_TIME
		draw_arc(Vector2(0, -5), 3.0 + spread * 8.0, 0.0, TAU, 16, Color(1, 1, 1, 1.0 - spread), 2.0)
		return
	match str(data.get("behaviour", "")):
		"hopper":
			_draw_slime()
		"archer":
			_draw_goblin()
		"flier":
			_draw_bat()
		"wisp":
			_draw_wisp(1.0 - _rise_left / RISE_TIME)
		"charger":
			_draw_cragboar()


## White while a blow's flash lasts.
func _flashing() -> bool:
	return _flash_left > 0.0


func _ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points: PackedVector2Array = []
	for i: int in 16:
		var angle: float = TAU * i / 16.0
		points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	draw_colored_polygon(points, color)


func _draw_slime() -> void:
	var phase: float = (brain as HopperBrain).hop_phase()
	var lift: float = roundf(sin(phase * PI) * 5.0) if phase >= 0.0 else 0.0
	SoftShadow.draw(self, Vector2.ZERO, Vector2(5, 2))
	var frame: StringName = &"hop" if phase >= 0.0 else (&"wide" if sin(_clock * 6.0) > 0.3 else &"rest")
	SpriteSheet.draw(self, SLIME_SHEET, SLIME_FRAMES[frame], SMALL, Vector2(-8, -15 - lift), false, _flashing())


func _draw_goblin() -> void:
	var drawing: bool = (brain as ArcherBrain).is_drawing()
	SoftShadow.draw(self, Vector2.ZERO, Vector2(5, 2))
	var side: bool = absf(brain.facing.x) > absf(brain.facing.y)
	var frame: StringName = &"front_draw" if drawing else &"front"
	if side:
		frame = &"side_draw" if drawing else &"side"
	elif brain.facing.y < 0.0:
		frame = &"back"
	# The side frames face left; facing right is the mirror image.
	SpriteSheet.draw(self, GOBLIN_SHEET, GOBLIN_FRAMES[frame], TALL, Vector2(-8, -23), side and brain.facing.x > 0.0, _flashing())
	if drawing:
		# The tell: a "!" over its head while it draws its bow.
		draw_rect(Rect2(-1, -27, 2, 4), TELL)
		draw_rect(Rect2(-1, -22, 2, 2), TELL)


## A Bogwisp: a light hanging over the ground, bobbing, its two frames flickering; the flare
## frame for the half second before a dart. `shown` (0 to 1) is how far it has risen or how
## much of it is left as it fades. With no body it is see-through and casts no shadow; where
## light reaches it, it is whole and has one.
func _draw_wisp(shown: float) -> void:
	var wisp: WispBrain = brain
	var solid: bool = wisp.is_solid()
	var bob: float = roundf(sin(_clock * 2.6) * 2.0)
	var frame: StringName = &"flare" if wisp.is_flaring() or wisp.is_darting() else (&"a" if sin(_clock * 9.0) > 0.0 else &"b")
	var alpha: float = (1.0 if solid or wisp.is_flaring() or wisp.is_darting() else WISP_UNLIT) * clampf(shown, 0.0, 1.0)
	if solid and not _fading:
		SoftShadow.draw(self, Vector2.ZERO, Vector2(4, 1.6), 0.7)
	if _flashing():
		SpriteSheet.draw(self, WISP_SHEET, WISP_FRAMES[frame], SMALL, Vector2(-8, -18 + bob), false, true)
		return
	var sheet_region: Rect2 = Rect2(Vector2(WISP_FRAMES[frame] * SMALL.x, 0), Vector2(SMALL))
	draw_texture_rect_region(WISP_SHEET, Rect2(Vector2(-8, -18 + bob), Vector2(SMALL)), sheet_region, Color(1, 1, 1, alpha))


func _draw_bat() -> void:
	var resting: bool = (brain as FlierBrain).is_resting()
	var height: float = 4.0 if resting else roundf(10.0 + sin(_clock * 5.0) * 1.5)
	SoftShadow.draw(self, Vector2.ZERO, Vector2(3.5, 1.5), 0.8)
	var frame: StringName = &"rest" if resting else (&"up" if sin(_clock * 22.0) > 0.0 else &"down")
	SpriteSheet.draw(self, BAT_SHEET, BAT_FRAMES[frame], SMALL, Vector2(-8, -8 - height), false, _flashing())


## The Cragboar (PixelLab's stone boar, the quarry charger plan's step 2): its strip's stand and
## step frames swap as it walks; winding up it holds its pawing picture, shakes a pixel and shows
## the goblin's "!"; rushing it swaps its rush and step pictures; skidding or dazed it slumps (one
## picture, from the front for every facing), and dazed three small sparks circle over it.
func _draw_cragboar() -> void:
	var boar: ChargerBrain = brain
	var side: bool = absf(boar.facing.x) > absf(boar.facing.y)
	var shake: float = 0.0
	if boar.is_winding_up():
		shake = 1.0 if int(_clock * 30.0) % 2 == 0 else -1.0
	SoftShadow.draw(self, Vector2.ZERO, Vector2(9, 2.5) if side else Vector2(7, 2.5))
	var frame: StringName = cragboar_frame()
	# The side frames face left; facing right is the mirror image. The dazed frame is a front's.
	var mirror: bool = side and boar.facing.x > 0.0 and frame != &"dazed"
	SpriteSheet.draw(self, CRAGBOAR_SHEET, CRAGBOAR_FRAMES[frame], CRAGBOAR_FRAME, Vector2(-16 + shake, -23), mirror, _flashing())
	if boar.is_winding_up():
		# The tell: the goblin's "!" over its head, for the whole wind-up.
		draw_rect(Rect2(-1, -31, 2, 4), TELL)
		draw_rect(Rect2(-1, -26, 2, 2), TELL)
	if boar.is_dazed():
		for i: int in 3:
			var angle: float = _clock * 5.0 + TAU * i / 3.0
			var star: Vector2 = Vector2(cos(angle) * 8.0, -21.0 + sin(angle) * 2.0).round()
			draw_rect(Rect2(star - Vector2(1, 1), Vector2(2, 2)), Color(1.0, 0.95, 0.5))
	if _clink_left > 0.0:
		var spark: Vector2 = Vector2(0, -14)
		var arm: float = 2.0 + (1.0 - _clink_left / CLINK_TIME) * 3.0
		draw_line(spark - Vector2(arm, 0), spark + Vector2(arm, 0), Color.WHITE, 1.0)
		draw_line(spark - Vector2(0, arm), spark + Vector2(0, arm), Color.WHITE, 1.0)


## Which of the Cragboar's frames shows now (CRAGBOAR_FRAMES): by its facing (front, back or side)
## and what it is doing. Walking swaps the stand and step pictures every CRAGBOAR_STEP seconds,
## rushing the rush and step pictures every CRAGBOAR_GALLOP; a skid or a daze is `dazed`.
func cragboar_frame() -> StringName:
	var boar: ChargerBrain = brain
	if boar.is_open():
		return &"dazed"
	var way: String = "front"
	if absf(boar.facing.x) > absf(boar.facing.y):
		way = "side"
	elif boar.facing.y < 0.0:
		way = "back"
	if boar.is_winding_up():
		return StringName(way + "_windup")
	if boar.is_rushing():
		return StringName(way + ("_rush" if int(_clock / CRAGBOAR_GALLOP) % 2 == 0 else "_step"))
	if _walking and int(_clock / CRAGBOAR_STEP) % 2 == 1:
		return StringName(way + "_step")
	return StringName(way)
