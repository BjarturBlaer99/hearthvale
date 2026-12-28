class_name Person
extends Thing
## One of the crew. At home they keep hours of their own: they work, sit together of an evening and sleep, and
## walk from one place to the next. Whoever is out with him is a Mate instead.

const PACE := 56.0
const S := 56

var zone: Zone
var who: String = ""
var face: String = "down"
var pose: String = "rest"
var clock: float = 0.0
var speaking: bool = false
var stride: float = 0.0
var walking: bool = false
## What they are about, as State.spot_of says it, with the name of the work.
var doing: String = ""
var route: Array[Vector2] = []
## In another zone, or on the way out of this one.
var away: bool = false
var settled: bool = false
var turned: float = 0.0
## Whoever carries things goes from one end of their work to the other: whether they are at the far end or on the way
## there, and how long they stay.
var far: bool = false
var lull: float = 4.0
var _nap: Sprite2D
var _drone: Sprite2D
var _load: Sprite2D


## One of them, already where they should be at this hour.
static func make(z: Zone, name_id: String) -> Person:
	var p: Person = Person.new()
	p._set_up(z, name_id)
	p.doing = p._about()
	var at: Array = z.st.place_of(name_id)
	if at[0] == z.key:
		p.position = Vector2(at[1], at[2])
		p._settle()
	else:
		p._go_out()
	p._show()
	return p


func _set_up(z: Zone, name_id: String) -> void:
	zone = z
	who = name_id
	id = name_id
	clock = randf() * 3.0
	shadow_half = 11.0
	spot = Rect2(-9, -5, 18, 8)
	picture(Art.piece("people/" + name_id, Rect2(0, 0, S, S)), Vector2(28, 50))
	z.sorted.add_child(self)
	z.things.append(self)
	hidden_word = _word
	on_use = _spoken_to


func _word() -> String:
	return "" if away or (settled and doing == "bed") else "Talk"


func _spoken_to() -> void:
	if not _sits():
		_look_to(zone.hero.position)
		turned = 1.6
		_show()
	zone.main.talk_to(self)


func _sits() -> bool:
	return settled and doing in ["stove", "tree"]


func _about() -> String:
	var s: String = zone.st.spot_of(who)
	return "work " + zone.st.job_of(who) if s == "work" else s


func _look_to(at: Vector2) -> void:
	var d: Vector2 = at - position
	if absf(d.x) > absf(d.y):
		face = "right" if d.x > 0.0 else "left"
	else:
		face = "down" if d.y > 0.0 else "up"


func _process(delta: float) -> void:
	super(delta)
	clock += delta
	turned -= delta
	_live(delta)
	_show()


# ------------------------------------------------------------ their day at home

func _live(delta: float) -> void:
	if zone.st.mate == who:
		zone.things.erase(self)
		zone.solids.erase(self)
		Mate.join(zone, who, zone.hero.position if away else position)
		queue_free()
		return
	if _about() != doing:
		_set_out()
	if not route.is_empty():
		_walk(delta)
	elif settled and not away:
		_stand()
		if doing.begins_with("work") and not zone.st.hungry:
			_work(delta)


## Off to the next place, here or in another zone.
func _set_out() -> void:
	var in_bed: bool = settled and doing == "bed"
	doing = _about()
	far = false
	var to: Array = zone.st.place_of(who)
	settled = false
	zone.solids.erase(self)
	if away:
		if to[0] != zone.key:
			return
		away = false
		visible = true
		position = zone.way_in()
	elif in_bed:
		var bed: Array = zone.st.bed_of(who)["bed"]
		position = Vector2(bed[1], bed[2])
	route = zone.way_for(position, Vector2(to[1], to[2]) if to[0] == zone.key else zone.way_in())


func _walk(delta: float) -> void:
	walking = true
	stride += delta * 7.0
	_look_to(route[0])
	position = position.move_toward(route[0], PACE * delta)
	if position.distance_to(route[0]) > 0.5:
		return
	route.pop_front()
	if route.is_empty():
		walking = false
		if zone.st.place_of(who)[0] == zone.key:
			_settle()
		else:
			_go_out()


func _go_out() -> void:
	away = true
	visible = false
	settled = false


## Where they stand just now, or are on the way to.
func _here() -> Array:
	return zone.st.job(who)["to"] if far else zone.st.place_of(who)


