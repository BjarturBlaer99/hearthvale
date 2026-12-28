extends GdUnitTestSuite
## The new story (the wasteland pivot, N10), through the real game: the main quest "One Hearth
## More" and its guide (the flask, searching, the shovel, a watch fire, the road east), which
## never stands in the story's way; the three new people, where they stand and what friendship
## with them opens; the gleaners' trust, read from friendship with both; Oda's eggs carried to
## the waystation; the lamps that burn again on three roads once the Pall is gone; and that no
## shown word still tells the cosy story or is another game's.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const MAIN: StringName = &"a_place_of_your_own"
const PLOUGHLANDS: String = "res://world/areas/ploughlands/ploughlands.tscn"
const HALL: String = "res://world/areas/quarry/quarry.tscn"
const ELDER_HOUSE: String = "res://world/areas/elder_house/elder_house.tscn"
const SHOP: String = "res://world/areas/shop/shop.tscn"
const VILLAGE: String = "res://world/areas/village/village.tscn"
const HOMESTEAD: String = "res://world/areas/homestead/homestead.tscn"
const TEST_SLOT: int = 938
## The twelve stages in the order they are walked, and the five that are the guide.
const STAGES: Array[String] = ["settle", "plant", "water", "search", "dig", "camp", "road", "bram", "keep", "rest", "crypt", "done"]
const GUIDE: Array[StringName] = [&"water", &"search", &"dig", &"camp", &"road"]
## The waystation's walls (N8), and where the three stand.
const WAYSTATION: Rect2i = Rect2i(14, 13, 9, 7)
const MAUD: Vector2i = Vector2i(17, 17)
const NELL: Vector2i = Vector2i(20, 17)
const HOD: Vector2i = Vector2i(11, 3)
const LIFT: Vector2i = Vector2i(10, 2)
## The two Lampmoths that roosted in the waystation, on the north bank of the Cut now.
const MOTHS: Dictionary = {"BatA": Vector2i(27, 1), "BatB": Vector2i(39, 1)}
## The roads whose two lamp posts burn again once the Pall is gone.
const RELIT: Dictionary = {
	&"north_fields": "res://world/areas/north_fields/north_fields.tscn",
	&"south_field": "res://world/areas/south_field/south_field.tscn",
	&"old_wood": "res://world/areas/old_wood/old_wood.tscn",
}
## Words of the cosy story that no quest, conversation or villager's thanks says any more.
const COSY_WORDS: Array[String] = ["sir aldric", "watchmen", "market day", "your farm", "farmstead", "lights over the old keep", "eggs for tilda",
	"a place of your own", "shopkeeper"]
## Words that would be another game's (whole words, any case): none is in a shown line.
const NOT_OURS: Array[String] = ["vault", "fallout", "radiation", "rads", "atomic", "nuclear", "bomb shelter", "bottle cap", "caps", "power armor",
	"power armour", "raider", "raiders", "ghoul", "mutant", "super mutant", "wasteland", "brotherhood", "settler", "settlers", "scavver", "creeper",
	"zombie", "skeleton", "enderman", "nether", "redstone", "villager", "guide", "merchant", "mechanic", "tinkerer", "goblin tinkerer", "demolitionist",
	"corruption", "crimson", "hallow", "gun", "guns", "rifle", "pistol", "bullet", "bullets", "perk", "perks"]

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	Quests.refresh()
	GameState.mine().number = 424242
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = TEST_SLOT


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	get_tree().paused = false
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	GameState.clear()


# --- The main quest ---------------------------------------------------------------------

func test_the_main_quest_is_one_hearth_more_in_twelve_stages() -> void:
	var quest: Dictionary = DataRegistry.get_quest(MAIN)
	assert_str(str(quest["title"])).is_equal("One Hearth More")
	assert_bool(bool(quest["auto_start"])).is_true()
	assert_array((quest["stages"] as Dictionary).keys()).override_failure_message("the old seven keep their ids, five new ones stand between").is_equal(STAGES)
	assert_that(Quests.runner.stage(MAIN)).override_failure_message("it begins by itself").is_equal(&"settle")
	assert_str(Quests.announcement(MAIN, &"started")).is_equal("New quest: One Hearth More")
	# The guide never stands in the story's way: each of its stages goes straight to "rest" once
	# the Vigil has fallen, before anything else is asked.
	for stage: StringName in GUIDE:
		var first: Dictionary = quest["stages"][String(stage)]["transitions"][0]
		assert_str(str(first["to"])).override_failure_message("%s: the Vigil's fall comes first" % stage).is_equal("rest")
		assert_dict(first["when"]).is_equal({"type": "flag", "flag": "keep_warden_beaten", "value": true})
	# Bram's own gate is what it was, and so are the story's.
	assert_that(StoryGates.FIRST_CROP).is_equal(&"planted_first_crop")
	assert_dict(quest["stages"]["bram"]["transitions"][0]["when"]).is_equal({"type": "flag", "flag": "keep_gate_open", "value": true})
	assert_dict(quest["stages"]["keep"]["transitions"][0]["when"]).is_equal({"type": "flag", "flag": "keep_warden_beaten", "value": true})
	assert_array(quest["stages"]["crypt"]["on_enter"]).is_equal([{"type": "set_flag", "flag": "crypt_open", "value": true}])


