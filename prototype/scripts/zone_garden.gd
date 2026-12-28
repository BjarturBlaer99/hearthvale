class_name ZoneGarden
extends Zone
## The garden under the city: four stone beds, a cherry tree and the machine sun it all grew by.

const SPOTS: Array[Vector2] = [
	Vector2(216, 231), Vector2(236, 231), Vector2(256, 231), Vector2(384, 231), Vector2(404, 231), Vector2(424, 231),
	Vector2(160, 344), Vector2(182, 344), Vector2(204, 344), Vector2(226, 344), Vector2(414, 344), Vector2(436, 344), Vector2(458, 344), Vector2(480, 344)]

var plants: Array[Sprite2D] = []
var soil: Array[Polygon2D] = []
var night: Sprite2D
var nest: Thing
var sun: Sprite2D
var lit: Array[Sprite2D] = []
var dawn: float = 0.0
var blooms: bool = false
var tree: Thing
var falling: Node2D
var time: float = 0.0
var wet_beds: int = 0


func tune() -> String:
	return "homestead"


func words() -> String:
	return "The Garden"


func build() -> void:
	extent = Vector2(640, 360)
	backdrop(Art.tex("garden"))
	night = _over("garden_night")
	walk.append(PackedVector2Array([Vector2(184, 212), Vector2(456, 212), Vector2(604, 358), Vector2(36, 358)]))
	for r: Rect2 in [Rect2(200, 224, 72, 20), Rect2(368, 224, 72, 20), Rect2(136, 320, 110, 40), Rect2(120, 336, 20, 24), Rect2(394, 320, 110, 40), Rect2(500, 336, 20, 24), Rect2(304, 258, 28, 9)]:
		solids[r] = r
	tree = thing("tree", Vector2(316, 264))
	tree.picture(Art.tex("props/tree"), Vector2(76, 134))
	for i: int in SPOTS.size():
		_bed(i)
	var way: Thing = thing("way", Vector2(209, 212), "Go in", true)
	way.spot = Rect2(-15, -8, 30, 8)
	way.on_use = func() -> void: main.go("bunker", "garden")
	var paint: Thing = thing("sun", Vector2(320, 212), "", true)
	paint.spot = Rect2(-36, -10, 72, 8)
	paint.hidden_word = func() -> String: return "Set the sun core" if st.count("spring") > 0 else ("Look at the sun" if st.flags.has("sun_wound") else "Look at the dead sun")
	paint.on_use = _use_sun
	if st.flags.has("sun_wound"):
		dawn = 1.0
		_wake_sun()
	_pickup("hoe", Vector2(166, 262), "took_hoe", "You took the Light Hoe.")
	_pickup("watering_can", Vector2(470, 262), "took_can", "You took the Mist Can.")
	if st.is_built("feast"):
		_over("garden_lights").material = Art.bright_material()
	for i: int in 2:
		if not st.is_gone("petal%d" % i) and not main.feasting:
			var p: Thing = thing("petal%d" % i, [Vector2(268, 286), Vector2(366, 268)][i], "Pick up")
			p.picture(Art.tex("petal"), Vector2(6, 10))
			p.on_use = func() -> void:
				if st.room("blossom") > 0:
					st.give("blossom")
					st.clear_place(p.id, 1)
					Sound.play("take_up")
					remove_thing(p)
	if st.flags.has("hens"):
		_bring_hens()
	refresh()


## Whom he sees when he looks up from his plate, and who sits with their back to us.
const GUESTS: Dictionary = {"hazel": [216, 292], "tilda": [266, 292], "bram": [374, 292], "fern": [424, 292], "dot": [258, 332], "soot": [296, 332], "pip": [344, 332], "button": [384, 332]}


## The long table under the tree, and all of them round it.
func bring_crew() -> void:
	if not main.feasting:
		super()
		return
	prop("feast_table", Vector2(320, 318), Rect2(-132, -38, 264, 38))
	for who: String in GUESTS:
		sorted.add_child(Guest.make(main, who, Vector2(GUESTS[who][0], GUESTS[who][1]), GUESTS[who][1] > 318))
	hero.begin(Hero.STILL, 99.0)
	for t: Thing in things:
		if t is Hen:
			t.position = [Vector2(170, 306), Vector2(478, 312)][(t as Hen).index]
			(t as Hen).goal = t.position


func _over(name: String) -> Sprite2D:
	var s: Sprite2D = Sprite2D.new()
	s.texture = Art.tex(name)
	s.centered = false
	s.z_index = -9
	under.add_child(s)
	return s


