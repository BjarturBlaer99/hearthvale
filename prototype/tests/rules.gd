extends Node
## The rules, the data, the saves and the ground, checked without playing. Run by run_rules.gd.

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
	game.folder = "user://test_rules"
	for t: Callable in [_pack, _bar, _body, _beds, _crafts, _trade, _place, _finds, _friends, _story, _saves, _data, _words, _ways, _menus, _late, _left_lying, _ram]:
		await t.call()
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
	s.flags["drip"] = true
	s.sleep()
	check(s.beds[0]["wet"] and not s.beds[1]["wet"], "the drip line waters what is tilled")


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
		check(Art.info("engines/engines").has(f), "%s has its pictures" % f)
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
				check(w[0] in ["give", "take", "flag", "quest", "friend", "say", "ui"], "%s/%s does %s" % [who, n, e])
				check(w[0] not in ["give", "take"] or Db.table("items").has(w[1]), "%s/%s: %s" % [who, n, e])
				check(w[0] != "quest" or Db.table("quests").has(w[1]), "%s/%s: %s" % [who, n, e])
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


## What lies on the ground lies there when he comes back, and the mainspring can always be found.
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
	same(there.call("spring"), 0, "no mainspring yet")
	main.st.flags["clock_beaten"] = true
	main._build("street", "bunker")
	same(there.call("spring"), 1, "the mainspring lies where the Clock fell")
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


## A ram's rush breaks on the raised shield; blows ring off its hide until then.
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
				same([main.st.hp, ram.mode], [8, "daze"], "the shield stops the ram " + what)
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