func test_a_new_game_is_guided_from_the_flask_to_the_gleaners_camp() -> void:
	# What lies inside the farmhouse door: the flask counts now.
	GameState.set_flag(&"took_hoe", true)
	GameState.set_flag(&"took_watering_can", true)
	GameState.set_flag(&"took_first_seeds", true)
	assert_that(_stage()).override_failure_message("the flask is still to take").is_equal(&"settle")
	assert_array(_done()).is_equal([false, true, true])
	GameState.set_flag(&"took_flask", true)
	assert_that(_stage()).is_equal(&"plant")
	GameState.set_flag(StoryGates.FIRST_CROP, true)
	assert_that(_stage()).override_failure_message("a seed in: the guide begins").is_equal(&"water")
	assert_bool(Quests.runner.journal(MAIN).contains("well in the middle of Hearthvale")).is_true()
	# Sweet water in the flask.
	GameState.add_item(&"flask")
	assert_that(_stage()).override_failure_message("an empty flask is no water").is_equal(&"water")
	GameState.add_item(&"sweet_water")
	assert_that(_stage()).is_equal(&"search")
	assert_bool(Quests.runner.journal(MAIN).contains("right click")).is_true()
	# Scrap from something searched.
	GameState.add_item(&"scrap", 4)
	assert_that(_stage()).is_equal(&"dig")
	assert_array(_done()).override_failure_message("a shovel to make, clay to dig").is_equal([false, false])
	# A shovel made (its scrap spent), and clay dug.
	GameState.add_item(&"wood", 2)
	assert_str(GameState.craft(&"shovel")).override_failure_message("the journal's recipe is the workbench's").is_equal("")
	assert_that(_stage()).override_failure_message("the shovel alone is half of it").is_equal(&"dig")
	assert_array(_done()).is_equal([true, false])
	GameState.add_item(&"clay")
	assert_that(_stage()).is_equal(&"camp")
	# A watch fire made: the journal's stone, wood and fibre are the recipe's.
	GameState.add_item(&"stone", 4)
	GameState.add_item(&"wood", 3)
	GameState.add_item(&"fibre", 2)
	assert_str(GameState.craft(&"watch_fire")).is_equal("")
	assert_that(_stage()).is_equal(&"road")
	assert_bool(Quests.runner.journal(MAIN).contains("Ploughlands")).is_true()
	# The gleaners' camp found: Maud's first words set the flag.
	GameState.set_flag(&"met_gleaners", true)
	assert_that(_stage()).is_equal(&"bram")
	assert_bool(Quests.runner.journal(MAIN).contains("slate-roofed")).is_true()
	GameState.set_flag(StoryGates.KEEP_GATE, true)
	assert_that(_stage()).is_equal(&"keep")
	assert_bool(GameState.get_flag(StoryGates.CRYPT_OPEN)).override_failure_message("and nothing below is open yet").is_false()


func test_what_he_made_and_used_up_before_the_guide_asked_still_counts() -> void:
	# He fills the flask and drinks it, finds scrap and spends it, digs clay and gives it away,
	# makes a fire and sets it down: all before his first seed. The guide asks for none of it again.
	GameState.add_item(&"flask")
	for item: StringName in [&"sweet_water", &"scrap", &"shovel", &"clay", &"watch_fire"]:
		GameState.add_item(item)
		if item != &"shovel":
			GameState.add_item(item, -1)
			assert_int(GameState.item_count(item)).is_equal(0)
	for flag: StringName in [&"took_flask", &"took_hoe", &"took_watering_can", &"took_first_seeds", StoryGates.FIRST_CROP]:
		GameState.set_flag(flag, true)
	assert_that(_stage()).override_failure_message("straight to the road east").is_equal(&"road")


func test_each_guide_stage_waits_for_its_own_thing_and_no_other() -> void:
	var asks: Dictionary = {&"water": &"sweet_water", &"search": &"scrap", &"dig": &"clay", &"camp": &"watch_fire"}
	for stage: StringName in asks:
		GameState.clear()
		GameState.new_game()
		Quests.refresh()
		GameState.set_quest_stage(MAIN, stage)
		GameState.add_item(&"flask")
		for other: StringName in asks:
			if other != stage and GUIDE.find(other) > GUIDE.find(stage):
				GameState.add_item(asks[other])
		assert_that(_stage()).override_failure_message("%s waits, whatever else he carries" % stage).is_equal(stage)
		GameState.add_item(asks[stage])
		assert_that(_stage()).override_failure_message("%s is done by its own thing" % stage).is_not_equal(stage)


func test_the_vigil_fallen_in_any_guide_stage_still_opens_the_crypt() -> void:
	for stage: StringName in GUIDE:
		GameState.clear()
		GameState.new_game()
		Quests.refresh()
		GameState.set_quest_stage(MAIN, stage)
		assert_that(_stage()).is_equal(stage)
		GameState.set_flag(StoryGates.WARDEN_BEATEN, true)
		assert_that(_stage()).override_failure_message("%s: the Vigil's fall is heard at once" % stage).is_equal(&"rest")
		assert_bool(GameState.get_flag(StoryGates.CRYPT_OPEN)).override_failure_message("the bars wait for dawn").is_false()
		GameState.start_next_day()
		assert_that(_stage()).is_equal(&"crypt")
		assert_bool(GameState.get_flag(StoryGates.CRYPT_OPEN)).override_failure_message("%s: the bars lift at dawn" % stage).is_true()


func test_bram_opens_the_keep_once_a_seed_is_in_whatever_the_journal_says() -> void:
	GameState.set_quest_stage(MAIN, &"water")
	GameState.set_flag(StoryGates.FIRST_CROP, true)
	assert_that(_stage()).is_equal(&"water")
	var house: AreaController = _load(ELDER_HOUSE)
	_talk(house, "Bram")
	assert_str(house.hud.dialogue.shown_text()).is_equal("Ah, come in, come in. Have you seen the lamp over the old keep at night?")
	_say(house, "What lamp?")
	assert_bool(house.hud.dialogue.shown_text().contains("A watch engine has woken")).is_true()
	_say(house, "I'll go.")
	assert_bool(GameState.get_flag(StoryGates.KEEP_GATE)).override_failure_message("the chain comes off").is_true()
	assert_that(_stage()).override_failure_message("and the journal goes on teaching").is_equal(&"water")
	# The guide done later, the journal passes Bram's stage at once.
	GameState.add_item(&"flask")
	for item: StringName in [&"sweet_water", &"scrap", &"shovel", &"clay", &"watch_fire"]:
		GameState.add_item(item)
	GameState.set_flag(&"met_gleaners", true)
	assert_that(_stage()).is_equal(&"keep")


func test_every_stage_fits_the_rule_of_one_to_three_things_to_do() -> void:
	var stages: Dictionary = DataRegistry.get_quest(MAIN)["stages"]
	for id: String in stages:
		var journal: String = str(stages[id]["journal"])
		assert_int(journal.length()).override_failure_message("%s: %d letters" % [id, journal.length()]).is_less_equal(200)
		if id != "done":
			assert_int((stages[id]["objectives"] as Array).size()).override_failure_message(id).is_between(1, 3)


# --- The people -------------------------------------------------------------------------

