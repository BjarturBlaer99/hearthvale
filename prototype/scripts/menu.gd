class_name Menu
extends Control
## Every list in the game: the pack, the stove, the bench, the shop, the chest, the pause menu and
## its pages. A page is a list of lines; the mouse points, a click chooses.

const TITLES: Dictionary = {"pause": "Paused", "pack": "Pack", "cook": "The Stove", "craft": "The Workbench", "smelt": "The Furnace", "shop": "Tilda's Counter", "store": "The Chest",
	"quests": "Quests", "help": "How to Play", "folk": "Crew and Skills", "settings": "Settings", "bar": "Item Bar", "sleep": "Your Bunk", "gift": "A Present", "drop": "Drop it?", "new": "Start again?", "plan": "The Plan", "pot": "The Pot"}
const TABS: Dictionary = {"pack": ["Food", "Everything"], "craft": ["Make", "Place"], "shop": ["Buy", "Sell"], "store": ["Put in", "Take out"], "folk": ["Crew", "Skills"]}
const ROWS := 10

var main: Main
var kind: String = ""
var tab: int = 0
var cursor: int = 0
var top: int = 0
var arg: String = ""
var lines: Array[Dictionary] = []
var note: String = ""
var note_good: bool = false
var lifted: int = -1
var back_to: String = ""


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE


func is_open() -> bool:
	return kind != ""


func open(what: String, with: String = "", from: String = "") -> void:
	kind = what
	arg = with
	back_to = from
	tab = 0
	cursor = 0
	top = 0
	note = ""
	lifted = -1
	if what == "pack" and not main.st.pack.keys().any(func(i: String) -> bool: return Db.item(i)["type"] == "food"):
		tab = 1
	if what == "shop" and with == "sell":
		tab = 1
	fill()
	if what == "plan":
		# on what he chose, or else on the first that is still to be built
		var next: Array = State.all_works().filter(func(i: String) -> bool: return not main.st.is_built(i))
		cursor = maxi(0, State.all_works().find(main.st.plan if main.st.plan != "" else (next[0] if not next.is_empty() else "")))


func close() -> void:
	var from: String = back_to
	var was: String = kind
	kind = ""
	if was == "store":
		main.close_store()
	if was == "gift" and main.talk.who != "" and main.talk.open:
		main.talk._finish()
	if from != "":
		open(from)
		if was in ["quests", "help", "folk", "bar", "settings"] and from == "pause":
			cursor = ["", "", "quests", "help", "folk", "bar", "settings"].find(was)


# ------------------------------------------------------------ what each page lists

func _line(text: String, act: Callable = Callable(), icon: String = "", right: String = "", dim: bool = false, about: String = "", needs: Dictionary = {}) -> void:
	lines.append({"text": text, "do": act, "icon": icon, "right": right, "dim": dim, "about": about, "needs": needs})


