extends Node
## The rules, the data, the saves and the ground, checked without playing. Run by run_rules.gd.

## Which third of them to run (0: all), and what is in the first two.
var part: int = 0
const FIRST: Array[String] = ["_crew_at_home", "_works", "_older_save", "_pack", "_bar", "_body", "_beds", "_crafts", "_trade", "_place"]
const SECOND: Array[String] = ["_comes_along", "_new_home", "_fourth_room", "_menus", "_light_and_fire", "_pot"]

var bad: int = 0
var good: int = 0
var game: Node


func _ready() -> void:
	_run.call_deferred()


func check(what: bool, text: String) -> void:
	if what:
		good += 1
	else:
		bad += 1
		print("FAULT  ", text)


func same(got: Variant, want: Variant, text: String) -> void:
	check(got == want, "%s: got %s, wanted %s" % [text, got, want])


func _run() -> void:
	game = get_node("/root/Game")
	game.folder = "user://test_rules%d" % part
	var all: Array[Callable] = [_pack, _bar, _body, _beds, _crafts, _trade, _place, _finds, _friends, _story, _saves, _data, _words, _ways, _menus, _late, _left_lying, _ram, _stray, _crew_work, _crew_at_home, _comes_along, _pot, _works, _light_and_fire, _new_home, _fourth_room, _a_home, _lamp_by_night, _school_day, _feast_held, _older_save, _old_names, _cat_world]
	for t: Callable in all:
		var name_id: String = t.get_method()
		if part > 0 and part != (1 if name_id in FIRST else (2 if name_id in SECOND else 3)):
			continue
		var was: int = Time.get_ticks_msec()
		await t.call()
		if part > 0 and Time.get_ticks_msec() - was > 1500:
			print("%s took %.1f s" % [name_id, (Time.get_ticks_msec() - was) / 1000.0])
	print("%d checks, %d faults" % [good + bad, bad])
	get_tree().quit(mini(1, bad))


func _pack() -> void:
	var s: State = State.fresh()
	same(s.add("scrap", 250), 50, "what doesn't fit in a stack of 200 comes back")
	same(s.count("scrap"), 200, "a full stack")
	var laid: Array = []
	s.dropped.connect(func(id: String, n: int) -> void: laid.append([id, n]))
	s.give("scrap", 3)
	same(laid, [["scrap", 3]], "a present that doesn't fit is laid at his feet")
	check(not s.take("wood", 1), "nothing is taken that he hasn't got")
	check(s.take("scrap", 200) and not s.pack.has("scrap"), "the last of a stack leaves the pack")


func _bar() -> void:
	var s: State = State.fresh()
	for id: String in ["rusty_sword", "axe", "bomb"]:
		s.add(id)
	same(s.bar.slice(0, 3), ["rusty_sword", "axe", "bomb"], "each thing takes the next slot")
	s.choose_hand(2)
	s.take("bomb")
	same(s.in_hand(), "", "nothing in hand after the last bomb")
	s.add("bomb")
	same(s.in_hand(), "bomb", "it comes back to its own slot")
	s.add("iron_sword")
	same(s.bar[0], "iron_sword", "the better blade takes the old one's slot")
	s.swap_bar(0, 1)
	for id: String in Db.table("items"):
		if State.goes_in_hand(id):
			s.add(id)
			check(id in s.bar or id == "rusty_sword", "%s has a slot" % id)
	same(s.bar.slice(0, 2), ["axe", "iron_sword"], "two slots change places")


func _body() -> void:
	var s: State = State.fresh()
	s.energy = 100.0
	s.add("stew")
	s.hp = 1
	check(s.eat("stew"), "he eats")
	same([int(s.energy), s.hp], [230, 5], "a stew gives energy and hearts")
	s.thirst = 10.0
	check(s.cost("hoe") > 2.4, "work costs a thirsty cat more")
	s.thirst = 40.0
	same(s.drink(), "water", "sweet water first")
	s.pack.erase("water")
	same(s.drink(), "", "an empty flask")
	same(s.fill("ditch_water"), 4, "the flask holds four")
	s.minute = 1559.0
	check(s.tick(2.0), "the day ends at two in the night")
	s.add("coin", 100)
	s.sleep(true)
	same([s.day, int(s.minute), int(s.energy), s.count("coin")], [2, 360, 150, 90], "a collapse costs a tenth and half his strength")
	s.sleep()
	same([s.day, int(s.energy), s.hp], [3, 300, s.hp_max], "a night's sleep")


func _beds() -> void:
	var s: State = State.fresh()
	s.add("carrot_seeds", 3)
	same(s.work_bed(0, "carrot_seeds"), "Clear it with the hoe first.", "no sowing among wild plants")
	s.work_bed(0, "hoe")
	same(s.work_bed(0, "carrot_seeds"), "Till it first.", "nor in untilled earth")
	s.work_bed(0, "hoe")
	same(s.work_bed(0, "carrot_seeds"), "", "sown")
	same(s.work_bed(0, "watering_can"), "The can is empty.", "an empty can")
	for i: int in 3:
		s.can_water = 1
		same(s.work_bed(0, "watering_can"), "", "watered")
		check(not s.is_ripe(0), "not ripe on day %d" % i)
		s.sleep()
	check(s.is_ripe(0), "three watered mornings")
	check(s.harvest(0) and s.count("carrot") == 2, "two carrots")
	s.work_bed(0, "carrot_seeds")
	s.sleep()
	same(s.crop_stage(0), 0, "one dry morning only waits")
	s.sleep()
	same(s.crop_stage(0), 4, "two wither it")
	s.work_bed(0, "hoe")
	same(s.beds[0]["crop"], "", "the hoe clears it")
	s.flags["built_water"] = true
	s.sleep()
	check(s.beds[0]["wet"] and not s.beds[1]["wet"], "the pipes water what is tilled")


func _crafts() -> void:
	var s: State = State.fresh()
	var r: Dictionary = Db.recipes("make").filter(func(x: Dictionary) -> bool: return x["makes"] == "pickaxe")[0]
	check(s.make("make", r).begins_with("You are short of"), "short of things, and told which")
	s.add("wood", 10)
	s.add("scrap", 10)
	same([s.make("make", r), s.count("pickaxe"), s.count("wood")], ["", 1, 7], "a pickaxe made")
	same(s.make("make", r), "You can carry no more of those.", "one is enough")
	check(not s.recipe_list("make").any(func(x: Dictionary) -> bool: return x["makes"] == "iron_sword"), "the iron blade wants its plans")
	s.flags["plans"] = true
	check(s.recipe_list("make").any(func(x: Dictionary) -> bool: return x["makes"] == "iron_sword"), "and has them")
	var smelt: Dictionary = Db.recipes("smelt")[0]
	s.add("copper_ore", 30)
	s.add("coal", 9)
	for i: int in 5:
		same(s.stoke(smelt), "", "bar %d on the fire" % (i + 1))
	same(s.stoke(smelt), "It holds five at the most.", "no sixth")
	check(not s.empty_furnace(), "not the same day")
	s.sleep()
	check(s.empty_furnace() and s.count("copper_bar") == 5, "five bars in the morning")


func _trade() -> void:
	var s: State = State.fresh()
	same(s.buy("bread", 16), "You can't pay for that.", "no chits, no bread")
	s.add("turnip", 4)
	same(s.sell("turnip", 9), 48, "he sells what he has and no more")
	same([s.buy("bread", 16), s.count("bread"), s.count("coin")], ["", 1, 32], "bread bought")
	s.store_put("home", "bread")
	same([s.count("bread"), s.stores["home"].get("bread")], [0, 1], "into the chest")
	s.store_take("home", "bread")
	same([s.count("bread"), s.stores["home"].size()], [1, 0], "and out")
	for w: Array in Db.table("shop")["sells"]:
		check(not w[0] in Db.table("shop")["buys"] or int(w[1]) > int(Db.item(w[0])["price"]), "%s can't be bought and sold for gain" % w[0])


func _place() -> void:
	var s: State = State.fresh()
	var c: Vector2i = Vector2i(5, 1)
	s.add("chest", 1)
	check(s.place(c, "chest") and s.count("chest") == 0, "a chest set down")
	same(s.why_not_place(c, "fence", false), "Something stands there.", "one thing to a cell")
	s.add("scrap", 5)
	s.store_put("yard", "scrap")
	same(s.take_up(c), "full", "a full chest stays")
	s.store_take("yard", "scrap")
	same([s.take_up(c), s.count("chest")], ["chest", 1], "an empty one comes up")
	s.dig(Vector2i(6, 1))
	check(s.why_not_place(Vector2i(6, 1), "fence", false) != "" and s.why_not_place(Vector2i(6, 1), "path", false) == "", "only flagstones close a hole")


func _finds() -> void:
	var s: State = State.fresh()
	same(s.roll("heap", "a", 3), s.roll("heap", "a", 3), "the same heap on the same day holds the same")
	s.clear_place("heap@1,1", 2)
	s.sleep()
	check(s.is_gone("heap@1,1"), "still empty the next morning")
	s.sleep()
	check(not s.is_gone("heap@1,1"), "full again after two")
	s.clear_place("wall", 0)
	for i: int in 9:
		s.sleep()
	check(s.is_gone("wall"), "what is gone for good stays gone")


func _friends() -> void:
	var s: State = State.fresh()
	s.greet("bram")
	s.greet("bram")
	same(s.friends["bram"]["points"], 6, "one talk a day counts")
	s.add("blossom", 2)
	check(s.gift("bram", "blossom") and s.marks("bram") == 1, "a present they like")
	check(not s.gift("bram", "blossom") and s.count("blossom") == 1, "one present a day")
	for i: int in 9:
		s.practise("farm")
	same(s.level("farm"), 1, "nine deeds in the garden are a level")
	check(s.cost("hoe") < 2.0, "and the hoe costs less")


func _story() -> void:
	var s: State = State.fresh()
	same(s.step_of("main"), "blade", "the story begins at the workbench")
	for f: String in ["took_blade", "plate"]:
		s.flags[f] = true
	s.check_quests()
	same(s.step_of("main"), "sow", "two steps on")
	for w: Array in [["sow", 1], ["water", 1], ["engine", 3]]:
		s.count_deed(w[0], w[1])
	for f: String in ["outside", "met_bram", "clock_told", "clock_beaten", "sun_wound"]:
		s.flags[f] = true
	s.check_quests()
	check(s.is_done("main") and s.count("coin") == 100, "the story ends, and pays")