func test_three_new_people_are_villagers_in_data_with_a_conversation_each() -> void:
	assert_int(DataRegistry.entries(&"villagers").size()).override_failure_message("the eight, and three").is_equal(11)
	var likes: Dictionary = {&"gleaner_maud": ["bread", "fried_egg"], &"nell": ["berry_jam", "wild_berries"], &"liftkeeper_hod": ["mushroom_soup", "roast_turnip"]}
	var names: Dictionary = {&"gleaner_maud": "Gleaner Maud", &"nell": "Nell", &"liftkeeper_hod": "Liftkeeper Hod"}
	for id: StringName in likes:
		var who: Dictionary = DataRegistry.get_villager(id)
		assert_str(str(who["name"])).is_equal(names[id])
		assert_str(str(who["dialogue"])).override_failure_message("their conversation has their id").is_equal(String(id))
		assert_array(who["likes"]).is_equal(likes[id])
		for item: String in who["likes"]:
			assert_str(str(DataRegistry.get_item(StringName(item))["type"])).override_failure_message("%s likes food" % id).is_equal("food")
		assert_array((who["thanks"] as Dictionary).keys()).contains_exactly_in_any_order(["liked", "other", "full"])
		assert_dict(DataRegistry.get_dialogue(id)).is_not_empty()
	assert_array(Array(DataRegistry.errors)).override_failure_message("the data loads clean").is_empty()
	assert_int(Villager.FIGURES.size()).override_failure_message("a figure each").is_equal(11)


func test_maud_and_nell_stand_in_the_waystation_off_the_zone() -> void:
	var land: AreaController = _arrive()
	var people: Array[Node] = land.interactables.get_children().filter(func(child: Node) -> bool: return child is Villager)
	assert_int(people.size()).override_failure_message("two gleaners, nobody else").is_equal(2)
	var where: Dictionary = {"GleanerMaud": [MAUD, &"maud", &"gleaner_maud"], "Nell": [NELL, &"nell", &"nell"]}
	for node_name: String in where:
		var who: Villager = land.interactables.get_node(NodePath(node_name))
		var cell: Vector2i = where[node_name][0]
		assert_that(who.cell()).override_failure_message(node_name).is_equal(cell)
		assert_that(who.figure).is_equal(where[node_name][1])
		assert_that(who.dialogue_id).is_equal(where[node_name][2])
		assert_int(who.reach).override_failure_message("%s stands still" % node_name).is_equal(0)
		assert_bool(who.present).override_failure_message("%s is there by day" % node_name).is_true()
		assert_bool(WAYSTATION.grow_individual(-1, -1, -1, 0).has_point(cell)).override_failure_message("%s is inside the walls" % node_name).is_true()
		assert_bool(land.zone.has(cell)).override_failure_message("%s stands off the zone" % node_name).is_false()
		assert_bool(land.grid.is_solid(cell)).is_false()
		assert_bool(land.terrain.is_occupied(cell)).override_failure_message("%s fills the cell" % node_name).is_true()
		# The cell before each is free to stand in, and nothing else stands on theirs.
		assert_bool(land.terrain.is_occupied(cell + Vector2i.DOWN)).is_false()
		for child: Node in land.interactables.get_children():
			if child != who and child is Node2D and not (child is Enemy and (child as Enemy).lying_low):
				assert_that(GridBody.cell_of((child as Node2D).position)).override_failure_message("%s shares a cell with %s" % [node_name, child.name]).is_not_equal(cell)
	# The camp is reached from the way in, and the two trunks are still there to search.
	var reached: Dictionary = _reachable(land, land.player.motor.cell)
	assert_bool(reached.has(MAUD + Vector2i.DOWN) and reached.has(NELL + Vector2i.DOWN)).is_true()
	for trunk: String in ["SearchTrunk", "SearchTrunkB"]:
		var thing: Searchable = land.interactables.get_node(NodePath(trunk))
		assert_bool(WAYSTATION.has_point(thing.cell())).is_true()
		assert_bool(reached.has(thing.cell() + Vector2i.DOWN)).override_failure_message("%s can still be searched" % trunk).is_true()


func test_the_two_lampmoths_roost_on_the_north_bank_of_the_cut_now() -> void:
	var land: AreaController = _arrive()
	for node_name: String in MOTHS:
		var moth: Enemy = land.interactables.get_node(NodePath(node_name))
		var cell: Vector2i = MOTHS[node_name]
		assert_that(moth.enemy_id).is_equal(&"bat")
		assert_that(GridBody.cell_of(moth.position)).override_failure_message(node_name).is_equal(cell)
		assert_bool(WAYSTATION.has_point(cell)).override_failure_message("people cannot live under a roost").is_false()
		assert_bool(land.zone.has(cell)).override_failure_message("%s is off the zone" % node_name).is_false()
		assert_bool(land.grid.is_solid(cell)).is_false()
		assert_int(cell.y).override_failure_message("north of the Cut's water").is_less(2)
		for person: Vector2i in [MAUD, NELL]:
			assert_int(absi(cell.x - person.x) + absi(cell.y - person.y)).override_failure_message("well away from the camp").is_greater(12)
	var bats: Array[Node] = land.interactables.get_children().filter(func(child: Node) -> bool: return child is Enemy and (child as Enemy).enemy_id == &"bat")
	assert_int(bats.size()).override_failure_message("still three Lampmoths by day").is_equal(3)


func test_the_gleaners_go_in_before_dark_and_hod_is_always_at_his_lift() -> void:
	GameState.set_time(float(GameState.day_clock().in_day("21:00")))
	var land: AreaController = _arrive()
	for node_name: String in ["GleanerMaud", "Nell"]:
		var who: Villager = land.interactables.get_node(NodePath(node_name))
		assert_bool(who.present).override_failure_message("%s has gone in to Hearthvale" % node_name).is_false()
		assert_bool(land.terrain.is_occupied(who.cell())).override_failure_message("and her cell is free").is_false()
	GameState.go_to(&"quarry", &"mouth")
	var hall: AreaController = _load(HALL)
	var hod: Villager = hall.interactables.get_node(^"LiftkeeperHod")
	assert_bool(hod.present).override_failure_message("underground he keeps no hours").is_true()


