class_name Zone
extends Node2D
## A zone: its picture, the ground he can walk on, what stands on it and who moves about.

var main: Main
var st: State
var key: String = ""
var extent: Vector2 = Vector2(640, 360)
## How far above its ground the view may rise (less than nothing): the sky of the street.
var top: float = 0.0
var walk: Array[PackedVector2Array] = []
## Whatever fills ground: any key, and the ground it fills.
var solids: Dictionary = {}
var under: Node2D
var sorted: Node2D
var fx: Fx
var over: Node2D
var tint: CanvasModulate
var things: Array[Thing] = []
var foes: Array[Foe] = []
var hero: Hero
## Who of the crew is out with him.
var mate: Mate
var lights: Array[Dictionary] = []
var shake: float = 0.0
var cam: Vector2 = Vector2.ZERO


func setup(m: Main, s: State) -> void:
	main = m
	st = s
	under = Node2D.new()
	add_child(under)
	sorted = Node2D.new()
	sorted.y_sort_enabled = true
	add_child(sorted)
	fx = Fx.new()
	add_child(fx)
	over = Node2D.new()
	add_child(over)
	tint = CanvasModulate.new()
	add_child(tint)
	hero = Hero.new()
	hero.zone = self
	hero.st = s
	build()
	sorted.add_child(hero)
	for l: Array in st.lying.get(key, []):
		drop(l[0], int(l[1]), Vector2(float(l[2]), float(l[3]))).left_by_him = true
	st.lying.erase(key)


## Each zone lays out its own ground and things here.
func build() -> void:
	pass


## Called when he has come in, by which way.
func entered(_from: String) -> void:
	pass


## The crew who are here at this hour, and whoever is with him.
func bring_crew() -> void:
	if st.mate != "":
		Mate.join(self, st.mate, beside(hero.position))
	if key != "street":
		for who: String in st.cats():
			if who != st.mate:
				Person.make(self, who)


## A place to stand a step or two from another.
func beside(at: Vector2) -> Vector2:
	for by: Vector2 in [-hero.ahead() * 26.0, Vector2(26, 0), Vector2(-26, 0), Vector2(0, 18), Vector2(0, -18)]:
		if can_stand(at + by) and can_stand(at + by * 0.5):
			return at + by
	return at


## Where one of the crew comes in from the rest of the bunker, and the way they walk to a place in here.
func way_in() -> Vector2:
	return Vector2.ZERO


func way_for(_from: Vector2, to: Vector2) -> Array[Vector2]:
	return [to]


func tune() -> String:
	return "homestead"


func words() -> String:
	return ""


# ------------------------------------------------------------ laying things out

func backdrop(t: Texture2D, at: Vector2 = Vector2.ZERO, wide: int = 320) -> void:
	# in pieces, so that no piece is lit by more lamps than the engine allows
	for x: int in range(0, t.get_width(), wide):
		var s: Sprite2D = Sprite2D.new()
		var a: AtlasTexture = AtlasTexture.new()
		a.atlas = t
		a.region = Rect2(x, 0, mini(wide, t.get_width() - x), t.get_height())
		s.texture = a
		s.centered = false
		s.position = at + Vector2(x, 0)
		s.z_index = -10
		under.add_child(s)


func floor_rect(x0: float, y0: float, x1: float, y1: float) -> void:
	walk.append(PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)]))


func thing(id: String, at: Vector2, word: String = "", flat: bool = false) -> Thing:
	var t: Thing = Thing.new()
	t.id = id
	t.position = at
	t.word = word
	(under if flat else sorted).add_child(t)
	things.append(t)
	return t


func fill(t: Thing, r: Rect2) -> Thing:
	t.solid = r
	t.spot = r
	solids[t] = Rect2(t.position + r.position, r.size)
	return t


func remove_thing(t: Thing) -> void:
	things.erase(t)
	solids.erase(t)
	t.queue_free()


func prop(name: String, at: Vector2, ground: Rect2 = Rect2(), word: String = "") -> Thing:
	var t: Thing = thing(name, at, word)
	t.picture(Art.tex("props/" + name), Art.prop_foot(name))
	if ground.size != Vector2.ZERO:
		fill(t, ground)
	return t


func light(at: Vector2, radius: float, colour: Color, always: bool = false, on: Node2D = null) -> PointLight2D:
	var l: PointLight2D = PointLight2D.new()
	l.texture = Art.tex("ui/glow")
	l.texture_scale = radius / 64.0
	l.color = colour
	l.position = at
	# mixed, not added: a spot goes to its lamplit colour and no further, however many lamps reach it
	l.blend_mode = Light2D.BLEND_MODE_MIX
	l.enabled = false
	(on if on != null else over).add_child(l)
	lights.append({"node": l, "colour": colour, "always": always})
	return l


func set_dark(dark: float, night: Color) -> void:
	tint.color = Color.WHITE.lerp(night, dark)
	for l: Dictionary in lights:
		if is_instance_valid(l["node"]):
			(l["node"] as PointLight2D).color = tint.color.lerp(l["colour"], dark)
			(l["node"] as PointLight2D).enabled = dark > 0.02
	lights = lights.filter(func(l: Dictionary) -> bool: return is_instance_valid(l["node"]))


func drop(id: String, n: int, at: Vector2) -> Drop:
	var d: Drop = Drop.make(self, id, n, at)
	sorted.add_child(d)
	return d