func _pickup(id: String, at: Vector2, flag: String, text: String) -> void:
	if st.flags.has(flag):
		return
	var t: Thing = thing(id, at, "Take")
	t.picture(Art.icon(id), Vector2(13, 20))
	t.shadow_half = 8.0
	t.on_use = func() -> void:
		st.flags[flag] = true
		st.add(id)
		if id == "watering_can":
			st.can_water = 10
		remove_thing(t)
		hero.hold_up(id, text)


func _bed(i: int) -> void:
	var dark: Polygon2D = Polygon2D.new()
	var w: float = 9.0 if i < 6 else 10.0
	var h: float = 7.0 if i < 6 else 14.0
	dark.polygon = PackedVector2Array([Vector2(-w, -h), Vector2(w, -h), Vector2(w, 0), Vector2(-w, 0)])
	dark.position = SPOTS[i] + Vector2(0, 1 if i < 6 else 4)
	dark.z_index = -8
	under.add_child(dark)
	for k: int in 3:
		var l: Line2D = Line2D.new()
		var y: float = -h + (k + 0.7) * h / 3.0
		l.points = PackedVector2Array([Vector2(-w + 1, y), Vector2(w - 1, y)])
		l.width = 1.0
		dark.add_child(l)
	soil.append(dark)
	var t: Thing = thing("bed%d" % i, SPOTS[i] + Vector2(0, 0.0 if i < 6 else -4.0))
	t.spot = Rect2(-7, -8, 14, 10) if i < 6 else Rect2(-9, -22, 18, 20)
	var s: Sprite2D = Sprite2D.new()
	s.centered = false
	t.add_child(s)
	plants.append(s)
	t.hidden_word = func() -> String: return "Harvest" if st.is_ripe(i) else ""
	t.on_use = func() -> void:
		if st.harvest(i):
			Sound.play("harvest")
			fx.burst(t.position + Vector2(0, -8), ["8cc152", "4f8a3c"], 8, 50.0, 60.0)
			refresh()
	t.on_tool = func(id: String) -> String:
		var why: String = st.work_bed(i, id)
		if why == "":
			var kind: String = Db.item(id).get("tool", "seed")
			Sound.play({"hoe": "hoe", "can": "pour", "seed": "plant"}[kind])
			fx.burst(t.position + Vector2(0, -4), {"hoe": ["6f4a39", "482c2f", "8cc152"], "can": ["b8ecf6", "4a9ac4"], "seed": ["d9c08a", "a88f60"]}[kind], 9, 46.0, 60.0)
			refresh()
		return why


## Shows every bed as it is.
func refresh() -> void:
	for i: int in SPOTS.size():
		var b: Dictionary = st.beds[i]
		var s: Sprite2D = plants[i]
		s.visible = b["soil"] == "wild" or b["crop"] != ""
		if b["soil"] == "wild":
			s.texture = Art.piece("wild", Rect2(int(b["kind"]) * 28, 0, 28, 32))
			s.position = Vector2(-14, -28)
		elif b["crop"] != "":
			var row: int = (Art.info("items")["crops"] as Array).find(b["crop"])
			s.texture = Art.piece("crops", Rect2(st.crop_stage(i) * 24, row * 32, 24, 32))
			s.position = Vector2(-12, -28)
		soil[i].visible = b["soil"] == "tilled"
		soil[i].color = Color("2a1a20") if b["wet"] else Color("5a3a30")
		for l: Line2D in soil[i].get_children():
			l.default_color = Color("452c30") if b["wet"] else Color("7a5240")


func _bring_hens() -> void:
	if nest != null:
		return
	st.check_quests()
	nest = thing("nest", Vector2(496, 292), "")
	nest.picture(Art.piece("nest", Rect2(0, 0, 48, 72)), Vector2(24, 68))
	fill(nest, Rect2(-12, -9, 24, 9))
	nest.hidden_word = func() -> String: return "Take the egg" if st.hens.any(func(h: Dictionary) -> bool: return h["egg"]) else ""
	nest.on_use = func() -> void:
		for h: Dictionary in st.hens:
			if h["egg"] and st.room("egg") > 0:
				h["egg"] = false
				st.give("egg")
				Sound.play("take_up")
				break
		_show_nest()
	_show_nest()
	for i: int in st.hens.size():
		Hen.make(self, i, Vector2(300 + i * 60, 300 - i * 14))


func _show_nest() -> void:
	var full: bool = st.hens.any(func(h: Dictionary) -> bool: return h["egg"])
	(nest.sprite.texture as AtlasTexture).region.position.x = 48 if full else 0