func fill() -> void:
	lines = []
	var st: State = main.st
	match kind:
		"pause":
			_line("Resume", close)
			_line("Save", func() -> void: _say("Saved." if main.save() else "It could not be saved.", true))
			_line("Quests", open.bind("quests", "", "pause"))
			_line("How to play", open.bind("help", "", "pause"))
			_line("Crew and skills", open.bind("folk", "", "pause"))
			_line("Item bar", open.bind("bar", "", "pause"))
			_line("Settings", open.bind("settings", "", "pause"))
			_line("Save and quit to title", main.to_title)
		"pack": _fill_pack(st)
		"cook": _fill_make(st, "cook")
		"craft": _fill_make(st, "make" if tab == 0 else "place")
		"smelt": _fill_make(st, "smelt")
		"plan":
			for id: String in State.all_works():
				_line(State.work_data(id)["name"], _work.bind(id))
		"pot": _fill_pot(st)
		"shop": _fill_shop(st)
		"store": _fill_store(st)
		"quests":
			for id: String in st.quests:
				_line(Db.quest(id)["name"], _track.bind(id), "", "done" if st.is_done(id) else ("tracked" if st.tracked == id else ""), st.is_done(id), st.step_text(id) + ("" if st.is_done(id) or st.tracked == id else "\n\nClick to keep it on the screen."))
		"help":
			for t: Array in Db.table("help")["topics"]:
				_line(t[0], Callable(), "", "", false, t[1])
		"folk": _fill_folk(st)
		"settings":
			var s: Dictionary = Game.settings
			_line("Music", _louder.bind("music"), "", str(s["music"]), false, "Click to turn it up; after 10 it is off.")
			_line("Sounds", _louder.bind("sound"), "", str(s["sound"]), false, "Click to turn it up; after 10 it is off.")
			_line("Tips", _flip.bind("tips"), "", "On" if s["tips"] else "Off")
			_line("Quest on the screen", _flip.bind("tracker"), "", "On" if s["tracker"] else "Off")
			_line("Full screen", _flip.bind("full"), "", "On" if s["full"] else "Off")
		"bar":
			for i: int in st.bar.size():
				var id: String = st.bar[i]
				_line("%s   %s" % [str((i + 1) % 10) if i < 10 else " ", Db.item_name(id) if id != "" else "-"], _move_slot.bind(i), id, "lifted" if lifted == i else "", id == "", "Click a slot to lift what is in it, and another to put it there.")
		"sleep":
			_line("Sleep until morning", main.sleep, "", "", false, "The day ends, and the game is saved.")
			_line("Not yet", close)
		"new":
			_line("Keep the game I have", close)
			_line("Start again from the beginning", main.new_game, "", "", false, "The game you have is written over when you next sleep, save, or go through a door.")
		"drop":
			_line("No, keep it", close)
			_line("Drop %s x%d" % [Db.item_name(arg), st.count(arg)], func() -> void:
				var id: String = arg
				var n: int = st.count(id)
				st.take(id, n)
				main.zone.drop(id, n, main.zone.hero.position + main.zone.hero.ahead() * 20.0).left_by_him = true
				kind = ""
				Sound.play("set_down"), arg)
		"gift":
			for id: String in main.gifts():
				_line(Db.item_name(id), func() -> void:
					kind = ""
					main.talk.thank(id), id, "x%d" % st.count(id), false, Db.item(id)["about"])
	cursor = clampi(cursor, 0, maxi(0, lines.size() - 1))
	_scroll()


func _fill_pack(st: State) -> void:
	var ids: Array = Db.table("items").keys().filter(func(i: String) -> bool: return st.count(i) > 0)
	for id: String in ids:
		var it: Dictionary = Db.item(id)
		if tab == 0 and it["type"] == "food":
			var good: String = "%s\n\n+%d strength" % [it["about"], it["energy"]]
			good += "\n+%s hearts" % (str(float(it["hearts"]) / 2.0).trim_suffix(".0")) if it["hearts"] > 0 else ""
			good += "\n%+d water" % it["thirst"] if it["thirst"] != 0 else ""
			_line(it["name"], _eat.bind(id), id, "x%d" % st.count(id), false, good)
		elif tab == 1:
			var keep: bool = it["type"] in ["key", "money", "drink"]
			_line(it["name"], (func() -> void: _say("You can't drop that.")) if keep else open.bind("drop", id, "pack"), id, "x%d" % st.count(id) if it["stack"] > 1 else "", false, it["about"])


func _eat(id: String) -> void:
	if main.st.energy >= 299.0 and main.st.hp >= main.st.hp_max and main.st.thirst >= 95.0:
		_say("You are full.")
		return
	main.st.eat(id)
	Sound.play("eat")
	_say("You ate the %s." % Db.item_name(id), true)


