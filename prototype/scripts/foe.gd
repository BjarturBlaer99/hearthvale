class_name Foe
extends Node2D
## What walks outside. A stray (a cat the war left out there, and saves call it the sweeper), a shimmer (moth),
## a shardback (ram), or the Tall One (clock): the names of old stay, since saves count by them.

## What flies off each as it is struck.
const CHIPS: Dictionary = {"sweeper": ["6a5648", "4a3a34", "a88f70", "b9b6ae"], "moth": ["9d6bf0", "d8c0ff", "ffffff"], "ram": ["8af0dc", "36b8b4", "f0fff4", "4b3f4e"], "clock": ["9d6bf0", "ffd27a", "4a3f7a", "ffffff"]}

var zone: Zone
var kind: String
var id: String = ""
var d: Dictionary
var hp: int = 1
var mode: String = "walk"
var time: float = 0.0
var dir: Vector2 = Vector2.RIGHT
var home: Vector2
var goal: Vector2
var push: Vector2 = Vector2.ZERO
var flash: float = 0.0
var look_right: bool = true
var frame_time: float = 0.0
var height: float = 0.0
var turns: int = 0
var ran: float = 0.0
var beam: Vector2 = Vector2.ZERO
var alarmed: bool = false
var wave: float = -1.0
## Whom it is after: him, or for a stray whoever is with him, if they are nearer.
var prey: Node2D
var _sprite: Sprite2D
var _mat: ShaderMaterial
var _size: Vector2
var _foot: Vector2


static func make(z: Zone, what: String, at: Vector2, name_id: String = "") -> Foe:
	var f: Foe = Foe.new()
	f.zone = z
	f.kind = what
	f.id = name_id
	f.d = Db.rules("foes")[what]
	f.hp = int(z.st.flags.get("clock_hp", f.d["hp"])) if what == "clock" else int(f.d["hp"])
	f.position = at
	f.home = at
	f.goal = at
	var info: Dictionary = Art.info("foes/foes")[what]
	f._size = Vector2(info["size"][0], info["size"][1])
	f._foot = Vector2(info["foot"][0], info["foot"][1])
	f._sprite = Sprite2D.new()
	f._sprite.centered = false
	f._sprite.texture = Art.piece("foes/" + what, Rect2(Vector2.ZERO, f._size))
	# strange beings shine by night, and so does the look of the Tall One
	f._mat = Art.flash_material(what in ["moth", "clock"])
	if what == "clock":
		f.material = Art.bright_material()
	f._sprite.material = f._mat
	f.add_child(f._sprite)
	z.sorted.add_child(f)
	z.foes.append(f)
	return f


func body() -> Rect2:
	var b: Array = d["body"]
	return Rect2(position.x + b[0], position.y + b[1], b[2], b[3])


func half() -> Vector2:
	return Vector2(float(d["body"][2]) * 0.38, 4)


func can_be_hit() -> bool:
	return mode not in ["dead", "flee"]


## A blow lands on it, or rings off it.
func struck(damage: int, from: Vector2, shove: float, blast: bool = false, by: Mate = null) -> void:
	alarmed = true
	if kind == "ram" and not blast and mode not in ["daze", "skid"]:
		Sound.play("clink")
		zone.fx.burst(position + Vector2(0, -20), ["ffffff", "8af0dc"], 5, 90.0)
		if by == null:
			zone.hero.push = -from * 70.0
		return
	if kind == "clock" and mode == "wound":
		damage *= 2
	hp -= damage
	if kind == "clock":
		# what he broke stays broken, should he fall and come back another night
		zone.st.flags["clock_hp"] = maxi(hp, 12)
	flash = 0.12
	Sound.play("hit")
	zone.fx.burst(position + Vector2(0, -float(d["body"][3]) * 0.5), CHIPS[kind], 8, 90.0)
	if kind != "clock":
		push = from * shove * (0.4 if kind == "ram" else 1.0)
		if kind == "sweeper" and mode in ["wind", "bite"]:
			set_mode("rest")
	if hp <= 0:
		die()


