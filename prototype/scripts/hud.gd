class_name Hud
extends Control
## What is on the screen as he plays: hearts, strength and water, the hour, the item bar, the news.

var main: Main
var news: Array[Dictionary] = []
var why: String = ""
var why_left: float = 0.0
var tip: String = ""
var tip_left: float = 0.0
var place: String = ""
var place_left: float = 0.0
var name_left: float = 0.0
var last_hand: String = ""
var last_step: String = ""
var step_left: float = 0.0
## What he has chosen to build and how much of it he has, as last seen.
var last_plan: String = ""
var plan_left: float = 0.0


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE


func tell(text: String, icon: String) -> void:
	for n: Dictionary in news:
		if n["text"] == text:
			n["t"] = 3.2
			return
	news.append({"text": text, "icon": icon, "t": 3.2})
	if news.size() > 5:
		news.pop_front()


func _process(delta: float) -> void:
	if main.st == null or main.zone == null:
		return
	why_left -= delta
	place_left -= delta
	name_left -= delta
	for n: Dictionary in news:
		n["t"] -= delta
	news = news.filter(func(n: Dictionary) -> bool: return n["t"] > 0.0)
	if tip_left > 0.0 and main.playing():
		tip_left -= delta
	if tip_left <= 0.0 and Game.settings["tips"] and main.playing() and main.zone.hero.doing == Hero.FREE:
		tip = main.st.next_tip()
		tip_left = 7.0 if tip != "" else 0.4
	var h: String = main.st.in_hand()
	if h != last_hand:
		last_hand = h
		name_left = 1.6
	var step: String = main.st.tracked + main.st.step_of(main.st.tracked)
	if step != last_step:
		last_step = step
		step_left = 9.0
	var now: String = main.st.plan
	if now != "":
		for id: String in State.work_data(now)["needs"]:
			now += " %d" % mini(main.st.count(id), int(State.work_data(main.st.plan)["needs"][id]))
	if now != last_plan:
		last_plan = now
		plan_left = 6.0
	if main.playing():
		step_left -= delta
		plan_left -= delta
		if main.zone.hero.idle > 4.0:
			step_left = maxf(step_left, 0.4)
			plan_left = maxf(plan_left, 0.4)
	queue_redraw()


func _draw() -> void:
	var st: State = main.st
	if st == null or main.zone == null:
		return
	_body(st)
	_mate(st)
	_hour(st)
	_bar(st)
	_words(st)
	_boss()


func _body(st: State) -> void:
	for i: int in st.hp_max / 2:
		var full: int = clampi(st.hp - i * 2, 0, 2)
		draw_texture_rect_region(Art.tex("ui/hearts"), Rect2(8 + i * 16, 7, 15, 14), Rect2(full * 15, 0, 15, 14))
	_gauge(Vector2(8, 25), "bolt", st.energy / 300.0, Color("f2b236") if st.energy >= 25.0 else Color("e0523a"), 100)
	_gauge(Vector2(8, 38), "drop", st.thirst / 100.0, Color("4a9ac4") if st.thirst >= 30.0 else Color("e0523a"), 74)
	var sips: int = st.count("water")
	var foul: int = st.count("ditch_water")
	for i: int in 4:
		var c: Color = Color("6ab8dc") if i < sips else (Color("8a8a50") if i < sips + foul else Color("20282c"))
		draw_rect(Rect2(98 + i * 6, 41, 5, 7), Color("08080e"))
		draw_rect(Rect2(99 + i * 6, 42, 3, 5), c)