func _fill_make(st: State, what: String) -> void:
	if what == "smelt" and not st.is_built("forge") and not st.furnace.is_empty():
		_line("%s x%d" % [Db.item_name(st.furnace["makes"]), st.furnace["n"]], Callable(), st.furnace["makes"], "tomorrow", true, "The furnace is lit. It will be ready in the morning. You can add to the load today, five bars at the most.")
	for r: Dictionary in st.recipe_list(what):
		var id: String = r["makes"]
		var it: Dictionary = Db.item(id)
		var n: int = int(r.get("n", 1))
		var about: String = r.get("about", it.get("about", ""))
		if what == "smelt":
			about += "\n\n" + ("Ready at once." if st.is_built("forge") else "Ready in the morning.")
		if it.get("type") == "food":
			about += "\n+%d strength" % it["energy"] + ("\n+%s hearts" % str(float(it["hearts"]) / 2.0).trim_suffix(".0") if it["hearts"] > 0 else "")
		_line(r.get("name", it.get("name", id)) + (" x%d" % n if n > 1 else ""), _make.bind(what, r), r.get("icon", id), "", not st.has_all(r["needs"]), about, r["needs"])


func _make(what: String, r: Dictionary) -> void:
	var why: String = main.st.stoke(r) if what == "smelt" else main.st.make(what, r)
	if why != "":
		Sound.play("nope")
		_say(why)
		return
	Sound.play({"cook": "furnace", "smelt": "furnace"}.get(what, "craft"))
	_say("The furnace is lit." if what == "smelt" and not main.st.is_built("forge") else "Made: %s." % r.get("name", Db.item_name(r["makes"])), true)


## Builds a work if he has all it needs, or else keeps in mind what it needs.
func _work(id: String) -> void:
	var st: State = main.st
	match PlanPage.button_word(st, id):
		"Build it":
			main.build_work(id)
		"Choose this":
			st.plan = id
			Sound.play("quest")
			_say("Chosen. Go and find what it needs.", true)
		_:
			Sound.play("nope")
			if st.plan == id:
				_say(st.shortage(State.work_data(id)["needs"]))
			elif not State.work_data(id).has("hand") and not State.work_data(id).get("later", false):
				_say(st.why_not_work(id))


func _fill_pot(st: State) -> void:
	for id: String in Db.table("items"):
		var each: int = State.fills(id)
		if each > 0 and st.count(id) > 0:
			_line(Db.item_name(id), _feed.bind(id), id, "x%d" % st.count(id), false, "%s\n\nEach is %d portion%s.\n\nClick puts one in. Hold Shift to put them all in." % [Db.item(id)["about"], each, "" if each == 1 else "s"])


func _feed(id: String) -> void:
	var was_hungry: bool = main.st.hungry
	var n: int = main.st.put_in_pot(id, main.st.count(id) if Input.is_key_pressed(KEY_SHIFT) else 1)
	if n == 0:
		Sound.play("nope")
		_say("The pot is full.")
		return
	Sound.play("fill")
	_say("Everybody has eaten!" if was_hungry and not main.st.hungry else "+%d in the pot." % (n * State.fills(id)), true)
	if main.zone is ZoneBunker:
		(main.zone as ZoneBunker).show_pot()


func _fill_shop(st: State) -> void:
	if tab == 0:
		for w: Array in Db.table("shop")["sells"]:
			_line(Db.item_name(w[0]), _buy.bind(w[0], int(w[1])), w[0], "%d" % w[1], st.count("coin") < int(w[1]), Db.item(w[0])["about"] + "\n\nYou have %d." % st.count(w[0]))
	else:
		for id: String in Db.table("shop")["buys"]:
			if st.count(id) > 0:
				_line("%s x%d" % [Db.item_name(id), st.count(id)], _sell.bind(id), id, "%d each" % Db.item(id)["price"], false, Db.item(id)["about"] + "\n\nClick sells one. Hold Shift to sell them all.")


func _buy(id: String, price: int) -> void:
	var why: String = main.st.buy(id, price)
	Sound.play("coin" if why == "" else "nope")
	_say(why if why != "" else "Bought: %s." % Db.item_name(id), why == "")