## Its blow was stopped by the shield.
func stopped() -> void:
	match kind:
		"ram": set_mode("daze")
		"sweeper", "moth":
			set_mode("rest")
			push = (position - zone.hero.position).normalized() * 150.0


func die() -> void:
	mode = "dead"
	time = 0.0
	zone.foe_gone(self)
	zone.st.count_deed("engine")
	zone.st.count_deed(kind)
	zone.st.practise("fight", 4 if kind == "clock" else 1)
	if id != "":
		zone.st.clear_place("foe:" + id, 1)
	Sound.play("boss_die" if kind == "clock" else "enemy_die")
	if kind == "clock":
		zone.st.flags["clock_beaten"] = true
		zone.shake = 0.8
	else:
		_scatter()
		zone.fx.burst(position + Vector2(0, -14), CHIPS[kind], 22 if kind != "sweeper" else 9, 130.0, 150.0)
		if kind == "sweeper":
			# a cat still, for all that: beaten, it lets go of what it stole and runs
			mode = "flee"
			look_right = position.x >= zone.hero.position.x
		else:
			queue_free()


func _scatter() -> void:
	for l: Array in d["drops"]:
		if randf() <= float(l[3]):
			zone.drop(l[0], randi_range(int(l[1]), int(l[2])), position + Vector2(randf_range(-16, 16), randf_range(-4, 8)))
	if randf() < 0.3 and kind != "clock":
		zone.drop("coin", randi_range(2, 6), position + Vector2(randf_range(-12, 12), 4))


func _flee(delta: float) -> void:
	if time < 0.16:
		return
	position.x += (205.0 if look_right else -205.0) * delta
	_sprite.modulate.a = clampf((1.5 - time) * 2.0, 0.0, 1.0)
	if fmod(time, 0.2) < delta:
		zone.fx.burst(position, ["b9b6ae", "8d8b86"], 2, 30.0, 30.0)
	if time > 1.5:
		queue_free()


## The light over his door has come on: a stray runs for it, and the rest keep to their own end of the street.
func turn_back(from_x: float) -> void:
	home.x = maxf(home.x, from_x + 100.0)
	goal = home
	if kind == "sweeper" and can_be_hit():
		zone.foes.erase(self)
		look_right = true
		set_mode("flee")


func set_mode(m: String) -> void:
	mode = m
	time = 0.0


# ------------------------------------------------------------ what it does

func _process(delta: float) -> void:
	time += delta
	frame_time += delta
	flash = maxf(0.0, flash - delta)
	if mode == "flee":
		_flee(delta)
		_show()
		return
	if mode == "dead":
		if fmod(time, 0.25) < delta:
			zone.fx.burst(position + Vector2(randf_range(-40, 40), randf_range(-100, -10)), CHIPS["clock"], 9, 110.0)
		if time > 1.8:
			_scatter()
			zone.explode(position, 0)
			queue_free()
		_show()
		return
	var was: float = position.x
	if push.length() > 4.0:
		position = zone.slide(position, push * delta, half()) if kind != "moth" else position + push * delta
		push = push.move_toward(Vector2.ZERO, 520.0 * delta)
	var hero: Hero = zone.hero
	if prey == null or not is_instance_valid(prey) or mode == "walk":
		prey = _choose()
	var to: Vector2 = prey.position - position
	# while the Tall One is awake, only the strays it called come at him
	var held: bool = id != "" and zone is ZoneStreet and (zone as ZoneStreet).clock_awake()
	var sees: bool = hero.awake() and not held and to.length() < float(d["sees"]) * (1.5 if alarmed else 1.0)
	match kind:
		"sweeper": _sweeper(delta, to, sees)
		"moth": _moth(delta, to, sees)
		"ram": _ram(delta, to, sees)
		"clock": _clock(delta, to, sees)
	if kind != "clock" and zone is ZoneStreet:
		var held_at: float = (zone as ZoneStreet).hold_back(was, position.x)
		if held_at != position.x and mode == "rush":
			set_mode("skid")
		position.x = held_at
	_touch(hero)
	if kind == "sweeper" and zone.mate != null and zone.mate.standing():
		_touch_mate(zone.mate)
	_show()