func test_hod_stands_beside_the_lift_and_in_nobodys_way() -> void:
	GameState.go_to(&"quarry", &"mouth")
	var hall: AreaController = _load(HALL)
	var hod: Villager = hall.interactables.get_node(^"LiftkeeperHod")
	assert_that(hod.cell()).is_equal(HOD)
	assert_that(hod.figure).is_equal(&"hod")
	assert_that(hod.dialogue_id).is_equal(&"liftkeeper_hod")
	assert_int(hod.reach).is_equal(0)
	assert_that((hall.interactables.get_node(^"Lift") as Node2D).position).override_failure_message("the lift is where it was").is_equal(Vector2(LIFT * 16))
	assert_bool(hall.grid.is_solid(HOD)).is_false()
	# The lift's own cell before it, the ladder down and the way out are all still reached.
	var reached: Dictionary = _reachable(hall, hall.player.motor.cell)
	assert_bool(reached.has(LIFT + Vector2i.DOWN)).override_failure_message("the cell before the lift").is_true()
	assert_bool(reached.has(HOD + Vector2i.DOWN)).is_true()
	var hole: Node2D = hall.interactables.get_node(^"LadderDown")
	assert_bool(reached.has(GridBody.cell_of(hole.position))).override_failure_message("the ladder down").is_true()
	assert_bool(reached.has(Vector2i(1, 3))).is_true()
	# He is talked to from the cell below him, and the lift from the cell below it.
	_talk(hall, "LiftkeeperHod")
	assert_str(hall.hud.dialogue.shown_name()).is_equal("Liftkeeper Hod")
	assert_bool(hall.hud.dialogue.shown_text().begins_with("Mind the cage.")).is_true()


func test_meeting_maud_is_the_road_steps_end_and_she_says_who_the_gleaners_are() -> void:
	GameState.set_quest_stage(MAIN, &"road")
	var land: AreaController = _arrive()
	_talk(land, "GleanerMaud")
	var box: DialogueBox = land.hud.dialogue
	assert_str(box.shown_name()).is_equal("Gleaner Maud")
	assert_bool(box.shown_text().begins_with("You walked out from Hearthvale?")).is_true()
	assert_bool(GameState.get_flag(&"met_gleaners")).is_true()
	assert_that(_stage()).override_failure_message("the camp is found").is_equal(&"bram")
	assert_array(Array(box.shown_options())).is_equal(["Who are the gleaners?", "Goodbye."])
	_say(land, "Who are the gleaners?")
	assert_bool(box.shown_text().contains("A gleaner picks over what a harvest leaves.")).is_true()
	_say(land, "Goodbye.")
	# The next talk is an ordinary one.
	GameState.start_next_day()
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	land = _arrive()
	_talk(land, "GleanerMaud")
	assert_bool(land.hud.dialogue.shown_text().begins_with("Back again?")).is_true()
	assert_array(Array(land.hud.dialogue.shown_options())).is_equal(["Who are the gleaners?", "Those two trunks...", "Why are the lamps dead out here?", "Goodbye."])
	assert_int(GameState.friend_marks(&"gleaner_maud")).override_failure_message("two talks, two points: no mark yet").is_equal(0)


func test_odas_basket_is_carried_to_maud_and_tilda_takes_none() -> void:
	var village: AreaController = _load(VILLAGE)
	_talk(village, "FarmerOda")
	_say(village, "Need a hand with anything?")
	assert_bool(village.hud.dialogue.shown_text().contains("out to Maud, at the old waystation in the Ploughlands")).is_true()
	_say(village, "I'll take it.")
	assert_int(GameState.item_count(&"egg_basket")).is_equal(1)
	assert_str(str(Array(village.hud.notice_lines()).back())).is_equal("New quest: Eggs for the Waystation")
	assert_bool(Quests.runner.journal(&"eggs_for_tilda").contains("Gleaner Maud is at the old waystation")).is_true()
	# Tilda has nothing to say about them.
	var shop: AreaController = _load(SHOP)
	_talk(shop, "Tilda")
	for answer: String in shop.hud.dialogue.shown_options():
		assert_bool(answer.to_lower().contains("egg")).override_failure_message("Tilda: '%s'" % answer).is_false()
	assert_bool((DataRegistry.get_dialogue(&"shop_tilda")["nodes"] as Dictionary).has("eggs")).is_false()
	# Maud takes them, on the first meeting too.
	var land: AreaController = _arrive()
	_talk(land, "GleanerMaud")
	assert_str(land.hud.dialogue.shown_options()[0]).is_equal("Eggs from Farmer Oda.")
	_say(land, "Eggs from Farmer Oda.")
	assert_int(GameState.item_count(&"egg_basket")).is_equal(0)
	assert_bool(GameState.get_flag(&"eggs_delivered")).is_true()
	assert_that(Quests.runner.stage(&"eggs_for_tilda")).is_equal(&"tell_oda")
	assert_bool(land.hud.dialogue.shown_text().begins_with("Eggs? From Oda?")).is_true()
	_say(land, "Something else.")
	assert_bool(Array(land.hud.dialogue.shown_options()).has("Eggs from Farmer Oda.")).override_failure_message("handed over once").is_false()
	village = _load(VILLAGE)
	_talk(village, "FarmerOda")
	_say(village, "Maud has her eggs.")
	assert_that(Quests.runner.status(&"eggs_for_tilda")).is_equal(QuestState.COMPLETE)
	assert_int(GameState.item_count(&"bomb")).override_failure_message("the reward is what it was").is_equal(5)
	assert_str(village.hud.notice_text()).is_equal("Quest complete: Eggs for the Waystation")


