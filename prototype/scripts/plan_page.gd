class_name PlanPage
extends RefCounted
## The plan table's page: the works on the left, the bunker in light on the right, and under it what the one he
## points at needs. Menu holds the list and the cursor; how it lies on the screen is here.

const FRAME := Rect2(18, 10, 604, 340)
const PICTURE := Rect2(212, 46, 396, 156)
const BUTTON := Rect2(424, 318, 184, 22)
const BUILT := Color("46d8e0")
const CHOSEN := Color("ffd35a")
const TO_COME := Color("2a6a78")


## Where each work's line is, and where the names of the parts are.
static func rows() -> Dictionary:
	var out: Dictionary = {"works": [], "parts": []}
	var y: float = 46.0
	for p: Dictionary in Db.table("works")["parts"]:
		out["parts"].append(Vector2(32, y))
		y += 13.0
		for id: String in p["works"]:
			out["works"].append(Rect2(28, y, 172, 18))
			y += 18.0
		y += 7.0
	return out


static func row_rect(i: int) -> Rect2:
	return rows()["works"][i]


## The mouse: a click on a line looks at it, a click on the button builds or chooses it.
static func point(menu: Menu, e: InputEventMouseButton) -> void:
	for i: int in menu.lines.size():
		if row_rect(i).has_point(e.position) and i != menu.cursor:
			menu.cursor = i
			menu.note = ""
			Sound.play("menu_move")
			return
	if BUTTON.has_point(e.position):
		menu.choose()


static func button_word(st: State, id: String) -> String:
	# what he must do with his own paws can still be chosen, so that he has on his screen what it needs
	var hand: bool = State.work_data(id).has("hand") and not st.is_built(id) and st.is_built("table")
	if st.why_not_work(id) != "" and not hand:
		return ""
	if st.has_all(State.work_data(id)["needs"]):
		return "" if hand else str(State.work_data(id).get("button", "Build it"))
	return "" if st.plan == id else "Choose this"


static func draw(menu: Menu) -> void:
	var st: State = menu.main.st
	var id: String = State.all_works()[menu.cursor]
	var alive: bool = st.is_built("table")
	Ui.box(menu, FRAME)
	Ui.heading(menu, FRAME.position + Vector2(14, 9), "The Plan")
	_cats(menu, st)
	_list(menu, st)
	menu.draw_rect(PICTURE.grow(3), Color("08080e"))
	menu.draw_rect(PICTURE.grow(2), Color("3f7f88") if alive else Color("2a3338"))
	menu.draw_rect(PICTURE, Color("0a0e12"))
	if alive:
		_light(menu, st, id)
	else:
		menu.draw_texture(Art.tex("plan/base"), PICTURE.position, Color(1, 1, 1, 0.16))
		Ui.middle(menu, PICTURE.get_center() - Vector2(0, 5), "The table is dark.", Ui.DIM)
	_about(menu, st, id)


## Nine paws, one for each who can live here.
static func _cats(menu: Menu, st: State) -> void:
	var most: int = int(Db.table("works")["most"])
	Ui.right(menu, Vector2(600 - most * 11, 25), "Cats at home")
	for i: int in most:
		menu.draw_texture(Art.tex("ui/paw"), Vector2(606 - (most - i) * 11, 25), Color.WHITE if i < st.mouths() else Color(0.25, 0.32, 0.32))


static func _list(menu: Menu, st: State) -> void:
	var at: Dictionary = rows()
	for i: int in at["parts"].size():
		Ui.text(menu, at["parts"][i], str(Db.table("works")["parts"][i]["name"]).to_upper(), Color("7fb6bc"))
	for i: int in menu.lines.size():
		var id: String = State.all_works()[i]
		var r: Rect2 = at["works"][i]
		if i == menu.cursor:
			menu.draw_rect(r, Color("2b3d38"))
			menu.draw_texture(Art.tex("ui/paw"), r.position + Vector2(3, 5))
		elif st.is_built(id):
			menu.draw_rect(Rect2(r.position + Vector2(5, 6), Vector2(7, 7)), Color("08080e"))
			menu.draw_rect(Rect2(r.position + Vector2(6, 7), Vector2(5, 5)), Ui.GREEN)
		var tone: Color = Ui.GREEN if st.is_built(id) else (Ui.TEXT if st.why_not_work(id) == "" or State.work_data(id).has("hand") else Ui.DIM)
		Ui.text(menu, r.position + Vector2(18, 5), menu.lines[i]["text"], Ui.GOLD if i == menu.cursor else tone)
		var right: String = ("built" if not State.work_data(id).has("scene") else "held") if st.is_built(id) else ("chosen" if st.plan == id else "")
		Ui.right(menu, Vector2(r.end.x - 5, r.position.y + 5), right, Ui.DIM if st.is_built(id) else Ui.GOLD)


static func _light(menu: Menu, st: State, chosen: String) -> void:
	menu.draw_texture(Art.tex("plan/base"), PICTURE.position)
	for id: String in State.all_works():
		var tone: Color = BUILT if st.is_built(id) else TO_COME
		if id == chosen:
			tone = (CHOSEN if not st.is_built(id) else Color.WHITE).lerp(tone, 0.3 + 0.3 * sin(Time.get_ticks_msec() * 0.005))
		menu.draw_texture(Art.tex("plan/" + id), PICTURE.position, tone)
	var y: float = PICTURE.position.y + fmod(Time.get_ticks_msec() * 0.03, PICTURE.size.y - 2.0)
	menu.draw_rect(Rect2(PICTURE.position.x, roundf(y), PICTURE.size.x, 2), Color(0.55, 0.95, 1.0, 0.10))


static func _about(menu: Menu, st: State, id: String) -> void:
	var w: Dictionary = State.work_data(id)
	Ui.heading(menu, Vector2(214, 208), w.get("short", w["name"]))
	var y: float = Ui.para(menu, Vector2(214, 232), w["about"], 196.0) + 5.0
	if w.has("who") and not st.is_built(id):
		y = Ui.para(menu, Vector2(214, y), w["who"], 196.0, Color("9fd8dc")) + 5.0
	var why: String = st.why_not_work(id)
	if menu.note != "":
		Ui.para(menu, Vector2(214, maxf(y, 318.0)), menu.note, 200.0, Ui.GREEN if menu.note_good else Ui.RED)
	if st.is_built(id):
		Ui.text(menu, Vector2(214, y), "Built." if not w.has("scene") else "It was a good evening.", Ui.GREEN)
		return
	if why != "":
		Ui.para(menu, Vector2(214, y), why, 196.0, Ui.GOLD if w.has("hand") else Ui.DIM)
	y = 214.0
	for n: String in w.get("needs", {}):
		var have: int = st.count(n)
		var need: int = int(w["needs"][n])
		Ui.icon(menu, n, Vector2(422, y - 9))
		Ui.text(menu, Vector2(452, y), Db.item_name(n))
		Ui.right(menu, Vector2(606, y), "%d / %d" % [have, need], Ui.GREEN if have >= need else Ui.RED)
		y += 21.0
	var word: String = button_word(st, id)
	if word != "":
		menu.draw_rect(BUTTON, Color("08080e"))
		menu.draw_rect(BUTTON.grow(-1), Color("3f574c"))
		menu.draw_rect(BUTTON.grow(-2), Color("2b3d38"))
		Ui.middle(menu, BUTTON.position + Vector2(92, 7), word, Ui.GOLD)