func _choose() -> Node2D:
	var m: Mate = zone.mate
	if kind != "sweeper" or m == null or not m.standing():
		return zone.hero
	# it doesn't change its mind for a step or two
	return m if position.distance_to(m.position) < position.distance_to(zone.hero.position) - (12.0 if prey != m else -12.0) else zone.hero


func _touch_mate(m: Mate) -> void:
	if mode in ["daze", "skid", "wound", "rest"]:
		return
	var b: Array = d["body"]
	if Rect2(position.x + b[0] + 4, position.y - 10, b[2] - 8, 14).has_point(m.position):
		m.struck(int(d["bite" if mode == "bite" else "touch"]), position, 190.0 if mode == "bite" else 120.0)


func _touch(hero: Hero) -> void:
	if not hero.awake() or mode in ["daze", "skid", "wound", "rest"]:
		return
	var b: Array = d["body"]
	var mine: Rect2 = Rect2(position.x + b[0] + 4, position.y - 10, b[2] - 8, 14)
	if kind == "moth":
		if mode != "dive" or height > 16.0:
			return
		mine = Rect2(position.x - 10, position.y - 8, 20, 14)
	if mine.has_point(hero.position):
		var hard: bool = mode in ["bite", "rush", "dive"]
		if hero.struck(int(d["bite" if hard else "touch"]), position, 210.0 if hard else 130.0, self) and kind in ["ram", "moth"]:
			set_mode("skid" if kind == "ram" else "rest")


func _go(delta: float, to: Vector2, speed: float) -> bool:
	var before: Vector2 = position
	if to.length() > 2.0:
		dir = to.normalized()
		if absf(dir.x) > 0.15:
			look_right = dir.x > 0.0
	var step: Vector2 = dir * speed * delta
	var fire: Vector2 = zone.call("fire_push", position + step) if zone.has_method("fire_push") and kind != "clock" else Vector2.ZERO
	position = zone.slide(position, step + fire * speed * 1.4 * delta, half())
	return position.distance_to(before) > speed * delta * 0.25


func _wander(delta: float) -> void:
	if position.distance_to(goal) < 6.0 or time > 5.0:
		time = 0.0
		goal = home + Vector2(randf_range(-90, 90), randf_range(-36, 36))
	if time > 1.2 and not _go(delta, goal - position, float(d["speed"]) * 0.5):
		time = 9.0


func _sweeper(delta: float, to: Vector2, sees: bool) -> void:
	match mode:
		"walk":
			if not sees:
				_wander(delta)
			elif to.length() < 46.0 and absf(to.y) < 22.0:
				set_mode("wind")
				look_right = to.x > 0.0
				Sound.play("charger_paw", 1.5)
			else:
				# it comes at him from the side
				_go(delta, to + Vector2(-34.0 * signf(to.x), 0) if absf(to.x) < 60.0 else to, float(d["speed"]))
		"wind":
			if time > 0.45:
				set_mode("bite")
				dir = to.normalized()
				Sound.play("whiff", 0.8)
		"bite":
			position = zone.slide(position, dir * 190.0 * delta, half())
			if time > 0.28:
				set_mode("rest")
		"rest":
			if time > 0.75:
				set_mode("walk")


