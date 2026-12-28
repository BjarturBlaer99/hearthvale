class_name Mate
extends Person
## The one of the crew who came along. They walk where he walked, fight what comes at him, and sit down when
## they have had enough: nobody dies.

enum { FOLLOW, STRIKE, HURT, DOWN, LEAVE }

const RUN := 158.0

var d: Dictionary
var act: int = FOLLOW
var time: float = 0.0
var cool: float = 0.0
var safe: float = 0.0
var calm: float = 0.0
var push: Vector2 = Vector2.ZERO
var trail: Array[Vector2] = []
var foe: Foe
var hit: bool = false
var aim: Vector2 = Vector2.RIGHT
var stuck: float = 0.0
var ray: float = 0.0
var ray_to: Vector2 = Vector2.ZERO
var _tool: Sprite2D
var _light: Node2D
var _mat: ShaderMaterial


static func join(z: Zone, name_id: String, at: Vector2) -> Mate:
	var m: Mate = Mate.new()
	m.d = Db.crew(name_id)
	m._set_up(z, name_id)
	m.shy = true
	m.position = at
	m.doing = "mate"
	m._mat = Art.flash_material()
	m.sprite.material = m._mat
	m._tool = Sprite2D.new()
	m._tool.centered = false
	m.add_child(m._tool)
	m._light = Node2D.new()
	m._light.material = Art.bright_material()
	m._light.draw.connect(m._draw_ray)
	m.add_child(m._light)
	z.mate = m
	m._show()
	return m


func _word() -> String:
	match act:
		DOWN: return "Help %s up" % Db.person(who)["name"]
		LEAVE: return ""
	return "Talk" if foe == null else ""


func _spoken_to() -> void:
	if act == DOWN:
		Sound.play("heart")
		_get_up(2)
		return
	super()


func standing() -> bool:
	return act not in [DOWN, LEAVE]


func begin(what: int) -> void:
	act = what
	time = 0.0
	hit = false


# ------------------------------------------------------------ each moment

func _live(delta: float) -> void:
	time += delta
	cool -= delta
	safe -= delta
	ray -= delta
	walking = false
	if act == LEAVE:
		_leave(delta)
		return
	if zone.st.mate != who:
		_go_home()
		return
	if push.length() > 4.0:
		position = zone.slide(position, push * delta)
		push = push.move_toward(Vector2.ZERO, 620.0 * delta)
	_remember()
	match act:
		DOWN:
			if time > zone.st.down_time():
				_get_up(0)
			return
		HURT:
			if time > 0.24:
				begin(FOLLOW)
			return
		STRIKE:
			_strike_on()
			return
	if not zone.hero.awake():
		return
	foe = _pick()
	calm = 0.0 if foe != null else calm + delta
	if calm > 8.0 and zone.st.mate_hp < int(d["hp"]):
		calm = 0.0
		zone.st.mate_hp += 1
	if foe != null:
		_fight(delta)
	elif not _fetch(delta):
		_follow(delta)


## Where he has walked, so that they can walk there too.
func _remember() -> void:
	var h: Vector2 = zone.hero.position
	if trail.is_empty() or trail[-1].distance_to(h) > 8.0:
		trail.append(h)
		if trail.size() > 90:
			trail.pop_front()


func _follow(delta: float) -> void:
	var h: Vector2 = zone.hero.position
	var far: float = position.distance_to(h)
	if far < 32.0:
		trail.clear()
		stuck = 0.0
		if zone.hero.moving:
			_look_to(h)
		return
	if far > 400.0:
		_catch_up()
		return
	# on from the last place of his that they have reached, or to the nearest
	var on: int = 0
	for i: int in trail.size():
		if position.distance_to(trail[i]) < 10.0 or position.distance_to(trail[i]) < position.distance_to(trail[on]):
			on = i
	if position.distance_to(trail[on]) < 10.0 and on < trail.size() - 1:
		on += 1
	trail = trail.slice(on)
	if _step(trail[0], RUN if far > 80.0 else 96.0, delta):
		stuck = 0.0
	else:
		stuck += delta
		if stuck > 0.9:
			_catch_up()


## Lost, or held up by something: they turn up again a few steps behind him.
func _catch_up() -> void:
	stuck = 0.0
	position = zone.beside(zone.hero.position)
	trail.clear()


## A step towards a place. Returns whether it got them anywhere.
func _step(to: Vector2, speed: float, delta: float) -> bool:
	var before: Vector2 = position
	var by: Vector2 = (to - position).limit_length(speed * delta)
	if by.length() < 0.05:
		return true
	_look_to(to)
	position = zone.slide(position, by)
	walking = true
	stride += delta * speed * 0.088
	return position.distance_to(before) > by.length() * 0.3


# ------------------------------------------------------------ fighting