func _saves() -> void:
	var file: String = game.path()
	for f: String in ["", ".backup", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file + f))
	check(not game.has_save(), "no save to begin with")
	game.new_game()
	var s: State = game.state
	s.add("scrap", 7)
	s.flags["plate"] = true
	s.built["4,2"] = {"id": "fence", "age": 1}
	s.beds[3]["soil"] = "tilled"
	s.minute = 701.5
	var was: Dictionary = s.to_dict()
	check(game.save_game() and game.has_save(), "saved")
	check(game.load_game(), "read back")
	same(JSON.stringify(game.state.to_dict()), JSON.stringify(was), "everything as it was")
	s = game.state
	s.add("scrap", 1)
	game.save_game()
	var broken: FileAccess = FileAccess.open(file, FileAccess.WRITE)
	broken.store_string("{ half a sa")
	broken.close()
	check(game.load_game() and game.state.count("scrap") == 7, "a broken save falls back on the one before it")
	check(not ProjectSettings.globalize_path("user://").contains("Hearthvale"), "its folder is not the big game's")
	check(ProjectSettings.globalize_path("user://").trim_suffix("/").ends_with("app_userdata/Tabbyhollow Prototype"), "the player's saves are still where they were")


func _data() -> void:
	var items: Dictionary = Db.table("items")
	var icons: Array = Art.info("items")["icons"]
	for id: String in items:
		check(id in icons, "%s has a picture" % id)
		check(items[id].has("name") and items[id].has("about") and int(items[id].get("stack", 0)) > 0, "%s is whole" % id)
	for kind: String in ["cook", "smelt", "make", "place"]:
		for r: Dictionary in Db.recipes(kind):
			check(r.has("flag") or items.has(r["makes"]), "%s makes something" % r["makes"])
			for n: String in r["needs"]:
				check(items.has(n), "%s needs %s" % [r["makes"], n])
	for w: Array in Db.table("shop")["sells"]:
		check(items.has(w[0]), "Tilda sells %s" % w[0])
	for id: String in Db.table("shop")["buys"]:
		check(items.has(id) and int(items[id]["price"]) > 0, "Tilda buys %s" % id)
	for t: String in Db.rules("loot"):
		for l: Array in Db.rules("loot")[t]:
			check(items.has(l[0]) and l[1] <= l[2], "%s in %s" % [l[0], t])
	for f: String in Db.rules("foes"):
		for l: Array in Db.rules("foes")[f]["drops"]:
			check(items.has(l[0]), "%s drops %s" % [f, l[0]])
		check(Art.info("foes/foes").has(f), "%s has its pictures" % f)
	for id: String in ["fence", "plate_wall", "lamp_post", "bench", "chest", "path"]:
		check(id in Art.info("items")["placed"], "%s has a picture on the ground" % id)
	var said: RegEx = RegEx.create_from_string("Sound\\.play\\(\"([a-z_]+)\"")
	for f: String in DirAccess.get_files_at("res://scripts"):
		if f.ends_with(".gd"):
			for m: RegExMatch in said.search_all(FileAccess.get_file_as_string("res://scripts/" + f)):
				check(ResourceLoader.exists("res://audio/sfx/%s.wav" % m.get_string(1)), "%s plays %s" % [f, m.get_string(1)])
	for t: String in ["title", "village", "night", "homestead", "boss"]:
		check(ResourceLoader.exists("res://audio/music/%s.wav" % t), "the tune %s" % t)


func _words() -> void:
	for who: String in Db.table("talk"):
		var p: Dictionary = Db.person(who)
		var nodes: Dictionary = p["nodes"]
		check(p["start"][-1][0] == "", "%s always has something to say" % who)
		for o: Array in p["start"]:
			check(nodes.has(o[1]), "%s begins at %s" % [who, o[1]])
		for n: String in nodes:
			for a: Array in nodes[n].get("ask", []):
				check(a[1] == "" or nodes.has(a[1]), "%s/%s leads to %s" % [who, n, a[1]])
				check(Ui.wide(a[0]) < 160.0, "the answer '%s' fits its box" % a[0])
			for l: String in nodes[n].get("say", []):
				check(Ui.fold(l, 428.0).size() <= 4, "%s/%s fits the box" % [who, n])
			for e: String in nodes[n].get("do", []):
				var w: PackedStringArray = e.split(":")
				check(w[0] in ["give", "take", "flag", "quest", "friend", "say", "ui", "job", "mate", "plan", "heal"], "%s/%s does %s" % [who, n, e])
				check(w[0] not in ["give", "take"] or Db.table("items").has(w[1]), "%s/%s: %s" % [who, n, e])
				check(w[0] != "job" or Db.crew(w[1])["jobs"].has(w[2]), "%s/%s: %s" % [who, n, e])
				check(w[0] != "mate" or w[1] == "home" or Db.table("talk").has(w[1]), "%s/%s: %s" % [who, n, e])
				check(w[0] != "quest" or Db.table("quests").has(w[1]), "%s/%s: %s" % [who, n, e])
		for o: Array in p["start"]:
			# what is said again and again must leave room to ask for something
			var n: Dictionary = nodes[o[1]]
			check(n.has("do") or n.get("plain", false) or n.has("ask") or n.get("one", false), "%s can be asked along at '%s'" % [who, o[1]])
		for a: Array in p.get("also", []):
			check(nodes.has(a[1]) and Ui.wide(a[0]) < 160.0, "%s can always be asked '%s'" % [who, a[0]])
	for q: String in Db.table("quests"):
		for s: Dictionary in Db.quest(q)["steps"]:
			check(Ui.fold(s["text"], 158.0).size() <= 7, "%s/%s fits the corner" % [q, s["id"]])
	for t: Array in Db.table("help")["tips"]:
		check(Ui.wide(t[2]) < 590.0, "the tip '%s' fits the screen" % t[0])
	for t: Array in Db.table("help")["topics"]:
		check(Ui.fold(t[1], 186.0).size() <= 17, "help on '%s' fits" % t[0])


## Every thing that can be used, in every zone, can be walked to from where he comes in.
func _ways() -> void:
	var main: Main = load("res://main.tscn").instantiate()
	get_tree().root.add_child(main)
	await get_tree().process_frame
	game.new_game()
	main._begin(game.state)
	for f: String in ["took_blade", "plate", "hens", "sun_wound"]:
		main.st.flags[f] = true
	main.st.hens = [{"petted": false, "egg": true}, {"petted": false, "egg": false}]
	main.title.open = false
	for z: Array in [["bunker", ""], ["garden", "bunker"], ["street", "bunker"]]:
		main._build(z[0], z[1])
		await get_tree().process_frame
		var zone: Zone = main.zone
		check(zone.can_stand(zone.hero.position), "he stands on ground as he comes into the %s" % z[0])
		var from: Vector2 = zone.hero.position
		var ground: Dictionary = _flood(zone, from)
		for t: Thing in zone.things:
			if t.id in ["tree", "crate", "tools", "boards", "planks"] or t.id.begins_with("lamp") or t.id == "plate":
				continue
			var tool: String = "hoe" if t.on_tool.is_valid() and t.says() == "" else ""
			if tool == "" and t.says() == "":
				continue
			check(_reachable(ground, zone, t, from, tool), "%s at %s can be reached in the %s" % [t.id, t.position, z[0]])
		if z[0] == "street":
			for x: int in range(1, 79, 6):
				for y: int in 4:
					var p: Vector2 = (zone as ZoneStreet).foot_of(Vector2i(x, y)) - Vector2(0, 8)
					check(not zone.can_stand(p) or _near(ground, p), "the lot at %d,%d can be walked to" % [x, y])
	main.zone.process_mode = Node.PROCESS_MODE_DISABLED
	main.queue_free()
	await get_tree().process_frame


## All the ground he can walk to from a place, in steps of six pixels.
func _flood(zone: Zone, from: Vector2) -> Dictionary:
	var seen: Dictionary = {Vector2i.ZERO: from}
	var next: Array[Vector2i] = [Vector2i.ZERO]
	while not next.is_empty():
		var c: Vector2i = next.pop_back()
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var p: Vector2 = from + Vector2(c + d) * 6.0
			if not seen.has(c + d) and zone.can_stand(p):
				seen[c + d] = p
				next.append(c + d)
	seen["from"] = from
	return seen


func _near(ground: Dictionary, p: Vector2) -> bool:
	var c: Vector2i = Vector2i(((p - ground["from"]) / 6.0).round())
	for x: int in range(-1, 2):
		for y: int in range(-1, 2):
			if ground.has(c + Vector2i(x, y)):
				return true
	return false


func _reachable(ground: Dictionary, zone: Zone, t: Thing, from: Vector2, tool: String) -> bool:
	var h: Hero = zone.hero
	var g: Rect2 = Rect2(t.position + t.spot.position, t.spot.size)
	for side: String in Hero.SIDES:
		var d: Vector2 = Hero.SIDES[side]
		for away: float in [12.0, 16.0, 8.0, 20.0, 4.0]:
			for slip: float in [0.0, 6.0, -6.0, 14.0, -14.0]:
				var p: Vector2 = g.get_center() - d * (g.size * 0.5).dot(d.abs()) - d * away + Vector2(d.y, d.x) * slip
				if not zone.can_stand(p):
					continue
				h.position = p
				h.face = side
				var got: bool = zone.in_front(tool) == t
				h.position = from
				if got and _near(ground, p):
					return true
	return false