func _moth(delta: float, to: Vector2, sees: bool) -> void:
	height = move_toward(height, 4.0 if mode == "dive" else 26.0, 90.0 * delta)
	match mode:
		"walk":
			var at: Vector2 = zone.hero.position + Vector2(cos(frame_time * 0.9 + home.x), sin(frame_time * 0.9 + home.x) * 0.55) * 84.0 if sees else home + Vector2(cos(frame_time * 0.5), sin(frame_time * 0.7)) * 50.0
			position = position.move_toward(at, float(d["speed"]) * (1.2 if sees else 0.6) * delta)
			look_right = to.x > 0.0
			if sees and time > 2.2 and to.length() < 120.0:
				set_mode("wind")
				Sound.play("torch", 1.5)
		"wind":
			if time > 0.4:
				set_mode("dive")
				dir = to.normalized()
				Sound.play("whiff", 1.4)
		"dive":
			position += dir * 210.0 * delta
			if time > 0.62:
				set_mode("rest")
		"rest":
			if time > 0.8:
				set_mode("walk")
	position = position.clamp(Vector2(20, 262), zone.extent - Vector2(20, 6))


func _ram(delta: float, to: Vector2, sees: bool) -> void:
	match mode:
		"walk":
			if not sees:
				_wander(delta)
			elif absf(to.y) < 14.0 and absf(to.x) < 230.0 and time > 0.6:
				set_mode("wind")
				look_right = to.x > 0.0
				Sound.play("charger_paw")
			else:
				_go(delta, Vector2(to.x * 0.25, to.y), float(d["speed"]))
				look_right = to.x > 0.0
		"wind":
			if time > 0.7:
				set_mode("rush")
				dir = Vector2.RIGHT if look_right else Vector2.LEFT
				ran = 0.0
				Sound.play("charger_rush")
		"rush":
			var before: Vector2 = position
			position = zone.slide(position, dir * 250.0 * delta, half())
			ran += 250.0 * delta
			if fmod(ran, 14.0) < 5.0:
				zone.fx.burst(position - dir * 20.0, ["b9b6ae", "8d8b86"], 1, 30.0, 30.0)
			if absf(position.x - before.x) < 1.0:
				set_mode("daze")
				zone.shake = 0.3
				Sound.play("charger_crash")
				zone.fx.burst(position + dir * 28.0 + Vector2(0, -16), ["ffffff", "8af0dc", "36b8b4", "b9b6ae"], 14, 120.0)
			elif ran > 300.0:
				set_mode("skid")
		"skid":
			position = zone.slide(position, dir * 60.0 * maxf(0.0, 0.5 - time) * delta, half())
			if time > 0.9:
				set_mode("walk")
		"daze":
			if time > 1.7:
				set_mode("walk")


## The Tall One. Three attacks, then the light it carries is too heavy: it sits down, and its eye goes dim.
func _clock(delta: float, to: Vector2, _sees: bool) -> void:
	if wave >= 0.0:
		wave += 170.0 * delta
		var flat: float = Vector2(to.x, to.y / 0.45).length()
		if absf(flat - wave) < 9.0:
			zone.hero.struck(2, position, 190.0, null)
		if wave > 190.0:
			wave = -1.0
	match mode:
		"walk":
			if not alarmed and to.length() > 250.0:
				return
			if not alarmed:
				alarmed = true
				time = 0.0
				Sound.play("boss_die", 1.5)
				zone.st.news.emit("The Tall One has seen you.", "")
			_go(delta, to + Vector2(0, -26), float(d["speed"]) * (1.0 if hp > 45 else 1.35))
			if time > (1.7 if hp > 45 else 1.1):
				if turns >= 3:
					turns = 0
					set_mode("wound")
					Sound.play("fall", 0.8)
				else:
					turns += 1
					var close: bool = to.length() < 120.0
					if turns == 2 and zone.foes.size() < 4:
						set_mode("chime")
						Sound.play("built", 0.6)
					else:
						set_mode("stomp_up" if close else "gaze")
						beam = zone.hero.position
						Sound.play("charger_paw" if close else "gaze", 0.8)
		"stomp_up":
			position = zone.slide(position, to.normalized() * 40.0 * delta, half())
			if time > 0.6:
				set_mode("stomp")
				wave = 10.0
				zone.shake = 0.35
				Sound.play("stomp")
				zone.fx.ring(position, 190.0, Color("c8a0ff"), 1.05)
				zone.fx.burst(position, ["8d8b86", "b9b6ae", "615f60"], 20, 170.0, 110.0)
		"stomp":
			if time > 0.7:
				set_mode("walk")
		"gaze":
			# the light finds him, stays where it found him a moment, and burns
			if time < 0.65:
				beam = beam.lerp(zone.hero.position, minf(1.0, 5.0 * delta))
			elif time < 1.35 and zone.hero.position.distance_to(beam) < 22.0 and time > 0.98:
				zone.hero.struck(2, position, 120.0, null)
			if time > 1.4:
				set_mode("walk")
		"chime":
			if time > 0.9:
				for s: float in [-1.0, 1.0]:
					var at: Vector2 = position + Vector2(74.0 * s, 24.0)
					if zone.can_stand(at):
						var f: Foe = Foe.make(zone, "sweeper", at)
						f.hp = 3
						f.alarmed = true
						zone.fx.ring(at, 26.0, Color("c8a0ff"))
				set_mode("walk")
		"wound":
			if time > 3.6:
				set_mode("walk")
				Sound.play("plate")