## Notes what lies on the ground, so that it lies there when he comes back.
func keep_lying() -> void:
	var list: Array = []
	for n: Node in sorted.get_children():
		if n is Drop and not n.is_queued_for_deletion():
			var d: Drop = n
			list.append([d.id, d.n, roundf(d.position.x), roundf(d.position.y)])
	st.lying[key] = list.slice(-60)


# ------------------------------------------------------------ the ground

func can_stand(p: Vector2, half: Vector2 = Vector2(7, 3), skip: Variant = null) -> bool:
	var inside: bool = false
	for poly: PackedVector2Array in walk:
		if Geometry2D.is_point_in_polygon(p, poly):
			inside = true
			break
	if not inside:
		return false
	for k: Variant in solids:
		if not (k is Object and skip is Object and k == skip) and (solids[k] as Rect2).grow_individual(half.x, half.y, half.x, half.y).has_point(p):
			return false
	return true


## Moves a body along the ground, sliding along what is in its way.
func slide(p: Vector2, by: Vector2, half: Vector2 = Vector2(7, 3), skip: Variant = null) -> Vector2:
	var steps: int = maxi(1, ceili(maxf(absf(by.x), absf(by.y)) / 2.0))
	var d: Vector2 = by / steps
	for i: int in steps:
		if can_stand(p + d, half, skip):
			p += d
			continue
		var moved: bool = false
		if d.x != 0.0 and can_stand(p + Vector2(d.x, 0), half, skip):
			p.x += d.x
			moved = true
		if d.y != 0.0 and can_stand(p + Vector2(0, d.y), half, skip):
			p.y += d.y
			moved = true
		if not moved:
			# a slanting edge: give a little to one side
			var side: Vector2 = Vector2(-signf(d.y), signf(d.x)) if absf(d.x) < 0.01 or absf(d.y) < 0.01 else Vector2.ZERO
			for k: float in [1.0, -1.0]:
				if side != Vector2.ZERO and can_stand(p + d + side * k * 1.5, half, skip):
					p += d * 0.6 + side * k * 1.5 if can_stand(p + d * 0.6 + side * k * 1.5, half, skip) else d + side * k * 1.5
					break
	return p


## The thing he would use, standing where he stands and facing as he faces.
func in_front(tooled: String = "") -> Thing:
	var p: Vector2 = hero.position + hero.ahead() * 14.0
	var best: Thing = null
	var shy: Thing = null
	var near: float = 15.0
	for t: Thing in things:
		if tooled == "" and (not t.on_use.is_valid() or t.says() == ""):
			continue
		if tooled != "" and not t.on_tool.is_valid():
			continue
		var d: float = t.distance_to(p)
		if t.shy:
			shy = t if d < 15.0 else shy
		elif d < near:
			near = d
			best = t
	return best if best != null else shy


## Works with the tool, or the seed, in his hand on what is before him. "" when something was done.
func work(id: String) -> String:
	var t: Thing = in_front(id)
	return "no" if t == null else str(t.on_tool.call(id))


# ------------------------------------------------------------ blows

## A blow of his: whatever its slice touches is struck once. Returns whether anything was.
func strike(centre: Vector2, angle: float, arc: float, reach: float, damage: int, push: float, already: Array) -> bool:
	var any: bool = false
	for f: Foe in foes.duplicate():
		if f in already or not f.can_be_hit():
			continue
		var near: Vector2 = centre.clamp(f.body().position, f.body().end)
		if centre.distance_to(near) <= reach and (arc >= 359.0 or centre.distance_to(near) < 8.0 or absf(angle_difference(deg_to_rad(angle), (near - centre).angle())) <= deg_to_rad(arc * 0.5)):
			already.append(f)
			f.struck(damage, (f.position - hero.position).normalized(), push)
			any = true
	for t: Thing in things.duplicate():
		if t in already or not t.on_blow.is_valid():
			continue
		var at: Vector2 = t.position + Vector2(0, -8)
		if centre.distance_to(at) <= reach + 4.0 and (arc >= 359.0 or absf(angle_difference(deg_to_rad(angle), (at - centre).angle())) <= deg_to_rad(arc * 0.5 + 12.0)):
			already.append(t)
			any = t.on_blow.call((t.position - hero.position).normalized()) or any
	return any


func explode(at: Vector2, damage: int) -> void:
	Sound.play("bomb")
	shake = 0.35
	fx.ring(at, 60.0, Color("8af0ff"))
	fx.burst(at + Vector2(0, -8), ["ffffff", "8af0ff", "3fd8e0", "9d6bf0", "5c606c", "c8d2ce"], 34, 170.0, 190.0)
	for f: Foe in foes.duplicate():
		if at.distance_to(at.clamp(f.body().position, f.body().end)) < 52.0:
			f.struck(damage, (f.position - at).normalized(), 200.0, true)
	if at.distance_to(hero.position) < 44.0:
		hero.struck(2, at, 160.0, null)
	for t: Thing in things.duplicate():
		if t.has_meta("bomb") and t.distance_to(at) < 46.0:
			(t.get_meta("bomb") as Callable).call()


func foe_gone(f: Foe) -> void:
	foes.erase(f)


# ------------------------------------------------------------ the view

func _process(delta: float) -> void:
	shake = maxf(0.0, shake - delta)
	look()


func look() -> void:
	var c: Vector2 = view(hero.position)
	cam = c.clamp(Vector2(0, top), extent - Vector2(640, 360))
	var jog: Vector2 = Vector2(randi_range(-2, 2), randi_range(-2, 2)) if shake > 0.0 else Vector2.ZERO
	position = -cam.round() + jog


func view(at: Vector2) -> Vector2:
	return at - Vector2(320, 200)
