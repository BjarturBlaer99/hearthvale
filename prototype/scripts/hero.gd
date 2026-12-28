class_name Hero
extends Node2D
## The cat. Where he is, what he is doing, and which picture shows it.

enum { FREE, SWING, CHARGE, TOOL, BOW, HURT, HOLD, FALLEN, STILL }

const WALK := 84.0
const RUN := 152.0
const S := 56
const FOOT := Vector2(28, 50)
const SIDES: Dictionary = {"down": Vector2.DOWN, "up": Vector2.UP, "left": Vector2.LEFT, "right": Vector2.RIGHT}

var zone: Zone
var st: State
var face: String = "down"
var doing: int = FREE
var time: float = 0.0
var length: float = 0.0
var attack: String = ""
var struck_already: Array = []
var sword: String = ""
var tool_id: String = ""
var done: bool = false
var button: bool = false
var held_for: float = 0.0
var next_heavy: bool = false
var combo_left: float = 0.0
var after_slash: bool = false
var running: bool = false
var moving: bool = false
var stride: float = 0.0
var idle: float = 0.0
var blocking: bool = false
var guard: float = 0.0
var safe: float = 0.0
var push: Vector2 = Vector2.ZERO
var pose: String = "idle"
var hold_icon: String = ""
var pushing: float = 0.0
var after_hold: Callable
var _body: Sprite2D
var _back: Sprite2D
var _front: Sprite2D
var _mat: ShaderMaterial
var lamp: PointLight2D
var _drone: Sprite2D


func _init() -> void:
	_back = Sprite2D.new()
	_body = Sprite2D.new()
	_front = Sprite2D.new()
	for s: Sprite2D in [_back, _body, _front]:
		s.centered = false
		add_child(s)
	_mat = Art.flash_material()
	_body.material = _mat
	_body.texture = Art.piece("cat", Rect2(0, 0, S, S))
	_body.position = -FOOT


func awake() -> bool:
	return doing != FALLEN


func ahead() -> Vector2:
	return SIDES[face]


func way() -> String:
	return face if face in ["down", "up"] else "side"


func flipped() -> bool:
	return face == "left"


func begin(what: int, long: float) -> void:
	doing = what
	time = 0.0
	length = long
	done = false


# ------------------------------------------------------------ what the player asks of him

func best_sword() -> String:
	return "iron_sword" if st.count("iron_sword") > 0 else ("rusty_sword" if st.count("rusty_sword") > 0 else "")


## The button for what is in his hand goes down.
func press_hand() -> void:
	var id: String = st.in_hand()
	match Db.item(id).get("type", ""):
		"sword", "": press_attack()
		"bow":
			if st.count("arrow") <= 0:
				press_attack()
			elif doing == FREE and not blocking:
				tool_id = id
				begin(BOW, 0.42)
		"tool", "seed", "bomb":
			if doing == FREE and not blocking:
				tool_id = id
				begin(TOOL, 0.40)
				_stop_pushing()


func press_attack() -> void:
	if best_sword() == "" or blocking:
		if best_sword() == "":
			zone.main.say_why("You have nothing to swing.")
		return
	button = true
	held_for = 0.0
	if doing == SWING and attack == "slash" and time > length * 0.5:
		next_heavy = true
	elif doing == FREE:
		if combo_left > 0.0:
			_swing("heavy")
		elif running and moving:
			_swing("lunge")
		else:
			_swing("slash")


func release_hand() -> void:
	button = false
	if doing == CHARGE:
		if time >= float(Db.rules("charge")):
			_swing("spin")
		else:
			begin(FREE, 0.0)


func _swing(kind: String) -> void:
	attack = kind
	sword = best_sword()
	struck_already = []
	next_heavy = false
	combo_left = 0.0
	st.spend(kind)
	begin(SWING, float(Db.rules("attacks")[kind]["time"]))
	Sound.play("sword", {"slash": 1.0, "heavy": 0.82, "spin": 0.9, "lunge": 1.12}[kind])


func use() -> void:
	if doing != FREE:
		return
	var t: Thing = zone.in_front()
	if t != null:
		_stop_pushing()
		t.on_use.call()


func hold_up(id: String, text: String = "", then: Callable = Callable()) -> void:
	hold_icon = id
	after_hold = then
	begin(HOLD, 1.15)
	Sound.play("item_get")
	if text != "":
		st.news.emit(text, id)