## The mouse points, a click chooses, and Esc leaves.
func _menus() -> void:
	var main: Main = load("res://main.tscn").instantiate()
	get_tree().root.add_child(main)
	await get_tree().process_frame
	game.new_game()
	main._begin(game.state)
	main.st.flags["took_blade"] = true
	main._build("bunker", "")
	main.title.open = false
	await get_tree().process_frame
	var bot: RefCounted = load("res://tests/bot.gd").new(get_tree(), main)
	await bot.tap("pause")
	same(main.menu.kind, "pause", "Esc opens the pause menu")
	await bot.point(main.menu.row_rect(3).get_center())
	same(main.menu.cursor, 3, "the mouse points at a line")
	await bot.click(main.menu.row_rect(3).get_center())
	same(main.menu.kind, "help", "a click chooses it")
	await bot.tap("pause")
	same(main.menu.kind, "pause", "Esc goes back a page")
	await bot.tap("pause")
	check(not main.menu.is_open(), "and out")
	var before: float = main.st.minute
	await bot.tap("pack")
	for i: int in 20:
		await get_tree().process_frame
	same(main.st.minute, before, "the clock waits while the pack is open")
	await bot.click(main.menu.tab_rect(1).get_center())
	same(main.menu.tab, 1, "a click turns the page")
	await bot.pick("Old Tin")
	same(main.menu.kind, "drop", "it asks before dropping")
	await bot.pick("Drop")
	same(main.st.count("tin"), 0, "dropped")
	check(main.zone.sorted.get_children().any(func(n: Node) -> bool: return n is Drop and n.id == "tin"), "and lying there")
	main.st.add("axe")
	main.st.add("bomb")
	main.menu.open("bar")
	await bot.click(main.menu.row_rect(0).get_center())
	await bot.click(main.menu.row_rect(1).get_center())
	same(main.st.bar.slice(0, 2), ["bomb", "axe"], "slots moved with two clicks")
	await bot.leave()
	main.queue_free()
	await get_tree().process_frame


## Up past two in the night: one collapse, one new day.
func _late() -> void:
	var main: Main = load("res://main.tscn").instantiate()
	get_tree().root.add_child(main)
	await get_tree().process_frame
	game.new_game()
	main._begin(game.state)
	main._build("street", "bunker")
	main.title.open = false
	main.st.minute = 1559.9
	Sound.heard.clear()
	await get_tree().create_timer(5.0).timeout
	same([main.st.day, main.st.zone, int(main.st.energy)], [2, "bunker", 150], "carried home once")
	same(Sound.heard.count("collapse"), 1, "and he falls once")
	main.queue_free()
	await get_tree().process_frame


## What lies on the ground lies there when he comes back, and the sun core can always be found.
func _left_lying() -> void:
	var main: Main = load("res://main.tscn").instantiate()
	get_tree().root.add_child(main)
	await get_tree().process_frame
	game.new_game()
	main._begin(game.state)
	main._build("street", "bunker")
	main.title.open = false
	main.zone.drop("scrap", 4, Vector2(700, 400))
	main._build("bunker", "street")
	check(main.save() and game.load_game(), "saved from the bunker")
	main._begin(game.state)
	main._build("street", "bunker")
	var there: Callable = func(id: String) -> int: return main.zone.sorted.get_children().filter(func(n: Node) -> bool: return n is Drop and n.id == id).size()
	same(there.call("scrap"), 1, "the scrap still lies in the street")
	same(there.call("spring"), 0, "no sun core yet")
	main.st.flags["clock_beaten"] = true
	main._build("street", "bunker")
	same(there.call("spring"), 1, "the sun core lies where the Tall One fell")
	main._build("bunker", "street")
	main._build("street", "bunker")
	same(there.call("spring"), 1, "and is still one")
	same(there.call("scrap"), 1, "and so is the scrap")
	main.st.add("spring")
	for n: Node in main.zone.sorted.get_children():
		if n is Drop:
			n.free()
	main._build("street", "bunker")
	same(there.call("spring"), 0, "and none once he has it")
	main.queue_free()
	await get_tree().process_frame


## A shardback's rush breaks on the raised shield; blows ring off its hide until then.
func _ram() -> void:
	for shield: bool in [true, false]:
		for side: float in [1.0, -1.0]:
			var main: Main = load("res://main.tscn").instantiate()
			get_tree().root.add_child(main)
			await get_tree().process_frame
			game.new_game()
			main._begin(game.state)
			main.st.minute = 600.0
			main.st.add("shield")
			main.st.add("rusty_sword")
			main._build("street", "bunker")
			main.title.open = false
			for f: Foe in main.zone.foes.duplicate():
				f.free()
			main.zone.foes.clear()
			var h: Hero = main.zone.hero
			h.position = Vector2(700, 400)
			h.face = "right" if side > 0.0 else "left"
			var ram: Foe = Foe.make(main.zone, "ram", Vector2(700 + 170 * side, 402))
			if shield:
				Input.action_press("block")
			var modes: Array[String] = []
			for i: int in 200:
				await get_tree().process_frame
				if modes.is_empty() or modes[-1] != ram.mode:
					modes.append(ram.mode)
				if ram.mode in ["daze", "skid"]:
					break
			var what: String = "from the %s, %s" % ["right" if side > 0.0 else "left", modes]
			if shield:
				same([main.st.hp, ram.mode], [8, "daze"], "the shield stops the shardback " + what)
				Input.action_release("block")
				var hp: int = ram.hp
				ram.struck(2, Vector2.RIGHT, 0.0)
				same(ram.hp, hp - 2, "and it can be hurt then")
				ram.set_mode("walk")
				ram.struck(2, Vector2.RIGHT, 0.0)
				same(ram.hp, hp - 2, "but not when it walks")
			else:
				same([main.st.hp, ram.mode], [6, "skid"], "without it the rush costs a heart " + what)
			main.queue_free()
			await get_tree().process_frame


## A stray is a cat, so it isn't killed: beaten, it counts once, drops what it stole, and runs.
func _stray() -> void:
	var main: Main = load("res://main.tscn").instantiate()
	get_tree().root.add_child(main)
	await get_tree().process_frame
	game.new_game()
	main._begin(game.state)
	main.st.minute = 600.0
	main._build("street", "bunker")
	main.title.open = false
	for f: Foe in main.zone.foes.duplicate():
		f.free()
	main.zone.foes.clear()
	main.zone.hero.position = Vector2(700, 420)
	main.st.hp = 8
	var stray: Foe = Foe.make(main.zone, "sweeper", Vector2(724, 420))
	var before: int = int(main.st.tally.get("sweeper", 0))
	stray.struck(99, Vector2.RIGHT, 0.0)
	same(stray.mode, "flee", "a beaten stray runs")
	check(not stray in main.zone.foes and not stray.can_be_hit(), "and cannot be struck again")
	same(int(main.st.tally.get("sweeper", 0)), before + 1, "it counts once")
	var from: float = stray.position.x
	for i: int in 48:
		await get_tree().process_frame
	check(is_instance_valid(stray) and stray.position.x > from + 60.0, "away from him")
	for i: int in 84:
		await get_tree().process_frame
	check(not is_instance_valid(stray), "and is gone")
	same(main.st.hp, 8, "it does him no harm on its way")
	main.queue_free()
	await get_tree().process_frame


## Who stays at home has something to show for it in the morning, and who was out has not.
func _crew_work() -> void:
	for who: String in Db.table("talk"):
		var c: Dictionary = Db.crew(who)
		check(c["jobs"].has(c["job"]) and Art.info("people")["hands"].has(who), "%s is whole" % who)
		for j: String in c["jobs"]:
			for g: Array in c["jobs"][j].get("gives", []):
				check(Db.table("items").has(g[0]), "%s/%s gives %s" % [who, j, g[0]])
			check(not c["jobs"][j].has("finds") or Db.rules("loot").has(c["jobs"][j]["finds"]), "%s/%s finds something" % [who, j])
			for g: Array in Db.rules("loot").get(c["jobs"][j].get("finds", ""), []):
				check(int(Db.item(g[0])["stack"]) >= 20, "%s/%s finds %s, and he will have room for it" % [who, j, g[0]])
	var s: State = State.fresh()
	s.pot = 40
	s.apply(["job:tilda:bake", "job:bram:darts"])
	check(s.holds("job:tilda:bake&!job:tilda:stores&job:pip:scout"), "they are asked to do something else")
	s.take_along("tilda")
	check(s.holds("mate:tilda&mate&!mate:pip") and s.mate_hp == 10, "Tilda comes along")
	s.take_along("bram")
	check(s.holds("mate:bram&!mate:tilda"), "one at a time")
	s.send_home()
	s.sleep()
	check(not s.box.has("bread") and not s.box.has("arrow") and not s.box.is_empty(), "only Pip had time to work: %s" % s.box)
	s.box = {}
	check(not s.sleep().is_empty(), "he is told of it in the morning")
	same([s.box.get("bread", 0), s.box.get("arrow", 0)], [1, 5], "a loaf and five darts")
	s.pack["bread"] = int(Db.item("bread")["stack"])
	var darts: int = s.count("arrow")
	s.empty_box()
	same([s.box, s.count("arrow")], [{"bread": 1}, darts + 5], "what he can't carry stays in the box")
	s.take_along("pip")
	check(str(s.sleep(true)[0]).contains("Pip carried you home"), "who is with him carries him home")
	same([s.mate, s.out], ["", []], "and in the morning everybody is at home")
	# Pip and the garden: watered at eight, or by the evening however early he sleeps
	s.apply(["job:pip:garden"])
	s.hens = [{"petted": false, "egg": false}]
	s.beds[0].merge({"soil": "tilled", "crop": "carrot", "age": 0}, true)
	s.minute = 479.0
	s.tick(1.0)
	check(s.beds[0]["wet"] and s.hens[0]["petted"], "at eight Pip has been round the garden")
	s.sleep()
	same([s.beds[0]["age"], s.hens[0]["egg"]], [1, true], "the crop has grown and there is an egg")
	s.sleep()
	same(s.beds[0]["age"], 2, "and grows the next day too")
	s.take_along("pip")
	s.sleep()
	same([s.beds[0]["age"], s.beds[0]["dry"]], [2, 1], "but not when Pip was out")


func _in_zone(z: String, from: String, st: State = null) -> Main:
	var main: Main = load("res://main.tscn").instantiate()
	get_tree().root.add_child(main)
	await get_tree().process_frame
	if st == null:
		game.new_game()
		st = game.state
		for f: String in ["took_blade", "plate", "met_bram"]:
			st.flags[f] = true
	main._begin(st)
	main._build(z, from)
	main.title.open = false
	await get_tree().process_frame
	return main


func _free(main: Main) -> void:
	main.queue_free()
	await get_tree().process_frame


func _one(main: Main, who: String) -> Person:
	for t: Thing in main.zone.things:
		if t is Person and t.id == who:
			return t
	return null


