extends GdUnitTestSuite
## What N7 (the wasteland pivot: building in the zones) added to a placeable's rules, pure:
## groups of things that run on to each other (a fence and a gate; a wall and a door), a use (a
## chest, a fire), a chest's slots, a light that burns at every hour, which things are plain
## enough to be drawn a row at a time, and the two new refusals: ground the zone leaves out, and
## a map that holds all it may.

const FENCE: Dictionary = {"id": "fence", "name": "Fence", "type": "placeable", "icon": "fence", "stackable": true, "max_stack": 99,
	"stats": {"layer": "standing", "joins": true}}
const GATE: Dictionary = {"id": "gate", "name": "Gate", "type": "placeable", "icon": "gate", "stackable": true, "max_stack": 20,
	"stats": {"layer": "standing", "joins": true, "blocks": false}}
const WALL: Dictionary = {"id": "clay_wall", "name": "Clay Wall", "type": "placeable", "icon": "clay_wall", "stackable": true, "max_stack": 99,
	"stats": {"layer": "standing", "joins": "wall"}}
const DOOR: Dictionary = {"id": "plank_door", "name": "Plank Door", "type": "placeable", "icon": "plank_door", "stackable": true, "max_stack": 20,
	"stats": {"layer": "standing", "joins": "wall", "blocks": false}}
const CHEST: Dictionary = {"id": "field_chest", "name": "Field Chest", "type": "placeable", "icon": "field_chest", "stackable": true, "max_stack": 10,
	"stats": {"layer": "standing", "use": "store", "slots": 12}}
const FIRE: Dictionary = {"id": "watch_fire", "name": "Watch Fire", "type": "placeable", "icon": "watch_fire", "stackable": true, "max_stack": 10,
	"stats": {"layer": "standing", "use": "boil", "light": {"at": [8, 9], "radius": 30, "strength": 0.34, "always": true, "flickers": true, "fire": true}}}
const LAMP: Dictionary = {"id": "lamp_post", "name": "Lamp Post", "type": "placeable", "icon": "lamp_post", "stackable": true, "max_stack": 10,
	"stats": {"layer": "standing", "light": {"at": [8, 3], "radius": 22, "strength": 0.3}}}
const SAPLING: Dictionary = {"id": "oak_sapling", "name": "Oak Sapling", "type": "placeable", "icon": "oak_sapling", "stackable": true, "max_stack": 10,
	"stats": {"layer": "standing", "grows": {"mornings": 4, "tree": "oak"}}}
const PATH: Dictionary = {"id": "dirt_path", "name": "Dirt Path", "type": "placeable", "icon": "dirt_path", "stackable": true, "max_stack": 99,
	"stats": {"layer": "lying", "fills": true}}


func test_the_new_words() -> void:
	assert_str(Placement.NOT_LAND_WORDS).is_equal("You can only build on your own land or out in the wilds.")
	assert_str(Placement.KEPT_CLEAR_WORDS).is_equal("This ground is kept clear.")
	assert_str(Placement.KEPT_CLEAR_WORDS).override_failure_message("the shovel's own words for the same ground").is_equal(Digging.KEPT_WORDS)
	assert_str(Placement.FULL_WORDS).is_equal("This ground holds all it can. Take something up first.")
	assert_str(Placement.CHEST_HOLDS_WORDS).is_equal("The chest still holds things. Empty it first.")
	assert_str(Buildings.OWN_LAND_WORDS).is_equal("A building wants your own land.")


func test_a_thing_joins_those_of_its_own_group() -> void:
	assert_that(Placement.FENCES).is_equal(&"fence")
	assert_that(Placement.join_group(FENCE)).is_equal(&"fence")
	assert_that(Placement.join_group(GATE)).is_equal(&"fence")
	assert_that(Placement.join_group(WALL)).is_equal(&"wall")
	assert_that(Placement.join_group(DOOR)).is_equal(&"wall")
	for alone: Dictionary in [CHEST, FIRE, LAMP, SAPLING, PATH, {}]:
		assert_that(Placement.join_group(alone)).override_failure_message(str(alone.get("id", "nothing"))).is_equal(&"")
		assert_bool(Placement.joins(alone)).is_false()
	assert_bool(Placement.joins(WALL) and Placement.joins(DOOR) and Placement.joins(FENCE)).is_true()
	# A fence runs on to a gate and a wall to a door; a wall never to a fence.
	assert_bool(Placement.joins_with(FENCE, GATE)).is_true()
	assert_bool(Placement.joins_with(WALL, DOOR)).is_true()
	assert_bool(Placement.joins_with(WALL, WALL)).is_true()
	assert_bool(Placement.joins_with(WALL, FENCE)).override_failure_message("a wall and a fence are two things").is_false()
	assert_bool(Placement.joins_with(GATE, DOOR)).is_false()
	assert_bool(Placement.joins_with(CHEST, CHEST)).override_failure_message("what joins nothing joins nothing").is_false()
	assert_bool(Placement.joins_with(WALL, {})).is_false()
	# A lying thing that said it joined would join nothing.
	var flat: Dictionary = PATH.duplicate(true)
	flat["stats"]["joins"] = "wall"
	assert_that(Placement.join_group(flat)).is_equal(&"")
	# A door is walked through, as a gate is; a wall fills its cell.
	assert_bool(Placement.blocks(WALL)).is_true()
	assert_bool(Placement.blocks(DOOR)).is_false()