## Something hits him. from: where it comes from; by: whose blow it is, to tell when its blow is stopped.
func struck(halves: int, from: Vector2, shove: float, by: Foe) -> bool:
	if safe > 0.0 or doing in [FALLEN, HOLD, STILL] or guard > 0.0:
		return false
	var dir: Vector2 = (position - from).normalized() if position != from else -ahead()
	if blocking and absf(angle_difference(ahead().angle(), (-dir).angle())) <= deg_to_rad(float(Db.rules("shield")["arc"]) * 0.5):
		guard = float(Db.rules("shield")["guard"])
		push = dir * shove * float(Db.rules("shield")["push"])
		st.spend("block")
		st.count_deed("block")
		Sound.play("clink")
		zone.fx.burst(position + ahead() * 14.0 + Vector2(0, -20), ["ffffff", "8af0ff", "3fd8e0"], 8, 90.0)
		if by != null:
			by.stopped()
		return false
	st.hurt(halves)
	Sound.play("hurt")
	zone.shake = 0.14
	push = dir * shove
	safe = 1.0
	begin(HURT, 0.24)
	if st.hp <= 0:
		fall()
	return true


func fall() -> void:
	if doing == FALLEN:
		return
	begin(FALLEN, 99.0)
	Sound.play("collapse")
	zone.main.collapse()


# ------------------------------------------------------------ each moment

func _process(delta: float) -> void:
	time += delta
	safe = maxf(0.0, safe - delta)
	guard = maxf(0.0, guard - delta)
	combo_left = maxf(0.0, combo_left - delta)
	if push.length() > 4.0:
		position = zone.slide(position, push * delta)
		push = push.move_toward(Vector2.ZERO, 620.0 * delta)
	moving = false
	running = false
	var want: Vector2 = Vector2.ZERO
	if zone.main.playing():
		want = Input.get_vector("left", "right", "up", "down")
	blocking = doing == FREE and st.count("shield") > 0 and zone.main.playing() and Input.is_action_pressed("block")
	match doing:
		FREE:
			_walk(want, delta)
			if st.energy <= 0.0:
				fall()
		SWING: _swing_on(want, delta)
		CHARGE:
			if not button:
				release_hand()
			elif time >= float(Db.rules("charge")) and not done:
				done = true
				Sound.play("skill", 1.6)
				zone.fx.burst(position + _paw() + Vector2(0, -4), ["ffffff", "ffe28a"], 6, 40.0, 40.0)
		TOOL: _tool_on()
		BOW:
			if time >= 0.15 and not done:
				done = true
				_loose()
			if time >= length:
				begin(FREE, 0.0)
		HURT:
			if time >= length:
				begin(FREE, 0.0)
		HOLD:
			if time >= length:
				begin(FREE, 0.0)
				hold_icon = ""
				if after_hold.is_valid():
					after_hold.call()
	_show()


func _walk(want: Vector2, delta: float) -> void:
	if want.length() < 0.2:
		idle += delta
		_stop_pushing()
		return
	idle = 0.0
	turn(want)
	moving = true
	running = Input.is_action_pressed("run") and not blocking and st.can_run()
	var speed: float = (RUN if running else WALK) * st.pace()
	var before: Vector2 = position
	position = zone.slide(position, want.limit_length() * speed * delta)
	stride += delta * (12.5 if running else 8.5)
	if running:
		st.spend("sprint", delta)
	if position.distance_to(before) < speed * delta * 0.3:
		pushing += delta
	else:
		_stop_pushing()


func _stop_pushing() -> void:
	pushing = 0.0


func turn(want: Vector2) -> void:
	if absf(want.x) > absf(want.y) + 0.05:
		face = "right" if want.x > 0.0 else "left"
	elif absf(want.y) > absf(want.x) + 0.05:
		face = "down" if want.y > 0.0 else "up"
	elif not (signf(want.x) == signf(ahead().x) or signf(want.y) == signf(ahead().y)):
		face = "right" if want.x > 0.0 else "left"