## At every hour, at any work, by the stove or under the tree: nobody stands where something must be used.
func _crew_at_home() -> void:
	for more: Array in [[], ["sun_wound"], ["built_table", "built_water", "built_kitchen", "came_hazel"], ["sun_wound", "built_table", "built_water", "built_kitchen", "came_hazel", "met_hazel"], ["built_table", "built_kitchen", "came_hazel", "met_hazel", "hungry"],
			["built_forge", "came_hazel", "met_hazel", "came_soot", "met_soot"], ["built_forge", "built_room", "came_hazel", "came_soot", "came_fern"], ["built_forge", "built_room", "came_hazel", "met_hazel", "came_soot", "met_soot", "came_fern", "met_fern"],
			["sun_wound", "built_table", "built_kitchen", "built_forge", "built_room", "came_hazel", "met_hazel", "came_soot", "met_soot", "came_fern", "met_fern"], ["built_table", "built_room", "came_hazel", "met_hazel", "came_soot", "met_soot", "came_fern", "met_fern", "hungry"], ["built_light", "came_dot", "came_button", "built_room", "came_fern"],
			["sun_wound", "built_table", "built_kitchen", "built_forge", "built_room", "built_light", "came_hazel", "met_hazel", "came_soot", "met_soot", "came_fern", "met_fern", "came_dot", "met_dot", "came_button", "met_button"],
			["sun_wound", "built_table", "built_kitchen", "built_forge", "built_room", "built_light", "built_school", "built_feast", "came_hazel", "met_hazel", "came_soot", "met_soot", "came_fern", "met_fern", "came_dot", "met_dot", "came_button", "met_button"],
			["built_table", "built_room", "built_school", "came_hazel", "met_hazel", "came_soot", "met_soot", "came_fern", "met_fern", "came_dot", "met_dot", "came_button", "met_button", "hungry"]]:
		for hour: Array in [[600.0, "stores", "strip", "scout"], [900.0, "bake", "darts", "garden"], [1200.0, "stores", "strip", "scout"], [1400.0, "stores", "strip", "scout"]]:
			game.new_game()
			var st: State = game.state
			for f: String in ["took_blade", "plate", "hens", "met_bram"] + more:
				st.flags[f] = true
			st.hungry = st.flags.has("hungry")
			st.minute = hour[0]
			st.work = {"tilda": hour[1], "bram": hour[2], "pip": hour[3]}
			st.box = {"scrap": 1}
			st.hens = [{"petted": false, "egg": true}, {"petted": false, "egg": false}]
			for z: Array in [["bunker", ""], ["garden", "bunker"]]:
				var main: Main = await _in_zone(z[0], z[1], st)
				var when: String = "at %d:00%s, %s" % [hour[0] / 60, " with " + ", ".join(more) if not more.is_empty() else "", z[0]]
				var from: Vector2 = main.zone.hero.position
				check(main.zone.can_stand(from), "he stands on free ground " + when)
				var ground: Dictionary = _flood(main.zone, from)
				var here: int = 0
				for t: Thing in main.zone.things:
					if t is Person and t.settled and st.spot_of(t.id) != "bed":
						here += 1
						check(main.zone.solids.has(t), "%s fills the ground they stand on %s" % [t.id, when])
					if t.id in ["tree", "crate", "tools", "plate"] or t.id.begins_with("hen") or t.says() == "":
						continue
					check(_reachable(ground, main.zone, t, from, ""), "%s can be reached %s" % [t.id, when])
				for i: int in 14 if z[0] == "garden" else 0:
					var bed: Thing = main.zone.things.filter(func(t: Thing) -> bool: return t.id == "bed%d" % i)[0]
					check(_reachable(ground, main.zone, bed, from, "hoe"), "bed %d can be worked %s" % [i, when])
				var want: int = 0
				for who: String in st.cats():
					want += 1 if st.spot_of(who) != "bed" and st.place_of(who)[0] == z[0] else 0
				same(here, want, "as many of them are here as should be " + when)
				await _free(main)
	# and they walk there themselves when the hour comes, down the stairs and up again
	var m: Main = await _in_zone("bunker", "")
	m.st.flags["sun_wound"] = true
	m.st.minute = 1139.9
	var tilda: Person = _one(m, "tilda")
	var at: Vector2 = tilda.position
	await get_tree().create_timer(2.0).timeout
	check(tilda.walking and tilda.position.distance_to(at) > 60.0 and not m.zone.solids.has(tilda), "at seven Tilda leaves her shelves")
	await get_tree().create_timer(9.0).timeout
	check(tilda.away and not tilda.visible and tilda.says() == "", "and goes down to the tree")
	m.st.minute = 1379.9
	await get_tree().create_timer(9.0).timeout
	check(tilda.settled and tilda.doing == "bed" and tilda.says() == "", "at eleven she comes up and goes to bed")
	await _free(m)


## One of them comes along: through the doors, after him, at what comes at him; sits down, and gets up.
func _comes_along() -> void:
	for who: String in ["tilda", "bram", "pip"]:
		var main: Main = await _in_zone("bunker", "")
		var st: State = main.st
		st.minute = 600.0
		var there: Vector2 = _one(main, who).position
		st.apply(["mate:" + who])
		await get_tree().process_frame
		await get_tree().process_frame
		check(main.zone.mate != null and main.zone.mate.position.distance_to(there) < 12.0 and main.zone.things.filter(func(t: Thing) -> bool: return t.id == who).size() == 1, "%s sets out from where they were" % who)
		await get_tree().create_timer(9.0).timeout
		check(main.zone.mate.position.distance_to(main.zone.hero.position) < 60.0, "%s comes to him through the rooms: %s" % [who, main.zone.mate.position])
		main._build("street", "bunker")
		await get_tree().process_frame
		var m: Mate = main.zone.mate
		check(m != null and m.who == who and main.zone.can_stand(m.position), "%s is with him in the street" % who)
		same(int(st.tally.get("along", 0)), 1, "it counts")
		same(main.zone.things.filter(func(t: Thing) -> bool: return t is Person).size(), 1, "the others stay at home")
		check(main.zone.in_front() == null or main.zone.in_front().id == "door", "%s is not between him and the door" % who)
		for f: Foe in main.zone.foes.duplicate():
			f.free()
		main.zone.foes.clear()
		main.zone.hero.position = Vector2(700, 420)
		m.position = Vector2(700, 440)
		m.trail.clear()
		main.st.hp = 8
		var stray: Foe = Foe.make(main.zone, "sweeper", Vector2(790, 420))
		var t: float = 0.0
		while t < 16.0 and stray != null and is_instance_valid(stray) and stray.mode != "flee":
			main.zone.hero.safe = 1.0
			st.mate_hp = 4
			await get_tree().process_frame
			t += get_process_delta_time()
		check(not is_instance_valid(stray) or stray.mode == "flee", "%s drives a stray off alone in %.1f s" % [who, t])
		same(int(st.tally.get("sweeper", 0)), 1, "and it counts for the crew")
		# a stray goes for whoever is nearer
		var near: Foe = Foe.make(main.zone, "sweeper", m.position + Vector2(60, 0))
		main.zone.hero.position = m.position + Vector2(-90, 0)
		near._process(0.01)
		check(near.prey == m, "a stray goes for %s, who is nearer" % who)
		m.position = main.zone.hero.position + Vector2(-90, 0)
		near._process(0.01)
		check(near.prey == main.zone.hero, "and for him when he is")
		near.free()
		main.zone.foes.clear()
		# enough is enough, and then it isn't
		m.safe = 0.0
		m.begin(Mate.FOLLOW)
		st.mate_hp = 1
		check(m.struck(2, m.position + Vector2(9, 0), 0.0) and not m.standing() and st.mate == who, "%s sits down" % who)
		check(not m.struck(2, m.position, 0.0) and m.says().begins_with("Help"), "and nothing more can happen to them")
		m.on_use.call()
		check(m.standing() and st.mate_hp == int(Db.crew(who)["hp"]) / 2 + 2, "he helps %s up" % who)
		m.safe = 0.0
		m.struck(20, m.position + Vector2(9, 0), 0.0)
		m.time = 14.0
		await get_tree().process_frame
		await get_tree().process_frame
		check(m.standing() and st.mate_hp >= 3, "or they get up by themselves")
		# lost, they find him again; sent home, they go
		main.zone.hero.position = Vector2(1300, 300)
		await get_tree().process_frame
		await get_tree().process_frame
		check(m.position.distance_to(main.zone.hero.position) < 60.0, "%s finds him again" % who)
		st.apply(["mate:home"])
		await get_tree().create_timer(2.4).timeout
		check(main.zone.mate == null and not is_instance_valid(m), "%s goes home" % who)
		await _free(main)
	# Pip picks things up, but not what he was meant to leave or to find himself
	var main: Main = await _in_zone("street", "")
	main.st.take_along("pip")
	main._build("street", "bunker")
	for f: Foe in main.zone.foes.duplicate():
		f.free()
	main.zone.foes.clear()
	main.zone.hero.position = Vector2(700, 420)
	main.zone.mate.position = Vector2(690, 430)
	var had: int = main.st.count("scrap")
	main.zone.drop("scrap", 3, Vector2(790, 430))
	main.zone.drop("spring", 1, Vector2(780, 450))
	main.zone.drop("stone", 1, Vector2(770, 410)).left_by_him = true
	await get_tree().create_timer(3.0).timeout
	same([main.st.count("scrap"), main.st.count("spring"), main.st.count("stone")], [had + 3, 0, 0], "Pip fetches the scrap, and leaves the sun core and what was put down")
	await _free(main)


