class_name ChargerBrain
extends EnemyBrain
## Cragboar (behaviour "charger", the Old Quarry; docs/progress/quarry-charger-plan.md): a boar
## of quarry stone that rushes in a line.
## - Idle, then wandering near home, until the hero comes within sight.
## - Line up: it walks (slowly) to share his row or column, along the shorter way.
## - Wind up, once he is within `lane` px of its row or column and within `reach`: it stops,
##   faces him, and the aim is fixed (one of the four ways) for `windup` seconds: the tell.
## - Rush along the aim at `rush_speed`, up to `rush_cells` cells. A step that covers less than
##   asked was stopped (a wall, a rock's cell, higher or lower ground, a pit's edge, the map's
##   edge): it is dazed for `daze`. Within `touch` px of the hero it skids (`recover_hit`); its
##   full length run, it skids (`recover`).
## - Skid and dazed: still, and only now do blows land; each is followed by a HURT_TIME flinch
##   and keeps it where it is (it is not knocked out of a skid or a daze). Then it rests a
##   moment (`rest`) and lines up again.
## Outside a skid or a daze blows clink off its hide (take_hit refuses; is_armoured() says so).
## A rush taken on the raised shield dazes it as a wall does (daze()).
##
## The numbers are data (the enemy's "charge": { "reach", "lane", "windup", "rush_speed",
## "rush_cells", "touch", "daze", "recover", "recover_hit", "rest" }), with these to fall back on.

## It ran into something (or onto the shield): `at` is where (area px), just ahead of it.
signal crashed(at: Vector2)

const WINDUP: StringName = &"windup"
const RUSH: StringName = &"rush"
const SKID: StringName = &"skid"
const DAZED: StringName = &"dazed"
const REST: StringName = &"rest"

const DEFAULTS: Dictionary = {"reach": 80.0, "lane": 8.0, "windup": 0.7, "rush_speed": 150.0, "rush_cells": 6,
	"touch": 10.0, "daze": 1.6, "recover": 0.8, "recover_hit": 0.6, "rest": 0.8}
## A rush that reaches him lands its blow: its touch stays live this long into the skid (the
## area checks touches before monsters move), and the shield that meets it then dazes it.
const REACH_CONTACT: float = 0.1
## How long it stands between wandering steps, and how long a step lasts (s).
const WANDER_REST: Vector2 = Vector2(0.8, 1.6)
const WANDER_STEP: float = 0.6
## Home again when this near (px).
const HOME_NEAR: float = 2.0

## How near the hero must be along its row or column (px) for it to wind up.
var reach: float
## How far from its row or column he may stand and still be in line (px).
var lane: float
## The tell (s), the rush's speed (px/s) and its longest run (cells).
var windup_time: float
var rush_speed: float
var rush_cells: int
## How near (px) its body and his meet: the rush ends there. Its touch (radius 5) and his body
## (radius 5) meet nearer than 10.
var touch: float
## How long a daze, a skid after a full run and a skid after reaching him last (s).
var daze_time: float
var recover_time: float
var recover_hit_time: float
## How long it stands after a skid or a daze before lining up again (s).
var rest_time: float
## The way it rushes: fixed as the wind-up begins.
var aim: Vector2 = Vector2.ZERO
## Whether its last rush ended by reaching him (the skid after it is `recover_hit`).
var reached: bool = false

var _rush_left: float = 0.0
var _in_state: float = 0.0
var _flinch: float = 0.0
var _going_home: bool = false


func _init(grid_body: GridBody, data: Dictionary, random: RandomNumberGenerator) -> void:
	super(grid_body, data, random)
	var numbers: Dictionary = data.get("charge", {}) if typeof(data.get("charge")) == TYPE_DICTIONARY else {}
	reach = float(numbers.get("reach", DEFAULTS["reach"]))
	lane = float(numbers.get("lane", DEFAULTS["lane"]))
	windup_time = float(numbers.get("windup", DEFAULTS["windup"]))
	rush_speed = float(numbers.get("rush_speed", DEFAULTS["rush_speed"]))
	rush_cells = int(numbers.get("rush_cells", DEFAULTS["rush_cells"]))
	touch = float(numbers.get("touch", DEFAULTS["touch"]))
	daze_time = float(numbers.get("daze", DEFAULTS["daze"]))
	recover_time = float(numbers.get("recover", DEFAULTS["recover"]))
	recover_hit_time = float(numbers.get("recover_hit", DEFAULTS["recover_hit"]))
	rest_time = float(numbers.get("rest", DEFAULTS["rest"]))


func is_winding_up() -> bool:
	return state == WINDUP


func is_rushing() -> bool:
	return state == RUSH


func is_dazed() -> bool:
	return state == DAZED


func is_skidding() -> bool:
	return state == SKID


## Skidding or dazed: blows land, and its touch rests.
func is_open() -> bool:
	return state == SKID or state == DAZED


## Whether a blow would clink off its hide now (and not land).
func is_armoured() -> bool:
	return not is_open() and state != DEAD


## Whether its touch hurts now: while it stands, walks, winds up or rushes, and for a moment
## as a rush that reached him turns into a skid (that is the rush's blow); never while dazed.
func touch_hurts() -> bool:
	match state:
		DEAD, DAZED:
			return false
		SKID:
			return reached and _in_state < REACH_CONTACT
	return true