## Where the blade is, in degrees, a share t of the way through an attack.
func blade_angle(t: float) -> float:
	var a: Dictionary = Db.rules("attacks")[attack]
	var e: float = 1.0 - pow(1.0 - clampf(t * 1.25, 0.0, 1.0), 2.4)
	var sweep: float = lerpf(float(a["from"]), float(a["to"]), e)
	match face:
		"right": return sweep
		"left": return 180.0 - sweep
		"down": return 90.0 - sweep if attack != "spin" else 90.0 + sweep
	return -90.0 + sweep


func _swing_on(want: Vector2, delta: float) -> void:
	var a: Dictionary = Db.rules("attacks")[attack]
	var t: float = time / length
	if attack == "lunge":
		if t < 0.45:
			position = zone.slide(position, ahead() * float(a["dash"]) * delta)
	elif want.length() > 0.2:
		position = zone.slide(position, want.limit_length() * WALK * 0.62 * st.pace() * delta)
		stride += delta * 8.5
	if t > 0.10 and t < 0.75:
		var centre: Vector2 = position + Vector2(0, -16) + ahead() * 4.0
		if zone.strike(centre, rad_to_deg(ahead().angle()), float(a["arc"]), float(a["reach"]), int(Db.item(sword)["damage"]) + int(a["add"]), float(a["push"]), struck_already):
			zone.main.freeze(0.045)
	if not done and t > 0.12:
		done = true
		var c: Vector2 = position + _paw() * 0.6 + Vector2(0, -6)
		if attack == "lunge":
			zone.fx.burst(position, ["b9b6ae", "8d8b86"], 6, 60.0, 30.0)
		else:
			zone.fx.trail(c, blade_angle(0.05), blade_angle(1.0), 14.0, 34.0 if sword == "rusty_sword" else 38.0, Color("ffd9a0") if sword == "rusty_sword" else Color("9af4ff"), length * 0.7)
	if t >= 1.0:
		var was: String = attack
		if next_heavy:
			_swing("heavy")
			return
		begin(FREE, 0.0)
		if was == "slash":
			combo_left = float(Db.rules("combo"))
			if button:
				begin(CHARGE, 99.0)


func _tool_on() -> void:
	if time >= 0.20 and not done:
		done = true
		_do_tool()
	if time >= length:
		begin(FREE, 0.0)


func _do_tool() -> void:
	var it: Dictionary = Db.item(tool_id)
	if it["type"] == "bomb":
		st.take(tool_id)
		zone.sorted.add_child(Bomb.make(zone, position + ahead() * 16.0, int(it["damage"])))
		Sound.play("bomb_set")
		return
	var kind: String = it.get("tool", "")
	var why: String = zone.work(tool_id)
	if why == "":
		if kind != "":
			st.spend(kind)
		return
	if why == "no":
		why = {"hoe": "There is nothing to hoe here.", "can": "There is nothing to water here.", "pick": "", "axe": "", "shovel": "This ground is too hard.", "": "Sow it in a tilled bed."}[kind]
		Sound.play("whiff")
	else:
		Sound.play("nope")
	zone.main.say_why(why)


func _loose() -> void:
	if not st.take("arrow"):
		return
	st.spend("shot")
	Sound.play("arrow")
	var s: Shot = Shot.new()
	s.zone = zone
	s.dir = ahead()
	s.damage = int(Db.item(tool_id)["damage"]) + (1 if st.level("fight") >= 3 else 0)
	s.position = position + ahead() * 12.0
	zone.sorted.add_child(s)


# ------------------------------------------------------------ how he looks

func _paw(which: String = "near") -> Vector2:
	var h: Variant = Art.info("cat")["hands"].get("%s/%s" % [way(), pose])
	if h == null or h[which] == null:
		return Vector2(8, -12)
	return Vector2(-h[which][0] if flipped() else h[which][0], h[which][1])