## A game saved before the crew moved in goes on where it was.
## The pot: everybody eats, or nobody works until they have.
func _pot() -> void:
	for id: String in Db.table("items"):
		same(State.fills(id) > 0, Db.item(id)["type"] == "food" and id not in ["berries", "mushroom"], "%s can go in the pot if it would feed anybody" % id)
	for r: Dictionary in Db.recipes("cook"):
		if State.fills(r["makes"]) > 0:
			var raw: int = 0
			for id: String in r["needs"]:
				raw += State.fills(id) * int(r["needs"][id])
			check(State.fills(r["makes"]) > raw, "%s feeds more than what went into it" % r["makes"])
	var s: State = State.fresh()
	var first: int = s.pot
	same([s.mouths(), first, s.hungry], [4, 12, false], "four to feed, and three days of the last stores")
	check(not s.holds("pot"), "nobody minds it yet")
	s.sleep()
	same([s.pot, s.hungry, s.box.is_empty()], [first - 4, false, false], "a night, four portions")
	s.sleep()
	var words: Array[String] = s.sleep()
	same([s.pot, s.hungry], [0, false], "on the third morning it is empty, and everybody has eaten")
	check(s.holds("pot&!hungry") and words.any(func(l: String) -> bool: return l.contains("won't feed everybody tonight")), "and he is told: %s" % [words])
	s.empty_box()
	s.box = {}
	words = s.sleep()
	check(s.hungry and not s.box.is_empty() and words.any(func(l: String) -> bool: return l.contains("Nobody will work")), "a night with nothing: they had worked that day, and won't now")
	s.flags["plate"] = true
	same([s.spot_of("tilda"), s.spot_of("bram"), s.spot_of("pip")], ["stove", "stove", "stove"], "they sit by the stove")
	s.apply(["job:pip:garden"])
	s.beds[0].merge({"soil": "tilled", "crop": "carrot", "age": 0}, true)
	s.minute = 479.0
	s.tick(1.0)
	check(not s.beds[0]["wet"], "and Pip leaves the garden be")
	s.box = {}
	s.sleep()
	check(s.box.is_empty() and s.hungry, "so the box is empty the next morning")
	s.pack["turnip"] = 6
	same([s.put_in_pot("turnip", 3), s.pot, s.hungry], [3, 3, true], "three turnips are not enough for four")
	same([s.put_in_pot("turnip"), s.pot, s.hungry], [1, 0, false], "with the fourth they eat at once")
	same(s.spot_of("tilda"), "work", "and get up")
	same([s.put_in_pot("scrap"), s.put_in_pot("stew"), s.pot], [0, 0, 0], "no scrap in it, and nothing he hasn't got")
	s.pack["stew"] = 20
	same([s.put_in_pot("stew", 20), s.pot, s.count("stew")], [8, 40, 12], "it holds forty")
	same([s.put_in_pot("stew"), s.count("stew")], [0, 12], "and no more")
	s.pot = 3
	s.sleep()
	same([s.pot, s.hungry], [0, true], "three portions for four: gone, and not enough")
	var again: State = State.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	same([again.pot, again.hungry, again.plan], [0, true, ""], "all of it is saved")