func test_the_camps_trust_is_two_marks_with_both_of_them() -> void:
	GameState.set_flag(&"met_gleaners", true)
	var per_mark: int = GameState.friendship().points_per_mark
	# Maud alone is not the camp.
	GameState.add_friendship(&"gleaner_maud", 2 * per_mark)
	var land: AreaController = _arrive()
	_talk(land, "GleanerMaud")
	assert_bool(land.hud.dialogue.shown_text().begins_with("Back again?")).override_failure_message("two marks with Maud alone").is_true()
	assert_bool(GameState.get_flag(&"gleaners_trust")).is_false()
	assert_bool(Array(land.hud.dialogue.shown_options()).has("Where was that blade again?")).is_false()
	_say(land, "Goodbye.")
	# One mark with Nell is not enough either; two is.
	GameState.add_friendship(&"nell", per_mark)
	_talk(land, "GleanerMaud")
	assert_bool(GameState.get_flag(&"gleaners_trust")).is_false()
	_say(land, "Goodbye.")
	GameState.add_friendship(&"nell", per_mark)
	_talk(land, "GleanerMaud")
	assert_bool(land.hud.dialogue.shown_text().contains("one of the camp's own")).is_true()
	assert_bool(land.hud.dialogue.shown_text().contains("Great Plough's nose")).is_true()
	assert_bool(GameState.get_flag(&"gleaners_trust")).is_true()
	assert_int(GameState.item_count(&"plough_blade")).override_failure_message("nobody hands a weapon over").is_equal(0)
	_say(land, "Thank you, Maud.")
	# Said once; asked for again by an answer.
	_talk(land, "GleanerMaud")
	assert_bool(land.hud.dialogue.shown_text().begins_with("Back again?")).is_true()
	_say(land, "Where was that blade again?")
	assert_bool(land.hud.dialogue.shown_text().contains("Great Plough's nose")).is_true()
	# What she points at lies where N9 laid it.
	var blade: ItemPickup = land.interactables.get_node(^"PloughBlade")
	assert_that(blade.item_id).is_equal(&"plough_blade")


func test_friendship_with_the_three_opens_a_telling_at_two_marks_and_a_present_at_four() -> void:
	GameState.set_flag(&"met_gleaners", true)
	var per_mark: int = GameState.friendship().points_per_mark
	var rows: Array = [
		["Nell", &"nell", "Up on the Lookout", &"glass", 2, "Where was that bow again?"],
		["LiftkeeperHod", &"liftkeeper_hod", "let it run into the wall", &"coal", 3, "How was a Ram Engine beaten?"],
	]
	for row: Array in rows:
		var who: StringName = row[1]
		var area: AreaController = _arrive() if who == &"nell" else _hall()
		_talk(area, row[0])
		assert_bool(GameState.get_flag(StringName("told/%s" % who))).override_failure_message("%s tells nothing to a stranger" % who).is_false()
		assert_bool(Array(area.hud.dialogue.shown_options()).has(row[5])).is_false()
		_say(area, "Goodbye.")
		GameState.add_friendship(who, 2 * per_mark)
		_talk(area, row[0])
		assert_bool(area.hud.dialogue.shown_text().contains(row[2])).override_failure_message("%s at two marks" % who).is_true()
		assert_bool(GameState.get_flag(StringName("told/%s" % who))).is_true()
		area.hud.dialogue.confirm()
		_talk(area, row[0])
		assert_bool(Array(area.hud.dialogue.shown_options()).has(row[5])).override_failure_message("%s: told once, asked again by an answer" % who).is_true()
		_say(area, "Goodbye.")
		GameState.add_friendship(who, 2 * per_mark)
		assert_int(GameState.item_count(row[3])).is_equal(0)
		_talk(area, row[0])
		assert_int(GameState.item_count(row[3])).override_failure_message("%s's present" % who).is_equal(row[4])
		assert_bool(GameState.get_flag(StringName("present/%s" % who))).is_true()
		area.hud.dialogue.confirm()
		_talk(area, row[0])
		assert_int(GameState.item_count(row[3])).override_failure_message("given once").is_equal(row[4])
		_say(area, "Goodbye.")
	# Maud's present.
	GameState.add_friendship(&"gleaner_maud", 4 * per_mark)
	var land: AreaController = _arrive()
	_talk(land, "GleanerMaud")
	assert_int(GameState.item_count(&"wire")).override_failure_message("three lengths of Engine Wire").is_equal(3)
	assert_bool(GameState.get_flag(&"present/gleaner_maud")).is_true()
	# What Nell points at lies where N9 laid it; what Hod tells of is the quarry's own monster.
	assert_that((land.interactables.get_node(^"SpringBow") as ItemPickup).item_id).is_equal(&"spring_bow")
	assert_str(str(DataRegistry.get_enemy(&"cragboar")["name"])).is_equal("Ram Engine")


func test_each_telling_and_present_waits_for_its_mark_to_the_point() -> void:
	# One point short of the mark nothing is said or given; at the mark it is. (The camp's trust,
	# which wants both gleaners, is said already.)
	GameState.set_flag(&"met_gleaners", true)
	GameState.set_flag(&"gleaners_trust", true)
	var per_mark: int = GameState.friendship().points_per_mark
	for row: Array in [
		["Nell", &"nell", 2, &"told/nell"], ["Nell", &"nell", 4, &"present/nell"],
		["LiftkeeperHod", &"liftkeeper_hod", 2, &"told/liftkeeper_hod"], ["LiftkeeperHod", &"liftkeeper_hod", 4, &"present/liftkeeper_hod"],
		["GleanerMaud", &"gleaner_maud", 4, &"present/gleaner_maud"],
	]:
		var who: StringName = row[1]
		var area: AreaController = _hall() if who == &"liftkeeper_hod" else _arrive()
		GameState.greet(who)
		GameState.add_friendship(who, int(row[2]) * per_mark - 1 - GameState.friend_points(who))
		_talk(area, row[0])
		assert_bool(GameState.get_flag(row[3])).override_failure_message("%s, a point short" % row[3]).is_false()
		_say(area, "Goodbye.")
		GameState.add_friendship(who, 1)
		_talk(area, row[0])
		assert_bool(GameState.get_flag(row[3])).override_failure_message("%s, at %d marks" % [row[3], row[2]]).is_true()
		area.hud.dialogue.confirm()


func test_at_four_marks_the_present_comes_before_what_was_never_told() -> void:
	# Four marks all at once (gifts between two talks): the present first, the telling next time.
	for row: Array in [["Nell", &"nell", _arrive], ["LiftkeeperHod", &"liftkeeper_hod", _hall]]:
		var who: StringName = row[1]
		GameState.add_friendship(who, 4 * GameState.friendship().points_per_mark)
		var area: AreaController = (row[2] as Callable).call()
		_talk(area, row[0])
		assert_bool(GameState.get_flag(StringName("present/%s" % who))).override_failure_message("%s's present first" % who).is_true()
		assert_bool(GameState.get_flag(StringName("told/%s" % who))).override_failure_message("%s's telling waits" % who).is_false()
		area.hud.dialogue.confirm()
		_talk(area, row[0])
		assert_bool(GameState.get_flag(StringName("told/%s" % who))).override_failure_message("%s's telling next" % who).is_true()
		area.hud.dialogue.confirm()