func _show() -> void:
	pose = "idle"
	match doing:
		FREE:
			if blocking:
				pose = "guard_hit" if guard > 0.0 else "guard"
			elif moving:
				pose = ("run_%d" if running else "walk_%d") % (int(stride) % 6)
			elif fmod(idle, 3.4) > 3.25:
				pose = "blink"
			elif fmod(idle, 1.6) > 0.8:
				pose = "breathe"
		SWING:
			var t: float = time / length
			pose = "swing_0" if t < 0.14 else ("swing_1" if t < 0.45 else "swing_2")
			if attack == "lunge":
				pose = "swing_1"
		CHARGE: pose = "swing_0"
		TOOL:
			var kind: String = Db.item(tool_id).get("tool", Db.item(tool_id)["type"])
			pose = "pour" if kind in ["can", "seed", "bomb"] else ("raise" if time < 0.17 else "strike")
		BOW: pose = "draw" if time < 0.15 else "loose"
		HURT: pose = "hurt"
		HOLD: pose = "hold"
		FALLEN: pose = "fallen"
		STILL: pose = "idle"
	var col: int = (Art.info("cat")["names"] as Array).find(pose)
	(_body.texture as AtlasTexture).region = Rect2(col * S, ["down", "up", "side"].find(way()) * S, S, S)
	_body.flip_h = flipped()
	_mat.set_shader_parameter("flash", 0.85 if doing == HURT and time < 0.08 else 0.0)
	_body.visible = safe <= 0.0 or doing == HURT or int(safe * 14.0) % 2 == 0
	_show_held()
	queue_redraw()


func _show_held() -> void:
	_back.visible = false
	_front.visible = false
	var s: Sprite2D = _back if face == "up" else _front
	s.flip_h = false
	s.rotation = 0.0
	s.offset = Vector2.ZERO
	s.modulate.a = 1.0
	_show_drone()
	match doing:
		SWING: _blade(s, sword, blade_angle(time / length))
		CHARGE:
			attack = "slash"
			_blade(s, sword, blade_angle(0.0) + (randf_range(-2, 2) if done else 0.0))
		TOOL:
			var kind: String = Db.item(tool_id).get("tool", "")
			if kind in ["axe", "pick", "shovel", "hoe"]:
				var up: float = {"right": -75.0, "left": -105.0, "down": -70.0, "up": -100.0}[face]
				var low: float = {"right": 42.0, "left": 138.0, "down": 100.0, "up": -88.0}[face]
				var k: float = clampf((time - 0.12) / 0.09, 0.0, 1.0)
				_blade(s, tool_id, lerpf(up, low, k))
			else:
				s.visible = true
				s.texture = Art.icon(tool_id)
				s.flip_h = flipped()
				s.position = _paw() + Vector2(-13 + (6 if not flipped() else -6), -14)
		BOW:
			_blade(s, "bow", 0.0 if flipped() else rad_to_deg(ahead().angle()))
			s.flip_h = flipped()
			s.position = _paw("far") - Vector2(31 if flipped() else 32, 32)
		HOLD:
			_front.visible = true
			_front.texture = Art.icon(hold_icon)
			_front.position = Vector2(-13, -68)
		FREE:
			if blocking:
				s.visible = true
				# a wall of light before him; it gives a little when something breaks on it
				s.texture = Art.piece("held/shield", Rect2({"down": 0, "up": 48, "side": 96}[way()], 0, 48, 48))
				s.flip_h = flipped()
				s.position = Vector2(-24, -46) + ahead() * Vector2(19.0, 9.0) - ahead() * (0.0 if guard <= 0.0 else 3.0)
				s.modulate.a = 1.0 if guard > 0.0 else 0.82 + 0.12 * sin(time * 9.0)


## The lamp drone keeps at his shoulder, wherever he is.
func _show_drone() -> void:
	if st.count("lantern") == 0:
		return
	if _drone == null:
		_drone = Sprite2D.new()
		_drone.position = Vector2(-16, -44)
		_drone.material = Art.bright_material()
		add_child(_drone)
	var beat: float = Time.get_ticks_msec() / 1000.0
	_drone.texture = Art.piece("held/drone", Rect2(16 if fmod(beat, 0.8) > 0.4 else 0, 0, 16, 16))
	var at: Vector2 = Vector2({"left": 16.0, "right": -16.0, "down": -17.0, "up": 17.0}[face], -43.0 + sin(beat * 2.4) * 2.0)
	_drone.position = _drone.position.lerp(at, 0.12)


func _blade(s: Sprite2D, id: String, angle: float) -> void:
	var n: int = int(Art.info("items")["angles"])
	var k: int = posmod(roundi(angle / (360.0 / n)), n)
	s.visible = true
	s.texture = Art.piece("held/" + id, Rect2(k * 64, 0, 64, 64))
	s.position = _paw() - Vector2(32, 32)


func _draw() -> void:
	Art.shadow(self, 17.0 if pose.begins_with("run") and way() == "side" else 11.0)