## The works of the plan: what they need, what they give, and who comes.
func _works() -> void:
	var all: Array = State.all_works()
	same(all.size(), Db.table("works")["works"].size(), "every work is in a part of the plan")
	for id: String in all:
		var w: Dictionary = State.work_data(id)
		check(ResourceLoader.exists("res://art/plan/%s.png" % id), "%s is drawn in the plan" % id)
		check(Ui.fold(w["about"], 196.0).size() <= 7, "what is said of %s fits" % id)
		check(Ui.head.get_string_size(w.get("short", w["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x <= 196.0, "and so does what it is called")
		check(w.has("needs") and (w.has("hand") or w.has("scene") or (w.has("stand") and w.has("done"))), "%s is whole" % id)
		for l: Array in w.get("scene", []):
			check((l[0] == "" or (Db.table("talk").has(l[0]) and Talk.FACE.get(l[0], 9) > 0)) and Ui.fold(l[1], 428.0).size() <= 4, "%s says it, and it fits" % l[0])
		for n: String in w.get("needs", {}):
			check(Db.table("items").has(n) and int(Db.item(n)["stack"]) >= int(w["needs"][n]), "%s needs %s, and he can carry it all" % [id, n])
	for who: String in Db.table("crew")["cats"]:
		check(Talk.PITCH.has(who) and ZoneGarden.GUESTS.has(who), "%s has a voice and a place at the table" % who)
	same(int(Db.table("works")["most"]), Db.table("crew")["cats"].size() + 1, "a place for each of them and one for him")
	var s: State = State.fresh()
	s.pot = 40
	same([s.why_not_work("kitchen"), s.why_not_work("table")], ["Mend the plan table first.", ""], "the table comes first")
	check(s.build_work("table").begins_with("You are short of") and not s.is_built("table"), "and is not mended with empty paws")
	for id: String in ["table", "water", "kitchen"]:
		s.plan = id
		for n: String in State.work_data(id)["needs"]:
			s.pack[n] = int(State.work_data(id)["needs"][n]) + 1
		same([s.build_work(id), s.is_built(id), s.plan], ["", true, ""], "%s built" % id)
		for n: String in State.work_data(id)["needs"]:
			same(s.count(n), 1, "%s took the %s it needed" % [id, n])
		check(s.build_work(id) != "", "%s is built once" % id)
	check(s.build_work("sun") != "" and not s.is_built("sun"), "the sun is set in the garden, not at the table")
	for id: String in ["light", "school", "feast"]:
		check(s.why_not_work(id).contains("Light and fire"), "%s waits for the second part" % id)
	s.beds[0]["soil"] = "tilled"
	check(not s.cats().has("hazel") and s.mouths() == 4, "nobody has come yet")
	var words: Array[String] = s.sleep()
	check(s.beds[0]["wet"], "the pipes water the beds")
	check(s.cats().has("hazel") and s.mouths() == 5 and words.any(func(l: String) -> bool: return l.contains("smelled the kitchen")), "somebody smelled the kitchen: %s" % [words])
	s.minute = 700.0
	same([s.spot_of("hazel"), s.place_of("hazel")[0]], ["door", "bunker"], "she waits by the great door")
	s.box = {}
	s.sleep()
	check(not s.box.has("hotpot"), "and cooks nothing before he has spoken to her")
	s.flags["met_hazel"] = true
	same(s.spot_of("hazel"), "work", "then she goes to the stove")
	check(not s.sleep().any(func(l: String) -> bool: return l.contains("smelled")) and s.box.get("hotpot", 0) == 1, "a hot dish every morning, and she came only once")


## The second part of the plan: the star forge, the closed room, the sun, and the two who come for them.
func _light_and_fire() -> void:
	var s: State = State.fresh()
	s.pot = 40
	var needs: Callable = func(id: String) -> void:
		for n: String in State.work_data(id)["needs"]:
			s.pack[n] = int(State.work_data(id)["needs"][n])
	for id: String in ["forge", "room"]:
		check(s.why_not_work(id).begins_with("Mend the plan table"), "%s waits for the table" % id)
	s.flags["built_table"] = true
	s.flags["built_water"] = true
	for id: String in ["forge", "room"]:
		needs.call(id)
		check(s.build_work(id).contains("A roof that holds") and not s.is_built(id) and s.has_all(State.work_data(id)["needs"]), "%s waits for the kitchen, and takes nothing" % id)
	same(s.why_not_work("sun"), State.work_data("sun")["hand"], "but the sun waits for nobody")
	s.flags["built_kitchen"] = true
	s.quests["home"] = 0
	s.flags["came_hazel"] = true
	s.flags["met_hazel"] = true
	s.tracked = "home"
	s.check_quests()
	check(s.is_done("home") and s.step_of("fire") == "works" and s.tracked == "main", "with the first part done he hears of the second")
	# the furnace, and what still lies in it when the forge comes
	s.pack = {"copper_ore": 9, "coal": 5}
	var copper: Dictionary = Db.recipes("smelt")[0]
	same([s.stoke(copper), s.stoke(copper), s.count("copper_bar"), s.empty_furnace()], ["", "", 0, false], "in the furnace two bars take the night")
	needs.call("forge")
	same([s.build_work("forge"), s.is_built("forge")], ["", true], "the star forge is built")
	check(s.empty_furnace() and s.count("copper_bar") == 2, "and what lay in the furnace is his")
	same([s.stoke(copper), s.count("copper_bar"), s.furnace.is_empty()], ["", 3, true], "a bar is ready at once")
	check(s.stoke(copper).begins_with("You are short"), "and not for nothing")
	# somebody saw the light
	check(not s.cats().has("soot"), "nobody has come for it yet")
	check(s.sleep().any(func(l: String) -> bool: return l.contains("stray")) and s.cats().has("soot"), "a stray comes to the light")
	same([s.mouths(), s.spot_of("soot")], [6, "door"], "one more to feed, and he waits by the door")
	s.flags["met_soot"] = true
	same([s.bed_of("soot")["asleep"], s.place_of("soot")[0]], ["soot_curled", "bunker"], "he sleeps on the floor by the forge")
	s.box = {}
	s.sleep()
	check(not s.box.is_empty(), "and there is something in the box for his carrying: %s" % s.box)
	# the closed room
	var hearts: int = s.hp_max
	s.hp = 1
	same(s.down_time(), 14.0, "whoever sits down sits a good while")
	needs.call("room")
	same([s.build_work("room"), s.hp_max, s.hp], ["", hearts + 2, hearts + 2], "the closed room is one more heart")
	same(s.down_time(), 7.0, "and they are up in half the time")
	same(s.bed_of("soot")["asleep"], "soot_asleep", "there is a bed for Soot")
	check(s.build_work("room") != "" and s.hp_max == hearts + 2, "once")
	check(s.sleep().any(func(l: String) -> bool: return l.contains("green coat")) and s.cats().has("fern"), "somebody heard the bang")
	s.hp = 3
	check(s.holds("hurt"), "he is hurt")
	s.apply(["flag:met_fern", "heal"])
	check(s.hp == s.hp_max and not s.holds("hurt"), "and Fern mends him")
	s.check_quests()
	check(s.is_done("fire"), "the errand is done with both of them in")
	# the sun
	s.pack = {"spring": 1, "copper_bar": 1, "wire": 9}
	s.plan = ""
	check(s.light_sun().contains("Copper Bar") and s.count("spring") == 1 and not s.is_built("sun") and s.plan == "sun", "the core needs its cradle, and he is told what for")
	s.beds[0].merge({"soil": "tilled", "crop": "pumpkin", "age": 3, "wet": false, "dry": 0}, true)
	s.beds[1].merge({"soil": "tilled", "crop": "turnip", "age": 0, "wet": true, "dry": 0}, true)
	check(not s.is_ripe(0) and s.crop_stage(0) == 2, "a pumpkin of three days is not ripe")
	s.pack["copper_bar"] = 2
	same([s.light_sun(), s.count("spring"), s.count("copper_bar"), s.count("wire"), s.plan], ["", 0, 0, 5, ""], "and then it shines")
	check(s.is_built("sun") and s.light_sun() != "" and s.is_ripe(0) and s.crop_stage(0) == 3, "and the pumpkin with it")
	s.sleep()
	check(s.is_ripe(1), "a turnip is ripe after one night")
	for crop: String in Db.rules("crops"):
		same(State.days_of(crop, true), State.days_of(crop, false) - 1, "%s is ripe a day sooner" % crop)
	same(s.mouths(), 7, "seven to feed")


## The same in the bunker itself: the light, the load, the way to the fourth room, and who mends him.
func _fourth_room() -> void:
	game.new_game()
	var st: State = game.state
	for f: String in ["took_blade", "plate", "met_bram", "built_table", "built_water", "built_kitchen", "came_hazel", "met_hazel", "clock_told"]:
		st.flags[f] = true
	st.minute = 600.0
	st.furnace = {"makes": "copper_bar", "n": 2, "ready": false}
	var main: Main = await _in_zone("bunker", "", st)
	var bot: RefCounted = load("res://tests/bot.gd").new(get_tree(), main)
	var z: ZoneBunker = main.zone
	check(z.extent.x == 960.0 and z.glow == null and z.things.any(func(t: Thing) -> bool: return t.id == "rubble"), "rubble at the end of the walkway")
	check(not z.can_stand(Vector2(1116, 300)) and not z.can_stand(Vector2(900, 336)), "and no way past it")
	for id: String in ["forge", "room"]:
		for n: String in State.work_data(id)["needs"]:
			st.pack[n] = int(State.work_data(id)["needs"][n])
		main.open_menu("plan")
		await bot.click(PlanPage.row_rect(State.all_works().find(id)).get_center())
		same(PlanPage.button_word(st, id), "Build it", "%s can be built" % id)
		await bot.click(PlanPage.BUTTON.get_center())
		await get_tree().create_timer(2.2).timeout
		check(st.is_built(id) and main.talk.open and main.zone.can_stand(main.zone.hero.position), "%s built, and he stands before it" % id)
		await bot.talk()
	z = main.zone
	check(z.glow != null and z.extent.x == 1284.0 and not z.things.any(func(t: Thing) -> bool: return t.id == "rubble"), "the forge glows and the way is clear")
	main.open_menu("plan")
	await bot.click(PlanPage.row_rect(State.all_works().find("sun")).get_center())
	same(PlanPage.button_word(st, "sun"), "Choose this", "the sun can be chosen, to know what it needs")
	await bot.click(PlanPage.BUTTON.get_center())
	same([st.plan, PlanPage.button_word(st, "sun")], ["sun", ""], "and is")
	await bot.leave()
	z._use_furnace()
	same([st.count("copper_bar"), st.furnace.is_empty()], [2, true], "the bars of the old furnace come out of the forge")
	st.pack["iron_ore"] = 3
	st.pack["coal"] = 1
	z._use_furnace()
	await bot.pick("Nova Bar")
	same(st.count("iron_bar"), 1, "a nova bar at once")
	await bot.leave()
	await bot.go(Vector2(1180, 280), 4.0)
	check(main.zone.hero.position.distance_to(Vector2(1180, 280)) < 12.0, "he walks into the fourth room: %s" % main.zone.hero.position)
	# both come in one night
	for f: String in ["came_soot", "came_fern"]:
		st.flags[f] = true
	st.hp = 3
	main._build("bunker", "")
	await get_tree().process_frame
	var soot: Person = _one(main, "soot")
	var fern: Person = _one(main, "fern")
	check(soot.settled and fern.settled and soot.position.distance_to(fern.position) > 40.0 and soot.position.x < 930.0 and fern.position.x < 930.0, "both wait by the great door")
	main.talk_to(fern)
	await bot.talk()
	check(st.flags.has("met_fern") and st.hp == st.hp_max, "Fern mends him before he has said a word")
	main.talk_to(soot)
	await bot.talk()
	check(st.flags.has("met_soot") and st.count("coin") > 0, "Soot gives back what was never his")
	same([z != main.zone, st.is_done("fire")], [true, false], "the errand looks at what is done")
	await get_tree().create_timer(12.0).timeout
	check(fern.settled and fern.position.distance_to(Vector2(1162, 246)) < 2.0, "Fern goes to her sick bed: %s" % fern.position)
	# from the door to the workshop with a load, and back without one
	var seen: Dictionary = {}
	var t: float = 0.0
	while t < 60.0 and not (seen.has("there") and seen.has("home")):
		await get_tree().process_frame
		t += get_process_delta_time()
		if soot.walking:
			seen["with" if soot._load != null and soot._load.visible else "without"] = true
		if soot.settled and soot.far:
			seen["there"] = soot.position.distance_to(Vector2(286, 266)) < 2.0
		elif soot.settled and seen.has("there"):
			seen["home"] = soot.position.distance_to(Vector2(738, 252)) < 2.0
	check(seen.get("with", false) and seen.get("there", false) and seen.get("home", false) and seen.has("without"), "Soot carries a load to the workshop and comes back for the next: %s" % seen)
	st.hp = 5
	main.talk_to(fern)
	check(main.talk.node["do"] == ["heal"], "she sees that he is hurt")
	await bot.talk()
	same(st.hp, st.hp_max, "and mends him again")
	await _free(main)


## A game in which the first two parts of the plan stand, and all who came for them have moved in.
func _seven() -> State:
	var s: State = State.fresh()
	s.pot = 40
	for f: String in ["took_blade", "plate", "met_bram", "met_tilda", "met_pip", "clock_told", "clock_beaten", "sun_wound", "built_table", "built_water", "built_kitchen", "built_forge", "built_room", "came_hazel", "met_hazel", "came_soot", "met_soot", "came_fern", "met_fern", "soot_bed"]:
		s.flags[f] = true
	s.quests = {"main": 10, "home": 3, "fire": 2, "nine": 0}
	s.day = 12
	s.minute = 600.0
	return s


func _bring_for(s: State, id: String) -> void:
	for n: String in State.work_data(id)["needs"]:
		s.pack[n] = int(State.work_data(id)["needs"][n])


## The last part of the plan: the light, the two who come for it, the school and the feast.
func _a_home() -> void:
	var s: State = _seven()
	s.flags.erase("sun_wound")
	s.quests["fire"] = 1
	s.quests.erase("nine")
	s.check_quests()
	same([s.is_done("fire"), s.step_of("nine"), s.why_not_work("light").contains("Light and fire")], [true, "sun", true], "the last part begins when the sun shines")
	s.flags["sun_wound"] = true
	s.check_quests()
	same([s.step_of("nine"), s.why_not_work("light"), s.why_not_work("school")], ["works", "", ""], "and then he may begin with either")
	check(s.why_not_work("feast").contains("7 of you"), "but the feast is for nine: %s" % s.why_not_work("feast"))
	_bring_for(s, "light")
	same([s.build_work("light"), s.count("part"), s.is_built("light"), s.cats().has("dot")], ["", 0, true, false], "the light is on")
	var words: Array[String] = s.sleep()
	check(words.any(func(l: String) -> bool: return l.contains("Two young ones")) and s.cats().has("dot") and s.cats().has("button") and s.mouths() == 9, "two come to it in one night: %s" % [words])
	check(not s.sleep().any(func(l: String) -> bool: return l.contains("Two young ones")), "once")
	s.minute = 900.0
	same([s.spot_of("dot"), s.spot_of("button")], ["door", "door"], "they wait by the door")
	check(s.why_not_work("feast").contains("by the great door"), "and nobody sits down before they have been asked in")
	s.flags["met_dot"] = true
	s.flags["met_button"] = true
	same([s.place_of("dot")[0], s.place_of("button")[0], s.job_of("pip")], ["garden", "garden", "scout"], "by day they play in the garden")
	var beds: Dictionary = {}
	for who: String in s.cats():
		beds[str(s.bed_of(who)["lies"].slice(0, 2))] = who
	same(beds.size(), 8, "a bed for each of them")
	# the school
	s.skills["farm"] = 0
	s.practise("farm", 2)
	same(s.skills["farm"], 2, "he learns as he always did")
	_bring_for(s, "school")
	same(s.build_work("school"), "", "the school is built")
	s.practise("farm", 2)
	s.practise("fight")
	same([s.skills["farm"], s.skills["fight"]], [6, 2], "and now twice as fast")
	same([s.place_of("dot")[0], s.place_of("button")[0], s.job_of("pip")], ["bunker", "bunker", "teach"], "the young ones are at the school, and Pip with them in the afternoon")
	s.minute = 700.0
	same([s.job_of("dot"), s.job_of("pip")], ["learn", "scout"], "but not in the morning")
	s.minute = 900.0
	check(s.holds("job:pip:scout") and s.holds("does:pip:teach") and not s.holds("does:pip:scout"), "he has been asked for the drone, all the same")
	s.box = {}
	s.hungry = false
	s.pot = 40
	s.out = ["tilda", "bram", "hazel", "soot", "fern", "dot", "button"]
	s._crew_night()
	check(not s.box.is_empty(), "and has something for the box even if the day ends while he teaches")
	s.sleep()
	s.check_quests()
	same(s.step_of("nine"), "feast", "nothing is left but the feast")
	# the feast
	s.minute = 600.0
	check(s.build_work("feast").begins_with("You are short of") and not s.is_built("feast"), "not without the food")
	_bring_for(s, "feast")
	s.take_along("tilda")
	s.pot = 3
	s.hungry = true
	var had: int = s.count("coin")
	same([s.build_work("feast"), s.mate, s.hungry, s.count("pie"), s.count("blossom")], ["", "", false, 0, 0], "everybody sits down")
	s.check_quests()
	same([s.is_done("nine"), s.count("coin")], [true, had + 100], "and the last errand is done")
	words = s.sleep()
	check(words.any(func(l: String) -> bool: return l.contains("slept late")) and not s.hungry and s.pot == 3, "nobody touches the pot that night")
	check(words.any(func(l: String) -> bool: return l.contains("won't feed everybody")), "though it won't do for the next")
	s.sleep()
	check(s.hungry and s.pot == 0, "and the day after they eat as they always did")
	# all of it can be had
	for id: String in State.work_data("feast")["needs"]:
		var made: Array = Db.recipes("cook").filter(func(r: Dictionary) -> bool: return r["makes"] == id)
		check(id == "blossom" or not made.is_empty(), "%s can be cooked" % id)
		for r: Dictionary in made:
			if r.has("known"):
				check(Db.table("talk").values().any(func(p: Dictionary) -> bool: return p["nodes"].values().any(func(n: Dictionary) -> bool: return r["known"] in n.get("do", []))), "somebody teaches him %s" % id)


## With the lamp over his door lit, what walks by night stays past the fallen tram.
func _lamp_by_night() -> void:
	for lit: bool in [false, true]:
		game.new_game()
		var st: State = _seven()
		st.minute = 1190.0
		if lit:
			st.flags["built_light"] = true
		var main: Main = await _in_zone("street", "bunker", st)
		var z: ZoneStreet = main.zone
		same(z.beam != null, lit, "the lamp hangs over the door")
		check(z.foes.any(func(f: Foe) -> bool: return f.position.x < ZoneStreet.LIGHT_END), "by day a stray walks this side of the tram")
		check(z.hold_back(960.0, 900.0) == 900.0, "and nothing holds it back")
		z.hero.position = Vector2(905, 440)
		z.hero.safe = 999.0
		var old: Foe = Foe.make(z, "ram", Vector2(700, 480), "")
		st.minute = 1201.0
		var worst: float = 9999.0
		for i: int in 900:
			await get_tree().process_frame
			st.minute = 1230.0
			z.hero.position = Vector2(905, 440)
			z.hero.safe = 999.0
			if i > 300:
				for f: Foe in z.foes:
					worst = minf(worst, f.position.x)
		if lit:
			check(worst >= ZoneStreet.LIGHT_END - 0.01, "nothing wild is nearer than the tram: %d" % worst)
			check(z.foes.size() >= 4 and z.foes.any(func(f: Foe) -> bool: return f.position.x < ZoneStreet.LIGHT_END + 160.0), "though it comes as near as it can: %s" % [z.foes.map(func(f: Foe) -> int: return int(f.position.x))])
			check(is_instance_valid(old) and old.position.x >= ZoneStreet.LIGHT_END, "a shardback goes back to its own end")
			check(z.fire_push(Vector2(500, 400)).x > 0.0 and z.hold_back(960.0, 900.0) == ZoneStreet.LIGHT_END and z.hold_back(700.0, 690.0) == 700.0 and z.hold_back(700.0, 710.0) == 710.0, "and only that way")
			main._build("street", "bunker")
			await get_tree().process_frame
			check(main.zone.foes.all(func(f: Foe) -> bool: return f.position.x > ZoneStreet.LIGHT_END), "nor is anything there when he comes out at night")
			st.minute = 600.0
			main._build("street", "bunker")
			check(main.zone.foes.any(func(f: Foe) -> bool: return f.position.x < ZoneStreet.LIGHT_END), "by day the strays are back")
		else:
			check(worst < ZoneStreet.LIGHT_END, "without it they come all the way: %d" % worst)
		await _free(main)
	# the Tall One is afraid of nothing
	var st: State = _seven()
	st.flags["built_light"] = true
	st.flags.erase("sun_wound")
	st.flags.erase("clock_beaten")
	st.quests["main"] = 8
	st.minute = 1260.0
	var main: Main = await _in_zone("street", "bunker", st)
	var z: ZoneStreet = main.zone
	z.clock_foe.position = Vector2(960, 440)
	z.clock_foe.alarmed = true
	z.hero.position = Vector2(700, 440)
	for i: int in 240:
		await get_tree().process_frame
		z.hero.safe = 999.0
	check(z.clock_foe.position.x < ZoneStreet.LIGHT_END, "but the Tall One walks where it likes: %d" % z.clock_foe.position.x)
	await _free(main)


## A day at the school: who is there, and that nobody walks through the table.
func _school_day() -> void:
	game.new_game()
	var st: State = _seven()
	for f: String in ["built_light", "built_school", "came_dot", "came_button"]:
		st.flags[f] = true
	st.minute = 600.0
	var main: Main = await _in_zone("bunker", "", st)
	var bot: RefCounted = load("res://tests/bot.gd").new(get_tree(), main)
	var z: ZoneBunker = main.zone
	check(z.lamp_glow != null and z.things.any(func(t: Thing) -> bool: return t.id == "desk"), "the lamp glows, and there is a table in the fourth room")
	var ground: Dictionary = _flood(z, z.hero.position)
	for t: Thing in z.things:
		if t.id == "desk" or (t is Person and (t as Person).settled):
			check(_reachable(ground, z, t, z.hero.position, ""), "%s can be reached with everybody at home" % t.id)
	for who: String in ["dot", "button"]:
		var p: Person = _one(main, who)
		check(p.settled and p.says() == "Talk" and p.position.x > 770.0 and p.position.x < 806.0, "%s waits by the great door" % who)
		main.talk_to(p)
		await bot.talk()
		check(st.flags.has("met_" + who), "%s moves in" % who)
	for to: Vector2 in [Vector2(1198, 256), Vector2(1230, 290), Vector2(1166, 290)]:
		for l: Array in [[Vector2(440, 300), to], [to, Vector2(440, 300)]]:
			var way: Array = [l[0]] + Array(z.way_for(l[0], l[1])) + [l[1]]
			var near: bool = false
			for i: int in way.size() - 1:
				for k: int in 60:
					near = near or Rect2(ZoneBunker.DESK + Vector2(-28, -23), Vector2(56, 24)).has_point(way[i].lerp(way[i + 1], k / 60.0))
			check(not near, "the way %s to %s goes round the table" % l)
	main.st.minute = 839.0
	var desk: Rect2 = Rect2(ZoneBunker.DESK + Vector2(-25, -19), Vector2(50, 18))
	var through: Array[String] = []
	var t: float = 0.0
	while t < 30.0 and not (_one(main, "pip").settled and _one(main, "pip").doing == "work teach"):
		await get_tree().process_frame
		t += get_process_delta_time()
		for who: String in ["pip", "dot", "button"]:
			if desk.has_point(_one(main, who).position) and who not in through:
				through.append(who)
	same(through, [], "nobody walks through the table")
	for l: Array in [["dot", 1166, 290], ["button", 1230, 290], ["pip", 1198, 256]]:
		check(_one(main, l[0]).settled and _one(main, l[0]).position.distance_to(Vector2(l[1], l[2])) < 2.0, "%s is at the school by two: %s" % [l[0], _one(main, l[0]).position])
	main.talk_to(_one(main, "pip"))
	check(str(main.talk.node["say"][0]).contains("TEACHER"), "and Pip is being a teacher")
	await bot.talk()
	st.minute = 1025.0
	t = 0.0
	while t < 30.0 and not (_one(main, "pip").settled and _one(main, "pip").doing == "work scout"):
		await get_tree().process_frame
		t += get_process_delta_time()
		if desk.has_point(_one(main, "pip").position):
			through.append("pip")
	check(through.is_empty() and _one(main, "pip").position.x < 600.0, "till five, and then he goes back to his drone")
	await _free(main)


## The feast from the button to the morning after it.
func _feast_held() -> void:
	game.new_game()
	var st: State = _seven()
	for f: String in ["built_light", "built_school", "came_dot", "met_dot", "came_button", "met_button", "hens"]:
		st.flags[f] = true
	st.quests["nine"] = 3
	_bring_for(st, "feast")
	st.minute = 1300.0
	var main: Main = await _in_zone("bunker", "", st)
	var bot: RefCounted = load("res://tests/bot.gd").new(get_tree(), main)
	main.open_menu("plan")
	await bot.click(PlanPage.row_rect(State.all_works().find("feast")).get_center())
	same(PlanPage.button_word(st, "feast"), "Lay the table", "the table can be laid")
	await bot.click(PlanPage.BUTTON.get_center())
	await get_tree().create_timer(2.6).timeout
	check(main.feasting and main.zone is ZoneGarden and not main.playing() and not main.talk.open and not main.hud.visible, "they sit down under the tree, and nothing else is on the screen")
	var guests: Array = main.zone.sorted.get_children().filter(func(n: Node) -> bool: return n is Guest)
	same(guests.size(), 8, "all eight of them")
	check(main.zone.things.all(func(t: Thing) -> bool: return not t is Person), "and nobody is anywhere else")
	var at: Vector2 = main.zone.hero.position
	await bot.tap("use")
	await bot.tap("attack")
	await bot.tap("pause")
	bot.lean(Vector2.LEFT)
	await get_tree().create_timer(1.6).timeout
	bot.let_go()
	check(main.zone.hero.position == at and not main.menu.is_open() and main.end_card < 0.0, "he stays at the table")
	check(main.talk.open and main.talk.who == "" and main.zone.process_mode == Node.PROCESS_MODE_INHERIT, "there is a word from each of them")
	var spoke: Dictionary = {}
	for i: int in 60:
		if not main.talk.open:
			break
		spoke[main.talk.who] = true
		main.talk.say_yes()
		await get_tree().process_frame
	same(spoke.size(), 9, "from all eight, and the rest of it: %s" % [spoke.keys()])
	check(main.end_card >= 0.0 and main.last_page.visible, "and then the last page")
	await bot.click(Vector2(320, 180))
	check(main.feasting and not main.fading, "which can't be clicked away at once")
	await get_tree().create_timer(2.3).timeout
	await bot.click(Vector2(320, 180))
	await get_tree().create_timer(2.6).timeout
	same([main.feasting, main.end_card, st.day, st.zone, st.is_done("nine")], [false, -1.0, 13, "bunker", true], "he wakes the next day")
	check(main.talk.open and main.hud.visible, "to be told how late it is")
	await bot.talk()
	check(main.playing(), "and goes on")
	main._build("garden", "bunker")
	await get_tree().process_frame
	check(not main.zone.sorted.get_children().any(func(n: Node) -> bool: return n is Guest), "the table is gone from the garden")
	await _free(main)


## The table and the pot as he uses them, with the mouse and the keys.
func _new_home() -> void:
	var main: Main = await _in_zone("bunker", "")
	var st: State = main.st
	var bot: RefCounted = load("res://tests/bot.gd").new(get_tree(), main)
	main.open_menu("plan")
	(main.zone as ZoneBunker)._use_table()
	check(st.quests.has("home") and st.plan == "table", "looking at the dark table is enough to begin")
	same(main.menu.cursor, 0, "the table is the first thing to mend")
	await bot.click(PlanPage.row_rect(2).get_center())
	same(main.menu.cursor, 2, "a click looks at the kitchen")
	await bot.point(PlanPage.row_rect(1).get_center())
	same(main.menu.cursor, 2, "and the mouse passing over another line does not")
	await bot.click(PlanPage.BUTTON.get_center())
	check(st.plan == "table" and main.menu.note != "", "which can't be chosen yet")
	st.pack.merge({"scrap": 18, "wire": 5, "part": 1, "clay": 14, "stone": 12, "glass": 1}, true)
	await bot.click(PlanPage.row_rect(0).get_center())
	same(PlanPage.button_word(st, "table"), "Build it", "he has all it needs")
	await bot.click(PlanPage.BUTTON.get_center())
	await get_tree().create_timer(2.2).timeout
	check(st.is_built("table") and not main.menu.is_open() and main.talk.open and not main.fading, "a click on the button mends it")
	check((main.zone as ZoneBunker).beam != null and main.zone.can_stand(main.zone.hero.position), "and he stands before it, lit")
	await bot.talk()
	check(main.playing(), "and can go on")
	main.open_menu("plan")
	await bot.click(PlanPage.row_rect(1).get_center())
	same(PlanPage.button_word(st, "water"), "Choose this", "he has no copper bar for the water")
	await bot.click(PlanPage.BUTTON.get_center())
	check(st.plan == "water" and main.menu.kind == "plan", "chosen, to go and find it")
	await get_tree().process_frame
	check(main.hud.last_plan.begins_with("water"), "and it is on his screen")
	await bot.tap("down")
	await bot.tap("yes")
	await get_tree().create_timer(2.2).timeout
	check(st.is_built("kitchen") and main.zone.can_stand(main.zone.hero.position), "the keys build the kitchen")
	await bot.talk()
	st.pack["copper_bar"] = 1
	st.pack["clay"] = 6
	st.pack["wire"] = 3
	main.build_work("water")
	await get_tree().create_timer(2.2).timeout
	await bot.talk()
	check(st.is_built("water") and st.plan == "" and main.zone.can_stand(main.zone.hero.position), "and the water runs")
	# the pot
	st.pot = 2
	st.pack["tin"] = 3
	main.open_menu("pot")
	await bot.pick("Old Tin")
	same([st.pot, st.count("tin")], [4, 2], "a tin in the pot")
	await bot.leave()
	# round the pot, not through it
	var z: ZoneBunker = main.zone
	for way: Array in [[Vector2(206, 240), Vector2(30, 262)], [Vector2(206, 240), Vector2(32, 260)], [Vector2(32, 260), Vector2(100, 284)], [Vector2(158, 336), Vector2(30, 262)], [Vector2(688, 270), Vector2(100, 254)], [Vector2(806, 262), Vector2(32, 260)]]:
		var p: Vector2 = way[0]
		for q: Vector2 in z.way_for(way[0], way[1]):
			var near: Vector2 = Geometry2D.get_closest_point_to_segment(ZoneBunker.POT + Vector2(0, -4), p, q)
			check(near.distance_to(ZoneBunker.POT + Vector2(0, -4)) > 9.0, "from %s to %s nobody walks through the pot" % way)
			p = q
	await _free(main)
	# who came in the night: spoken to at the door, and then to the stove
	game.new_game()
	st = game.state
	for f: String in ["took_blade", "plate", "met_bram", "built_table", "built_kitchen", "came_hazel"]:
		st.flags[f] = true
	st.minute = 500.0
	main = await _in_zone("bunker", "", st)
	bot = load("res://tests/bot.gd").new(get_tree(), main)
	var hazel: Person = _one(main, "hazel")
	check(hazel.settled and hazel.says() == "Talk" and hazel.position.x > 780.0, "Hazel stands by the great door")
	main.talk_to(hazel)
	await bot.talk()
	check(st.flags.has("met_hazel") and st.count("hotpot") == 1, "she gives him something hot")
	await get_tree().create_timer(1.0).timeout
	check(hazel.walking, "and goes to see to the stove")
	await _free(main)


func _older_save() -> void:
	for l: Array in [[7, true, 7], [5, false, 4], [4, false, 4], [6, true, 6], [2, false, 2]]:
		var s: State = State.fresh()
		var d: Dictionary = s.to_dict()
		for f: String in ["mate", "mate_hp", "out", "work", "box"]:
			d.erase(f)
		d["version"] = 1
		d["quests"] = {"main": l[0]}
		if l[1]:
			d["flags"]["met_bram"] = true
		var was: String = JSON.stringify(d)
		var n: State = State.from_dict(JSON.parse_string(was))
		check(n != null and int(n.quests["main"]) == l[2] and n.quests.has("crew") == l[1], "an older game at step %d goes on at step %d" % [l[0], l[2]])
		check(n.mate == "" and n.box.is_empty() and n.spot_of("tilda") == "work", "with everybody at home")
		same(JSON.stringify(d), was, "and what was read is left as it was")
		n.add("coin", 5)
		check(State.from_dict(JSON.parse_string(JSON.stringify(n.to_dict()))).count("coin") == n.count("coin"), "and is saved and read again as a game of today")
	# one of the game with the crew, from before the plan table
	for told: bool in [false, true]:
		var d: Dictionary = State.fresh().to_dict()
		for f: String in ["pot", "hungry", "plan"]:
			d.erase(f)
		d["version"] = 2
		d["quests"] = {"main": 8 if told else 5, "crew": 0}
		d["flags"] = {"met_bram": true, "drip": true}
		if told:
			d["flags"]["clock_told"] = true
		var n: State = State.from_dict(JSON.parse_string(JSON.stringify(d)))
		check(n != null and n.pot == 12 and not n.hungry and int(n.quests["main"]) == d["quests"]["main"], "a game with the crew goes on, with something in the pot")
		check(n.is_built("water") and not n.flags.has("drip"), "pipes made at the workbench still water the garden")
		same([n.quests.has("home"), n.plan], [told, "table" if told else ""], "and who has heard of the Tall One hears of the plan table")
	# one of the game with the plan table, from before the second part of the plan
	for done: int in [1, 3]:
		var d: Dictionary = State.fresh().to_dict()
		d["version"] = 3
		d["quests"]["home"] = done
		d["flags"]["sun_wound"] = true
		var n: State = State.from_dict(JSON.parse_string(JSON.stringify(d)))
		check(n != null and n.is_built("sun") and n.quests.has("fire") == (done == 3), "a game with %d steps of the first part done goes on" % done)
	# and one from before the last part
	for done: int in [1, 2]:
		var d: Dictionary = State.fresh().to_dict()
		d["version"] = 4
		d["quests"]["home"] = 3
		d["quests"]["fire"] = done
		d["tracked"] = "main"
		var n: State = State.from_dict(JSON.parse_string(JSON.stringify(d)))
		check(n != null and n.quests.has("nine") == (done == 2), "a game with %d steps of the second part done goes on" % done)
	var later: Dictionary = State.fresh().to_dict()
	later["version"] = State.VERSION + 1
	check(State.from_dict(later) == null, "a game from a later version is not read")


## What a save of the first days may name, by the names it had then: all of it must still be here.
func _old_names() -> void:
	for id: String in ["coin", "scrap", "wire", "glass", "wood", "stone", "coal", "copper_ore", "iron_ore", "copper_bar", "iron_bar", "clay", "fibre", "part", "berries", "mushroom", "tin", "turnip", "carrot", "pumpkin", "egg", "bread", "roast_turnip", "stew", "soup", "omelette", "pie", "water", "ditch_water", "turnip_seeds", "carrot_seeds", "pumpkin_seeds", "blossom", "rusty_sword", "iron_sword", "axe", "pickaxe", "shovel", "hoe", "watering_can", "bow", "arrow", "bomb", "shield", "lantern", "key", "spring", "heart_piece", "fence", "plate_wall", "lamp_post", "bench", "watch_fire", "chest", "path", "sapling"]:
		check(Db.item(id).has("name"), "an old save may hold %s" % id)
	for id: String in ["sweeper", "moth", "ram", "clock"]:
		check(Db.rules("foes").has(id), "an old save may count %s" % id)
	var steps: Dictionary = {"main": ["blade", "crate", "sow", "water", "bram", "out", "stop", "tell", "clock", "spring"], "tilda": ["bring"], "pip": ["nest"], "bram": ["stew"], "box": ["open"], "crew": ["along", "box"],
		"home": ["table", "works", "hazel"], "fire": ["works", "cats"], "nine": ["sun", "works", "cats", "feast"]}
	for id: String in steps:
		same(Db.quest(id)["steps"].map(func(s: Dictionary) -> String: return s["id"]), steps[id], "the steps of %s are the ones an old save counts by" % id)


## A world of cats, and none of the words of the story before it.
func _cat_world() -> void:
	var shown: Array[String] = []
	for id: String in Db.table("items"):
		shown.append(Db.item(id)["name"] + ". " + Db.item(id)["about"])
	for id: String in Db.rules("foes"):
		shown.append(Db.rules("foes")[id]["name"])
	for file: String in ["quests", "talk", "help", "works", "crew"]:
		_words_in(JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % file)), shown)
	for file: String in DirAccess.get_files_at("res://scripts"):
		if file.ends_with(".gd"):
			for m: RegExMatch in RegEx.create_from_string("\"([A-Z][^\"]* [^\"]*)\"").search_all(FileAccess.get_file_as_string("res://scripts/" + file)):
				shown.append(m.get_string(1))
	check(shown.size() > 250, "the words were found")
	var old: RegEx = RegEx.create_from_string("(?i)\\b(engines?|sweepers?|moths?|rams?|night clock|mainspring|people|humans?|man|men|woman|persons?|pickaxe|bow|arrows?(?! keys)|bombs?|vaults?)\\b")
	for s: String in shown:
		var m: RegExMatch = old.search(s)
		check(m == null, "an old word, '%s', in: %s" % [m.get_string() if m != null else "", s])


## Every line of words, not names, in a piece of data.
func _words_in(v: Variant, to: Array[String]) -> void:
	if v is String and (v as String).contains(" "):
		to.append(v)
	elif v is Array:
		for x: Variant in v:
			_words_in(x, to)
	elif v is Dictionary:
		for x: Variant in v.values():
			_words_in(x, to)