## Who is with him, and how much they can still take.
func _mate(st: State) -> void:
	if st.mate == "" or main.zone.mate == null:
		return
	var at: Vector2 = Vector2(8, 53)
	var most: int = int(Db.crew(st.mate)["hp"])
	var down: bool = not main.zone.mate.standing()
	draw_rect(Rect2(at, Vector2(29 + most * 5, 21)), Color(0.03, 0.04, 0.06, 0.66))
	var top: int = {"tilda": 10, "bram": 10, "pip": 13}[st.mate]
	draw_texture_rect_region(Art.tex("people/" + st.mate), Rect2(at + Vector2(1, 2), Vector2(26, 18)), Rect2((18 if down else 0) * 56 + 15, top + (8 if down else 0), 26, 18), Color(1, 1, 1, 0.6 if down else 1.0))
	for i: int in most:
		draw_rect(Rect2(at + Vector2(29 + i * 5 - (i % 2), 8), Vector2(4, 6)), Color("08080e"))
		draw_rect(Rect2(at + Vector2(30 + i * 5 - (i % 2), 9), Vector2(3 if i % 2 == 0 else 2, 4)), Color("e0523a") if i < st.mate_hp and not down else Color("3a2a30"))


func _gauge(at: Vector2, icon: String, share: float, colour: Color, long: int) -> void:
	draw_texture(Art.tex("ui/" + icon), at)
	var r: Rect2 = Rect2(at + Vector2(12, 3), Vector2(long, 7))
	draw_rect(r, Color("08080e"))
	draw_rect(r.grow(-1), Color("20282c"))
	var w: float = roundf((long - 2) * clampf(share, 0.0, 1.0))
	draw_rect(Rect2(r.position + Vector2.ONE, Vector2(w, 5)), colour)
	draw_rect(Rect2(r.position + Vector2.ONE, Vector2(w, 1)), colour.lightened(0.4))


func _hour(st: State) -> void:
	var at: Vector2 = Vector2(605, 6)
	draw_texture(Art.tex("ui/dial"), at)
	var t: float = (st.minute - 360.0) / 1200.0
	var turn: float = PI + t * TAU * 0.83
	var p: Vector2 = at + Vector2(13, 13) + Vector2(cos(turn), sin(turn)) * 7.0
	draw_rect(Rect2(p.round() - Vector2(2, 2), Vector2(5, 5)), Color("08080e"))
	draw_rect(Rect2(p.round() - Vector2(1, 1), Vector2(3, 3)), Color("ffe28a") if not st.is_night() else Color("d8e4f0"))
	Ui.right(self, Vector2(600, 8), "Day %d" % st.day, Ui.TEXT, true)
	Ui.right(self, Vector2(600, 19), st.hour_text(), Ui.GOLD, true)
	Ui.icon(self, "coin", Vector2(607, 32))
	Ui.right(self, Vector2(606, 41), str(st.count("coin")), Ui.TEXT, true)
	var a: float = clampf(step_left * 2.5, 0.0, 1.0)
	var below: float = 58.0
	if a > 0.0 and Game.settings["tracker"] and st.quests.has(st.tracked) and not st.is_done(st.tracked):
		var lines: PackedStringArray = Ui.fold(st.step_text(st.tracked), 158)
		var y: float = 62.0
		draw_rect(Rect2(466, y - 4, 168, 15 + lines.size() * Ui.LINE), Color(0.03, 0.04, 0.06, 0.66 * a))
		draw_rect(Rect2(466, y - 4, 2, 15 + lines.size() * Ui.LINE), Color(Ui.GOLD, a))
		Ui.text(self, Vector2(473, y - 1), Db.quest(st.tracked)["name"], Color(Ui.GOLD, a))
		for l: String in lines:
			y += Ui.LINE
			Ui.text(self, Vector2(473, y), l, Color(Ui.TEXT, a))
		below += 19.0 + lines.size() * Ui.LINE
	if Game.settings["tracker"] and st.plan != "" and plan_left > 0.0:
		_plan(st, below, clampf(plan_left * 2.5, 0.0, 1.0))