func test_the_camps_trust_wants_mauds_own_two_marks_as_well_as_nells() -> void:
	GameState.set_flag(&"met_gleaners", true)
	var per_mark: int = GameState.friendship().points_per_mark
	GameState.greet(&"gleaner_maud")
	GameState.add_friendship(&"nell", 5 * per_mark)
	GameState.add_friendship(&"gleaner_maud", 2 * per_mark - 1 - GameState.friend_points(&"gleaner_maud"))
	var land: AreaController = _arrive()
	_talk(land, "GleanerMaud")
	assert_bool(GameState.get_flag(&"gleaners_trust")).override_failure_message("Nell's word alone is not enough").is_false()
	_say(land, "Goodbye.")
	GameState.add_friendship(&"gleaner_maud", 1)
	_talk(land, "GleanerMaud")
	assert_bool(GameState.get_flag(&"gleaners_trust")).is_true()


func test_a_basket_brought_to_maud_on_a_later_visit_is_taken_too() -> void:
	# He met her first and was sent by Oda afterwards: the other place her answer stands.
	GameState.set_flag(&"met_gleaners", true)
	GameState.set_quest_stage(&"eggs_for_tilda", &"deliver")
	Quests.refresh()
	assert_int(GameState.item_count(&"egg_basket")).is_equal(1)
	var land: AreaController = _arrive()
	_talk(land, "GleanerMaud")
	assert_bool(land.hud.dialogue.shown_text().begins_with("Back again?")).is_true()
	_say(land, "Eggs from Farmer Oda.")
	assert_int(GameState.item_count(&"egg_basket")).override_failure_message("she takes the basket").is_equal(0)
	assert_bool(GameState.get_flag(&"eggs_delivered")).is_true()
	assert_that(Quests.runner.stage(&"eggs_for_tilda")).is_equal(&"tell_oda")


func test_the_eggs_are_offered_only_with_the_basket_and_only_when_oda_asked() -> void:
	GameState.set_flag(&"met_gleaners", true)
	var land: AreaController = _arrive()
	# A basket and no errand.
	GameState.add_item(&"egg_basket")
	_talk(land, "GleanerMaud")
	assert_bool(Array(land.hud.dialogue.shown_options()).has("Eggs from Farmer Oda.")).override_failure_message("Oda has asked nothing").is_false()
	_say(land, "Goodbye.")
	# The errand and no basket. (That one is put away first: the errand gives its own, and a
	# second would lie at his feet and be what he takes instead of talking.)
	GameState.add_item(&"egg_basket", -1)
	GameState.set_quest_stage(&"eggs_for_tilda", &"deliver")
	Quests.refresh()
	GameState.add_item(&"egg_basket", -GameState.item_count(&"egg_basket"))
	assert_int(GameState.item_count(&"egg_basket")).is_equal(0)
	_talk(land, "GleanerMaud")
	assert_bool(Array(land.hud.dialogue.shown_options()).has("Eggs from Farmer Oda.")).override_failure_message("no basket in his pack").is_false()
	_say(land, "Goodbye.")
	assert_int(GameState.item_count(&"egg_basket")).is_equal(0)


func test_a_gift_they_like_is_worth_more_and_each_gives_thanks_in_their_own_words() -> void:
	GameState.set_flag(&"met_gleaners", true)
	GameState.add_item(&"bread", 2)
	var land: AreaController = _arrive()
	_talk(land, "GleanerMaud")
	assert_bool(Array(land.hud.dialogue.shown_options()).has(Friendship.GIVE_WORDS)).override_failure_message("she can be given a gift").is_true()
	var given: Dictionary = GameState.give_gift(&"gleaner_maud", &"bread")
	assert_bool(bool(given["liked"])).override_failure_message("Maud likes bread").is_true()
	assert_bool(bool(GameState.give_gift(&"nell", &"bread")["liked"])).override_failure_message("Nell would rather have jam").is_false()


func test_the_friends_page_has_room_for_eleven() -> void:
	GameState.add_friendship(&"nell", 9)
	var land: AreaController = _arrive()
	assert_bool(land.open_pause_menu()).is_true()
	land.hud.pause_menu.choose(PauseMenu.FRIENDS)
	var page: FriendsPage = land.hud.pause_menu.friends_page
	assert_array(Array(page.shown_lines())).is_equal([
		"Elder Bram 0/5", "Farmer Oda 0/5", "Gleaner Maud 0/5", "Guard Rolf 0/5", "Liftkeeper Hod 0/5", "Nell 2/5", "Old Henrik 0/5", "Pip 0/5",
		"Shepherd Edda 0/5", "Tilda 0/5", "Wenna 0/5",
	])
	var panel: Control = page.get_node(^"Panel")
	var rows: Control = page.get_node(^"Panel/Rows")
	var how: Label = page.get_node(^"Panel/How")
	var help: Label = page.get_node(^"Panel/Help")
	assert_float(rows.position.y + 11.0 * FriendsPage.ROW_HEIGHT).override_failure_message("the eleventh row ends above the line that says how").is_less_equal(how.position.y)
	assert_float(how.position.y + 12.0).override_failure_message("and that line above the keys").is_less_equal(help.position.y)
	assert_float(help.position.y + help.size.y).override_failure_message("which are inside the box").is_less_equal(panel.size.y)
	assert_float(panel.size.y).override_failure_message("the box is on the screen").is_less(float(get_viewport().get_visible_rect().size.y))
	page.close()
	land.hud.pause_menu.resume()
	get_tree().paused = false


# --- A game from before the new story ---------------------------------------------------