func _sell(id: String) -> void:
	var pay: int = main.st.sell(id, main.st.count(id) if Input.is_key_pressed(KEY_SHIFT) else 1)
	Sound.play("coin")
	_say("+%d chits" % pay, true)


func _fill_store(st: State) -> void:
	var from: Dictionary = st.pack if tab == 0 else st.stores[arg]
	for id: String in Db.table("items"):
		if int(from.get(id, 0)) > 0 and (tab == 1 or not Db.item(id)["type"] in ["key", "money", "drink", "sword", "tool", "bow", "shield", "lantern"]):
			_line(Db.item_name(id), (func() -> void:
				if tab == 0:
					main.st.store_put(arg, id)
				else:
					main.st.store_take(arg, id)
				Sound.play("set_down" if tab == 0 else "take_up")), id, "x%d" % from[id], false, Db.item(id)["about"])


func _fill_folk(st: State) -> void:
	if tab == 0:
		for who: String in st.cats():
			var met: bool = st.flags.has("met_" + who)
			var likes: Array = Db.person(who)["likes"].map(func(i: String) -> String: return Db.item_name(i))
			_line(Db.person(who)["name"] if met else "?", Callable(), "", "%d of 4" % st.marks(who) if met else "", not met, "Likes: %s.\n\n%s" % [", ".join(likes), _about(st, who)] if met else "One of the crew. You have not spoken yet.")
	else:
		for s: String in st.skills:
			var l: int = st.level(s)
			var levels: Array = Db.rules("skills")["levels"]
			var next: String = "%d of %d to the next." % [st.skills[s], levels[l]] if l < levels.size() else "As good as it gets."
			var good: String = {"fight": "Blows cost less. At 3, darts hit harder.", "farm": "Garden work costs less. At 3, each crop gives one more.", "scav": "Tool work costs less. At 2, a search finds more; at 3, so does a tool.", "cook": "Your dishes give more strength."}[s]
			_line(Db.rules("skills")["names"][s], Callable(), "", "level %d" % l, false, good + "\n\n" + next)


## What one of the crew is doing just now, and what they have been asked to do.
func _about(st: State, who: String) -> String:
	var now: String = "Too hungry to work." if st.hungry and st.spot_of(who) in ["work", "stove"] else {"mate": "Out with you.", "work": "At work.", "door": "At the great door.", "stove": "Sitting by the stove.", "tree": "Sitting under the cherry tree.", "bed": "Asleep."}[st.spot_of(who)]
	return "%s\n\nWork: %s." % [now, st.job(who)["name"]]


func _track(id: String) -> void:
	if not main.st.is_done(id):
		main.st.tracked = id


func _louder(what: String) -> void:
	Game.settings[what] = (int(Game.settings[what]) + 1) % 11
	Game.save_settings()


func _flip(what: String) -> void:
	Game.settings[what] = not Game.settings[what]
	Game.save_settings()


func _move_slot(i: int) -> void:
	if lifted < 0:
		if main.st.bar[i] != "":
			lifted = i
			Sound.play("take_up")
		return
	main.st.swap_bar(lifted, i)
	lifted = -1
	Sound.play("set_down")


func _say(t: String, good: bool = false) -> void:
	note = t
	note_good = good


# ------------------------------------------------------------ pointing and choosing

func small() -> bool:
	return kind in ["pause", "sleep", "drop", "new"]


func frame() -> Rect2:
	return Rect2(220, 70, 200, 60 + lines.size() * 18) if small() else Rect2(90, 44, 460, 262)


func row_rect(i: int) -> Rect2:
	if kind == "plan":
		return PlanPage.row_rect(i)
	var f: Rect2 = frame()
	return Rect2(f.position.x + 12, f.position.y + (34 if small() else 50) + (i - top) * (18 if small() else 20), f.size.x - 24 if small() else 232, 18 if small() else 20)


func tab_rect(i: int) -> Rect2:
	return Rect2(frame().position + Vector2(14 + i * 86, 30), Vector2(80, 14))