## What to go for: the nearest thing near him that a blow can hurt just now.
func _pick() -> Foe:
	var h: Vector2 = zone.hero.position
	if position.distance_to(h) > 210.0:
		return null
	var best: Foe = null
	for f: Foe in zone.foes:
		if not f.can_be_hit() or f.position.distance_to(h) > 175.0:
			continue
		if (f.kind == "ram" and f.mode not in ["daze", "skid"]) or (f.kind == "clock" and f.mode != "wound"):
			continue
		if best == null or f.position.distance_to(position) < best.position.distance_to(position):
			best = f
	return best


func _fight(delta: float) -> void:
	var to: Vector2 = foe.position - position
	var speed: float = float(d["speed"])
	if d.has("keeps"):
		var clear: bool = _clear_to(foe.position)
		if to.length() < float(d["keeps"]) and cool > 0.0:
			_step(position - to, speed * 0.8, delta)
			_look_to(foe.position)
		elif to.length() > float(d["reach"]) or not clear:
			_near(foe.position, speed, delta)
		else:
			_look_to(foe.position)
			if cool <= 0.0:
				_wind_up(to)
		return
	var b: Rect2 = foe.body()
	var gap: float = maxf(0.0, absf(to.x) - b.size.x * 0.5)
	if gap < float(d["reach"]) * 0.6 and absf(to.y) < 17.0:
		_look_to(foe.position)
		if cool <= 0.0:
			_wind_up(to)
	else:
		var side: float = -1.0 if to.x > 0.0 else 1.0
		_near(foe.position + Vector2(side * (b.size.x * 0.5 + float(d["reach"]) * 0.35), 0), speed, delta)


## Towards a place, round what is in the way as well as they can.
func _near(at: Vector2, speed: float, delta: float) -> void:
	if _step(at, speed, delta):
		stuck = maxf(0.0, stuck - delta)
		return
	stuck += delta
	if stuck > 0.35:
		_step(position + (at - position).orthogonal() * (1.0 if int(clock) % 2 == 0 else -1.0), speed, delta)
	if stuck > 1.6:
		_catch_up()


func _clear_to(at: Vector2) -> bool:
	var n: int = int(position.distance_to(at) / 10.0)
	for i: int in range(1, n):
		if not zone.can_stand(position.lerp(at, float(i) / n), Vector2(1, 1)):
			return false
	return true


func _wind_up(to: Vector2) -> void:
	aim = to.normalized() if to != Vector2.ZERO else Vector2.RIGHT
	begin(STRIKE)
	if d.has("keeps"):
		Sound.play("torch", 1.7)


func _strike_on() -> void:
	var there: bool = is_instance_valid(foe) and foe in zone.foes and foe.can_be_hit()
	if not hit and d.has("keeps") and there:
		aim = (foe.position - position).normalized()
		_look_to(foe.position)
	if not hit and time >= float(d["wind"]):
		hit = true
		if d.has("keeps"):
			_shoot(there)
		else:
			_blow(there)
	if time >= float(d["time"]):
		cool = float(d["rest"]) * randf_range(0.9, 1.2)
		begin(FOLLOW)


func _blow(there: bool) -> void:
	Sound.play("sword", 0.72 if float(d["damage"]) > 1.0 else 1.35)
	var long: float = float(d["reach"])
	zone.fx.trail(position + _paw() * 0.6 + Vector2(0, -5), _angle(0.0), _angle(1.0), long * 0.4, long, Color("9af4ff"), 0.2)
	if there:
		var b: Rect2 = foe.body()
		var c: Vector2 = position + Vector2(0, -14)
		if c.distance_to(c.clamp(b.position, b.end)) < long + 6.0:
			foe.struck(int(d["damage"]), aim, float(d["push"]), false, self)


func _shoot(there: bool) -> void:
	Sound.play("arrow", 0.6)
	ray = 0.22
	ray_to = (foe.body().get_center() - position) if there else aim * float(d["reach"])
	if there:
		foe.struck(int(d["damage"]), aim, float(d["push"]), false, self)
	zone.fx.burst(position + ray_to, ["ffb43a", "fff0a8", "ffffff"], 8, 70.0, 60.0)


## Something hits them. Returns whether it hurt.
func struck(halves: int, from: Vector2, shove: float) -> bool:
	if safe > 0.0 or not standing():
		return false
	zone.st.mate_hp = maxi(0, zone.st.mate_hp - halves)
	safe = 0.9
	calm = 0.0
	push = (position - from).normalized() * shove
	Sound.play("hurt", 1.25)
	begin(HURT)
	if zone.st.mate_hp <= 0:
		begin(DOWN)
		foe = null
		zone.st.flags["mate_down"] = true
		Sound.play("fall")
		zone.st.news.emit("%s has to sit down a while." % Db.person(who)["name"], "")
	return true


func _get_up(more: int) -> void:
	zone.st.mate_hp = mini(int(d["hp"]), int(d["hp"]) / 2 + more)
	safe = 1.0
	zone.fx.burst(position + Vector2(0, -16), ["f7a8c0", "ffd3df", "ffffff"], 8, 50.0, 60.0)
	begin(FOLLOW)