func _settle() -> void:
	settled = true
	lull = randf_range(4.0, 7.0)
	face = _here()[3]
	if doing == "bed":
		var l: Array = zone.st.bed_of(who)["lies"]
		position = Vector2(l[0], l[1])


## Once he is out of the way they fill the ground they stand on.
func _stand() -> void:
	if turned <= 0.0 and not _sits():
		face = _here()[3]
	if doing != "bed" and not zone.solids.has(self):
		var r: Rect2 = Rect2(position + spot.position, spot.size)
		if not r.grow_individual(8, 4, 8, 4).has_point(zone.hero.position):
			zone.solids[self] = r


func _work(delta: float) -> void:
	lull -= delta
	if lull <= 0.0 and turned <= 0.0 and zone.st.job(who).has("to"):
		# with a load to the far end, and back for the next
		far = not far
		settled = false
		zone.solids.erase(self)
		route = zone.way_for(position, Vector2(_here()[1], _here()[2]))
		return
	var chips: Array = zone.st.job(who).get("chips", [])
	if not chips.is_empty() and turned <= 0.0 and fmod(clock, 1.3) < delta:
		var side: Vector2 = Hero.SIDES[face]
		zone.fx.burst(position + side * 17.0 + Vector2(0, -15), chips, 4, 34.0, 44.0)


# ------------------------------------------------------------ how they look

func _pose() -> String:
	if walking:
		return "walk_%d" % (int(stride) % 6)
	if _sits():
		return "sit_blink" if fmod(clock, 4.1) > 3.9 else "sit"
	if settled and doing.begins_with("work") and not zone.st.hungry and turned <= 0.0:
		return "work_1" if fmod(clock, 1.3) < 0.34 else "work_0"
	if fmod(clock, 3.7) > 3.55:
		return "blink"
	return "breathe" if fmod(clock, 1.8) > 0.9 else "rest"


func way() -> String:
	return face if face in ["down", "up"] else "side"


func _show() -> void:
	pose = _pose()
	var asleep: bool = settled and doing == "bed" and not away
	sprite.visible = not asleep
	_show_nap(asleep)
	if asleep:
		return
	var col: int = (Art.info("people")["names"] as Array).find(pose)
	(sprite.texture as AtlasTexture).region = Rect2(col * S, ["down", "up", "side"].find(way()) * S, S, S)
	sprite.flip_h = face == "left"
	_show_load(far and walking)
	_show_drone(settled and doing.begins_with("work") and not zone.st.hungry and bool(zone.st.job(who).get("drone", false)))


func _show_nap(on: bool) -> void:
	if shadow_half != (0.0 if on else 11.0):
		shadow_half = 0.0 if on else 11.0
		queue_redraw()
	if not on:
		if _nap != null:
			_nap.visible = false
		return
	var bed: Dictionary = zone.st.bed_of(who)
	var l: Array = bed["lies"]
	if _nap == null:
		var t: Texture2D = Art.tex("people/" + bed["asleep"])
		_nap = Sprite2D.new()
		_nap.centered = false
		_nap.texture = Art.piece("people/" + bed["asleep"], Rect2(0, 0, t.get_width() / 2, t.get_height()))
		_nap.position = -Vector2(l[2], l[3])
		add_child(_nap)
	_nap.visible = true
	var r: AtlasTexture = _nap.texture
	r.region.position.x = r.region.size.x if fmod(clock, 2.6) > 1.3 else 0.0


## What somebody carries, held before them.
func _show_load(on: bool) -> void:
	if _load == null:
		if not on:
			return
		_load = Sprite2D.new()
		_load.texture = Art.tex("props/haul")
		add_child(_load)
	_load.visible = on
	_load.z_index = -1 if face == "up" else 0
	_load.position = {"left": Vector2(-13, -17), "right": Vector2(13, -17), "down": Vector2(0, -15), "up": Vector2(0, -20)}[face] - Vector2(0, int(stride) % 2)


## Pip's little drone, on its way up to the vent or down from it.
func _show_drone(on: bool) -> void:
	if _drone == null:
		if not on:
			return
		_drone = Sprite2D.new()
		add_child(_drone)
	_drone.visible = on
	_drone.texture = Art.piece("held/drone", Rect2(16 if fmod(clock, 0.5) > 0.25 else 0, 0, 16, 16))
	_drone.position = Vector2(sin(clock * 0.9) * 15.0, -60.0 - 9.0 * sin(clock * 0.55)).round()