func test_a_chest_and_a_fire_have_a_use() -> void:
	assert_that(Placement.USE_STORE).is_equal(&"store")
	assert_that(Placement.USE_BOIL).is_equal(&"boil")
	assert_that(Placement.use_of(CHEST)).is_equal(&"store")
	assert_that(Placement.use_of(FIRE)).is_equal(&"boil")
	for none: Dictionary in [FENCE, GATE, WALL, DOOR, LAMP, SAPLING, PATH, {}]:
		assert_that(Placement.use_of(none)).override_failure_message(str(none.get("id", "nothing"))).is_equal(&"")
	assert_int(Placement.slots_of(CHEST)).is_equal(12)
	assert_int(Placement.slots_of(FIRE)).override_failure_message("a fire holds nothing").is_equal(0)
	assert_int(Placement.slots_of(FENCE)).is_equal(0)
	var odd: Dictionary = CHEST.duplicate(true)
	odd["stats"]["use"] = "juggle"
	assert_that(Placement.use_of(odd)).override_failure_message("an unknown use is no use").is_equal(&"")
	assert_int(Placement.slots_of(odd)).is_equal(0)
	# Both stand and fill their cells: he faces one to use it.
	assert_bool(Placement.blocks(CHEST) and Placement.blocks(FIRE)).is_true()


func test_a_fire_burns_at_every_hour_and_a_lamp_from_dusk_to_dawn() -> void:
	assert_dict(Placement.light_of(FIRE)).is_equal({"at": Vector2(8, 9), "radius": 30.0, "strength": 0.34, "always": true, "flickers": true, "fire": true})
	assert_bool(Placement.shines(FIRE, false)).override_failure_message("a fire by day").is_true()
	assert_bool(Placement.shines(FIRE, true)).is_true()
	assert_bool(Placement.shines(LAMP, false)).override_failure_message("a lamp post by day").is_false()
	assert_bool(Placement.shines(LAMP, true)).is_true()
	assert_bool(Placement.shines(FENCE, true)).override_failure_message("what gives no light never shines").is_false()
	assert_bool(Placement.shines({}, true)).is_false()


func test_plain_things_are_those_about_which_nothing_changes() -> void:
	for plain: Dictionary in [FENCE, GATE, WALL, DOOR]:
		assert_bool(Placement.is_plain(plain)).override_failure_message("%s is drawn with its row" % plain["id"]).is_true()
	for own: Dictionary in [CHEST, FIRE, LAMP, SAPLING]:
		assert_bool(Placement.is_plain(own)).override_failure_message("%s keeps a node of its own" % own["id"]).is_false()
	assert_bool(Placement.is_plain(PATH)).override_failure_message("a lying thing is not a plain standing one").is_false()
	assert_bool(Placement.is_plain({})).is_false()