func test_a_hero_from_before_the_new_story_carries_on_through_the_real_areas() -> void:
	# The fixture: day 4, waiting on Bram, Oda's basket in his pack, the tampers beaten and
	# not reported.
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/saves/v7_before_the_new_story.json"))
	DirAccess.make_dir_recursive_absolute(SaveSystem.save_dir)
	var file: FileAccess = FileAccess.open(SaveSystem.slot_path(TEST_SLOT), FileAccess.WRITE)
	file.store_string(JSON.stringify(old, "\t"))
	file.close()
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
	Quests.refresh()
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	assert_that(_stage()).is_equal(&"bram")
	# Bram's word opens the keep, in his new words.
	var house: AreaController = _load(ELDER_HOUSE)
	_talk(house, "Bram")
	_say(house, "What lamp?")
	_say(house, "I'll go.")
	assert_that(_stage()).is_equal(&"keep")
	assert_bool(GameState.get_flag(StoryGates.KEEP_GATE)).is_true()
	# The basket he was carrying to Tilda goes to Maud, and Oda pays what he promised.
	var land: AreaController = _arrive()
	_talk(land, "GleanerMaud")
	assert_bool(GameState.get_flag(&"met_gleaners")).is_true()
	_say(land, "Eggs from Farmer Oda.")
	assert_int(GameState.item_count(&"egg_basket")).is_equal(0)
	var village: AreaController = _load(VILLAGE)
	_talk(village, "FarmerOda")
	_say(village, "Maud has her eggs.")
	assert_that(Quests.runner.status(&"eggs_for_tilda")).is_equal(QuestState.COMPLETE)
	assert_int(GameState.item_count(&"bomb")).is_equal(5)
	village.hud.dialogue.confirm()
	# Rolf hears of the tampers and pays the bounty.
	var coins: int = GameState.item_count(&"coin")
	_talk(village, "GuardRolf")
	_say(village, "The tampers are dealt with.")
	assert_that(Quests.runner.status(&"slime_bounty")).is_equal(QuestState.COMPLETE)
	assert_int(GameState.item_count(&"coin")).is_equal(coins + 40)
	# Saved and read again, it is the same game.
	assert_int(SaveSystem.save_to_slot(TEST_SLOT)).is_equal(OK)
	GameState.clear()
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
	Quests.refresh()
	assert_that(_stage()).is_equal(&"keep")
	assert_bool(GameState.get_flag(&"met_gleaners")).is_true()
	assert_that(Quests.runner.status(&"eggs_for_tilda")).is_equal(QuestState.COMPLETE)


# --- The lamps --------------------------------------------------------------------------

func test_the_lamps_on_three_roads_burn_again_once_the_pall_is_gone() -> void:
	var rules: LampRules = LampRules.new(DataRegistry.get_rules(DataRegistry.RULES_LAMPS))
	assert_that(rules.relit_flag).is_equal(&"crypt_shade_beaten")
	assert_array(Array(rules.relit).map(func(id: StringName) -> String: return String(id))).contains_exactly_in_any_order(["north_fields", "south_field", "old_wood"])
	GameState.set_time(float(GameState.day_clock().in_day("22:00")))
	var dead: int = 0
	for id: StringName in RELIT:
		var area: AreaController = _load(RELIT[id])
		assert_bool(area.lamps_burn_here()).override_failure_message("%s: dead while the Pall is bound" % id).is_false()
		assert_int(_lamp_glows(area)).override_failure_message("%s: no lamp gives light" % id).is_equal(0)
		dead += area.dead_lamps
	assert_int(dead).override_failure_message("six lamps on three roads, as Nell counts them").is_equal(6)
	GameState.set_flag(&"crypt_shade_beaten", true)
	for id: StringName in RELIT:
		var area: AreaController = _load(RELIT[id])
		assert_bool(area.lamps_burn_here()).override_failure_message("%s: lit once the Pall is gone" % id).is_true()
		assert_int(area.dead_lamps).override_failure_message("%s: none dead" % id).is_equal(0)
		assert_int(_lamp_glows(area)).override_failure_message("%s: both its lamps give light at night" % id).is_equal(2)
		var decor: TileMapLayer = area.get_node(^"Decor")
		assert_int(decor.get_used_cells_by_id(GreyboxTiles.SOURCE_ID, GreyboxTiles.coords(GreyboxTiles.LAMP_DEAD)).size()).override_failure_message("%s: none shown dead" % id).is_equal(0)
		assert_int(decor.get_used_cells_by_id(GreyboxTiles.SOURCE_ID, GreyboxTiles.coords(GreyboxTiles.LAMP_LIT)).size()).override_failure_message("%s: both shown lit" % id).is_equal(2)
	# The Ploughlands' lamp line is further from the hearth, and stays dead.
	var land: AreaController = _arrive()
	assert_bool(land.lamps_burn_here()).is_false()
	assert_int(land.dead_lamps).is_equal(8)
	# Hearthvale's burn as they always did.
	var village: AreaController = _load(VILLAGE)
	assert_bool(village.lamps_burn_here()).is_true()


func test_the_gleaners_speak_of_the_lamps_before_and_after() -> void:
	GameState.set_flag(&"met_gleaners", true)
	var land: AreaController = _arrive()
	_talk(land, "Nell")
	assert_bool(Array(land.hud.dialogue.shown_options()).has("The lamps burn near Hearthvale.")).override_failure_message("nothing to tell yet").is_false()
	_say(land, "Goodbye.")
	GameState.set_flag(&"crypt_shade_beaten", true)
	_talk(land, "Nell")
	_say(land, "The lamps burn near Hearthvale.")
	assert_bool(land.hud.dialogue.shown_text().contains("Six lamps on three roads")).is_true()
	_say(land, "Goodbye.")
	_talk(land, "GleanerMaud")
	assert_bool(Array(land.hud.dialogue.shown_options()).has("Why are the lamps dead out here?")).is_false()
	_say(land, "The lamps burn near Hearthvale.")
	assert_bool(land.hud.dialogue.shown_text().contains("Ours are dead yet")).is_true()


# --- The names and the words ------------------------------------------------------------

func test_the_land_is_your_steading_and_its_house_your_farmhouse() -> void:
	GameState.go_to(&"homestead", &"east_road")
	var farm: AreaController = _load(HOMESTEAD)
	assert_str(farm.area_name).is_equal("Your steading")
	assert_that(farm.area_id).override_failure_message("its id is what it was").is_equal(&"homestead")
	assert_str(Buildings.STANDS_WORDS % "Coop").is_equal("The Coop stands on your steading.")
	assert_str(Herd.NO_HOME_WORDS % ["hen", "coop"]).is_equal("A hen needs a coop on your steading.")