func step(by: int) -> void:
	if lines.is_empty():
		return
	cursor = posmod(cursor + by, lines.size())
	Sound.play("menu_move")
	_scroll()


func _scroll() -> void:
	if small() or kind == "plan":
		top = 0
		return
	top = clampi(top, maxi(0, cursor - ROWS + 1), maxi(0, mini(cursor, maxi(0, lines.size() - ROWS))))


func turn_tab(by: int) -> void:
	if not TABS.has(kind):
		return
	tab = posmod(tab + by, TABS[kind].size())
	cursor = 0
	top = 0
	note = ""
	Sound.play("menu_select")
	fill()


func choose() -> void:
	if lines.is_empty():
		return
	var act: Callable = lines[cursor]["do"]
	if not act.is_valid():
		return
	if kind in ["pause", "sleep", "drop", "new", "settings", "quests"]:
		Sound.play("menu_select")
	act.call()
	if kind != "":
		fill()


func handle(e: InputEvent) -> void:
	if kind == "plan" and (e is InputEventMouseMotion or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)):
		# what he points at stays put while the mouse goes over to the button
		if e is InputEventMouseButton:
			PlanPage.point(self, e)
	elif e is InputEventMouseMotion or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		for i: int in range(top, mini(lines.size(), top + (99 if small() else ROWS))):
			if row_rect(i).has_point(e.position) and i != cursor:
				cursor = i
				if e is InputEventMouseMotion:
					Sound.play("menu_move")
		if e is InputEventMouseButton:
			if TABS.has(kind):
				for i: int in TABS[kind].size():
					if tab_rect(i).has_point(e.position):
						turn_tab(i - tab)
						return
			choose()
	elif e is InputEventMouseButton and e.pressed:
		match e.button_index:
			MOUSE_BUTTON_WHEEL_UP: step(-1)
			MOUSE_BUTTON_WHEEL_DOWN: step(1)
			MOUSE_BUTTON_RIGHT: leave()
	elif e.is_action_pressed("up", true):
		step(-1)
	elif e.is_action_pressed("down", true):
		step(1)
	elif e.is_action_pressed("left"):
		turn_tab(-1)
	elif e.is_action_pressed("right"):
		turn_tab(1)
	elif e.is_action_pressed("pause") or e.is_action_pressed("pack"):
		leave()
	elif e.is_action_pressed("yes") or e.is_action_pressed("use") or e.is_action_pressed("attack"):
		choose()


func leave() -> void:
	if lifted >= 0:
		lifted = -1
		fill()
		return
	Sound.play("menu_select", 0.8)
	close()


func _process(_delta: float) -> void:
	visible = is_open()
	if is_open():
		queue_redraw()