# ------------------------------------------------------------ picking things up

## Pip brings him what lies about. Not what he put down himself, nor what is his to find.
func _fetch(delta: float) -> bool:
	if not d.get("fetches", false):
		return false
	var best: Drop = null
	for n: Node in zone.sorted.get_children():
		if n is Drop and not n.is_queued_for_deletion():
			var o: Drop = n
			if o.wait > 0.0 or o.left_by_him or Db.item(o.id)["type"] == "key" or o.id == "heart_piece" or zone.st.room(o.id) < 1:
				continue
			if o.position.distance_to(zone.hero.position) < 150.0 and zone.can_stand(o.position) and (best == null or o.position.distance_to(position) < best.position.distance_to(position)):
				best = o
	if best == null:
		return false
	if best.position.distance_to(position) < 12.0:
		best.picked_up()
	elif not _step(best.position, 118.0, delta):
		stuck += delta
		if stuck > 1.2:
			stuck = 0.0
			best.left_by_him = true
	return true


# ------------------------------------------------------------ going home

func _go_home() -> void:
	zone.mate = null
	if zone.key != "street":
		zone.things.erase(self)
		var p: Person = Person.make(zone, who)
		p.away = false
		p.visible = true
		zone.solids.erase(p)
		p.position = position
		p.doing = ""
		p.settled = false
		queue_free()
		return
	begin(LEAVE)


## Off along the street towards the door, and out of sight.
func _leave(delta: float) -> void:
	_step(Vector2(304, maxf(position.y - 10.0, 262.0)), 100.0, delta)
	modulate.a = clampf(1.8 - time, 0.0, 1.0)
	if time > 1.8:
		zone.remove_thing(self)


# ------------------------------------------------------------ how they look

func _pose() -> String:
	match act:
		DOWN: return "sit_blink" if fmod(clock, 1.6) > 0.5 else "sit"
		HURT: return "hurt"
		STRIKE:
			if d.has("keeps"):
				return "aim"
			return "swing_0" if not hit else ("swing_1" if time - float(d["wind"]) < 0.12 else "swing_2")
	if walking:
		return "walk_%d" % (int(stride) % 6)
	return super()


func _paw() -> Vector2:
	var h: Variant = Art.info("people")["hands"][who].get("%s/%s" % [way(), pose])
	if h == null:
		return Vector2(8, -12)
	return Vector2(-h["near"][0] if face == "left" else h["near"][0], h["near"][1])


## Where the hook or the cutter is, in degrees, a share t of the way through a blow.
func _angle(t: float) -> float:
	var sweep: float = lerpf(-110.0, 60.0, 1.0 - pow(1.0 - clampf(t, 0.0, 1.0), 2.0))
	match face:
		"right": return sweep
		"left": return 180.0 - sweep
		"down": return 90.0 - sweep
	return -90.0 + sweep


func _show() -> void:
	super()
	if _tool == null:
		return
	_mat.set_shader_parameter("flash", 0.85 if act == HURT and time < 0.08 else 0.0)
	sprite.visible = act in [HURT, DOWN] or safe <= 0.0 or int(safe * 14.0) % 2 == 0
	_tool.visible = act == STRIKE
	if act == STRIKE:
		var turn: float = rad_to_deg(aim.angle()) if d.has("keeps") else _angle(0.0 if not hit else (time - float(d["wind"])) / 0.18)
		var n: int = int(Art.info("items")["angles"])
		_tool.texture = Art.piece("held/" + str(d["tool"]), Rect2(posmod(roundi(turn / (360.0 / n)), n) * 64, 0, 64, 64))
		_tool.position = _paw() - Vector2(32, 32)
		_tool.show_behind_parent = false
		_tool.z_index = 0
		move_child(_tool, 0 if face == "up" else get_child_count() - 1)
	_light.queue_redraw()


## Old Bram's beam: a thread of light while he aims, and then all of it at once.
func _draw_ray() -> void:
	if not d.has("keeps"):
		return
	var from: Vector2 = _paw() + aim * 22.0
	if act == STRIKE and not hit and is_instance_valid(foe):
		_light.draw_line(from, foe.body().get_center() - position, Color("ffb43a", 0.35 + 0.3 * sin(time * 40.0)), 1.0)
		_light.draw_rect(Rect2((from - Vector2(2, 2)).round(), Vector2(5, 5)), Color("fff0a8", clampf(time * 2.0, 0.0, 1.0)))
	elif ray > 0.0:
		var a: float = ray / 0.22
		_light.draw_line(from, ray_to, Color("ffb43a", 0.8 * a), 5.0)
		_light.draw_line(from, ray_to, Color("fff0a8", a), 3.0)
		_light.draw_line(from, ray_to, Color(1, 1, 1, a), 1.0)