func test_the_dungeons_plaques_and_the_endings_tell_of_aldric_the_wright() -> void:
	var plaques: Dictionary = {
		&"sign_chapel": "HERE ALDRIC THE WRIGHT BOUND THE PALL WITH LIGHT.",
		&"sign_keep_rounds": "THE WATCH ENGINES WALKED THEIR ROUND: north-east, south-west, north-west, south-east.",
		&"sign_keep_warden": "- Aldric, wright",
		&"sign_crypt_narthex": "IT CAME OUT OF THE ENGINES THE DAY THEY STOPPED.",
		&"sign_crypt_ossuary": "HERE LIE THE LAMPLIGHTERS. Visit them in turn:\nthe south torch, the north torch, then the foot of the pillar. Out of turn, begin again.",
		&"sign_crypt_epitaph": "ALDRIC THE WRIGHT RESTS HERE.\nMy blade for the hand that ends it. Light all four before the first one dies.",
		&"sign_crypt_trench": "A good stone will mend it.",
		&"sign_crypt_reliquary": "Light the two torches in its far corners, in one run.",
		&"ending_keep": "The Iron Vigil's lamp goes dark, and the Old Keep falls quiet at last.",
		&"ending_crypt": "The engines will not wake. But tonight the lamps on the roads will hold a flame.",
	}
	for id: StringName in plaques:
		assert_bool(JSON.stringify(DataRegistry.get_dialogue(id)).contains(JSON.stringify(plaques[id]).trim_prefix("\"").trim_suffix("\""))).override_failure_message(String(id)).is_true()
	# The hints the puzzles need are word for word what they were.
	assert_bool(str(DataRegistry.get_dialogue(&"sign_crypt_narthex")["nodes"]["read"]["text"]).contains("Four flames hold it fast. No blade bites it in the dark.")).is_true()


func test_no_shown_word_still_tells_the_cosy_story() -> void:
	# Whole words: "your farm" is gone, "your farmhouse" stands.
	var pattern: RegEx = RegEx.new()
	pattern.compile("(?i)\\b(%s)\\b" % "|".join(COSY_WORDS))
	for line: String in _shown_lines():
		var hit: RegExMatch = pattern.search(line)
		assert_object(hit).override_failure_message("'%s' is still said: %s" % [hit.get_string() if hit != null else "", line]).is_null()


func test_no_shown_word_is_another_games() -> void:
	var pattern: RegEx = RegEx.new()
	pattern.compile("(?i)\\b(%s)\\b" % "|".join(NOT_OURS))
	for line: String in _shown_lines():
		var hit: RegExMatch = pattern.search(line)
		assert_object(hit).override_failure_message("'%s' in: %s" % [hit.get_string() if hit != null else "", line]).is_null()


func test_every_line_a_person_says_is_no_longer_than_the_longest_there_was() -> void:
	# The dialogue box was fitted to the cosy game's longest line (197 letters).
	for talk: Dictionary in DataRegistry.entries(&"dialogues"):
		for key: String in talk["nodes"]:
			var node: Dictionary = talk["nodes"][key]
			assert_int(str(node["text"]).length()).override_failure_message("%s/%s" % [talk["id"], key]).is_less_equal(197)
			for option: Dictionary in node.get("options", []):
				assert_int(str(option["text"]).length()).override_failure_message("%s/%s: '%s'" % [talk["id"], key, option["text"]]).is_less_equal(34)


# --- Helpers ----------------------------------------------------------------------------

## Every line the quests, the conversations and the villagers' thanks can show.
func _shown_lines() -> PackedStringArray:
	var out: PackedStringArray = []
	for quest: Dictionary in DataRegistry.entries(&"quests"):
		out.append(str(quest["title"]))
		for stage: Dictionary in (quest["stages"] as Dictionary).values():
			out.append(str(stage.get("journal", "")))
			for objective: Dictionary in stage.get("objectives", []):
				out.append(str(objective["text"]))
	for talk: Dictionary in DataRegistry.entries(&"dialogues"):
		for name: Variant in (talk.get("speakers", {}) as Dictionary).values():
			out.append(str(name))
		for node: Dictionary in (talk["nodes"] as Dictionary).values():
			out.append(str(node["text"]))
			for option: Dictionary in node.get("options", []):
				out.append(str(option["text"]))
	for who: Dictionary in DataRegistry.entries(&"villagers"):
		out.append(str(who["name"]))
		for words: Variant in (who["thanks"] as Dictionary).values():
			out.append(str(words))
	return out


## How many of the area's lights are a lamp post's.
func _lamp_glows(area: AreaController) -> int:
	return area.glows_now().filter(func(glow: Dictionary) -> bool: return glow["color"] == Ambience.LAMP).size()


func _stage() -> StringName:
	return Quests.runner.stage(MAIN)


## Whether each thing to do at the main quest's stage is done, in order.
func _done() -> Array:
	return Quests.runner.objectives(MAIN).map(func(one: Dictionary) -> bool: return bool(one["done"]))


func _arrive() -> AreaController:
	GameState.go_to(&"ploughlands", &"west_road")
	return _load(PLOUGHLANDS)


func _hall() -> AreaController:
	GameState.go_to(&"quarry", &"mouth")
	return _load(HALL)


func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	return _area


func _talk(area: AreaController, node_name: String) -> void:
	Steps.stand_before(area, node_name)
	assert_bool(area.interact()).override_failure_message("talk to %s" % node_name).is_true()


## Picks the answer that reads `text`.
func _say(area: AreaController, text: String) -> void:
	var box: DialogueBox = area.hud.dialogue
	var options: PackedStringArray = box.shown_options()
	var index: int = options.find(text)
	assert_int(index).override_failure_message("'%s' isn't among %s" % [text, options]).is_greater_equal(0)
	if index < 0:
		return
	box.move_cursor(index - box.selected)
	box.confirm()


func _reachable(area: AreaController, start: Vector2i) -> Dictionary:
	var seen: Dictionary = {start: true}
	var queue: Array[Vector2i] = [start]
	var sides: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for side: Vector2i in sides:
			var next: Vector2i = cell + side
			if not seen.has(next) and area.terrain.check_move(cell, next).is_allowed():
				seen[next] = true
				queue.append(next)
	return seen