# ------------------------------------------------------------ how it looks

func _frame() -> int:
	var f: float = frame_time
	match kind:
		"sweeper":
			if mode == "flee":
				return 4 if time < 0.16 else 6 + int(time * 9.0) % 2
			return {"wind": 4, "bite": 5, "rest": 0}.get(mode, int(f * 7.0) % 4)
		"moth": return (4 + int(f * 14.0) % 2) if mode in ["dive", "wind"] else int(f * 11.0) % 4
		"ram":
			match mode:
				"wind": return 4 + int(f * 9.0) % 2
				"rush": return 6 + int(f * 14.0) % 4
				"daze", "skid": return 10
			return int(f * 6.0) % 4
	match mode:
		"stomp_up": return 4
		"stomp": return 5
		"gaze": return 6 + int(f * 6.0) % 2
		"wound": return 8
		"dead": return 9
		"chime": return int(f * 12.0) % 4
	return int(f * 5.0) % 4 if alarmed else 0


func _show() -> void:
	(_sprite.texture as AtlasTexture).region = Rect2(_frame() * _size.x, 0, _size.x, _size.y)
	_sprite.flip_h = not look_right and kind != "clock"
	var fx: float = _foot.x if not _sprite.flip_h else _size.x - _foot.x
	var jog: float = randf_range(-1, 1) if mode == "wind" else 0.0
	_sprite.position = Vector2(-fx + jog, -_foot.y - height)
	_mat.set_shader_parameter("flash", 0.85 if flash > 0.04 else 0.0)
	queue_redraw()


func _draw() -> void:
	if kind == "clock":
		Art.shadow(self, 54.0, 0.0, 0.35)
		if mode == "gaze":
			_draw_beam()
		return
	Art.shadow(self, {"sweeper": 17.0, "moth": 9.0, "ram": 30.0}[kind], 0.0, (0.42 if kind != "moth" else 0.3) * _sprite.modulate.a)
	if mode == "daze":
		for i: int in 3:
			var a: float = frame_time * 5.0 + i * TAU / 3.0
			draw_rect(Rect2((Vector2(cos(a) * 12.0 + (27.0 if look_right else -27.0), sin(a) * 4.0 - 40.0)).round(), Vector2(3, 3)), Color("ffe28a"))


func _draw_beam() -> void:
	var from: Vector2 = Vector2(0, -118)
	var at: Vector2 = beam - position
	var hot: bool = time > 0.98
	var c: Color = Color("ff7a3a") if hot else Color("ffe28a")
	var side: Vector2 = (at - from).orthogonal().normalized() * (20.0 if hot else 9.0)
	draw_colored_polygon(PackedVector2Array([from - side * 0.2, from + side * 0.2, at + side, at - side]), Color(c, 0.42 if hot else 0.20))
	draw_set_transform(at, 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, 22.0, Color(c, 0.55 if hot else 0.3), hot, -1.0 if hot else 2.0)
	draw_set_transform(Vector2.ZERO)