func test_ground_the_zone_leaves_out_is_kept_clear() -> void:
	var off: Dictionary = Placement.site(true, true, false, false, false, false, &"", &"", false, false, false)
	for item: Dictionary in [FENCE, WALL, DOOR, CHEST, FIRE, PATH, SAPLING]:
		assert_str(Placement.why_not(item, off)).override_failure_message(str(item["id"])).is_equal(Placement.KEPT_CLEAR_WORDS)
		assert_str(Placement.why_not(item, Placement.site())).override_failure_message("%s on a zone cell" % item["id"]).is_equal("")
	# A site that says nothing of a zone is his own land, as every site was before N7.
	var old: Dictionary = Placement.site()
	old.erase("zone")
	old.erase("full")
	assert_str(Placement.why_not(WALL, old)).is_equal("")
	# The order: no land, no ground, the road, a doorstep and the field are said first; what
	# stands on kept ground is not said at all.
	assert_str(Placement.why_not(WALL, Placement.site(false, true, false, false, false, false, &"", &"", false, false, false))).is_equal(Placement.NOT_LAND_WORDS)
	assert_str(Placement.why_not(WALL, Placement.site(true, false, false, false, false, false, &"", &"", false, false, false))).is_equal(Placement.NO_GROUND_WORDS)
	assert_str(Placement.why_not(WALL, Placement.site(true, true, true, false, false, false, &"", &"", false, false, false))).is_equal(Placement.ROAD_WORDS)
	assert_str(Placement.why_not(WALL, Placement.site(true, true, false, false, false, true, &"", &"fence", true, true, false))).override_failure_message(
		"kept ground with something on it is kept ground").is_equal(Placement.KEPT_CLEAR_WORDS)


func test_a_map_that_holds_all_it_may_takes_no_more() -> void:
	var full: Dictionary = Placement.site(true, true, false, false, false, false, &"", &"", false, false, true, true)
	for item: Dictionary in [FENCE, WALL, CHEST, PATH]:
		assert_str(Placement.why_not(item, full)).override_failure_message(str(item["id"])).is_equal(Placement.FULL_WORDS)
	# It is the last thing said: a cell that would refuse anyway says its own reason.
	assert_str(Placement.why_not(WALL, Placement.site(true, true, false, false, false, true, &"", &"", false, false, true, true))).is_equal(Placement.CLEAR_FIRST_WORDS)
	assert_str(Placement.why_not(WALL, Placement.site(true, true, false, false, false, false, &"", &"fence", false, false, true, true))).is_equal(Placement.TAKEN_WORDS)
	assert_str(Placement.why_not(WALL, Placement.site(true, true, false, false, false, false, &"", &"", true, false, true, true))).is_equal(Placement.SOMEONE_WORDS)
	assert_str(Placement.why_not(WALL, Placement.site(true, true, false, false, false, false, &"", &"", false, false, false, true))).is_equal(Placement.KEPT_CLEAR_WORDS)


func test_what_is_wrong_with_a_use_a_group_or_a_light_is_said() -> void:
	for good: Dictionary in [WALL, DOOR, CHEST, FIRE]:
		assert_array(Array(Placement.problems(good, ["oak"]))).override_failure_message(str(good["id"])).is_empty()
	var odd: Dictionary = CHEST.duplicate(true)
	odd["stats"]["use"] = "juggle"
	assert_array(Array(Placement.problems(odd, []))).contains_exactly([
		"'use' must be \"store\" (a chest) or \"boil\" (a fire).", "'slots' is for a thing whose 'use' is \"store\"."])
	odd = CHEST.duplicate(true)
	odd["stats"].erase("slots")
	assert_array(Array(Placement.problems(odd, []))).contains_exactly(["a thing whose 'use' is \"store\" needs 'slots', a whole number of 1 or more."])
	odd["stats"]["slots"] = 0
	assert_array(Array(Placement.problems(odd, []))).contains_exactly(["a thing whose 'use' is \"store\" needs 'slots', a whole number of 1 or more."])
	odd = FIRE.duplicate(true)
	odd["stats"]["slots"] = 4
	assert_array(Array(Placement.problems(odd, []))).contains_exactly(["'slots' is for a thing whose 'use' is \"store\"."])
	odd = CHEST.duplicate(true)
	odd["stats"]["blocks"] = false
	assert_array(Array(Placement.problems(odd, []))).contains_exactly(["a thing with a 'use' fills its cell and doesn't grow: he faces it to use it."])
	odd = WALL.duplicate(true)
	odd["stats"]["joins"] = ""
	assert_array(Array(Placement.problems(odd, []))).contains_exactly(["'joins' must be true or false, or the name of the group it joins (\"wall\")."])
	var flat: Dictionary = PATH.duplicate(true)
	flat["stats"]["use"] = "boil"
	assert_array(Array(Placement.problems(flat, []))).contains_exactly(["'use' is for a standing thing: a lying one never blocks, joins, shines, grows or is used."])
	odd = FIRE.duplicate(true)
	odd["stats"]["light"]["always"] = "yes"
	assert_int(Placement.problems(odd, []).size()).override_failure_message("a light's flags are true or false").is_equal(1)