## What he has chosen to build, and how much he has of each thing it needs.
func _plan(st: State, y: float, a: float) -> void:
	var w: Dictionary = State.work_data(st.plan)
	var all: bool = st.has_all(w["needs"])
	draw_rect(Rect2(466, y, 168, 28 if all else 50), Color(0.03, 0.04, 0.06, 0.66 * a))
	draw_rect(Rect2(466, y, 2, 28 if all else 50), Color("46d8e0", a))
	Ui.text(self, Vector2(473, y + 3), w["name"], Color("9fe8ec", a))
	if all:
		Ui.text(self, Vector2(473, y + 14), "You have it all. Go home and build it.", Color(Ui.GREEN, a))
		return
	var x: float = 470.0
	for id: String in w["needs"]:
		var need: int = int(w["needs"][id])
		draw_texture_rect_region(Art.tex("icons"), Rect2(x + 4, y + 12, 26, 26), Rect2(Art.icon_index(id) * 26, 0, 26, 26), Color(1, 1, 1, a))
		Ui.middle(self, Vector2(x + 17, y + 38), "%d/%d" % [mini(st.count(id), need), need], Color(Ui.GREEN if st.count(id) >= need else Ui.TEXT, a))
		x += 40.0


func _bar(st: State) -> void:
	var list: Array = st.bar
	var last: int = 0
	for i: int in list.size():
		if list[i] != "":
			last = i
	if main.zone is ZoneStreet and (main.zone as ZoneStreet).building:
		_build_bar(main.zone as ZoneStreet)
		return
	if last == 0 and list[0] == "":
		return
	var x: float = roundf(320.0 - (last + 1) * 15.0)
	var fade: float = 0.35 if main.zone.hero.position.y - main.zone.cam.y > (296.0 if main.zone is ZoneGarden else 322.0) and absf(main.zone.hero.position.x - main.zone.cam.x - 320.0) < (last + 1) * 15.0 + (90.0 if main.zone is ZoneGarden else 20.0) else 1.0
	for i: int in last + 1:
		var at: Vector2 = Vector2(x + i * 30, 329)
		draw_texture(Art.tex("ui/slot_on" if i == st.hand else "ui/slot"), at, Color(1, 1, 1, fade))
		var id: String = list[i]
		if id == "" or st.count(id) <= 0:
			continue
		draw_texture_rect_region(Art.tex("icons"), Rect2(at + Vector2(1, 1), Vector2(26, 26)), Rect2(Art.icon_index(id) * 26, 0, 26, 26), Color(1, 1, 1, fade))
		var n: int = st.count("arrow") if Db.item(id)["type"] == "bow" else (st.can_water if id == "watering_can" else (st.count(id) if Db.item(id)["stack"] > 1 else -1))
		if n >= 0 and fade == 1.0:
			Ui.right(self, at + Vector2(27, 18), str(n), Ui.TEXT, true)
	if name_left > 0.0 and st.in_hand() != "":
		Ui.middle(self, Vector2(320, 317), Db.item_name(st.in_hand()), Ui.GOLD, true)


func _build_bar(z: ZoneStreet) -> void:
	var list: Array = main.placeables()
	var x: float = roundf(320.0 - list.size() * 15.0)
	_band(64, "Left click: set down   Right click: take up   Wheel: choose   B: done", Ui.TEXT)
	for i: int in list.size():
		var at: Vector2 = Vector2(x + i * 30, 78)
		var on: bool = i == posmod(z.chosen, list.size())
		draw_texture(Art.tex("ui/slot_on" if on else "ui/slot"), at)
		Ui.icon(self, list[i], at + Vector2(1, 1))
		Ui.right(self, at + Vector2(27, 18), str(main.st.count(list[i])), Ui.TEXT, true)
	if list.is_empty():
		_band(80, "You have nothing left to set down.", Ui.GOLD)
	else:
		var bad: String = z.why_not()
		_band(110, bad if bad != "" else Db.item_name(list[posmod(z.chosen, list.size())]), Ui.RED if bad != "" else Ui.GOLD)


## A line of words in the middle of the screen, on a dark band.
func _band(y: float, words: String, colour: Color) -> void:
	var w: float = Ui.wide(words) + 12.0
	draw_rect(Rect2(320.0 - roundf(w / 2.0), y - 3.0, w, 14), Color(0.03, 0.04, 0.06, 0.8))
	Ui.middle(self, Vector2(320, y), words, colour)