func _use_sun() -> void:
	if st.count("spring") > 0:
		var why: String = st.shortage(State.work_data("sun")["needs"])
		if why != "":
			st.light_sun()
			main.say_lines(["The core fits. But the cradle it sat in is burned through, and won't hold it: that wants 2 copper bars and 4 glow wire.", why])
			return
		hero.hold_up("spring", "", func() -> void:
			st.light_sun()
			main.say_lines(["The core slides home. Behind the painted sky something begins, very softly, to hum."], _sunrise))
	elif st.flags.has("sun_wound"):
		main.say_lines(["It hums, very softly, and it is warm. It feels like a morning you nearly remember."])
	else:
		main.say_lines(["The machine sun. The garden grew by it, and so did you.", "One ember glows in the glass. The place for its core is empty."])


## He stands and watches it come up, and only then is there anything to say.
func _sunrise() -> void:
	hero.begin(Hero.STILL, 0.0)
	_wake_sun()
	Sound.play("solved")
	shake = 0.3
	fx.burst(Vector2(320, 108), ["fff8d0", "ffe28a", "f2b236"], 60, 130.0, 130.0)
	await get_tree().create_timer(3.4).timeout
	if is_inside_tree() and main.zone == self:
		hero.begin(Hero.FREE, 0.0)
		main.ending()


## The machine sun, its core in place: it comes up, and the room and the tree with it.
func _wake_sun() -> void:
	if sun != null:
		return
	lit = [_over("garden_sun"), _over("garden_sun_night")]
	sun = Sprite2D.new()
	sun.texture = Art.tex("ui/glow")
	sun.position = Vector2(320, 108)
	sun.z_index = -7
	under.add_child(sun)
	falling = Node2D.new()
	falling.draw.connect(_draw_petals)
	over.add_child(falling)
	_shine(0.0)


func _shine(delta: float) -> void:
	dawn = minf(1.0, dawn + delta / 2.4)
	var dark: float = snappedf(st.darkness(), 0.2)
	lit[0].modulate.a = dawn
	lit[1].modulate.a = dawn * dark
	sun.scale = Vector2.ONE * (0.78 + 0.03 * sin(time * 1.4))
	sun.modulate = Color(1.0, 0.86, 0.42, 0.24 * dawn * (1.0 - dark * 0.5))
	falling.queue_redraw()
	if not blooms and dawn > 0.55:
		blooms = true
		tree.picture(Art.tex("props/tree_full"), Vector2(76, 134))
		refresh()
		if delta > 0.0:
			fx.burst(Vector2(316, 190), ["f7a8c0", "ffd3df", "e8638c"], 50, 120.0, 90.0)


## The blossom falls all day under the sun.
func _draw_petals() -> void:
	for i: int in 16:
		var t: float = fmod(time * (0.05 + 0.012 * (i % 4)) + i * 0.173, 1.0)
		var x: float = 246.0 + fmod(i * 61.0, 150.0) + sin(t * 9.0 + i) * 12.0
		var a: float = dawn * minf(1.0, (1.0 - t) * 5.0) * minf(1.0, t * 8.0)
		falling.draw_rect(Rect2(roundf(x), roundf(lerpf(166.0, 300.0 + i % 5 * 8.0, t)), 2 if fmod(t * 11.0, 1.0) > 0.4 else 1, 1 + i % 2), Color("f7a8c0" if i % 3 else "ffd3df", a))


func way_in() -> Vector2:
	return Vector2(209, 216)


## Down past the end of the near bed, and back the same way.
func way_for(from: Vector2, to: Vector2) -> Array[Vector2]:
	var out: Array[Vector2] = [Vector2(190, 224), Vector2(184, 256)]
	if from.y > 230.0 and to.y > 230.0:
		return [to]
	if to.y <= 230.0:
		out.reverse()
	out.append(to)
	return out


func entered(from: String) -> void:
	st.flags["in_garden"] = true
	if from == "feast":
		hero.position = Vector2(320, 292)
		hero.face = "down"
		return
	hero.position = Vector2(192, 220)
	hero.face = "down"


func _process(delta: float) -> void:
	super(delta)
	time += delta
	night.modulate.a = snappedf(st.darkness(), 0.2)
	if sun != null:
		_shine(delta)
	if st.flags.has("hens") and nest == null:
		_bring_hens()
	# Pip may have been round with the water since
	var wet: int = st.beds.filter(func(b: Dictionary) -> bool: return b["wet"]).size()
	if wet != wet_beds:
		wet_beds = wet
		refresh()


func view(_at: Vector2) -> Vector2:
	return Vector2.ZERO