func _draw() -> void:
	if not is_open():
		return
	draw_rect(Rect2(0, 0, 640, 360), Color(0.0, 0.0, 0.02, 0.45))
	if kind == "plan":
		PlanPage.draw(self)
		return
	var f: Rect2 = frame()
	Ui.box(self, f)
	Ui.heading(self, f.position + Vector2(14, 10), "The Star Forge" if kind == "smelt" and main.st.is_built("forge") else TITLES[kind])
	if kind == "pot":
		var st: State = main.st
		Ui.right(self, f.position + Vector2(f.size.x - 16, 10), "In the pot: %d portion%s" % [st.pot, "" if st.pot == 1 else "s"], Ui.RED if st.pot < st.mouths() else Ui.GREEN)
		Ui.right(self, f.position + Vector2(f.size.x - 16, 22), "They are hungry. %d will feed them all." % st.mouths() if st.hungry else "%d cats eat %d each night" % [st.mouths(), st.mouths()], Ui.DIM)
	if kind in ["shop", "pack"]:
		Ui.icon(self, "coin", f.position + Vector2(f.size.x - 36, 6))
		Ui.right(self, f.position + Vector2(f.size.x - 38, 14), str(main.st.count("coin")))
	if TABS.has(kind):
		for i: int in TABS[kind].size():
			var t: Rect2 = tab_rect(i)
			draw_rect(t, Color("08080e"))
			draw_rect(t.grow(-1), Color("3f574c") if i == tab else Color("1a2428"))
			Ui.middle(self, t.position + Vector2(40, 3), TABS[kind][i], Ui.GOLD if i == tab else Ui.DIM)
	for i: int in range(top, mini(lines.size(), top + (99 if small() else ROWS))):
		var l: Dictionary = lines[i]
		var r: Rect2 = row_rect(i)
		if i == cursor:
			draw_rect(r, Color("2b3d38"))
			draw_texture(Art.tex("ui/paw"), r.position + Vector2(3, r.size.y / 2.0 - 4))
		var x: float = r.position.x + 16
		if l["icon"] != "":
			Ui.icon(self, l["icon"], Vector2(x - 2, r.position.y - 3), l["dim"])
			x += 26
		Ui.text(self, Vector2(x, r.position.y + r.size.y / 2.0 - 4), l["text"], Ui.DIM if l["dim"] else (Ui.GOLD if i == cursor else Ui.TEXT))
		if l["right"] != "":
			Ui.right(self, Vector2(r.end.x - 6, r.position.y + r.size.y / 2.0 - 4), l["right"], Ui.DIM if l["dim"] else Ui.TEXT)
	if not small():
		if lines.is_empty():
			Ui.text(self, f.position + Vector2(18, 58), {"pack": "Nothing.", "store": "Nothing.", "pot": "You carry nothing that would feed anybody."}.get(kind, "Nothing here."), Ui.DIM)
		if top > 0:
			Ui.middle(self, row_rect(top).position + Vector2(116, -8), "...", Ui.GOLD)
		if top + ROWS < lines.size():
			Ui.middle(self, row_rect(top + ROWS).position + Vector2(116, -4), "...", Ui.GOLD)
		_draw_side(f)
	elif not lines.is_empty() and str(lines[cursor]["about"]) != "":
		var words: PackedStringArray = Ui.fold(lines[cursor]["about"], 176)
		Ui.box(self, Rect2(f.position.x, f.end.y + 4, f.size.x, 14 + words.size() * Ui.LINE))
		Ui.para(self, Vector2(f.position.x + 12, f.end.y + 12), lines[cursor]["about"], 176)
	if note != "" and small():
		Ui.middle(self, Vector2(320, f.end.y - 19), note, Ui.GREEN if note_good else Ui.RED)


func _draw_side(f: Rect2) -> void:
	var x: float = f.position.x + 254
	draw_rect(Rect2(x - 4, f.position.y + 50, 1, 190), Color("3f574c"))
	if lines.is_empty():
		return
	var l: Dictionary = lines[cursor]
	var y: float = f.position.y + 50
	if l["icon"] != "":
		draw_rect(Rect2(x + 68, y, 58, 58), Color("08080e"))
		draw_rect(Rect2(x + 69, y + 1, 56, 56), Color("22302f"))
		Ui.icon(self, l["icon"], Vector2(x + 71, y + 3), false, 2)
		y += 64
	for p: String in str(l["about"]).split("\n"):
		y = Ui.para(self, Vector2(x + 6, y), p, 186.0)
	y += 6
	for id: String in l["needs"]:
		var have: int = main.st.count(id)
		var need: int = int(l["needs"][id])
		Ui.icon(self, id, Vector2(x + 2, y - 8))
		Ui.text(self, Vector2(x + 30, y), Db.item_name(id))
		Ui.right(self, Vector2(x + 190, y), "%d / %d" % [have, need], Ui.GREEN if have >= need else Ui.RED)
		y += 19
	if note != "":
		for w: String in Ui.fold(note, 186):
			Ui.text(self, Vector2(x + 6, f.end.y - 20 - Ui.LINE * (Ui.fold(note, 186).size() - 1) + Ui.LINE * Ui.fold(note, 186).find(w)), w, Ui.GREEN if note_good else Ui.RED)