## How far through the tell it is, 0 to 1 (0 outside a wind-up).
func windup_phase() -> float:
	if state != WINDUP or windup_time <= 0.0:
		return 0.0
	return clampf(_in_state / windup_time, 0.0, 1.0)


## A rush met the raised shield: it is dazed as by a wall. Only while it rushes, or as a rush
## that reached him turns into its skid. Returns whether it was.
func daze() -> bool:
	if state == RUSH or (state == SKID and reached and _in_state < REACH_CONTACT):
		_crash()
		return true
	return false


## Blows land only while it skids or is dazed, each followed by a flinch that keeps it there.
## Anything else clinks off its hide (and wakes it, if it was idle).
func take_hit(damage: int, _push: Vector2, _kind: StringName = &"contact") -> bool:
	if state == DEAD:
		return false
	if not is_open():
		if state == IDLE or state == WANDER:
			_going_home = false
			change_state(CHASE)
		return false
	if _flinch > 0.0:
		return false
	health = maxi(health - damage, 0)
	_flinch = HURT_TIME
	if health == 0:
		change_state(DEAD)
	return true


func step(hero: Vector2, delta: float) -> void:
	_in_state += delta
	_flinch = maxf(0.0, _flinch - delta)
	super(hero, delta)


func _enter_state(next: StringName) -> void:
	_in_state = 0.0
	match next:
		IDLE:
			_timer = rng.randf_range(WANDER_REST.x, WANDER_REST.y)
		WANDER:
			_timer = WANDER_STEP
			if not _going_home:
				facing = wander_direction()
		WINDUP:
			_timer = windup_time
		RUSH:
			_rush_left = rush_cells * GridBody.TILE
		SKID:
			_timer = recover_hit_time if reached else recover_time
		DAZED:
			_timer = daze_time
		REST:
			_timer = rest_time


func _think(hero: Vector2, delta: float) -> void:
	match state:
		IDLE:
			if notices(hero):
				change_state(CHASE)
			elif _timer <= 0.0:
				change_state(WANDER)
		WANDER:
			if notices(hero):
				_going_home = false
				change_state(CHASE)
			elif _going_home:
				if body.position.distance_to(home) <= HOME_NEAR:
					_going_home = false
					change_state(IDLE)
				elif move(toward(home), delta) < speed * delta * 0.1:
					# Something is in the way home: it settles where it is.
					_going_home = false
					home = body.position
					change_state(IDLE)
			else:
				move(facing, delta)
				if _timer <= 0.0:
					change_state(IDLE)
		CHASE:
			if has_lost(hero):
				_going_home = true
				change_state(WANDER)
			elif _in_line(hero):
				aim = _line_to(hero)
				facing = aim
				change_state(WINDUP)
			else:
				_line_up(hero, delta)
		WINDUP:
			facing = aim
			if _timer <= 0.0:
				reached = false
				change_state(RUSH)
		RUSH:
			_rush(hero, delta)
		SKID, DAZED:
			if _timer <= 0.0:
				change_state(REST)
		REST:
			if _timer <= 0.0:
				change_state(CHASE)


## Whether he stands in line with it: within `lane` of its row or column, and within `reach`
## along it.
func _in_line(hero: Vector2) -> bool:
	var offset: Vector2 = hero - body.position
	if absf(offset.y) <= lane and absf(offset.x) <= reach:
		return true
	return absf(offset.x) <= lane and absf(offset.y) <= reach


## The way to him along the row or column he shares with it.
func _line_to(hero: Vector2) -> Vector2:
	var offset: Vector2 = hero - body.position
	if absf(offset.y) <= lane and absf(offset.x) > lane:
		return Vector2(signf(offset.x), 0.0)
	if absf(offset.x) <= lane and absf(offset.y) > lane:
		return Vector2(0.0, signf(offset.y))
	return EnemyBrain.cardinal(offset)


## A step toward sharing his row or column, along the shorter way; if that way is blocked, the
## other. Once he is in its row or column but beyond reach, along it toward him.
func _line_up(hero: Vector2, delta: float) -> void:
	var offset: Vector2 = hero - body.position
	var across: Vector2
	var along: Vector2
	if absf(offset.x) <= absf(offset.y):
		# Nearer his column than his row: across to the column, then down it.
		across = Vector2(signf(offset.x), 0.0) if absf(offset.x) > lane else Vector2.ZERO
		along = Vector2(0.0, signf(offset.y))
	else:
		across = Vector2(0.0, signf(offset.y)) if absf(offset.y) > lane else Vector2.ZERO
		along = Vector2(signf(offset.x), 0.0)
	var first: Vector2 = across if across != Vector2.ZERO else along
	var second: Vector2 = along if across != Vector2.ZERO else across
	if move(first, delta) < speed * delta * 0.1 and second != Vector2.ZERO:
		move(second, delta)


func _rush(hero: Vector2, delta: float) -> void:
	facing = aim
	var wanted: float = minf(rush_speed * delta, _rush_left)
	var got: float = body.walk(aim, wanted)
	_rush_left -= got
	if got < wanted - 0.001:
		_crash()
		return
	# (Strictly nearer, as touches are measured: its touch and his body meet in that very frame.)
	if distance_to(hero) < touch:
		reached = true
		change_state(SKID)
	elif _rush_left <= 0.001:
		change_state(SKID)


func _crash() -> void:
	reached = false
	crashed.emit(body.position + aim * GridBody.BODY_RADIUS * 2.0)
	change_state(DAZED)