func _words(st: State) -> void:
	var y: float = 42.0 if main.zone is ZoneStreet and (main.zone as ZoneStreet).clock_awake() else 8.0
	for n: Dictionary in news:
		var w: float = Ui.wide(n["text"]) + 14.0
		var pic: bool = Db.table("items").has(n["icon"])
		w += 22.0 if pic else 0.0
		var a: float = clampf(float(n["t"]) * 3.0, 0.0, 1.0)
		draw_rect(Rect2(320 - roundf(w / 2.0), y, w, 15), Color(0.03, 0.04, 0.06, 0.78 * a))
		if pic:
			Ui.icon(self, n["icon"], Vector2(322 - roundf(w / 2.0), y - 6), a < 1.0)
		Ui.text(self, Vector2(327 - roundf(w / 2.0) + (22 if pic else 0), y + 3), n["text"], Color(Ui.GOLD if n["icon"] in ["quest", "skill", "friend", "heart"] else Ui.TEXT, a))
		y += 17.0
	if place_left > 0.0:
		var a: float = clampf(place_left, 0.0, 1.0)
		var ww: float = Ui.head.get_string_size(place, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		Ui.heading(self, Vector2(321 - roundf(ww / 2.0), 97), place, Color(0.03, 0.03, 0.05, a))
		Ui.heading(self, Vector2(320 - roundf(ww / 2.0), 96), place, Color(Ui.GOLD, a))
	if main.playing() and main.zone.hero.doing == Hero.FREE:
		var t: Thing = main.zone.in_front()
		if t != null:
			var top: float = t.sprite.position.y if t.sprite != null else -30.0
			var at: Vector2 = t.position + Vector2(0, maxf(top, -66.0) - 14.0 - t.high) - main.zone.cam.round()
			at.y = clampf(at.y, 62.0, 300.0)
			var w: float = Ui.wide(t.says()) + 12.0
			at.x = clampf(at.x, w / 2.0 + 4.0, 636.0 - w / 2.0)
			draw_rect(Rect2((at - Vector2(roundf(w / 2.0), 0)).round(), Vector2(w, 14)), Color("08080e"))
			draw_rect(Rect2((at - Vector2(roundf(w / 2.0) - 1, -1)).round(), Vector2(w - 2, 12)), Color("1d2a2a"))
			Ui.middle(self, at.round() + Vector2(1, 2), t.says(), Ui.GOLD)
	if why_left > 0.0:
		Ui.middle(self, Vector2(320, 304), why, Color(1.0, 0.85, 0.6, clampf(why_left * 3.0, 0.0, 1.0)), why_left > 0.3)
	elif tip != "" and tip_left > 0.0:
		var w: float = Ui.wide(tip) + 30.0
		Ui.box(self, Rect2(320 - roundf(w / 2.0), 284, w, 24))
		draw_texture(Art.tex("ui/paw"), Vector2(327 - roundf(w / 2.0), 291))
		Ui.text(self, Vector2(341 - roundf(w / 2.0), 292), tip)
	if st.minute >= 1470.0 and int(st.minute) % 2 == 0:
		Ui.middle(self, Vector2(320, 270), "It is very late. Go home.", Ui.RED, true)


func _boss() -> void:
	if not main.zone is ZoneStreet:
		return
	if not (main.zone as ZoneStreet).clock_awake():
		return
	var f: Foe = (main.zone as ZoneStreet).clock_foe
	var r: Rect2 = Rect2(180, 26, 280, 9)
	Ui.middle(self, Vector2(320, 14), Db.rules("foes")["clock"]["name"], Ui.GOLD, true)
	draw_rect(r, Color("08080e"))
	draw_rect(r.grow(-1), Color("2a1a20"))
	var w: float = 278.0 * f.hp / float(f.d["hp"])
	draw_rect(Rect2(181, 27, w, 7), Color("c9552e") if f.mode != "wound" else Color("ffe28a"))
	draw_rect(Rect2(181, 27, w, 1), Color("ffb08a"))
