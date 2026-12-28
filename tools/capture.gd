extends SceneTree
## Saves screenshots of an area with the hero at a few spots, for reviewing a build without
## playing it. Needs a window (not --headless):
##   godot --path . -s res://tools/capture.gd -- <output_dir>
## A -s script compiles before the autoloads exist, so GameState is looked up at runtime.

## [file name, area id, hero cell, facing, damage in half hearts, action]. Actions: "" (none),
## "talk" (to what is in front), "swing" (the sword, caught mid-swing), and with the bow, arrows
## and bombs in hand: "bar" (the item bar, the bow's slot lit), "shoot" (an arrow in flight), "bomb" (lit);
## "flag:<name>" sets that flag first (a door already opened); "gaze" waits for a boss's eye to
## open; "pause" opens the pause menu and "settings" the settings from it; "accept" talks and
## takes the first answer twice (accepting a quest); "questlog" starts the quests, moves them on
## a little and opens the quest log; "take" picks up what lies underfoot (the hero holds it up);
## "walk" catches the hero mid-stride; "fall" takes every heart; in the crypt, "lantern" gives
## the Lantern, "sunk" shows the Trench with its block already in, "pit" walks the hero into a
## pit, "haunt" lets the Shade come, and "braziers" lights its hall. The area id "title"
## shows the title screen instead of an area ("finished": with a finished game saved, in a
## slot of its own), and "ending" the ending screen (after two quests and an hour and a bit of
## play). Every shot is taken at noon (NOON), unless its action is "time:<HH:MM>".
## "energy:<n>" leaves the hero with that much energy; "collapse" takes it all (he is caught
## lying where he fell, and never gets home: nothing is saved). "food_menu" opens the food menu (Tab)
## with food in the pack and the energy bar half spent; "cook" faces the hearth with the makings of tea.
## "lights" talks to Elder Bram once a first crop is in; "story_log" opens the quest log of a
## game just begun; "try" tries what the hero faces (the keep's chained gate). The main quest
## has begun before every shot, so its notice is not in each of them, except "begin": a game's
## first moment, with the notice. "skill_up" tills the cell that raises the hero's farming;
## "skills_pause" opens the pause menu with skills at different levels; "cook_menu" opens the
## item menu of a hero at the top level of cooking, with dishes and plain food. With food in
## his pack before Pip: "gift_talk" shows the answer that gives, "gift_list" the list it
## opens, and "gift_given" a gift Pip likes, which makes a first mark. "friends_page" opens the
## pause menu's Friends page with friendships at different marks. "friend:<villager>:<points>"
## talks to whoever the hero faces with that much friendship behind him (a favour asked, a
## recipe taught, a present); "long_log" opens the quest log with eight quests, scrolled;
## "new_dishes" opens the item menu with the three dishes that are taught. Crafting: "workbench"
## opens the workbench's list with some things within reach and some not; "furnished" shows the
## farmhouse with every furnishing made and the furnace burning; "chest" opens the chest's two
## lists; "furnace_talk" asks the cold furnace what to smelt; "boulder" swings the plain Pickaxe at
## a boulder of the homestead, which wants a better one; "sprinkler" shows the plot the
## morning after two sprinklers were set. "shop_ore" opens Tilda's list of what she buys with
## a turnip and a pack from the quarry; "favour:<villager>:<points>" talks to a villager who
## has taught her recipe already, so that at three marks she asks her favour. The Homestead's
## build mode: "build:<x>,<y>" opens it with a stock of placeables and the ghost on that cell
## ("build:<x>,<y>:<slot>" with that slot of the build bar chosen); "yard" shows a yard hedged,
## fenced, gated, floored and furnished east of the farmhouse ("yard_night": after dark, its
## lamp post lit; "yard_hand": in build mode, the hand moving its bench); "saplings" shows an
## oak and a cherry sapling at each age and the hero behind a grown oak; "place_tab" opens the
## workbench's "Place" tab; "shop_land" opens Tilda's list on what she sells for the land.
## "yard_detail" (the warm-ground plan, step 3): the yard, a stone lying on grass with ground
## details round it, and build mode's ghost on another detail.
## The Homestead's buildings (phase 3), "b:<what>": "b:tab" opens the workbench's "Build" tab;
## "b:ghost:<x>,<y>" opens build mode with the Coop's kit and its ghost held at that cell; "b:site"
## shows the Coop's site set down; "b:farm" the farm with every building standing (BUILT) ("b:night":
## the same at 22:00, the windows lit), as do
## "b:fill" (the can filled at the Well), "b:hay" (hay put in the Silo), "b:demolish" (the Coop
## pulled down with a full stack of wood: half its materials back, what doesn't fit at his feet),
## "b:moved" (the Shed moved west, the hero just out of its door) and "b:big" (the Big Coop and
## the Big Barn); "b:room" shows a room bare and "b:shed" the shed furnished, its furnace burning.
## The Homestead's animals (phase 4), "a:<what>", each on the farm of ANIMALS (a coop and a barn
## west of the farmhouse with fenced pastures, the silo east of it, four hens, two sheep and two
## cows, one of each with its product ready): "a:farm" the animals out by day; "a:night" the same
## after dark (in their rooms); "a:oda" Oda's list, a hen just bought; "a:sheep" the hero facing a
## sheep with wool to give; "a:silo" hay put in the silo; "a:hearth" the hearth's list with the
## makings of the three dishes; "a:dishes" the item menu with the three; "a:tilda" Tilda's list of
## what she buys, with the products and cloth; "a:blanket" the wool blanket on the bed;
## "a:weave" the workbench's "Make" tab with wool to weave.
## The Homestead's favours (phase 5), "f:ask:<villager>" and "f:done:<villager>", for Tilda and
## Farmer Oda at three marks, what each teaches or asks at two already done: "ask" talks to them
## as they ask their favour; "done" hands over the six eggs (Tilda), or tells of the coop that
## stands since this morning (Oda), and is caught as they give the reward.
## The Cragboar's films (the quarry charger plan's steps 1 and 3) follow the homestead's: "charger_windup",
## "charger_wall", "charger_dodge", "charger_shield", and each floor's "charger_floor4" to "charger_floor6" (CHARGER_FILMS), each a grid of pictures
## CHARGER_EVERY seconds apart of the row the rush runs along, saved as film_charger_<name>.png.
## Film shots (tool polish, 2026-11-19): `-- <output_dir> film [names]` films strokes of work on
## the homestead instead, each a grid of FILM_PICTURES pictures FILM_EVERY seconds apart, cropped
## round the hero and enlarged (a stroke of several blows takes a row of pictures a blow). A film
## is [name, hero cell, facing, what he carries ("hoe", "can", "can_empty", "seed", "sprinkler",
## "pick", "copper_pick", "sword", "axe", "ripe"; or the farm of the "a:" shots: "a:sheep" with a sheep
## that has wool before him, "a:hen" with a hen that has nothing, "a:silo" with hay in his pack),
## what he does ("use", "swing" or "interact"), blows].
const FILMS: Array = [
	["hoe_side", Vector2i(24, 18), Vector2.RIGHT, "hoe", "use", 1],
	["hoe_left", Vector2i(26, 18), Vector2.LEFT, "hoe", "use", 1],
	["hoe_down", Vector2i(24, 16), Vector2.DOWN, "hoe", "use", 1],
	["hoe_up", Vector2i(24, 19), Vector2.UP, "hoe", "use", 1],
	["can_pour_side", Vector2i(24, 18), Vector2.RIGHT, "can", "use", 1],
	["can_pour_down", Vector2i(24, 16), Vector2.DOWN, "can", "use", 1],
	["can_pour_up", Vector2i(26, 19), Vector2.UP, "can", "use", 1],
	["can_fill_pond", Vector2i(3, 22), Vector2.RIGHT, "can_empty", "use", 1],
	["seed_plant", Vector2i(24, 18), Vector2.RIGHT, "seed", "use", 1],
	["sprinkler_set", Vector2i(24, 18), Vector2.RIGHT, "sprinkler", "use", 1],
	["sprinkler_down", Vector2i(24, 16), Vector2.DOWN, "sprinkler", "use", 1],
	["pick_rock", Vector2i(34, 9), Vector2.RIGHT, "pick", "use", 2],
	["pick_boulder_copper", Vector2i(13, 7), Vector2.RIGHT, "copper_pick", "use", 3],
	# The axe (icons-axe-bar plan, step A2): the wood the sword cut until then.
	["axe_stump_side", Vector2i(20, 12), Vector2.LEFT, "axe", "use", 3],
	["axe_log_up", Vector2i(27, 7), Vector2.UP, "axe", "use", 3],
	["axe_log_down", Vector2i(27, 5), Vector2.DOWN, "axe", "use", 3],
	["sword_knocks_on_a_stump", Vector2i(20, 12), Vector2.LEFT, "sword", "swing", 1],
	# The sword's reach (2026-11-25): one swing down into the weeds of the field's column 28,
	# one to the side along row 18, one up and one to the left on open ground.
	["sword_reach_down", Vector2i(28, 16), Vector2.DOWN, "sword", "swing", 1],
	["sword_reach_side", Vector2i(26, 18), Vector2.RIGHT, "sword", "swing", 1],
	["sword_reach_up", Vector2i(34, 13), Vector2.UP, "sword", "swing", 1],
	["sword_reach_left", Vector2i(36, 12), Vector2.LEFT, "sword", "swing", 1],
	["harvest", Vector2i(24, 18), Vector2.RIGHT, "ripe", "interact", 1],
	["take_wool", Vector2i(6, 13), Vector2.RIGHT, "a:sheep", "interact", 1],
	["pet_hen", Vector2i(6, 13), Vector2.RIGHT, "a:hen", "interact", 1],
	["silo_hay", Vector2i(35, 11), Vector2.RIGHT, "a:silo", "interact", 1],
	# The sword's other attacks (attacks-shield-bow plan, step A), pressed as a player would
	# (ATTACK_FILMS): the heavy blow into the weeds of column 28, the spin among the weeds and
	# the rock east of the farmhouse, the lunge running east on open ground.
	["sword_heavy_down", Vector2i(28, 16), Vector2.DOWN, "sword", "heavy", 1],
	["sword_heavy_side", Vector2i(26, 18), Vector2.RIGHT, "sword", "heavy", 1],
	["sword_spin", Vector2i(36, 8), Vector2.DOWN, "sword", "spin", 1],
	["sword_spin_up", Vector2i(34, 13), Vector2.UP, "sword", "spin", 1],
	["sword_lunge_side", Vector2i(32, 12), Vector2.RIGHT, "sword", "lunge", 1],
	["sword_lunge_up", Vector2i(36, 13), Vector2.UP, "sword", "lunge", 1],
	# The shield (attacks-shield-bow plan, step C): F held, an enemy's arrow flying at him from
	# three cells off, from the front; and the same from behind, where it lands.
	["shield_block_side", Vector2i(33, 12), Vector2.RIGHT, "shield", "block", 1],
	["shield_block_down", Vector2i(34, 10), Vector2.DOWN, "shield", "block", 1],
	["shield_block_up", Vector2i(34, 13), Vector2.UP, "shield", "block", 1],
	["shield_from_behind", Vector2i(33, 12), Vector2.LEFT, "shield", "block_behind", 1],
	# The bow drawn and loosed (step D): one shot each way, the arrow leaving at the loose.
	["bow_side", Vector2i(33, 12), Vector2.RIGHT, "bow", "use", 1],
	["bow_down", Vector2i(34, 10), Vector2.DOWN, "bow", "use", 1],
	["bow_up", Vector2i(34, 13), Vector2.UP, "bow", "use", 1],
	# The hero's backpack (2026-12-04): him walking, running and standing (MOVE_FILMS) each
	# way on open ground east of the farmhouse, the sword and the shield in his pack.
	["hero_walk_down", Vector2i(34, 10), Vector2.DOWN, "shield", "walk", 1],
	["hero_walk_up", Vector2i(34, 13), Vector2.UP, "shield", "walk", 1],
	["hero_walk_side", Vector2i(37, 12), Vector2.LEFT, "shield", "walk", 1],
	["hero_run_down", Vector2i(35, 10), Vector2.DOWN, "shield", "run", 1],
	["hero_run_up", Vector2i(35, 13), Vector2.UP, "shield", "run", 1],
	["hero_run_side", Vector2i(37, 13), Vector2.LEFT, "shield", "run", 1],
	["hero_stand_down", Vector2i(34, 12), Vector2.DOWN, "shield", "stand", 1],
	["hero_stand_up", Vector2i(34, 12), Vector2.UP, "shield", "stand", 1],
	["hero_stand_side", Vector2i(34, 12), Vector2.LEFT, "shield", "stand", 1],
	# The scavenged weapons (the wasteland pivot, N9). Each blade in his paws each way he faces
	# ("facings": a slash down, up, left and right, a row of the grid each), then each of the
	# sword's attacks with it where the sword's own films are; the Spring Bow each way, then a
	# shot to the side, down and up (LONG_FILMS: its shot is longer than the Bow's).
	["plough_blade_each_way", Vector2i(34, 12), Vector2.DOWN, "plough", "facings", 1],
	["plough_blade_slash_down", Vector2i(28, 16), Vector2.DOWN, "plough", "swing", 1],
	["plough_blade_slash_side", Vector2i(26, 18), Vector2.RIGHT, "plough", "swing", 1],
	["plough_blade_slash_up", Vector2i(34, 13), Vector2.UP, "plough", "swing", 1],
	["plough_blade_heavy_side", Vector2i(26, 18), Vector2.RIGHT, "plough", "heavy", 1],
	["plough_blade_spin", Vector2i(36, 8), Vector2.DOWN, "plough", "spin", 1],
	["plough_blade_lunge_side", Vector2i(32, 12), Vector2.RIGHT, "plough", "lunge", 1],
	["harrow_pike_each_way", Vector2i(34, 12), Vector2.DOWN, "pike", "facings", 1],
	["harrow_pike_slash_down", Vector2i(28, 16), Vector2.DOWN, "pike", "swing", 1],
	["harrow_pike_slash_side", Vector2i(26, 18), Vector2.RIGHT, "pike", "swing", 1],
	["harrow_pike_slash_up", Vector2i(34, 13), Vector2.UP, "pike", "swing", 1],
	["harrow_pike_heavy_side", Vector2i(26, 18), Vector2.RIGHT, "pike", "heavy", 1],
	["harrow_pike_spin", Vector2i(36, 8), Vector2.DOWN, "pike", "spin", 1],
	["harrow_pike_lunge_side", Vector2i(32, 12), Vector2.RIGHT, "pike", "lunge", 1],
	["spring_bow_each_way", Vector2i(34, 12), Vector2.DOWN, "spring", "facings", 1],
	["spring_bow_side", Vector2i(33, 12), Vector2.RIGHT, "spring", "use", 1],
	["spring_bow_down", Vector2i(34, 10), Vector2.DOWN, "spring", "use", 1],
	["spring_bow_up", Vector2i(34, 13), Vector2.UP, "spring", "use", 1],
]
## How many pictures a film of what he carries takes, where FILM_PICTURES is too few (N9: the
## Spring Bow's shot is 0.6 s).
const LONG_FILMS: Dictionary = {"spring": 18}
## A "facings" film (N9): the seconds between its pictures, by what he carries, so that the six
## pictures of a facing run from the stroke's start to its end.
const FACING_EVERY: Dictionary = {"plough": 0.06, "pike": 0.055, "spring": 0.09}
## The hero's own films (the backpack plan): how many pictures each takes, and how far apart. A
## walk and a run hold the key of the way he faces (a run with sprint); standing holds none, its
## pictures far enough apart to catch a breath and a blink.
const MOVE_FILMS: Dictionary = {"walk": [18, 0.04], "run": [18, 0.04], "stand": [18, 0.2]}
## How each of the sword's other attacks is pressed in a film, and how many pictures it takes:
## "heavy" presses, then again 0.2 s on, as the slash follows through; "spin" holds the button
## through the slash and lets go at 1.0 s, once charged; "lunge" runs the way he faces for a
## moment and presses. The same presses on the game before the attacks show what they did then.
const ATTACK_FILMS: Dictionary = {"heavy": 24, "spin": 36, "lunge": 12, "block": 18, "block_behind": 18}
const FILM_PICTURES: int = 12
## The Cragboar's films (the quarry charger plan's step 1), on floor 5 with its other monsters
## taken out: [hero cell, facing, the Cragboar's cell, seconds, the cell the picture is round].
## "windup": he stands in its row; it winds up, rushes, reaches him and skids. "wall": a rock
## between them; it rushes into the rock and is dazed. "dodge": he steps up out of the row as
## it winds up; it rushes past its full length and skids, and he strikes it. "shield": he holds
## the Wooden Shield up; the rush meets it, and he strikes the dazed boar twice.
const CHARGER_FILMS: Dictionary = {
	"windup": [Vector2i(12, 6), Vector2.RIGHT, Vector2i(16, 6), 1.8, Vector2i(14, 6)],
	"wall": [Vector2i(7, 6), Vector2.RIGHT, Vector2i(12, 6), 2.8, Vector2i(10, 6)],
	"dodge": [Vector2i(11, 6), Vector2.RIGHT, Vector2i(16, 6), 2.2, Vector2i(13, 6)],
	"shield": [Vector2i(12, 6), Vector2.RIGHT, Vector2i(16, 6), 2.8, Vector2i(14, 6)],
	# Step 3: each floor's own Cragboar where it stands, the floor's other monsters left as they
	# are; he stands five cells west of it in its row and steps up out of it as it winds up, as
	# in "dodge". The sixth item is the floor.
	"floor4": [Vector2i(11, 4), Vector2.RIGHT, Vector2i(16, 4), 2.6, Vector2i(13, 4), &"quarry_4"],
	"floor5": [Vector2i(11, 6), Vector2.RIGHT, Vector2i(16, 6), 2.6, Vector2i(13, 6), &"quarry_5"],
	"floor6": [Vector2i(12, 8), Vector2.RIGHT, Vector2i(17, 8), 2.6, Vector2i(14, 8), &"quarry_6"],
}
const CHARGER_EVERY: float = 0.08
const CHARGER_ZOOM: int = 3
const CHARGER_COLUMNS: int = 4
## The area round a Cragboar film's cell that its pictures show (px).
const CHARGER_VIEW: Vector2i = Vector2i(176, 96)
## Floor 5's own monsters (its own Cragboar too, since step 3), taken out of the Cragboar's films.
const FLOOR_5_MONSTERS: Array[String] = ["BatA", "BatB", "ArcherA", "Cragboar"]
const FILM_EVERY: float = 0.04
## How much of the area round the hero a film's picture shows (px), and how much bigger.
const FILM_CROP: int = 72
const FILM_ZOOM: int = 4
const FILM_COLUMNS: int = 6
const SHOTS: Array = [
	["1_village_square", &"village", Vector2i(23, 20), Vector2.DOWN, 0, ""],
	["2_village_north_rise", &"village", Vector2i(24, 9), Vector2.UP, 0, ""],
	["3_village_doors_hurt", &"village", Vector2i(23, 16), Vector2.UP, 3, ""],
	["4_village_east_meadow", &"village", Vector2i(41, 24), Vector2.RIGHT, 0, ""],
	["5_village_field_and_pond", &"village", Vector2i(20, 29), Vector2.DOWN, 0, ""],
	["6_reading_the_sign", &"village", Vector2i(26, 19), Vector2.UP, 0, "talk"],
	["7_elder_house", &"elder_house", Vector2i(5, 6), Vector2.UP, 0, ""],
	["8_talking_to_bram", &"elder_house", Vector2i(5, 4), Vector2.UP, 0, "lights"],
	["9_weaver_house", &"weaver_house", Vector2i(7, 4), Vector2.UP, 0, ""],
	["10_training_yard", &"village", Vector2i(8, 30), Vector2.RIGHT, 2, ""],
	["11_swinging_at_the_dummy", &"village", Vector2i(9, 29), Vector2.RIGHT, 0, "swing"],
	["12_south_field_slimes", &"south_field", Vector2i(12, 12), Vector2.LEFT, 0, ""],
	["13_goblin_on_the_plateau", &"south_field", Vector2i(31, 13), Vector2.UP, 0, ""],
	["14_bats_by_the_ruin", &"south_field", Vector2i(24, 22), Vector2.RIGHT, 0, ""],
	["15_tildas_shop", &"shop", Vector2i(5, 4), Vector2.UP, 0, "talk"],
	["16_the_item_bar", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "bar"],
	["17_shooting_the_bow", &"south_field", Vector2i(20, 12), Vector2.RIGHT, 0, "shoot"],
	["18_a_lit_bomb", &"south_field", Vector2i(20, 12), Vector2.DOWN, 0, "bomb"],
	["19_stairway_in_the_ruin", &"south_field", Vector2i(31, 21), Vector2.UP, 0, ""],
	["20_cellar_entry_hall", &"ruin_cellar", Vector2i(7, 27), Vector2.UP, 0, ""],
	["21_cellar_hall", &"ruin_cellar", Vector2i(7, 18), Vector2.UP, 0, "flag:dungeon/ruin_cellar/door/hall_door"],
	["22_cistern_push_room", &"cistern", Vector2i(4, 28), Vector2.UP, 0, ""],
	["23_cistern_plate_room", &"cistern", Vector2i(5, 15), Vector2.LEFT, 0, ""],
	["24_cistern_switch_room", &"cistern", Vector2i(22, 17), Vector2.UP, 0, ""],
	["25_cistern_cracked_wall", &"cistern", Vector2i(17, 5), Vector2.LEFT, 0, ""],
	["26_cistern_combined_room", &"cistern", Vector2i(7, 8), Vector2.LEFT, 0, ""],
	["27_village_keep_road", &"village", Vector2i(36, 4), Vector2.UP, 0, ""],
	["28_keep_entrance", &"keep", Vector2i(22, 41), Vector2.UP, 0, ""],
	["29_keep_guard_room", &"keep", Vector2i(12, 38), Vector2.LEFT, 0, ""],
	["30_keep_great_hall", &"keep", Vector2i(22, 30), Vector2.UP, 0, ""],
	["31_keep_plate_room", &"keep", Vector2i(12, 27), Vector2.LEFT, 0, ""],
	["32_keep_armoury", &"keep", Vector2i(7, 19), Vector2.UP, 0, ""],
	["33_keep_gallery", &"keep", Vector2i(7, 8), Vector2.UP, 0, ""],
	["34_keep_twin_crystals", &"keep", Vector2i(32, 27), Vector2.RIGHT, 0, ""],
	["35_keep_big_key_room", &"keep", Vector2i(37, 20), Vector2.UP, 0, ""],
	["36_keep_old_store", &"keep", Vector2i(32, 38), Vector2.RIGHT, 0, ""],
	["37_the_warden_wakes", &"keep", Vector2i(22, 20), Vector2.UP, 0, ""],
	["38_the_wardens_eye_opens", &"keep", Vector2i(22, 20), Vector2.UP, 0, "gaze"],
	["39_the_warden_beaten", &"keep", Vector2i(22, 18), Vector2.UP, 0, "flag:keep_warden_beaten"],
	["40_fields_road_in", &"north_fields", Vector2i(20, 25), Vector2.UP, 0, ""],
	["41_fields_bridge", &"north_fields", Vector2i(15, 12), Vector2.UP, 0, ""],
	["42_fields_plateau", &"north_fields", Vector2i(24, 18), Vector2.RIGHT, 0, ""],
	["43_fields_hidden_meadow", &"north_fields", Vector2i(6, 5), Vector2.LEFT, 0, ""],
	["44_wood_road", &"old_wood", Vector2i(11, 19), Vector2.UP, 0, ""],
	["45_wood_keep_gate", &"old_wood", Vector2i(19, 8), Vector2.UP, 0, ""],
	["46_wood_shrine", &"old_wood", Vector2i(27, 13), Vector2.RIGHT, 0, ""],
	["47_wood_shrine_opened", &"old_wood", Vector2i(31, 13), Vector2.RIGHT, 0, "flag:dungeon/old_wood/door/shrine_wall"],
	["48_title_screen", &"title", Vector2i.ZERO, Vector2.DOWN, 0, ""],
	["49_pause_menu", &"keep", Vector2i(22, 30), Vector2.UP, 1, "pause"],
	["50_settings", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "settings"],
	["51_the_end", &"keep", Vector2i(22, 14), Vector2.UP, 0, "flag:keep_warden_beaten"],
	["52_village_market", &"village", Vector2i(28, 23), Vector2.UP, 0, ""],
	["53_village_field_and_chickens", &"village", Vector2i(16, 30), Vector2.LEFT, 0, ""],
	["54_village_washing_line_and_nook", &"village", Vector2i(3, 25), Vector2.UP, 0, ""],
	["55_fields_shepherd_and_plateau", &"north_fields", Vector2i(25, 23), Vector2.UP, 0, ""],
	["56_cistern_secret_room", &"cistern", Vector2i(22, 29), Vector2.UP, 0, "flag:dungeon/cistern/door/secret_wall"],
	["57_old_wood_fireflies", &"old_wood", Vector2i(6, 18), Vector2.UP, 0, ""],
	["58_wenna_has_a_problem", &"weaver_house", Vector2i(7, 4), Vector2.UP, 0, "talk"],
	["59_a_new_quest", &"weaver_house", Vector2i(7, 4), Vector2.UP, 0, "accept"],
	["60_the_shuttle_by_the_stream", &"north_fields", Vector2i(32, 8), Vector2.RIGHT, 0, ""],
	["61_quest_log", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "questlog"],
	["62_holding_up_the_sword", &"village", Vector2i(6, 29), Vector2.RIGHT, 0, "take"],
	["63_walking", &"village", Vector2i(23, 17), Vector2.LEFT, 0, "walk"],
	["64_fallen", &"south_field", Vector2i(12, 12), Vector2.LEFT, 0, "fall"],
	["65_chapel_door_barred", &"village", Vector2i(23, 7), Vector2.UP, 0, ""],
	["66_chapel_door_open", &"village", Vector2i(23, 7), Vector2.UP, 0, "flag:crypt_open"],
	["67_crypt_narthex", &"crypt", Vector2i(22, 41), Vector2.UP, 0, ""],
	["68_crypt_trench", &"crypt", Vector2i(33, 38), Vector2.RIGHT, 0, ""],
	["69_crypt_trench_bridged", &"crypt", Vector2i(36, 37), Vector2.RIGHT, 0, "sunk"],
	["70_crypt_falling", &"crypt", Vector2i(35, 38), Vector2.RIGHT, 0, "pit"],
	["71_crypt_hall", &"crypt", Vector2i(22, 30), Vector2.UP, 0, ""],
	["72_crypt_lanterns_tomb", &"crypt", Vector2i(38, 27), Vector2.RIGHT, 0, ""],
	["73_crypt_dark_path_no_lantern", &"crypt", Vector2i(37, 19), Vector2.UP, 0, ""],
	["74_crypt_dark_path", &"crypt", Vector2i(37, 19), Vector2.UP, 0, "lantern"],
	["75_crypt_knights_tomb", &"crypt", Vector2i(37, 7), Vector2.UP, 0, "lantern"],
	["76_crypt_ossuary", &"crypt", Vector2i(11, 38), Vector2.LEFT, 0, "lantern"],
	["77_crypt_broken_floor", &"crypt", Vector2i(10, 28), Vector2.LEFT, 0, "lantern"],
	["78_crypt_reliquary", &"crypt", Vector2i(7, 16), Vector2.UP, 0, "lantern"],
	["79_the_shade_haunts", &"crypt", Vector2i(22, 19), Vector2.UP, 0, "haunt"],
	["80_the_shade_bound", &"crypt", Vector2i(22, 19), Vector2.UP, 0, "braziers"],
	["81_bram_tells_the_tale", &"elder_house", Vector2i(5, 4), Vector2.UP, 0, "tale"],
	["82_the_chapel_plaque", &"village", Vector2i(21, 7), Vector2.UP, 0, "talk"],
	["83_the_wardens_plaque", &"keep", Vector2i(20, 42), Vector2.UP, 0, "talk"],
	["84_the_narthex_inscription", &"crypt", Vector2i(24, 41), Vector2.DOWN, 0, "talk"],
	["85_aldrics_epitaph", &"crypt", Vector2i(36, 6), Vector2.UP, 0, "lantern_talk"],
	["86_the_ending", &"ending", Vector2i.ZERO, Vector2.DOWN, 0, ""],
	["87_title_after_the_ending", &"title", Vector2i.ZERO, Vector2.DOWN, 0, "finished"],
	["88_the_reliquarys_stone", &"crypt", Vector2i(8, 24), Vector2.UP, 0, "lantern_talk"],
	["89_village_at_dawn", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "time:06:00"],
	["90_village_at_dusk", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "time:18:45"],
	["91_village_at_nightfall", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "time:20:00"],
	["92_village_at_night", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "time:23:30"],
	["93_north_rise_at_night", &"village", Vector2i(24, 9), Vector2.UP, 0, "time:22:00"],
	["94_fields_at_night", &"north_fields", Vector2i(20, 20), Vector2.DOWN, 0, "time:01:00"],
	["95_a_house_at_night", &"elder_house", Vector2i(5, 6), Vector2.UP, 0, "time:22:00"],
	["96_the_cottage_door", &"village", Vector2i(8, 16), Vector2.UP, 0, ""],
	["97_home", &"home", Vector2i(5, 6), Vector2.UP, 0, ""],
	["98_the_bed_asks", &"home", Vector2i(2, 3), Vector2.LEFT, 0, "talk"],
	["99_a_new_morning", &"home", Vector2i(2, 3), Vector2.LEFT, 3, "sleep"],
	["100_tired", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "energy:18"],
	["101_out_of_energy", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "collapse"],
	["102_wild_berries", &"north_fields", Vector2i(7, 15), Vector2.LEFT, 0, ""],
	["103_mushrooms_in_the_wood", &"old_wood", Vector2i(5, 19), Vector2.LEFT, 0, ""],
	["104_fallen_blossom", &"village", Vector2i(20, 28), Vector2.RIGHT, 0, ""],
	["105_food_in_the_item_menu", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "food_menu"],
	["106_the_hearth_lists_what_to_cook", &"home", Vector2i(5, 2), Vector2.UP, 0, "cook"],
	["107_the_shop_is_shut", &"village", Vector2i(8, 25), Vector2.UP, 0, "shut"],
	["108_monsters_at_night", &"south_field", Vector2i(12, 12), Vector2.LEFT, 0, "time:22:00"],
	["109_lit_windows", &"village", Vector2i(12, 16), Vector2.UP, 0, "time:21:30"],
	["110_the_plot", &"homestead", Vector2i(25, 16), Vector2.DOWN, 0, ""],
	["111_soil_tilled_and_watered", &"homestead", Vector2i(24, 19), Vector2.RIGHT, 0, "farm"],
	["112_the_hoe_at_work", &"homestead", Vector2i(24, 18), Vector2.RIGHT, 0, "hoe"],
	["113_the_tools_at_home", &"home", Vector2i(6, 6), Vector2.DOWN, 0, ""],
	["114_tools_on_the_item_bar", &"homestead", Vector2i(25, 16), Vector2.DOWN, 0, "tools_bar"],
	["115_filling_the_can_at_the_well", &"village", Vector2i(17, 19), Vector2.RIGHT, 0, "fill"],
	["116_crops_growing_and_ripe", &"homestead", Vector2i(25, 16), Vector2.DOWN, 0, "crops"],
	["117_a_ripe_turnip_to_pick", &"homestead", Vector2i(22, 19), Vector2.UP, 0, "crops"],
	["118_planting_a_seed", &"homestead", Vector2i(27, 19), Vector2.UP, 0, "plant"],
	["119_seeds_on_the_item_bar", &"homestead", Vector2i(25, 16), Vector2.DOWN, 0, "seeds_bar"],
	["120_tildas_list_to_buy_from", &"shop", Vector2i(5, 4), Vector2.UP, 0, "shop_buy"],
	["121_selling_the_harvest", &"shop", Vector2i(5, 4), Vector2.UP, 0, "shop_sell"],
	["122_meals_at_the_hearth", &"home", Vector2i(5, 2), Vector2.UP, 0, "meals"],
	["123_the_story_in_the_quest_log", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "story_log"],
	["124_bram_welcomes_a_newcomer", &"elder_house", Vector2i(5, 4), Vector2.UP, 0, "talk"],
	["125_the_keeps_gate_is_chained", &"old_wood", Vector2i(19, 4), Vector2.UP, 0, "try"],
	["126_the_gate_unchained", &"old_wood", Vector2i(19, 5), Vector2.UP, 0, "flag:keep_gate_open"],
	["127_the_day_the_warden_fell", &"village", Vector2i(23, 7), Vector2.UP, 0, "flag:keep_warden_beaten"],
	["128_a_game_begins", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "begin"],
	["129_a_skill_rises", &"homestead", Vector2i(24, 18), Vector2.RIGHT, 0, "skill_up"],
	["130_skills_in_the_pause_menu", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "skills_pause"],
	["131_a_good_cooks_dishes", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "cook_menu"],
	["132_something_to_give", &"village", Vector2i(27, 25), Vector2.UP, 0, "gift_talk"],
	["133_the_gift_list", &"village", Vector2i(27, 25), Vector2.UP, 0, "gift_list"],
	["134_a_gift_pip_likes", &"village", Vector2i(27, 25), Vector2.UP, 0, "gift_given"],
	["135_the_friends_page", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "friends_page"],
	["136_pip_asks_a_favour", &"village", Vector2i(27, 25), Vector2.UP, 0, "friend:pip:8"],
	["137_wenna_teaches_a_recipe", &"weaver_house", Vector2i(7, 4), Vector2.UP, 0, "friend:wenna:8"],
	["138_a_present_from_tilda", &"shop", Vector2i(5, 4), Vector2.UP, 0, "friend:tilda:16"],
	["139_eight_quests_in_the_log", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "long_log"],
	["140_the_dishes_that_are_taught", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "new_dishes"],
	# Willowmere (2026-11-17): the marsh by day, and after dark with the Bogwisps over its pools.
	["141_willowmere_by_day", &"willowmere", Vector2i(21, 14), Vector2.DOWN, 0, "time:12:00"],
	["142_willowmere_by_night", &"willowmere", Vector2i(21, 14), Vector2.DOWN, 0, "time:22:00"],
	# The Old Quarry (2026-11-17): its mouth in the North Fields, its hall, a floor of each band,
	# and the dark floors with no light and with the Lantern.
	["143_quarry_mouth", &"north_fields", Vector2i(35, 6), Vector2.RIGHT, 0, ""],
	["144_quarry_hall", &"quarry", Vector2i(4, 4), Vector2.DOWN, 0, ""],
	["145_quarry_floor_1", &"quarry_1", Vector2i(9, 2), Vector2.DOWN, 0, ""],
	["146_quarry_floor_5", &"quarry_5", Vector2i(2, 5), Vector2.RIGHT, 0, ""],
	["147_quarry_floor_8_dark", &"quarry_8", Vector2i(11, 2), Vector2.DOWN, 0, ""],
	["148_quarry_floor_8_lantern", &"quarry_8", Vector2i(11, 2), Vector2.DOWN, 0, "lantern"],
	["149_quarry_floor_9_heart", &"quarry_9", Vector2i(16, 2), Vector2.DOWN, 0, "lantern"],
	# Crafting (2026-11-17): the workbench's list in the bare home; the home with all four
	# furnishings and the furnace burning; the chest's two lists; the plot the morning after two
	# sprinklers were set; the cold furnace's list; and fallen wood in the Old Wood. (The home
	# is the farmhouse since the Homestead: shot 151 keeps the name it had.)
	["150_the_workbench_list", &"home", Vector2i(8, 3), Vector2.RIGHT, 0, "workbench"],
	["151_the_cottage_furnished", &"home", Vector2i(5, 5), Vector2.UP, 0, "furnished"],
	["152_the_chest_two_lists", &"home", Vector2i(2, 3), Vector2.UP, 0, "chest"],
	["153_sprinklers_on_the_plot", &"homestead", Vector2i(25, 16), Vector2.DOWN, 0, "sprinkler"],
	["154_the_furnace_asks", &"home", Vector2i(6, 3), Vector2.UP, 0, "furnace_talk"],
	["155_fallen_wood", &"old_wood", Vector2i(24, 8), Vector2.DOWN, 0, ""],
	# The balance pass (mining and crafting, phase 3): what Tilda buys, and the two favours
	# asked at three marks.
	["156_tilda_buys_ore_and_bars", &"shop", Vector2i(5, 4), Vector2.UP, 0, "shop_ore"],
	["157_wenna_asks_for_coal", &"weaver_house", Vector2i(7, 4), Vector2.UP, 0, "favour:wenna:12"],
	["158_edda_asks_for_iron", &"north_fields", Vector2i(25, 22), Vector2.UP, 0, "favour:shepherd_edda:12"],
	# The Homestead (2026-11-18), phase 1: the farm as he comes in by the road; the farmhouse from
	# its yard; the old cottage's door tried; the can filled at the pond; the plain pickaxe at a
	# boulder; the overgrown land west of the house; the farm at night; weeds cut on the field;
	# and the field with its clear corner. (Shots 110 to 119, 129 and 153, which stood at the
	# village's plot, stand at the field's clear corner; 96 and 115 are still in the village:
	# the locked cottage with the lane's west end, and the well.)
	["159_arriving_on_the_farm", &"homestead", Vector2i(37, 14), Vector2.LEFT, 0, ""],
	["160_the_farmhouse_and_its_yard", &"homestead", Vector2i(28, 13), Vector2.UP, 0, ""],
	["161_the_old_cottage_is_locked", &"village", Vector2i(8, 15), Vector2.UP, 0, "try"],
	["162_filling_the_can_at_the_pond", &"homestead", Vector2i(3, 22), Vector2.RIGHT, 0, "fill"],
	["163_a_boulder_wants_a_better_pickaxe", &"homestead", Vector2i(13, 7), Vector2.RIGHT, 0, "boulder"],
	["164_the_overgrown_land", &"homestead", Vector2i(12, 15), Vector2.UP, 0, ""],
	["165_the_farm_at_night", &"homestead", Vector2i(28, 13), Vector2.DOWN, 0, "time:22:00"],
	["166_cutting_weeds_on_the_field", &"homestead", Vector2i(27, 18), Vector2.RIGHT, 0, "swing"],
	["167_the_field_and_its_clear_corner", &"homestead", Vector2i(28, 16), Vector2.DOWN, 0, ""],
	# The Homestead, phase 2 (2026-11-19): build mode with a green ghost and the build bar; a
	# red ghost on the road, with its words; a yard fenced, gated and paved, the hero before
	# its fence; the hero walking through its gate; the yard after dark, its lamp post lit;
	# saplings at each age, and the hero behind a grown oak; the hand moving the yard's bench;
	# the workbench's "Place" tab; and what Tilda sells for the land.
	["168_build_mode_a_green_ghost", &"homestead", Vector2i(30, 13), Vector2.RIGHT, 0, "build:33,12:1"],
	["169_a_red_ghost_on_the_road", &"homestead", Vector2i(30, 13), Vector2.RIGHT, 0, "build:32,14:1"],
	["170_a_fenced_yard_with_paths", &"homestead", Vector2i(33, 14), Vector2.UP, 0, "yard"],
	["171_through_the_gate", &"homestead", Vector2i(34, 13), Vector2.DOWN, 0, "yard"],
	["172_a_lamp_post_at_night", &"homestead", Vector2i(37, 13), Vector2.LEFT, 0, "yard_night"],
	["173_saplings_and_a_grown_tree", &"homestead", Vector2i(34, 12), Vector2.DOWN, 0, "saplings"],
	["174_the_hand_moves_a_bench", &"homestead", Vector2i(37, 13), Vector2.LEFT, 0, "yard_hand"],
	["175_the_workbench_place_tab", &"home", Vector2i(8, 3), Vector2.RIGHT, 0, "place_tab"],
	["176_tilda_sells_for_the_land", &"shop", Vector2i(5, 4), Vector2.UP, 0, "shop_land"],
	# The Homestead, phase 3: buildings.
	["177_the_workbench_build_tab", &"home", Vector2i(8, 3), Vector2.RIGHT, 0, "b:tab"],
	["178_a_kits_ghost_green", &"homestead", Vector2i(30, 13), Vector2.RIGHT, 0, "b:ghost:35,12"],
	["179_a_kits_ghost_red_on_the_road", &"homestead", Vector2i(30, 13), Vector2.RIGHT, 0, "b:ghost:34,15"],
	["180_a_building_site", &"homestead", Vector2i(30, 13), Vector2.RIGHT, 0, "b:site"],
	["181_the_farm_with_every_building", &"homestead", Vector2i(28, 13), Vector2.DOWN, 0, "b:farm"],
	["182_before_the_coops_door", &"homestead", Vector2i(5, 15), Vector2.DOWN, 0, "b:farm"],
	["183_the_well_fills_the_can", &"homestead", Vector2i(21, 13), Vector2.UP, 0, "b:fill"],
	["184_the_silo_takes_hay", &"homestead", Vector2i(34, 12), Vector2.UP, 0, "b:hay"],
	["185_inside_the_coop", &"coop", Vector2i(5, 6), Vector2.UP, 0, "b:room"],
	["186_inside_the_barn", &"barn", Vector2i(5, 6), Vector2.UP, 0, "b:room"],
	["187_inside_the_shed", &"shed", Vector2i(5, 6), Vector2.UP, 0, "b:room"],
	["188_the_shed_furnished", &"shed", Vector2i(5, 5), Vector2.UP, 0, "b:shed"],
	["189_the_big_coop_and_the_big_barn", &"homestead", Vector2i(28, 13), Vector2.DOWN, 0, "b:big"],
	["190_the_shed_moved_and_its_door", &"homestead", Vector2i(15, 18), Vector2.DOWN, 0, "b:moved"],
	["191_a_demolition_and_its_refund", &"homestead", Vector2i(30, 13), Vector2.RIGHT, 0, "b:demolish"],
	# The Homestead's animals (phase 4).
	["192_odas_list", &"village", Vector2i(15, 32), Vector2.UP, 0, "a:oda"],
	["193_hens_in_their_pasture", &"homestead", Vector2i(16, 15), Vector2.UP, 0, "a:farm"],
	["194_sheep_and_cows_in_theirs", &"homestead", Vector2i(12, 16), Vector2.LEFT, 0, "a:farm"],
	["195_inside_the_coop_at_night", &"coop", Vector2i(5, 6), Vector2.UP, 0, "a:night"],
	["196_inside_the_barn_at_night", &"barn", Vector2i(5, 6), Vector2.UP, 0, "a:night"],
	["197_a_sheep_with_wool_to_give", &"homestead", Vector2i(6, 13), Vector2.RIGHT, 0, "a:sheep"],
	["198_the_silo_takes_hay_for_the_herd", &"homestead", Vector2i(35, 11), Vector2.RIGHT, 0, "a:silo"],
	["199_the_hearth_and_the_three_dishes", &"home", Vector2i(5, 2), Vector2.UP, 0, "a:hearth"],
	["200_the_three_dishes", &"home", Vector2i(5, 5), Vector2.UP, 0, "a:dishes"],
	["201_tildas_list_of_what_she_buys", &"shop", Vector2i(5, 4), Vector2.UP, 0, "a:tilda"],
	["202_the_wool_blanket_on_the_bed", &"home", Vector2i(2, 3), Vector2.LEFT, 0, "a:blanket"],
	["203_cloth_at_the_workbench", &"home", Vector2i(8, 3), Vector2.RIGHT, 0, "a:weave"],
	# The Homestead's two favours (phase 5).
	["204_tilda_asks_for_six_eggs", &"shop", Vector2i(5, 4), Vector2.UP, 0, "f:ask:tilda"],
	["205_tilda_has_her_eggs", &"shop", Vector2i(5, 4), Vector2.UP, 0, "f:done:tilda"],
	["206_oda_asks_for_a_coop", &"village", Vector2i(15, 32), Vector2.UP, 0, "f:ask:farmer_oda"],
	["207_oda_hears_the_coop_stands", &"village", Vector2i(15, 32), Vector2.UP, 0, "f:done:farmer_oda"],
	# The tool polish, step 4: the buildings' windows lit at night, and a site's string.
	["208_the_farm_at_night_its_windows_lit", &"homestead", Vector2i(16, 13), Vector2.DOWN, 0, "b:night"],
	# Warmer colours and busier ground, step 3: a stone lying among the ground's details, and the ghost.
	["209_a_stone_and_the_ghost_on_detailed_grass", &"homestead", Vector2i(30, 15), Vector2.DOWN, 0, "yard_detail"],
	# Icons, an axe and the item bar, step I2: the Tab menu's two lists, Food and Pack.
	["210_the_tab_menu_with_a_few_things", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "pack:few:food:0"],
	["211_the_pack_with_a_few_things", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "pack:few:pack:0"],
	["212_the_pack_full_scrolled", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "pack:full:pack:9"],
	["213_tab_with_no_food", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "pack:no_food:pack:0"],
	# Icons, an axe and the item bar, step A2: the axe in play, struck at the blow in three
	# facings; the workbench's "Make" tab with the two better axes; the bar with the axe in hand.
	["214_chopping_a_stump_to_the_side", &"homestead", Vector2i(20, 12), Vector2.LEFT, 0, "chop"],
	["215_chopping_a_stump_facing_down", &"north_fields", Vector2i(3, 16), Vector2.DOWN, 0, "chop"],
	["216_chopping_a_stump_facing_up", &"north_fields", Vector2i(31, 25), Vector2.UP, 0, "chop"],
	["217_the_make_tab_with_the_axes", &"home", Vector2i(8, 3), Vector2.RIGHT, 0, "axe_make"],
	["218_the_bar_with_the_axe_in_hand", &"homestead", Vector2i(30, 13), Vector2.DOWN, 0, "axe_bar"],
	["219_the_bar_after_the_last_seed", &"homestead", Vector2i(30, 13), Vector2.DOWN, 0, "bar_seed_gone"],
	["220_the_bar_with_the_seeds_back", &"homestead", Vector2i(30, 13), Vector2.DOWN, 0, "bar_seed_back"],
	["221_the_bar_with_a_copper_hoe", &"homestead", Vector2i(30, 13), Vector2.DOWN, 0, "bar_copper_hoe"],
	# Icons, an axe and the item bar, step B2: the pause menu's "Item bar", its screen with the
	# axe lifted over the hoe's slot, and the bar after the two swapped.
	["222_the_pause_menu_with_item_bar", &"homestead", Vector2i(30, 13), Vector2.DOWN, 0, "bar_pause"],
	["223_the_item_bar_screen_with_the_axe_lifted", &"homestead", Vector2i(30, 13), Vector2.DOWN, 0, "bar_lifted"],
	["224_the_bar_after_the_axe_and_hoe_swapped", &"homestead", Vector2i(30, 13), Vector2.DOWN, 0, "bar_swapped"],
	# The polish plan's step D: the hero in the keep's doorway, the bottom row of its first room,
	# under the item bar, which has grown faint over him.
	["225_the_item_bar_faint_over_the_hero", &"keep", Vector2i(22, 43), Vector2.UP, 0, "bar"],
	# The quarry charger plan's step 1: a Cragboar (its stand-in, drawn in code) on floor 5's
	# long middle row, as CHARGER_FILMS sets it up: "charger:<film>:<seconds>" is that film's
	# moment. Winding up (the "!"), rushing, dazed against a rock, dazed on the raised shield.
	["226_a_cragboar_winding_up", &"quarry_5", Vector2i(12, 6), Vector2.RIGHT, 0, "charger:windup:0.35"],
	["227_a_cragboar_rushing", &"quarry_5", Vector2i(12, 6), Vector2.RIGHT, 0, "charger:windup:0.86"],
	["228_a_cragboar_dazed_against_a_rock", &"quarry_5", Vector2i(7, 6), Vector2.RIGHT, 0, "charger:wall:1.4"],
	["229_a_cragboar_dazed_on_the_shield", &"quarry_5", Vector2i(12, 6), Vector2.RIGHT, 0, "charger:shield:1.3"],
	# The lava cavern plan's step 1: floor 9 with the day's ladder down showing (in sight from the
	# start since 2026-12-03; the Lantern in his hand: "ladder_nine"), the Ember Hollow on floor 10 from its ladder and from its middle, and the
	# lift in the hall offering floor 10 once it has been reached ("lift_ten").
	["230_floor_9_with_its_ladder_down", &"quarry_9", Vector2i(6, 8), Vector2.RIGHT, 0, "ladder_nine"],
	["231_the_ember_hollow_from_its_ladder", &"quarry_10", Vector2i(8, 1), Vector2.DOWN, 0, ""],
	["232_the_ember_hollow_by_its_lava", &"quarry_10", Vector2i(10, 6), Vector2.LEFT, 0, ""],
	["233_the_lift_offers_floor_10", &"quarry", Vector2i(10, 3), Vector2.UP, 0, "lift_ten"],
	# The lava cavern plan's step 2: the Iron Pickaxe at a rock of Ember Ore (the hero moved
	# beside today's first one: "ember_pick"), the Copper Pickaxe told it wants a better one
	# ("ember_weak"), the furnace offering the Ember Bar, the "Make" tab ending with the three
	# Ember tools, Tilda buying the ore and the bar, and the Ember Hoe and Can at work.
	["234_the_iron_pickaxe_at_ember_ore", &"quarry_10", Vector2i(8, 1), Vector2.DOWN, 0, "ember_pick"],
	["235_a_lesser_pickaxe_at_ember_ore", &"quarry_10", Vector2i(8, 1), Vector2.DOWN, 0, "ember_weak"],
	["236_the_furnace_offers_the_ember_bar", &"home", Vector2i(6, 3), Vector2.UP, 0, "ember_furnace"],
	["237_the_make_tab_with_the_ember_tools", &"home", Vector2i(8, 3), Vector2.RIGHT, 0, "ember_make"],
	["238_tilda_buys_ember_ore_and_bars", &"shop", Vector2i(5, 4), Vector2.UP, 0, "ember_sell"],
	["239_the_ember_hoe_at_work", &"homestead", Vector2i(24, 18), Vector2.RIGHT, 0, "ember_till"],
	["240_the_ember_can_at_work", &"homestead", Vector2i(24, 18), Vector2.RIGHT, 0, "ember_pour"],
	# The drop-and-double plan: the Pack list asking to drop the turnips ("Yes" lit), and the
	# turnips lying where he stood, the hero a step above them so they show.
	["241_the_pack_asks_to_drop_the_turnips", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "drop:ask"],
	["242_the_turnips_lying_at_his_feet", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "drop:down"],
	# The ladder in sight (2026-12-03): a floor just arrived on, where the ladder and the lift
	# set him down, its ladder down already there with no rock over it.
	["243_floor_2_just_arrived_its_ladder_in_sight", &"quarry_2", Vector2i(7, 1), Vector2.DOWN, 0, ""],
	["244_floor_5_just_arrived_its_ladder_in_sight", &"quarry_5", Vector2i(1, 4), Vector2.RIGHT, 0, ""],
	# The game is called Tabbyhollow (2026-12-04): the title screen with its new name, on the
	# capture's own empty slot, so the player's save is not read.
	["245_the_title_named_tabbyhollow", &"title", Vector2i.ZERO, Vector2.DOWN, 0, "fresh"],
	# The hero's backpack (2026-12-04, docs/progress/hero-backpack-plan.md): him standing in the
	# square at noon, from the front, from behind and from the side, at the game's own size.
	["246_the_hero_from_the_front", &"village", Vector2i(23, 20), Vector2.DOWN, 0, ""],
	["247_the_hero_from_behind", &"village", Vector2i(23, 20), Vector2.UP, 0, ""],
	["248_the_hero_from_the_side", &"village", Vector2i(23, 20), Vector2.LEFT, 0, ""],
	# Easier to read (the UI plan's step 1, 2026-12-04): the news at the top on its band over the
	# roofs, and a message line on its own ("band_news"); the prompt on its band and the name of
	# what was just put in hand beside the bar ("crops_hand": the carrot seeds chosen); build
	# mode's words on a band, under its three-line hint in a box that fits them; and the
	# workbench's needs with the line he is short of in red. The two-line hint shows in each.
	["249_the_news_on_a_band", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "band_news"],
	["250_the_prompt_and_the_name_in_hand", &"homestead", Vector2i(22, 19), Vector2.UP, 0, "crops_hand"],
	["251_build_modes_words_on_a_band", &"homestead", Vector2i(30, 13), Vector2.RIGHT, 0, "build:33,12:1"],
	["252_the_workbench_marks_what_is_short", &"home", Vector2i(8, 3), Vector2.RIGHT, 0, "workbench"],
	# Quest tracking (the UI plan's step 2, 2026-12-04): the quest on the screen under the corner
	# box at three points of the main quest (the hoe taken, one of three ticked; on the farm with a
	# seed to plant; the keep's two things to do), the quest log with a quest chosen for the screen
	# (its pennant) and a finished one greyed ("tracked_log"), and the chosen quest on the screen.
	["253_the_tracker_the_hoe_taken", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "flag:took_hoe"],
	["254_the_tracker_on_the_farm", &"homestead", Vector2i(22, 19), Vector2.UP, 0, "stage:plant"],
	["255_the_tracker_the_keep", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "stage:keep"],
	["256_the_quest_log_a_quest_tracked", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "tracked_log"],
	["257_the_tracker_a_quest_chosen", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "tracked"],
	# How to play (the UI plan's step 3, 2026-12-06): the pause menu's eight lines with "How to
	# play" highlighted ("help_pause"), and the page on three of its topics ("help:<id>"): the
	# keys, the farm, and friends at the foot of the list, scrolled.
	["258_the_pause_menu_how_to_play", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help_pause"],
	["259_how_to_play_controls", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help:controls"],
	["260_how_to_play_farming", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help:farming"],
	["261_how_to_play_friends_scrolled", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help:friends"],
	# Tips the first time (the UI plan's step 4, 2026-12-06): each of the ten tips in the box at the
	# bottom left, at its moment ("tip:<id>", set up by TIP_MOMENTS), with every other tip seen. Every
	# other shot is taken with every tip seen, so no tip covers it.
	["262_tip_your_steading_lies_west", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "tip:farm_lies_west"],
	["263_tip_in_the_farmhouse", &"home", Vector2i(5, 6), Vector2.UP, 0, "tip:in_the_farmhouse"],
	["264_tip_the_hoe", &"homestead", Vector2i(22, 16), Vector2.DOWN, 0, "tip:the_hoe"],
	["265_tip_seeds", &"homestead", Vector2i(22, 19), Vector2.UP, 0, "tip:seeds"],
	["266_tip_the_can", &"homestead", Vector2i(10, 22), Vector2.LEFT, 0, "tip:the_can"],
	["267_tip_the_sword", &"village", Vector2i(5, 30), Vector2.DOWN, 0, "tip:the_sword"],
	["268_tip_tired", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "tip:tired"],
	["269_tip_night", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "tip:night"],
	["270_tip_build_mode", &"homestead", Vector2i(30, 13), Vector2.RIGHT, 0, "tip:build_mode"],
	["271_tip_the_quarry", &"quarry", Vector2i(2, 4), Vector2.RIGHT, 0, "tip:the_quarry"],
	# The look over the screen (the shaders plan, 2026-12-13): the same places before and after
	# each step. Step 1, the vignette: the village at noon and at night, the farmhouse, a quarry
	# floor, the crypt (no look: it is left as it is), and the settings with "Screen effects".
	["272_screen_village_noon", &"village", Vector2i(23, 20), Vector2.DOWN, 0, ""],
	["273_screen_village_night", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "time:22:00"],
	["274_screen_the_farmhouse", &"home", Vector2i(5, 6), Vector2.UP, 0, "time:21:00"],
	["275_screen_quarry_floor_5", &"quarry_5", Vector2i(2, 5), Vector2.RIGHT, 0, ""],
	["276_screen_the_crypt", &"crypt", Vector2i(22, 30), Vector2.UP, 0, ""],
	["277_screen_settings", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "settings"],
	# Step 2, the grade (with 272 to 274): the village at dawn and at dusk, Willowmere at night.
	["278_screen_village_dawn", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "time:06:30"],
	["279_screen_village_dusk", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "time:18:30"],
	["280_screen_willowmere_night", &"willowmere", Vector2i(21, 14), Vector2.DOWN, 0, "time:22:00"],
	# Step 3, the glow (with 273, 274 and 280): a crystal in the keep, the Ember Hollow's lava, the
	# crypt's first torches, and floor 8's Bogwisps by the Lantern (their light never blooms).
	["281_screen_a_crystal_in_the_keep", &"keep", Vector2i(35, 26), Vector2.DOWN, 0, ""],
	["282_screen_the_ember_hollow", &"quarry_10", Vector2i(10, 6), Vector2.LEFT, 0, ""],
	["283_screen_the_crypt_by_its_torches", &"crypt", Vector2i(22, 38), Vector2.UP, 0, ""],
	["284_screen_wisps_by_the_lantern", &"quarry_8", Vector2i(8, 4), Vector2.LEFT, 0, "lantern"],
	# Thirst and scarcity (the wasteland pivot, N4; "n4:<what>", set up by _set_up_n4 and played by
	# _act_on_n4). The thirst bar under the energy bar, at the village's well with the flask; a
	# drink there; thirsty; the flask where it lies in the farmhouse; pond water for the flask;
	# boiling it at the hearth; the Tab menu's Food list with both waters.
	["285_the_thirst_bar_at_the_well", &"village", Vector2i(17, 19), Vector2.RIGHT, 0, "n4:bar"],
	["286_a_drink_at_the_well", &"village", Vector2i(17, 19), Vector2.RIGHT, 0, "n4:well"],
	["287_thirsty", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "n4:thirsty"],
	["288_the_flask_in_the_farmhouse", &"home", Vector2i(4, 6), Vector2.DOWN, 0, "n4:flask"],
	["289_pond_water_for_the_flask", &"village", Vector2i(27, 27), Vector2.RIGHT, 0, "n4:pond"],
	["290_boiling_it_at_the_hearth", &"home", Vector2i(5, 2), Vector2.UP, 0, "n4:boil"],
	["291_water_in_the_food_list", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "n4:food"],
	# Searching: the old trunk in the locked cottage's yard, faced and then searched; its scrap
	# heap; a husk in the South Field; the fallen hut in Willowmere; the trunk in the ruin's cellar.
	["292_a_trunk_to_search", &"village", Vector2i(4, 13), Vector2.RIGHT, 0, "n4:prompt"],
	["293_the_trunk_searched", &"village", Vector2i(4, 13), Vector2.RIGHT, 0, "n4:search"],
	["294_the_scrap_heap_by_the_cottage", &"village", Vector2i(12, 11), Vector2.DOWN, 0, "n4:prompt"],
	["295_a_husk_in_the_south_field", &"south_field", Vector2i(18, 8), Vector2.LEFT, 0, "n4:prompt"],
	["296_the_fallen_hut_in_willowmere", &"willowmere", Vector2i(17, 13), Vector2.UP, 0, "n4:prompt"],
	["297_a_trunk_in_the_ruins_cellar", &"ruin_cellar", Vector2i(2, 23), Vector2.LEFT, 0, "n4:prompt"],
	# Lean shops: Tilda's list with what is left today, the bread sold out. The morning after a
	# day without food. The title with a save of the new game. The help page and the three tips.
	["298_tildas_shelves_sold_out", &"shop", Vector2i(5, 4), Vector2.UP, 0, "n4:sold_out"],
	["299_a_morning_after_no_food", &"home", Vector2i(2, 3), Vector2.LEFT, 0, "n4:hungry"],
	["300_the_title_with_a_new_save", &"title", Vector2i.ZERO, Vector2.DOWN, 0, "saved"],
	["301_help_water_food_and_searching", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help:water"],
	["302_tip_the_flask", &"home", Vector2i(4, 6), Vector2.DOWN, 0, "tip:the_flask"],
	["303_tip_thirsty", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "tip:thirsty"],
	["304_tip_searching", &"village", Vector2i(6, 15), Vector2.UP, 0, "tip:searching"],
	# The wasteland pivot's N5: the eight people re-dressed, the seven monsters redrawn under their
	# new names, the three countryside maps by night with the night's own monsters, and the lamp
	# posts dead outside the holdout.
	["305_bram_in_the_holdouts_clothes", &"elder_house", Vector2i(6, 5), Vector2.UP, 0, ""],
	["306_tilda_at_her_counter", &"shop", Vector2i(7, 4), Vector2.LEFT, 0, ""],
	["307_wenna_at_her_loom", &"weaver_house", Vector2i(5, 4), Vector2.RIGHT, 0, ""],
	["308_pip_in_the_village", &"village", Vector2i(29, 25), Vector2.LEFT, 0, ""],
	["309_guard_rolf_on_the_north_rise", &"village", Vector2i(35, 6), Vector2.UP, 0, ""],
	["310_farmer_oda_by_the_stall", &"village", Vector2i(15, 32), Vector2.UP, 0, ""],
	["311_shepherd_edda_in_the_fields", &"north_fields", Vector2i(25, 22), Vector2.UP, 0, ""],
	["312_old_henrik_on_the_boards", &"willowmere", Vector2i(18, 14), Vector2.UP, 0, ""],
	["313_tampers_in_the_south_field", &"south_field", Vector2i(15, 12), Vector2.LEFT, 0, ""],
	["314_lampmoths_by_the_ruin", &"south_field", Vector2i(24, 22), Vector2.RIGHT, 0, ""],
	["315_a_breaker_on_the_plateau", &"south_field", Vector2i(31, 13), Vector2.UP, 0, ""],
	["316_straylights_by_the_lantern", &"quarry_8", Vector2i(8, 4), Vector2.LEFT, 0, "lantern"],
	["317_a_ram_engine_winding_up", &"quarry_5", Vector2i(12, 6), Vector2.RIGHT, 0, "charger:windup:0.35"],
	["318_a_ram_engine_rushing", &"quarry_5", Vector2i(12, 6), Vector2.RIGHT, 0, "charger:windup:0.86"],
	["319_a_ram_engine_dazed_against_a_rock", &"quarry_5", Vector2i(7, 6), Vector2.RIGHT, 0, "charger:wall:1.4"],
	["320_the_iron_vigil_wakes", &"keep", Vector2i(22, 20), Vector2.UP, 0, ""],
	["321_the_iron_vigils_lamp_lit", &"keep", Vector2i(22, 20), Vector2.UP, 0, "gaze"],
	["322_the_crypt_pall_haunts", &"crypt", Vector2i(22, 19), Vector2.UP, 0, "haunt"],
	["323_the_crypt_pall_bound", &"crypt", Vector2i(22, 19), Vector2.UP, 0, "braziers"],
	["324_the_south_field_by_night", &"south_field", Vector2i(23, 13), Vector2.UP, 0, "time:22:00"],
	["325_the_north_fields_by_night", &"north_fields", Vector2i(20, 21), Vector2.LEFT, 0, "time:22:00"],
	["326_the_old_wood_by_night", &"old_wood", Vector2i(18, 12), Vector2.UP, 0, "time:22:00"],
	["327_a_dead_lamp_post_by_day", &"south_field", Vector2i(23, 10), Vector2.LEFT, 0, ""],
	["328_hearthvales_lamps_still_burn", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "time:22:00"],
	# The wasteland pivot's N6: zones, part one. The three countryside maps with dead scrub, thorn
	# and rubble standing on their zones, a scrap heap and old timber, the shovel in his hands,
	# dug earth, what a dug cell gave, two refusals, the workbench's line, the tip and the help
	# ("n6:<what>", set up by _set_up_n6 and played by _act_on_n6). The zone itself is never
	# shown on the screen: tools/zone_picture.gd tints it for the documents.
	["329_the_south_field_scrub_and_rubble", &"south_field", Vector2i(5, 15), Vector2.DOWN, 0, ""],
	["330_the_north_fields_heap_and_thorn", &"north_fields", Vector2i(27, 5), Vector2.UP, 0, ""],
	["331_the_old_wood_rubble_and_scrub", &"old_wood", Vector2i(20, 18), Vector2.UP, 0, ""],
	["332_a_scrap_heap_and_old_timber", &"south_field", Vector2i(18, 25), Vector2.RIGHT, 0, ""],
	["333_the_shovel_in_his_hands", &"south_field", Vector2i(12, 8), Vector2.UP, 0, "n6:stroke"],
	["334_dug_earth_by_day", &"south_field", Vector2i(14, 8), Vector2.LEFT, 0, "n6:dug"],
	["335_what_a_dug_cell_gave", &"south_field", Vector2i(13, 7), Vector2.UP, 0, "n6:found"],
	["336_the_road_is_not_dug", &"south_field", Vector2i(17, 5), Vector2.RIGHT, 0, "n6:refuse"],
	["337_ground_kept_clear", &"south_field", Vector2i(16, 5), Vector2.RIGHT, 0, "n6:refuse"],
	["338_clear_this_first", &"south_field", Vector2i(10, 5), Vector2.RIGHT, 0, "n6:refuse"],
	["339_the_workbench_makes_a_shovel", &"home", Vector2i(9, 4), Vector2.UP, 0, "n6:craft"],
	["340_tip_the_shovel", &"south_field", Vector2i(6, 3), Vector2.DOWN, 0, "tip:the_shovel"],
	["341_help_your_land_and_the_shovel", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help:building"],
	["342_dug_earth_at_dusk", &"south_field", Vector2i(14, 8), Vector2.LEFT, 0, "n6:dusk"],
	# The wasteland pivot's N7: zones, part two. Build mode out in the wilds with a green ghost
	# and a red one and the reason in words, a walled camp with a door, the field chest open,
	# the watch fire by night and its boiling, a camp on dug earth, the Old Wood with all a map
	# holds and the words for it, a kit refused off his own land, the village still refused,
	# the workbench's "Place" tab, the tip, the help's line, and walled into one cell with the
	# hand on a wall ("n7:<what>", set up by _set_up_n7 and played by _act_on_n7).
	["343_build_mode_in_the_wilds_a_green_ghost", &"south_field", Vector2i(12, 7), Vector2.DOWN, 0, "n7:ghost"],
	["344_a_red_ghost_on_ground_kept_clear", &"south_field", Vector2i(12, 7), Vector2.DOWN, 0, "n7:red"],
	["345_a_walled_camp_with_a_door", &"south_field", Vector2i(12, 11), Vector2.UP, 0, "n7:camp"],
	["346_the_field_chest_open", &"south_field", Vector2i(11, 7), Vector2.UP, 0, "n7:chest"],
	["347_the_watch_fire_by_night", &"south_field", Vector2i(12, 7), Vector2.RIGHT, 0, "n7:night"],
	["348_the_fire_boils_ditch_water", &"south_field", Vector2i(12, 7), Vector2.RIGHT, 0, "n7:boil"],
	["349_a_camp_on_dug_earth", &"south_field", Vector2i(12, 11), Vector2.UP, 0, "n7:dug"],
	["350_all_a_map_holds_in_the_old_wood", &"old_wood", Vector2i(19, 7), Vector2.DOWN, 0, "n7:crowd"],
	["351_the_old_wood_holds_all_it_can", &"old_wood", Vector2i(19, 7), Vector2.DOWN, 0, "n7:limit"],
	["352_a_building_wants_his_own_land", &"south_field", Vector2i(12, 7), Vector2.DOWN, 0, "n7:kit"],
	["353_the_village_is_not_built_on", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "n7:village"],
	["354_the_workbench_place_tab_with_the_camp", &"home", Vector2i(9, 4), Vector2.UP, 0, "n7:bench"],
	["355_tip_the_camp", &"south_field", Vector2i(6, 3), Vector2.DOWN, 0, "tip:the_camp"],
	["356_help_building_in_the_wilds", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help:building"],
	["357_walled_in_the_hand_on_a_wall", &"south_field", Vector2i(12, 7), Vector2.DOWN, 0, "n7:walled"],
	["358_the_camp_at_dusk", &"south_field", Vector2i(12, 11), Vector2.UP, 0, "n7:dusk"],
	# The wasteland pivot's N8: the Ploughlands, one wide map east of the village. The way in
	# from both sides (the village's new road east and its sign, the road's end, the west gate
	# and its sign), the map's landmarks by day, the old road and the Great Plough by night, a
	# hulk searched, its zone dug and built on, and the words when it holds all it can
	# ("n8:<what>", set up by _set_up_n8 and played by _act_on_n8).
	["359_the_villages_road_east_and_its_sign", &"village", Vector2i(28, 32), Vector2.UP, 0, ""],
	["360_the_roads_end_in_the_village", &"village", Vector2i(45, 32), Vector2.RIGHT, 0, ""],
	["361_the_ploughlands_west_gate", &"ploughlands", Vector2i(2, 21), Vector2.RIGHT, 0, ""],
	["362_the_sign_at_the_gate", &"ploughlands", Vector2i(3, 21), Vector2.UP, 0, "n8:sign"],
	["363_the_lamp_line_on_the_old_road", &"ploughlands", Vector2i(12, 21), Vector2.RIGHT, 0, ""],
	["364_the_waystation", &"ploughlands", Vector2i(18, 18), Vector2.UP, 0, ""],
	["365_the_far_steading", &"ploughlands", Vector2i(8, 6), Vector2.UP, 0, ""],
	["366_the_cut", &"ploughlands", Vector2i(34, 5), Vector2.UP, 0, ""],
	["367_on_the_lookout", &"ploughlands", Vector2i(43, 12), Vector2.DOWN, 0, ""],
	["368_the_watch_line", &"ploughlands", Vector2i(75, 28), Vector2.RIGHT, 0, ""],
	["369_the_great_plough", &"ploughlands", Vector2i(66, 24), Vector2.UP, 0, ""],
	["370_searching_the_great_plough", &"ploughlands", Vector2i(62, 22), Vector2.RIGHT, 0, "n8:search"],
	["371_the_breaking_yard", &"ploughlands", Vector2i(40, 39), Vector2.UP, 0, ""],
	["372_the_dry_tower", &"ploughlands", Vector2i(69, 38), Vector2.UP, 0, ""],
	["373_the_sump", &"ploughlands", Vector2i(5, 35), Vector2.RIGHT, 0, ""],
	["374_the_old_road_by_night", &"ploughlands", Vector2i(33, 27), Vector2.RIGHT, 0, "time:22:00"],
	["375_the_great_plough_by_night", &"ploughlands", Vector2i(66, 24), Vector2.UP, 0, "time:22:00"],
	["376_digging_the_ploughlands", &"ploughlands", Vector2i(11, 26), Vector2.RIGHT, 0, "n8:dug"],
	["377_a_camp_on_the_ploughlands", &"ploughlands", Vector2i(8, 29), Vector2.UP, 0, "n8:camp"],
	["378_the_camp_by_night", &"ploughlands", Vector2i(8, 29), Vector2.UP, 0, "n8:night"],
	["379_build_mode_on_the_ploughlands", &"ploughlands", Vector2i(8, 26), Vector2.DOWN, 0, "n8:ghost"],
	["380_the_ploughlands_hold_all_they_can", &"ploughlands", Vector2i(3, 21), Vector2.DOWN, 0, "n8:limit"],
	# The wasteland pivot's N9: the scavenged weapons ("n9:<what>", set up by _set_up_n9 and
	# played by _act_on_n9). In the village's training yard: the Plough Blade and the Harrow
	# Pike struck at the dummy, the Spring Bow at full draw and its Shard Arrow in flight, the
	# item bar with a slot for each. At home: the workbench's four lines, with all each needs
	# and short of some. The Pack's list. In the Ploughlands: where each lies, and one taken.
	["381_the_plough_blade_struck_at_the_dummy", &"village", Vector2i(9, 29), Vector2.RIGHT, 0, "n9:plough"],
	["382_the_harrow_pike_struck_from_two_cells_off", &"village", Vector2i(8, 29), Vector2.RIGHT, 0, "n9:pike"],
	["383_the_spring_bow_at_full_draw", &"village", Vector2i(6, 29), Vector2.RIGHT, 0, "n9:bow"],
	["384_a_shard_arrow_in_flight", &"village", Vector2i(6, 29), Vector2.RIGHT, 0, "n9:arrow"],
	["385_the_item_bar_with_a_slot_for_each", &"village", Vector2i(7, 29), Vector2.DOWN, 0, "n9:bar"],
	["386_the_workbench_lists_the_four", &"home", Vector2i(8, 3), Vector2.RIGHT, 0, "n9:bench"],
	["387_the_workbench_short_of_wire_for_the_pike", &"home", Vector2i(8, 3), Vector2.RIGHT, 0, "n9:short"],
	["388_the_weapons_in_the_pack", &"village", Vector2i(7, 29), Vector2.DOWN, 0, "n9:pack"],
	["389_the_plough_blade_by_the_great_plough", &"ploughlands", Vector2i(61, 20), Vector2.RIGHT, 0, "n9:lie"],
	["390_the_harrow_pike_in_the_breaking_yard", &"ploughlands", Vector2i(41, 37), Vector2.RIGHT, 0, "n9:lie"],
	["391_the_spring_bow_and_its_arrows_on_the_lookout", &"ploughlands", Vector2i(41, 11), Vector2.UP, 0, "n9:lie"],
	["392_the_plough_blade_taken", &"ploughlands", Vector2i(62, 20), Vector2.DOWN, 0, "n9:take"],
	["393_the_pike_in_hand_on_the_ploughlands", &"ploughlands", Vector2i(41, 37), Vector2.RIGHT, 0, "n9:pike"],
	# The wasteland pivot's N10: settlements and the new story ("n10:<what>", set up by
	# _set_up_n10 and played by _act_on_n10). The main quest in the quest log and on the screen
	# at its first step and at three of the guide's; the gleaners in the waystation, the first
	# meeting, who they are, what two marks with each of them and with both open; Liftkeeper
	# Hod by his lift; Elder Bram's new words; Oda's eggs and where they go; a plaque in each
	# old work; the ending; the lamps on a road before and after it; eleven friends; the land's
	# new name; and the favours under their new names.
	["394_the_new_story_in_the_quest_log", &"home", Vector2i(5, 5), Vector2.DOWN, 0, "n10:log"],
	["395_the_first_step_on_the_screen", &"home", Vector2i(5, 5), Vector2.DOWN, 0, "n10:plain"],
	["396_the_guide_sends_him_to_the_well", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "n10:stage:water"],
	["397_the_guide_at_the_shovel_in_the_quest_log", &"south_field", Vector2i(12, 11), Vector2.DOWN, 0, "n10:log:dig"],
	["398_the_guide_sends_him_east", &"village", Vector2i(28, 32), Vector2.UP, 0, "n10:stage:road"],
	["399_the_gleaners_in_the_waystation", &"ploughlands", Vector2i(18, 19), Vector2.UP, 0, "n10:plain@road"],
	["400_meeting_gleaner_maud", &"ploughlands", Vector2i(17, 18), Vector2.UP, 0, "n10:meet@road"],
	["401_who_the_gleaners_are", &"ploughlands", Vector2i(17, 18), Vector2.UP, 0, "n10:who@bram"],
	["402_nell_tells_of_the_spring_bow", &"ploughlands", Vector2i(20, 18), Vector2.UP, 0, "n10:nell@bram"],
	["403_the_camps_trust", &"ploughlands", Vector2i(17, 18), Vector2.UP, 0, "n10:trust@bram"],
	["404_maud_takes_odas_eggs", &"ploughlands", Vector2i(17, 18), Vector2.UP, 0, "n10:basket@bram"],
	["405_liftkeeper_hod_by_the_lift", &"quarry", Vector2i(10, 4), Vector2.UP, 0, "n10:plain@keep"],
	["406_talking_to_hod", &"quarry", Vector2i(11, 4), Vector2.UP, 0, "n10:talk@keep"],
	["407_hod_tells_of_the_ram_engine", &"quarry", Vector2i(11, 4), Vector2.UP, 0, "n10:hod@keep"],
	["408_bram_speaks_of_the_lamp", &"elder_house", Vector2i(5, 4), Vector2.UP, 0, "n10:bram@bram"],
	["409_bram_asks_him_to_go", &"elder_house", Vector2i(5, 4), Vector2.UP, 0, "n10:engine@bram"],
	["410_oda_sends_eggs_to_the_waystation", &"village", Vector2i(15, 32), Vector2.UP, 0, "n10:eggs@search"],
	["411_the_chapel_plaque", &"village", Vector2i(21, 7), Vector2.UP, 0, "n10:talk@keep"],
	["412_the_watch_engines_round", &"keep", Vector2i(34, 17), Vector2.UP, 0, "n10:talk@keep"],
	["413_the_vigils_plaque", &"keep", Vector2i(20, 42), Vector2.UP, 0, "n10:talk@keep"],
	["414_the_narthex_inscription", &"crypt", Vector2i(24, 41), Vector2.DOWN, 0, "n10:lantern@crypt"],
	["415_the_wrights_epitaph", &"crypt", Vector2i(36, 6), Vector2.UP, 0, "n10:lantern@crypt"],
	["416_the_endings_last_words", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "n10:last@crypt"],
	["417_the_ending", &"ending", Vector2i.ZERO, Vector2.DOWN, 0, ""],
	["418_a_dead_lamp_on_the_north_road", &"north_fields", Vector2i(20, 24), Vector2.UP, 0, "n10:dark@crypt"],
	["419_the_same_lamp_after_the_ending", &"north_fields", Vector2i(20, 24), Vector2.UP, 0, "n10:lit@done"],
	["420_eleven_friends", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "n10:friends"],
	["421_your_steading", &"homestead", Vector2i(30, 13), Vector2.DOWN, 0, "n10:plain"],
	["422_the_favours_under_their_new_names", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "n10:favours"],
	# The wasteland pivot's N11: How to play page by page, and the four tips it added.
	["423_how_to_play_controls", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help:controls"],
	["424_how_to_play_first_days", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help:first_days"],
	["425_how_to_play_water", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help:water"],
	["426_how_to_play_your_day", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help:your_day"],
	["427_how_to_play_searching", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help:searching"],
	["428_how_to_play_building", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help:building"],
	["429_how_to_play_farming", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help:farming"],
	["430_how_to_play_carrying", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help:carrying"],
	["431_how_to_play_fighting", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help:fighting"],
	["432_how_to_play_friends", &"village", Vector2i(23, 20), Vector2.DOWN, 0, "help:friends"],
	["433_tip_wrong_way", &"willowmere", Vector2i(3, 14), Vector2.RIGHT, 0, "tip:wrong_way"],
	["434_tip_the_gleaners", &"ploughlands", Vector2i(4, 22), Vector2.RIGHT, 0, "tip:the_gleaners"],
	["435_tip_scrap_blade", &"ploughlands", Vector2i(18, 22), Vector2.DOWN, 0, "tip:scrap_blade"],
	["436_tip_the_spring_bow", &"ploughlands", Vector2i(18, 22), Vector2.DOWN, 0, "tip:the_spring_bow"],
	# ...and what the ten days settled: Tilda buys scrap, and a fall costs a tenth of his chits.
	["437_tilda_buys_scrap", &"shop", Vector2i(5, 4), Vector2.UP, 0, "n11:scrap"],
	["438_what_a_fall_costs", &"quarry", Vector2i(11, 6), Vector2.DOWN, 0, "n11:fell"],
	# The old city (step 1): Hearthvale's brick street by day and by night, the chapel and the road,
	# a flat's room, and the brick farmhouse among the farm's own buildings.
	["439_the_old_citys_street", &"village", Vector2i(16, 18), Vector2.DOWN, 0, ""],
	["440_the_street_at_night", &"village", Vector2i(16, 18), Vector2.DOWN, 0, "time:22:30"],
	["441_the_soot_dark_chapel_at_dusk", &"village", Vector2i(24, 9), Vector2.UP, 0, "time:19:15"],
	["442_a_flat_papered_and_tiled", &"weaver_house", Vector2i(5, 6), Vector2.UP, 0, ""],
	["443_the_farmhouse_and_the_farms_own_buildings", &"homestead", Vector2i(28, 13), Vector2.DOWN, 0, "b:farm"],
]
## What the hero of an "n9:" shot carries: the three scavenged weapons beside the old ones.
const N9_ARMS: Array = [[&"wooden_sword", 1], [&"bow", 1], [&"arrow", 12], [&"plough_blade", 1], [&"harrow_pike", 1],
	[&"spring_bow", 1], [&"shard_arrow", 24]]
## What the workbench's shots are made with: all the four lines need ("bench"), and too little
## wire and iron for the pike ("short").
const N9_STOCK: Dictionary = {
	"bench": [[&"scrap", 15], [&"wire", 7], [&"wood", 9], [&"iron_bar", 3], [&"glass", 2]],
	"short": [[&"scrap", 6], [&"wire", 1], [&"wood", 5], [&"glass", 3]],
}
## The camp of the "n8:" shots, on the Ploughlands' zone south of the old road by the west gate
## (columns 6 to 10, rows 24 to 27): clay walls north, west and south with a plank door in the
## south wall, plate walls east; inside a field chest and a watch fire, and a dirt path through
## the door.
const N8_CAMP: Array = [
	[&"clay_wall", [Vector2i(6, 24), Vector2i(7, 24), Vector2i(8, 24), Vector2i(9, 24), Vector2i(10, 24), Vector2i(6, 25), Vector2i(6, 26),
		Vector2i(6, 27), Vector2i(7, 27), Vector2i(9, 27)]],
	[&"plate_wall", [Vector2i(10, 25), Vector2i(10, 26), Vector2i(10, 27)]],
	[&"plank_door", [Vector2i(8, 27)]],
	[&"field_chest", [Vector2i(7, 25)]],
	[&"watch_fire", [Vector2i(9, 25)]],
	[&"dirt_path", [Vector2i(8, 26), Vector2i(8, 27), Vector2i(8, 28)]],
]
## The cells dug before the "n8:dug" shot's area loads.
const N8_DUG: Array[Vector2i] = [Vector2i(12, 25), Vector2i(13, 25), Vector2i(13, 26), Vector2i(12, 27)]
## The camp of the "n7:" shots, on the south field's zone (columns 10 to 14, rows 5 to 9):
## [item, the cells it is set down in]. Clay walls north, west and south with a plank door in
## the south wall, plate walls east; inside a field chest and a watch fire, and a dirt path
## through the door.
const N7_CAMP: Array = [
	[&"clay_wall", [Vector2i(10, 5), Vector2i(11, 5), Vector2i(12, 5), Vector2i(13, 5), Vector2i(14, 5), Vector2i(10, 6), Vector2i(10, 7),
		Vector2i(10, 8), Vector2i(10, 9), Vector2i(11, 9), Vector2i(13, 9)]],
	[&"plate_wall", [Vector2i(14, 6), Vector2i(14, 7), Vector2i(14, 8), Vector2i(14, 9)]],
	[&"plank_door", [Vector2i(12, 9)]],
	[&"field_chest", [Vector2i(11, 6)]],
	[&"watch_fire", [Vector2i(13, 7)]],
	[&"dirt_path", [Vector2i(12, 8), Vector2i(12, 9), Vector2i(12, 10)]],
]
## The same camp half built, for the ghost's shots: the south wall is still to do.
const N7_HALF: Array = [
	[&"clay_wall", [Vector2i(10, 5), Vector2i(11, 5), Vector2i(12, 5), Vector2i(13, 5), Vector2i(14, 5), Vector2i(10, 6), Vector2i(10, 7),
		Vector2i(10, 8), Vector2i(10, 9), Vector2i(11, 9)]],
	[&"plate_wall", [Vector2i(14, 6), Vector2i(14, 7), Vector2i(14, 8)]],
	[&"plank_door", [Vector2i(12, 9)]],
]
## What lies in the camp's chest for its shot.
const N7_CHEST: Array = [[&"scrap", 14], [&"clay", 22], [&"wood", 30], [&"stone", 18], [&"sweet_water", 4], [&"bread", 3], [&"wire", 5]]
## What fills a zone with things (the same helper the measure and the playtest use).
const CAMP_FILL: String = "res://tools/camp_fill.gd"
## The cells dug before the "n6:dug" shot's area loads: a patch in the south field's zone.
const N6_DUG: Array[Vector2i] = [
	Vector2i(10, 6), Vector2i(11, 6), Vector2i(12, 6), Vector2i(13, 6), Vector2i(15, 6), Vector2i(10, 7), Vector2i(11, 7),
	Vector2i(12, 7), Vector2i(13, 7), Vector2i(11, 8), Vector2i(12, 8), Vector2i(13, 8), Vector2i(12, 9), Vector2i(13, 10),
]
## What a tip's shot (262 to 271) sets up for its moment: the hour, his energy, what he carries
## before the area loads, and what he takes once it has (the first thing for the hand goes in it).
const TIP_MOMENTS: Dictionary = {
	"night": {"time": "20:30"},
	"tired": {"energy": 20.0},
	"build_mode": {"before": [[&"fence", 8], [&"lamp_post", 1]]},
	"the_hoe": {"after": [[&"hoe", 1]]},
	"seeds": {"after": [[&"turnip_seeds", 5]]},
	"the_can": {"after": [[&"watering_can", 1], [&"water", 4]]},
	"the_sword": {"after": [[&"wooden_sword", 1]]},
	# N4's three: the flask just taken (the farmhouse's own tip is seen by then), thirsty, and
	# within three cells of the old trunk in the cottage's yard.
	"the_flask": {"after": [[&"flask", 1]], "seen": [&"in_the_farmhouse"]},
	"thirsty": {"thirst": 28.0},
	"searching": {},
	"the_shovel": {"after": [[&"shovel", 1]]},
	"the_camp": {"before": [[&"clay_wall", 6], [&"watch_fire", 1]], "seen": [&"the_shovel"]},
	# N11's: on a road that isn't the steading's, on the Ploughlands before the camp is met, and
	# with a scavenged blade or the Spring Bow taken in hand.
	"wrong_way": {},
	"the_gleaners": {},
	"scrap_blade": {"after": [[&"plough_blade", 1]]},
	"the_spring_bow": {"after": [[&"spring_bow", 1], [&"shard_arrow", 6]]},
}
## What the Tab menu's shots carry (210 to 213): a few things, a full pack, and no food.
const PACK_STOCK: Dictionary = {
	"few": [[&"wooden_sword", 1], [&"coin", 35], [&"bread", 2], [&"wild_berries", 3], [&"stone", 6]],
	"full": [[&"wooden_sword", 1], [&"coin", 412], [&"bow", 1], [&"arrow", 20], [&"bomb", 5], [&"small_key", 1],
		[&"hoe", 1], [&"watering_can", 1], [&"water", 10], [&"pickaxe", 1], [&"turnip_seeds", 8], [&"bread", 3],
		[&"egg", 4], [&"stone", 40], [&"wood", 25], [&"copper_ore", 7], [&"copper_bar", 2], [&"coal", 5],
		[&"fibre", 12], [&"hay", 8], [&"weavers_shuttle", 1]],
	"drop": [[&"wooden_sword", 1], [&"coin", 35], [&"hoe", 1], [&"turnip", 23], [&"stone", 6]],
	"no_food": [[&"wooden_sword", 1], [&"coin", 35], [&"hoe", 1], [&"watering_can", 1], [&"water", 10], [&"stone", 6]],
}
## What a build shot carries: enough of each thing for a yard, in the order of the build bar.
const BUILD_STOCK: Array = [[&"fence", 30], [&"gate", 3], [&"dirt_path", 12], [&"stone_path", 20], [&"wood_path", 12],
	[&"wooden_flooring", 12], [&"stone_flooring", 12], [&"hedge", 8], [&"lamp_post", 2], [&"bench", 2],
	[&"flower_bed_red", 2], [&"flower_bed_yellow", 2], [&"flower_bed_blue", 2], [&"oak_sapling", 2], [&"cherry_sapling", 2]]
## The yard of the "yard" shots, east of the farmhouse: [item, the cells it is set down in].
## A hedge along the north of (32..36, 10..13) and a fence round the rest, with a gate in its
## west side and one in its south side; a wooden floor inside with a lamp post and a bench on
## it; a stone path through the south gate and a dirt path from the west gate to the door's
## path; and three flower beds below that.
const YARD: Array = [
	[&"hedge", [Vector2i(32, 10), Vector2i(33, 10), Vector2i(34, 10), Vector2i(35, 10), Vector2i(36, 10)]],
	[&"fence", [Vector2i(32, 11), Vector2i(36, 11), Vector2i(36, 12),
		Vector2i(32, 13), Vector2i(33, 13), Vector2i(35, 13), Vector2i(36, 13)]],
	[&"gate", [Vector2i(32, 12), Vector2i(34, 13)]],
	[&"wooden_flooring", [Vector2i(33, 11), Vector2i(34, 11), Vector2i(35, 11), Vector2i(33, 12), Vector2i(34, 12), Vector2i(35, 12)]],
	[&"stone_path", [Vector2i(34, 13)]],
	[&"dirt_path", [Vector2i(29, 12), Vector2i(30, 12), Vector2i(31, 12), Vector2i(32, 12)]],
	[&"lamp_post", [Vector2i(33, 11)]],
	[&"bench", [Vector2i(35, 11)]],
	[&"flower_bed_red", [Vector2i(29, 13)]],
	[&"flower_bed_yellow", [Vector2i(30, 13)]],
	[&"flower_bed_blue", [Vector2i(31, 13)]],
]
## The "saplings" shot: [item, cell, the mornings it has seen]. An oak at each of its three
## pictures and grown, and a cherry the same, with room to stand behind the grown oak.
const SAPLINGS: Array = [
	[&"oak_sapling", Vector2i(30, 13), 0], [&"oak_sapling", Vector2i(31, 13), 2], [&"oak_sapling", Vector2i(32, 13), 3],
	[&"oak_sapling", Vector2i(34, 13), 4],
	[&"cherry_sapling", Vector2i(30, 16), 0], [&"cherry_sapling", Vector2i(31, 16), 2], [&"cherry_sapling", Vector2i(32, 16), 4],
	[&"cherry_sapling", Vector2i(36, 13), 6],
]
## Where every building stands in the "b:" shots (its top-left corner), on ground cleared for
## them (BUILT_CLEARED): the Silo east of the farmhouse, the Coop, the Barn, the Shed and the
## Well on the land west of it.
const BUILT: Dictionary = {&"coop": Vector2i(3, 12), &"silo": Vector2i(34, 10), &"barn": Vector2i(8, 7),
	&"shed": Vector2i(16, 7), &"well": Vector2i(21, 11)}
const BUILT_CLEARED: Array = [Rect2i(29, 8, 9, 6), Rect2i(3, 6, 23, 8), Rect2i(3, 14, 17, 6)]
## The farm of the "a:" shots: where each building stands, the ground cleared for them, each
## pasture (its ground, and the gate in its fence), the herd in the order bought, and which of
## them has its product ready (the same farm as tools/playtest.gd -- animals).
const ANIMALS: Dictionary = {
	"standing": {&"coop": Vector2i(14, 7), &"barn": Vector2i(4, 7), &"silo": Vector2i(36, 10)},
	"cleared": [Rect2i(29, 8, 9, 6), Rect2i(2, 6, 18, 11), Rect2i(20, 16, 18, 1)],
	"pens": [[Rect2i(13, 10, 6, 4), Vector2i(16, 14)], [Rect2i(3, 11, 8, 5), Vector2i(7, 16)]],
	"herd": [&"chicken", &"chicken", &"chicken", &"chicken", &"sheep", &"sheep", &"cow", &"cow"],
	"ready": [0, 2, 4, 6],
}
## Where "b:moved" moves the Shed.
const SHED_MOVED: Vector2i = Vector2i(13, 15)
## The hour every shot is taken at unless it says another: noon, in minutes since midnight.
const NOON: float = 720.0
## The save slot the "finished" title uses, so the player's own save is left alone.
const CAPTURE_SLOT: int = 994


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if args.size() > 0 else "user://captures"
	DirAccess.make_dir_recursive_absolute(out_dir)
	var game_state: Node = root.get_node("GameState")
	if args.size() > 1 and args[1] == "film":
		await _film(out_dir, args.slice(2))
		quit()
		return
	for shot: Array in SHOTS:
		# Shot numbers after the folder take only those shots: -- <output_dir> 1 30 71
		if args.size() > 1 and not args.slice(1).has(str(shot[0]).get_slice("_", 0)):
			continue
		game_state.call(&"clear")
		game_state.call(&"new_game")
		# Every capture's mine rolls the same way, so the same shot shows the same rocks.
		(game_state.call(&"mine") as RefCounted).set(&"number", 1)
		game_state.call(&"damage", shot[4])
		var clock: RefCounted = game_state.call(&"day_clock")
		game_state.call(&"set_time", float(clock.call(&"in_day", str(shot[5]).trim_prefix("time:"))) if str(shot[5]).begins_with("time:") else NOON)
		if str(shot[5]).begins_with("flag:"):
			game_state.call(&"set_flag", StringName(str(shot[5]).trim_prefix("flag:")), true)
		if shot[5] == "lights":
			game_state.call(&"set_flag", &"planted_first_crop", true)
		if str(shot[5]).begins_with("stage:"):
			# The main quest at a stage of its own (the tracker's shots).
			game_state.call(&"set_quest_stage", &"a_place_of_your_own", StringName(str(shot[5]).trim_prefix("stage:")))
		# The main quest begins by itself: here, where there is no HUD yet to announce it.
		if shot[5] != "begin":
			root.get_node("Quests").call(&"refresh")
		# Tips (the UI plan's step 4): every tip seen, but in a tip's own shot, which sets up its
		# moment.
		var tips_seen: Array = game_state.get(&"tips_seen")
		tips_seen.assign(root.get_node("DataRegistry").call(&"ids", &"tips"))
		var tip_id: String = str(shot[5]).trim_prefix("tip:") if str(shot[5]).begins_with("tip:") else ""
		if tip_id != "":
			tips_seen.erase(StringName(tip_id))
			var moment: Dictionary = TIP_MOMENTS.get(tip_id, {})
			if moment.has("time"):
				game_state.call(&"set_time", float(clock.call(&"in_day", str(moment["time"]))))
			if moment.has("energy"):
				game_state.call(&"set_energy", float(moment["energy"]))
			if moment.has("thirst"):
				game_state.call(&"set_thirst", float(moment["thirst"]))
			for other: StringName in moment.get("seen", []):
				tips_seen.append(other)
			for item: Array in moment.get("before", []):
				game_state.call(&"add_item", item[0], item[1])
		if shot[5] == "sunk":
			game_state.call(&"set_flag", &"dungeon/crypt/block/trench", "37,36")
		if shot[5] in ["lantern", "haunt", "braziers", "lantern_talk", "ladder_nine"]:
			game_state.call(&"add_item", &"lantern", 1)
		if shot[5] == "tale":
			game_state.call(&"set_flag", &"keep_warden_beaten", true)
		if shot[5] in ["furnished", "chest", "furnace_talk"]:
			# Everything the workbench makes for the home, each in its own place.
			for furnishing: String in ["furnace", "chest", "rug", "lamp"]:
				game_state.call(&"set_flag", StringName("home/%s" % furnishing), true)
		if shot[5] == "furnished":
			game_state.call(&"light_furnace", &"copper_bar", 3)
		if shot[1] == &"ending":
			# A game of seven days: thirty-one crops picked, three friends made.
			for day: int in 6:
				game_state.call(&"start_next_day")
			game_state.call(&"add_tally", &"crops_picked", 31)
			for friend: Array in [[&"pip", 14], [&"wenna", 20], [&"elder_bram", 12], [&"tilda", 7]]:
				game_state.call(&"add_friendship", friend[0], friend[1])
			game_state.call(&"add_play_time", 4031.0)
			game_state.call(&"add_heart_container")
			game_state.call(&"add_heart_container")
			for quest: StringName in [&"lost_shuttle", &"slime_bounty"]:
				game_state.call(&"set_flag", StringName("quest/%s/complete" % quest), true)
			var ending: Node = (load("res://ui/ending_screen.tscn") as PackedScene).instantiate()
			root.add_child(ending)
			await _frames(30)
			_save(out_dir, shot[0])
			ending.queue_free()
			await _frames(2)
			continue
		if str(shot[5]).begins_with("charger:"):
			var parts: PackedStringArray = str(shot[5]).split(":")
			var set_up: Array = await _charger_scene(game_state, parts[1])
			await _charger_play(parts[1], set_up, float(parts[2]), func() -> void: pass)
			_save(out_dir, shot[0])
			(set_up[0] as Node).queue_free()
			await _frames(3)
			continue
		if shot[5] == "lift_ten":
			for stop: int in [4, 7, 10]:
				game_state.call(&"set_flag", StringName("quarry/lift/%d" % stop), true)
		if shot[1] == &"title":
			var saves: Node = root.get_node("SaveSystem")
			var own_slot: int = saves.get(&"current_slot")
			if shot[5] == "fresh":
				saves.set(&"current_slot", CAPTURE_SLOT)
				saves.call(&"erase_slot", CAPTURE_SLOT)
			if shot[5] == "finished":
				saves.set(&"current_slot", CAPTURE_SLOT)
				game_state.call(&"add_play_time", 4031.0)
				game_state.call(&"update_player", &"village", Vector2i(23, 20))
				game_state.call(&"set_flag", &"game_finished", true)
				saves.call(&"save_game")
			if shot[5] == "saved":
				# A save of the new game (N4), three days in: the title offers it, and only it.
				saves.set(&"current_slot", CAPTURE_SLOT)
				for day: int in 2:
					game_state.call(&"start_next_day")
				game_state.call(&"add_play_time", 1930.0)
				game_state.call(&"update_player", &"homestead", Vector2i(28, 12))
				saves.call(&"save_game")
			var title: Node = (load("res://ui/title_screen.tscn") as PackedScene).instantiate()
			root.add_child(title)
			await _frames(30)
			_save(out_dir, shot[0])
			title.queue_free()
			await _frames(2)
			if shot[5] in ["finished", "fresh", "saved"]:
				saves.call(&"erase_slot", CAPTURE_SLOT)
				saves.set(&"current_slot", own_slot)
			continue
		if str(shot[5]).begins_with("b:"):
			_set_up_buildings(game_state, str(shot[5]))
		if str(shot[5]).begins_with("a:"):
			_set_up_animals(game_state, str(shot[5]))
		if str(shot[5]).begins_with("f:"):
			_set_up_favour(game_state, str(shot[5]))
		if str(shot[5]).begins_with("n4:"):
			_set_up_n4(game_state, str(shot[5]).trim_prefix("n4:"))
		if str(shot[5]).begins_with("n6:"):
			_set_up_n6(game_state, str(shot[5]).trim_prefix("n6:"))
		if str(shot[5]).begins_with("n7:"):
			_set_up_n7(game_state, str(shot[5]).trim_prefix("n7:"))
		if str(shot[5]).begins_with("n8:"):
			_set_up_n8(game_state, str(shot[5]).trim_prefix("n8:"))
		if str(shot[5]).begins_with("n9:"):
			_set_up_n9(game_state, str(shot[5]).trim_prefix("n9:"))
		if str(shot[5]).begins_with("n10:"):
			_set_up_n10(game_state, str(shot[5]).trim_prefix("n10:"))
		var scene: Node = (load(WorldPaths.scene_for(shot[1])) as PackedScene).instantiate()
		root.add_child(scene)
		var player: Node = scene.get(&"player")
		var motor: PlayerMotor = player.get(&"motor")
		motor.place(shot[2])
		player.call(&"face", shot[3])
		if scene.has_method(&"update_room"):
			scene.call(&"update_room")
		if tip_id != "":
			for item: Array in (TIP_MOMENTS.get(tip_id, {}) as Dictionary).get("after", []):
				game_state.call(&"add_item", item[0], item[1])
		if shot[5] == "swing":
			game_state.call(&"add_item", &"wooden_sword", 1)
			game_state.call(&"set_flag", &"took_wooden_sword", true)
		if shot[5] in ["bar", "shoot", "bomb"]:
			for item: Array in [[&"bow", 1], [&"arrow", 10], [&"bomb", 3]]:
				game_state.call(&"add_item", item[0], item[1])
			if shot[5] == "bar":
				game_state.call(&"add_item", &"wooden_sword", 1)
				game_state.call(&"set_flag", &"took_wooden_sword", true)
			game_state.call(&"equip", &"bomb" if shot[5] == "bomb" else &"bow")
		if shot[5] == "cook":
			game_state.call(&"add_item", &"cherry_blossom", 4)
		if shot[5] == "n11:scrap":
			for item: Array in [[&"coin", 34], [&"turnip", 4], [&"copper_ore", 6], [&"scrap", 64], [&"wire", 12]]:
				game_state.call(&"add_item", item[0], item[1])
		if shot[5] == "n11:fell":
			game_state.call(&"add_item", &"coin", 87)
			game_state.call(&"damage", 99)
			# The words the hall says as a hero who fell on a floor below wakes in it.
			game_state.set(&"arrival_notice", "You wake up back at the entrance. You lost %d chits on the way." % int(game_state.call(&"fall")))
		if shot[5] in ["shop_buy", "shop_sell", "meals"]:
			# A purse and a harvest: enough to buy seeds, to sell, and to cook every dish.
			for item: Array in [[&"coin", 34], [&"turnip", 4], [&"carrot", 2], [&"wheat", 6], [&"potato", 2], [&"pumpkin", 1], [&"mushroom", 3]]:
				game_state.call(&"add_item", item[0], item[1])
		if shot[5] in ["crops", "plant", "seeds_bar", "crops_hand"]:
			# The plot in the middle of a season: the top row growing, the middle row ripe (a column
			# a crop: turnip, carrot, wheat, potato, pumpkin), and along the bottom a seed just
			# planted, a sprout and a withered crop. The last column is tilled and empty.
			var cells: Dictionary = {}
			var raised: Array = [["turnip", 2, 3], ["carrot", 2, 4], ["wheat", 3, 5], ["potato", 3, 5], ["pumpkin", 4, 8]]
			for x: int in raised.size():
				cells["%d,0" % x] = {"watered": true, "crop": raised[x][0], "stage": raised[x][1]}
				cells["%d,1" % x] = {"watered": false, "crop": raised[x][0], "stage": raised[x][2]}
			cells["0,2"] = {"watered": true, "crop": "carrot", "stage": 0}
			cells["1,2"] = {"watered": true, "crop": "pumpkin", "stage": 1}
			cells["2,2"] = {"watered": false, "crop": "wheat", "stage": 2, "dry": 2, "withered": true}
			for y: int in 3:
				cells["5,%d" % y] = {"watered": y == 0}
			(game_state.call(&"farm") as Farm).load_saved({"cells": cells})
			root.get_node("EventBus").emit_signal(&"farm_changed")
			for item: Array in [[&"hoe", 1], [&"watering_can", 1], [&"water", 6], [&"turnip_seeds", 5], [&"carrot_seeds", 3], [&"pumpkin_seeds", 2], [&"turnip", 4], [&"pumpkin", 1]]:
				game_state.call(&"add_item", item[0], item[1])
			game_state.call(&"equip", &"turnip_seeds")
		if shot[5] == "skill_up":
			# One point short of the second level of farming, with the hoe in hand.
			(game_state.get(&"skill_points") as Dictionary)[&"farming"] = 9
			game_state.call(&"add_item", &"hoe", 1)
			game_state.call(&"equip", &"hoe")
		if shot[5] == "skills_pause":
			for skill: Array in [[&"combat", 30], [&"farming", 55], [&"cooking", 12]]:
				(game_state.get(&"skill_points") as Dictionary)[skill[0]] = skill[1]
		if shot[5] == "cook_menu":
			(game_state.get(&"skill_points") as Dictionary)[&"cooking"] = 90
			for item: Array in [[&"vegetable_stew", 1], [&"roast_turnip", 2], [&"bread", 2], [&"turnip", 3], [&"wild_berries", 4]]:
				game_state.call(&"add_item", item[0], item[1])
			game_state.call(&"set_energy", 30.0)
		if shot[5] in ["gift_talk", "gift_list", "gift_given"]:
			for item: Array in [[&"wild_berries", 4], [&"bread", 2], [&"cherry_blossom", 3], [&"turnip", 2], [&"pumpkin_pie", 1], [&"carrot", 2]]:
				game_state.call(&"add_item", item[0], item[1])
		if str(shot[5]).begins_with("friend:") or str(shot[5]).begins_with("favour:"):
			var parts: PackedStringArray = str(shot[5]).split(":")
			game_state.call(&"add_friendship", StringName(parts[1]), int(parts[2]))
		if str(shot[5]).begins_with("favour:"):
			# The two who teach at two marks and ask at three have taught already (the flags, so
			# that no news of a recipe stands over the picture).
			for recipe: StringName in [&"recipe/berry_jam", &"recipe/shepherds_pie"]:
				game_state.call(&"set_flag", recipe, true)
		if shot[5] == "shop_ore":
			# A turnip, and what a few days in the quarry leave in the pack: she buys the ore, the
			# bars and the crystal, and not the stone, the coal or the wood.
			for item: Array in [[&"coin", 34], [&"turnip", 2], [&"stone", 30], [&"copper_ore", 12], [&"coal", 6], [&"iron_ore", 5],
					[&"gold_ore", 2], [&"crystal", 1], [&"copper_bar", 4], [&"iron_bar", 2], [&"gold_bar", 1], [&"wood", 4]]:
				game_state.call(&"add_item", item[0], item[1])
		if shot[5] in ["ember_pick", "ember_weak"]:
			game_state.call(&"add_item", &"wooden_sword", 1)
			game_state.call(&"add_item", &"iron_pickaxe" if shot[5] == "ember_pick" else &"copper_pickaxe", 1)
			game_state.call(&"equip", &"iron_pickaxe" if shot[5] == "ember_pick" else &"copper_pickaxe")
		if shot[5] == "ember_furnace":
			game_state.call(&"set_flag", &"home/furnace", true)
			for item: Array in [[&"ember_ore", 7], [&"coal", 3], [&"gold_ore", 3]]:
				game_state.call(&"add_item", item[0], item[1])
		if shot[5] == "ember_make":
			# The iron tools and five Ember Bars: all three Ember tools known and within reach.
			for item: Array in [[&"iron_hoe", 1], [&"iron_watering_can", 1], [&"iron_pickaxe", 1], [&"ember_bar", 5]]:
				game_state.call(&"add_item", item[0], item[1])
		if shot[5] == "ember_sell":
			for item: Array in [[&"coin", 34], [&"gold_ore", 2], [&"ember_ore", 5], [&"gold_bar", 1], [&"ember_bar", 2], [&"coal", 3]]:
				game_state.call(&"add_item", item[0], item[1])
		if shot[5] in ["ember_till", "ember_pour"]:
			for item: Array in [[&"ember_hoe", 1], [&"ember_watering_can", 1], [&"water", 5]]:
				game_state.call(&"add_item", item[0], item[1])
			game_state.call(&"equip", &"ember_hoe" if shot[5] == "ember_till" else &"ember_watering_can")
			if shot[5] == "ember_pour":
				# The row before him tilled, so the can's four cells are wet at one pour.
				for x: int in range(3, 8):
					game_state.call(&"till_soil", Vector2i(x, 1))
		if shot[5] == "new_dishes":
			for item: Array in [[&"berry_jam", 2], [&"carrot_cake", 1], [&"shepherds_pie", 1], [&"bread", 1]]:
				game_state.call(&"add_item", item[0], item[1])
			game_state.call(&"set_energy", 30.0)
		if shot[5] == "friends_page":
			# Friendships at every stage: none, a first point, and so on up to a full one.
			var points: Dictionary = {&"elder_bram": 9, &"farmer_oda": 4, &"guard_rolf": 1, &"pip": 20, &"tilda": 13, &"wenna": 17}
			for villager: StringName in points:
				game_state.call(&"add_friendship", villager, points[villager])
		if shot[5] in ["farm", "hoe", "tools_bar", "fill"]:
			# The farm's tools in hand, the can half full; and for "farm" a morning's work done:
			# two rows tilled, the first of them watered.
			for item: Array in [[&"hoe", 1], [&"watering_can", 1], [&"water", 5]]:
				game_state.call(&"add_item", item[0], item[1])
			game_state.call(&"equip", &"watering_can" if shot[5] == "fill" else &"hoe")
			if shot[5] == "farm":
				for x: int in 6:
					for y: int in 2:
						game_state.call(&"till_soil", Vector2i(x, y))
					game_state.call(&"water_soil", Vector2i(x, 0))
		if str(shot[5]).begins_with("build:") or str(shot[5]).begins_with("yard"):
			for item: Array in BUILD_STOCK:
				game_state.call(&"add_item", item[0], item[1])
		if str(shot[5]).begins_with("yard"):
			for row: Array in YARD:
				for cell: Vector2i in row[1]:
					game_state.call(&"set_down", &"homestead", cell, row[0])
		if shot[5] == "yard_night":
			game_state.call(&"set_time", float(clock.call(&"in_day", "22:00")))
		if shot[5] == "saplings":
			# Each as old as the list says, as if set down that many mornings ago.
			var land: RefCounted = game_state.call(&"homestead")
			for sapling: Array in SAPLINGS:
				land.call(&"set_down", sapling[1], &"standing", sapling[0], sapling[2])
			root.get_node("EventBus").emit_signal(&"homestead_changed")
		if shot[5] == "place_tab":
			# Wood and stone for most of the list, and none of the lamp post's iron or coal.
			for item: Array in [[&"wood", 9], [&"stone", 2]]:
				game_state.call(&"add_item", item[0], item[1])
		if shot[5] == "shop_land":
			game_state.call(&"add_item", &"coin", 34)
		if shot[5] in ["chop", "axe_bar", "bar_pause", "bar_lifted", "bar_swapped"]:
			# The axe in hand (the bar's own things with it), facing wood.
			for item: Array in [[&"wooden_sword", 1], [&"hoe", 1], [&"watering_can", 1], [&"pickaxe", 1], [&"axe", 1]]:
				game_state.call(&"add_item", item[0], item[1])
			game_state.call(&"set_flag", &"took_wooden_sword", true)
			game_state.call(&"equip", &"axe")
		if shot[5] in ["bar_seed_gone", "bar_seed_back", "bar_copper_hoe"]:
			# The bar's columns (step B1): his tools, with the turnip seeds second. The last seed
			# sown leaves their slot empty; bought again, they come back to it; a copper hoe made
			# from the hoe takes the hoe's slot.
			for item: Array in [[&"wooden_sword", 1], [&"turnip_seeds", 1], [&"hoe", 1], [&"watering_can", 1], [&"pickaxe", 1], [&"axe", 1]]:
				game_state.call(&"add_item", item[0], item[1])
			game_state.call(&"set_flag", &"took_wooden_sword", true)
			if shot[5] != "bar_copper_hoe":
				game_state.call(&"equip", &"turnip_seeds")
				game_state.call(&"add_item", &"turnip_seeds", -1)
			if shot[5] == "bar_seed_back":
				game_state.call(&"add_item", &"turnip_seeds", 5)
				game_state.call(&"equip", &"turnip_seeds")
			if shot[5] == "bar_copper_hoe":
				game_state.call(&"add_item", &"copper_bar", 2)
				game_state.call(&"equip", &"hoe")
				game_state.call(&"craft", &"copper_hoe")
		if shot[5] == "axe_make":
			# The axe, two copper bars and an iron bar: both better axes are known, the copper one
			# within reach and the iron one greyed (it wants the copper axe).
			for item: Array in [[&"axe", 1], [&"copper_bar", 2], [&"iron_bar", 1]]:
				game_state.call(&"add_item", item[0], item[1])
		if shot[5] == "boulder":
			# The plain Pickaxe in hand, at a boulder that wants the Copper one.
			game_state.call(&"add_item", &"pickaxe", 1)
			game_state.call(&"equip", &"pickaxe")
		if shot[5] == "workbench":
			# Nine recipes known (Farming and Mining at their second level), six of them within
			# reach: the list scrolls, and the rest are greyed.
			for skill: StringName in [&"farming", &"mining"]:
				(game_state.get(&"skill_points") as Dictionary)[skill] = 10
			for item: Array in [[&"hoe", 1], [&"watering_can", 1], [&"pickaxe", 1], [&"stone", 30], [&"copper_ore", 5], [&"coal", 2],
					[&"wood", 4], [&"copper_bar", 2], [&"wheat", 8], [&"cherry_blossom", 3]]:
				game_state.call(&"add_item", item[0], item[1])
		if shot[5] == "chest":
			# A pack after a day in the mine and on the plot, and a chest with a few days in it.
			for item: Array in [[&"copper_ore", 30], [&"coal", 12], [&"stone", 40], [&"wood", 9], [&"turnip", 6], [&"wheat", 5], [&"bread", 2]]:
				game_state.call(&"add_item", item[0], item[1])
			var chest: RefCounted = game_state.call(&"store")
			for stack: Array in [["copper_ore", 60, 60], ["copper_ore", 12, 60], ["iron_ore", 18, 60], ["copper_bar", 7, 40], ["pumpkin", 3, 60], ["potato", 8, 60]]:
				chest.call(&"put", stack[0], stack[1], stack[2])
		if shot[5] == "furnace_talk":
			for item: Array in [[&"copper_ore", 11], [&"coal", 8], [&"iron_ore", 3]]:
				game_state.call(&"add_item", item[0], item[1])
		if shot[5] == "sprinkler":
			# The whole plot tilled, two sprinklers set, crops beside them and in the corners; then a
			# night goes by. The four cells beside each sprinkler are wet in the morning, and the
			# corners are dry.
			var cells: Dictionary = {}
			for x: int in 6:
				for y: int in 3:
					cells["%d,%d" % [x, y]] = {"watered": false}
			for at: String in ["1,1", "4,1"]:
				cells[at] = {"watered": false, "sprinkler": true}
			for grown: Array in [["0,1", "turnip", 2], ["1,0", "carrot", 2], ["2,1", "turnip", 1], ["1,2", "wheat", 3], ["3,1", "potato", 3],
					["4,0", "pumpkin", 4], ["5,1", "carrot", 1], ["4,2", "turnip", 2], ["0,0", "turnip", 1], ["5,2", "wheat", 2]]:
				cells[grown[0]] = {"watered": true, "crop": grown[1], "stage": grown[2]}
			(game_state.call(&"farm") as Farm).load_saved({"cells": cells})
			game_state.call(&"start_next_day")
			game_state.call(&"set_time", NOON)
			root.get_node("EventBus").emit_signal(&"farm_changed")
			for item: Array in [[&"hoe", 1], [&"watering_can", 1], [&"water", 4], [&"sprinkler", 2]]:
				game_state.call(&"add_item", item[0], item[1])
			game_state.call(&"equip", &"sprinkler")
		if shot[5] == "shut":
			# An hour after closing: the hero tries the shop's door.
			game_state.call(&"set_time", float(clock.call(&"in_day", "19:00")))
			scene.call(&"interact")
		if shot[5] in ["talk", "accept", "tale", "lantern_talk", "cook", "lights", "try", "gift_talk", "gift_list", "gift_given", "furnace_talk", "lift_ten", "ember_furnace"] or str(shot[5]).begins_with("friend:") or str(shot[5]).begins_with("favour:"):
			scene.call(&"interact")
		if str(shot[5]).begins_with("f:"):
			scene.call(&"interact")
			if str(shot[5]).begins_with("f:done:"):
				# Handing over, or telling, is the first answer.
				scene.get(&"hud").get(&"dialogue").call(&"confirm")
		if shot[5] in ["gift_talk", "gift_list", "gift_given"]:
			# The answer that gives is the second of Pip's three.
			scene.get(&"hud").get(&"dialogue").call(&"move_cursor", 1)
			if shot[5] != "gift_talk":
				scene.get(&"hud").get(&"dialogue").call(&"confirm")
			if shot[5] == "gift_given":
				# Berries, which he likes: with the day's first talk that is a first mark.
				scene.get(&"hud").get(&"gift_menu").call(&"confirm")
		if shot[5] == "sleep":
			# A night in bed, on a slot of its own, caught as the morning's words show.
			var saves: Node = root.get_node("SaveSystem")
			var own_slot: int = saves.get(&"current_slot")
			saves.set(&"current_slot", CAPTURE_SLOT)
			game_state.call(&"sleep")
			saves.call(&"erase_slot", CAPTURE_SLOT)
			saves.set(&"current_slot", own_slot)
			await _frames(110)
		if shot[5] == "tale":
			scene.get(&"hud").get(&"dialogue").call(&"confirm")
		if shot[5] == "accept":
			for i: int in 2:
				scene.get(&"hud").get(&"dialogue").call(&"confirm")
		if str(shot[5]).begins_with("energy:"):
			game_state.call(&"set_energy", float(str(shot[5]).trim_prefix("energy:")))
		if str(shot[5]).begins_with("n10:lantern"):
			# The crypt's inscriptions: its moths would knock him about before the words show.
			for child: Node in (scene.get(&"interactables") as Node).get_children():
				var script: Script = child.get_script()
				if script != null and script.resource_path.ends_with("/enemy.gd"):
					child.queue_free()
		await _frames(30)
		if shot[5] == "collapse":
			# Caught as he lies: the way home is stopped before he can take it.
			scene.set(&"travel", func(_path: String) -> void: pass)
			game_state.call(&"set_energy", 0.0)
			await _frames(24)
			_save(out_dir, shot[0])
			scene.free()
			await _frames(2)
			continue
		if shot[5] == "swing":
			player.call(&"swing")
			await _frames(9)
		elif shot[5] == "take":
			scene.call(&"interact")
			await _frames(4)
		elif shot[5] == "walk":
			# By the clock, like "gaze": a third of a second of walking, whatever the frame rate.
			Input.action_press(&"move_left")
			await create_timer(0.34).timeout
			_save(out_dir, shot[0])
			Input.action_release(&"move_left")
		elif shot[5] == "fall":
			game_state.call(&"damage", 99)
			await _frames(6)
		elif shot[5] == "pit":
			Input.action_press(&"move_right")
			await create_timer(0.5).timeout
			Input.action_release(&"move_right")
		elif shot[5] == "haunt":
			await create_timer(1.6).timeout
		elif shot[5] == "braziers":
			for child: Node in scene.get(&"interactables").get_children():
				if String(child.name).begins_with("ShadeBrazier"):
					child.call(&"light")
			await create_timer(0.5).timeout
		elif shot[5] == "band_news":
			var news_hud: Node = scene.get(&"hud")
			news_hud.call(&"show_notice", "Quest updated: One Hearth More")
			news_hud.call(&"show_notice", "Farming rose to level 2.")
			news_hud.call(&"show_message", "The cottage stands empty, and its door is locked.")
			await _frames(2)
		elif shot[5] == "crops_hand":
			# The carrot seeds put in hand by the keys: their name shows by the bar.
			var held: Array = game_state.call(&"hand_entries")
			var carrots: int = -1
			for index: int in held.size():
				if str((held[index] as Dictionary).get("id", "")) == "carrot_seeds":
					carrots = index
			scene.call(&"choose_slot", carrots - int(scene.get(&"hud").get(&"item_bar").get(&"top")))
			await _frames(2)
		elif shot[5] in ["bar", "tools_bar", "seeds_bar"]:
			# What can be in hand is on the bar at the bottom: nothing to open.
			await _frames(2)
		elif shot[5] in ["shop_buy", "shop_sell"]:
			scene.call(&"open_shop", &"tilda", &"sell" if shot[5] == "shop_sell" else &"buy")
			var counter: Node = scene.get(&"hud").get(&"shop_menu")
			# One deal made, so the line that says so shows; and the cursor moved down the list.
			counter.call(&"move_cursor", 3 if shot[5] == "shop_buy" else 1)
			counter.call(&"confirm")
			await _frames(2)
		elif shot[5] == "n11:scrap":
			scene.call(&"open_shop", &"tilda", &"sell")
			scene.get(&"hud").get(&"shop_menu").call(&"move_cursor", 2)
			await _frames(2)
		elif shot[5] == "shop_ore":
			scene.call(&"open_shop", &"tilda", &"sell")
			var ore_counter: Node = scene.get(&"hud").get(&"shop_menu")
			# A bar of copper sold, so the line that says so shows; the cursor on the bars.
			ore_counter.call(&"move_cursor", 5)
			ore_counter.call(&"confirm")
			await _frames(2)
		elif shot[5] == "meals":
			scene.call(&"interact")
			scene.get(&"hud").get(&"dialogue").call(&"move_cursor", 4)
			await _frames(2)
		elif shot[5] in ["cook_menu", "new_dishes"]:
			scene.call(&"open_item_menu")
			await _frames(2)
		elif str(shot[5]).begins_with("build:"):
			# Build mode open, the ghost on the cell named (and the slot named chosen).
			var build_parts: PackedStringArray = str(shot[5]).split(":")
			var at: PackedStringArray = build_parts[1].split(",")
			scene.call(&"open_build")
			if build_parts.size() > 2:
				scene.get(&"build").call(&"choose_slot", int(build_parts[2]))
			scene.get(&"build").call(&"point_at", Vector2i(int(at[0]), int(at[1])))
			await _frames(3)
		elif shot[5] == "yard_detail":
			await _show_ground_detail(scene)
		elif shot[5] == "yard_hand":
			# Build mode with the hand chosen: the bench lifted, and the ghost where it would go.
			scene.call(&"open_build")
			var hand_mode: Node = scene.get(&"build")
			while hand_mode.get(&"chosen") != &"hand":
				hand_mode.call(&"step", -1)
			hand_mode.call(&"point_at", Vector2i(35, 11))
			hand_mode.call(&"set_down")
			hand_mode.call(&"point_at", Vector2i(34, 12))
			await _frames(3)
		elif str(shot[5]).begins_with("b:"):
			await _act_on_buildings(scene, str(shot[5]))
		elif str(shot[5]).begins_with("a:"):
			await _act_on_animals(scene, str(shot[5]))
		elif shot[5] == "place_tab":
			# The "Place" tab, the cursor on the fence and one made, so the line that says so shows.
			scene.call(&"open_craft")
			var bench_list: Node = scene.get(&"hud").get(&"craft_menu")
			bench_list.call(&"switch_tab", 1)
			bench_list.call(&"move_cursor", 5)
			bench_list.call(&"confirm")
			await _frames(2)
		elif shot[5] == "shop_land":
			# The cursor on the oak sapling and one bought, so the line that says so shows.
			scene.call(&"open_shop", &"tilda", &"buy")
			var land_counter: Node = scene.get(&"hud").get(&"shop_menu")
			land_counter.call(&"move_cursor", 9)
			land_counter.call(&"confirm")
			await _frames(2)
		elif shot[5] == "workbench":
			# The cursor on the chest, which he hasn't the wood for: its needs show what is short.
			scene.call(&"open_craft")
			scene.get(&"hud").get(&"craft_menu").call(&"move_cursor", 1)
			await _frames(2)
		elif shot[5] == "chest":
			# One stack put away, so the line that says so shows.
			scene.call(&"open_store")
			scene.get(&"hud").get(&"store_menu").call(&"move_cursor", 3)
			scene.get(&"hud").get(&"store_menu").call(&"confirm")
			await _frames(2)
		elif shot[5] in ["hoe", "fill", "plant", "boulder", "ember_till", "ember_pour"]:
			scene.call(&"use_item")
			await _frames(7)
		elif shot[5] in ["ember_pick", "ember_weak"]:
			# Beside today's first rock of Ember Ore with open ground to its side, facing it.
			await _face_ember_ore(scene)
			scene.call(&"use_item")
			await _frames(7 if shot[5] == "ember_pick" else 3)
		elif shot[5] == "ember_furnace":
			# The cursor on the Ember Bar, the fourth answer.
			scene.get(&"hud").get(&"dialogue").call(&"move_cursor", 3)
			await _frames(2)
		elif shot[5] == "ember_make":
			# The "Make" tab scrolled to its end, the three Ember tools in view, the cursor on the hoe.
			scene.call(&"open_craft")
			var ember_list: Node = scene.get(&"hud").get(&"craft_menu")
			var ember_ids: Array = (ember_list.call(&"entries") as Array).map(func(recipe: Dictionary) -> String: return str(recipe["id"]))
			ember_list.call(&"move_cursor", ember_ids.find("ember_pickaxe"))
			ember_list.call(&"move_cursor", -2)
			await _frames(2)
		elif shot[5] == "ember_sell":
			scene.call(&"open_shop", &"tilda", &"sell")
			var ember_counter: Node = scene.get(&"hud").get(&"shop_menu")
			# An Ember Ore sold, so the line that says so shows; the cursor on the Ember Bar.
			var ember_lines: Array = (ember_counter.call(&"entries") as Array).map(func(offer: Dictionary) -> String: return str(offer["item"]))
			ember_counter.call(&"move_cursor", ember_lines.find("ember_ore"))
			ember_counter.call(&"confirm")
			ember_counter.call(&"move_cursor", ember_lines.find("ember_bar") - ember_lines.find("ember_ore"))
			await _frames(2)
		elif shot[5] == "chop":
			# Caught just after the blow: the axe struck, the splinters flying.
			scene.call(&"use_item")
			await _frames(11)
		elif shot[5] == "axe_make":
			# The "Make" tab scrolled to its end, both axes in view, the cursor on the Copper Axe.
			scene.call(&"open_craft")
			var axe_list: Node = scene.get(&"hud").get(&"craft_menu")
			var ids: Array = (axe_list.call(&"entries") as Array).map(func(recipe: Dictionary) -> String: return str(recipe["id"]))
			axe_list.call(&"move_cursor", ids.find("iron_axe"))
			axe_list.call(&"move_cursor", -1)
			await _frames(2)
		elif shot[5] == "skill_up":
			scene.call(&"use_item")
			await _frames(20)
		elif shot[5] == "food_menu":
			for item: Array in [[&"bow", 1], [&"arrow", 10], [&"bread", 2], [&"wild_berries", 3], [&"blossom_tea", 1]]:
				game_state.call(&"add_item", item[0], item[1])
			game_state.call(&"set_energy", 48.0)
			scene.call(&"open_item_menu")
			await _frames(2)
		elif str(shot[5]).begins_with("pack:"):
			# pack:<stock>:<list>:<steps down>: the Tab menu opened over that stock, turned to
			# the list named (if it has two: a capture of the game before step I2 shows Food only).
			var pack_parts: PackedStringArray = str(shot[5]).split(":")
			for item: Array in PACK_STOCK[pack_parts[1]]:
				game_state.call(&"add_item", item[0], item[1])
			game_state.call(&"set_energy", 48.0)
			scene.call(&"open_item_menu")
			var tab_menu: Node = scene.get(&"hud").get(&"item_menu")
			if tab_menu.has_method(&"switch_list") and str(tab_menu.get(&"list")) != pack_parts[2]:
				tab_menu.call(&"switch_list")
			if bool(tab_menu.call(&"is_open")):
				tab_menu.call(&"move_cursor", int(pack_parts[3]))
			await _frames(2)
		elif str(shot[5]).begins_with("drop:"):
			# The Pack opened over PACK_STOCK's "drop", the turnips chosen and "Yes" lit; for
			# "down", yes, the menu closed, and the hero a step up from where they lie.
			for item: Array in PACK_STOCK["drop"]:
				game_state.call(&"add_item", item[0], item[1])
			scene.call(&"open_item_menu")
			var drop_menu: Node = scene.get(&"hud").get(&"item_menu")
			if str(drop_menu.get(&"list")) != "pack":
				drop_menu.call(&"switch_list")
			drop_menu.call(&"move_cursor", 3)
			drop_menu.call(&"confirm")
			drop_menu.call(&"move_cursor", -1)
			if str(shot[5]) == "drop:down":
				drop_menu.call(&"confirm")
				drop_menu.call(&"close")
				player.get(&"motor").call(&"place", shot[2] + Vector2i(0, -1))
				player.call(&"sync_from_motor")
			await _frames(3)
		elif shot[5] == "shoot":
			scene.call(&"use_item")
			await _frames(18)
		elif shot[5] == "gaze":
			# By the clock, not frames: a fast screen draws many more frames a second.
			await create_timer(3.2).timeout
		elif shot[5] == "questlog":
			var runner: RefCounted = root.get_node("Quests").get(&"runner")
			for quest_id: StringName in [&"lost_shuttle", &"slime_bounty", &"eggs_for_tilda"]:
				runner.call(&"start", quest_id)
			for flag: StringName in [&"eggs_delivered", &"told_oda_eggs"]:
				game_state.call(&"set_flag", flag, true)
			game_state.call(&"add_item", &"weavers_shuttle", 1)
			scene.call(&"open_pause_menu")
			scene.get(&"hud").get(&"pause_menu").call(&"choose", &"quests")
			scene.get(&"hud").get(&"pause_menu").get(&"quest_log").call(&"move_cursor", 1)
			await _frames(2)
		elif shot[5] == "help_pause":
			scene.call(&"open_pause_menu")
			var pause_menu: Node = scene.get(&"hud").get(&"pause_menu")
			for step: int in 3:
				pause_menu.call(&"move_cursor", 1)
			await _frames(2)
		elif shot[5].begins_with("help:"):
			# The How to play page, stepped down to the topic named.
			scene.call(&"open_pause_menu")
			var pause_menu: Node = scene.get(&"hud").get(&"pause_menu")
			pause_menu.call(&"choose", &"help")
			var page: Node = pause_menu.get(&"how_to_play")
			var topic: StringName = StringName(shot[5].trim_prefix("help:"))
			for step: int in (page.get(&"cursor").get(&"options") as Array).size():
				if page.get(&"cursor").call(&"selected_id") == topic:
					break
				page.call(&"move_cursor", 1)
			await _frames(2)
		elif shot[5] in ["tracked_log", "tracked"]:
			# Three quests begun, Tilda's eggs done, and the Lost Shuttle chosen for the screen.
			var runner: RefCounted = root.get_node("Quests").get(&"runner")
			for quest_id: StringName in [&"lost_shuttle", &"slime_bounty", &"eggs_for_tilda"]:
				runner.call(&"start", quest_id)
			for flag: StringName in [&"eggs_delivered", &"told_oda_eggs"]:
				game_state.call(&"set_flag", flag, true)
			game_state.call(&"track_quest", &"lost_shuttle")
			await _frames(2)
			if shot[5] == "tracked_log":
				scene.call(&"open_pause_menu")
				scene.get(&"hud").get(&"pause_menu").call(&"choose", &"quests")
				scene.get(&"hud").get(&"pause_menu").get(&"quest_log").call(&"move_cursor", 2)
				await _frames(2)
		elif shot[5] == "long_log":
			# Every quest begun, two of them done: eight lines and "Back", the cursor well down.
			var runner: RefCounted = root.get_node("Quests").get(&"runner")
			for quest_id: StringName in [&"lost_shuttle", &"slime_bounty", &"eggs_for_tilda", &"pie_for_pip", &"rations_for_the_watch", &"seed_stock", &"elders_supper"]:
				runner.call(&"start", quest_id)
			for flag: StringName in [&"eggs_delivered", &"told_oda_eggs", &"seed_wheat_given"]:
				game_state.call(&"set_flag", flag, true)
			scene.call(&"open_pause_menu")
			scene.get(&"hud").get(&"pause_menu").call(&"choose", &"quests")
			scene.get(&"hud").get(&"pause_menu").get(&"quest_log").call(&"move_cursor", 5)
			await _frames(2)
		elif shot[5] == "friends_page":
			scene.call(&"open_pause_menu")
			scene.get(&"hud").get(&"pause_menu").call(&"choose", &"friends")
			await _frames(2)
		elif shot[5] == "story_log":
			scene.call(&"open_pause_menu")
			scene.get(&"hud").get(&"pause_menu").call(&"choose", &"quests")
			await _frames(2)
		elif shot[5] in ["bar_pause", "bar_lifted", "bar_swapped"]:
			# The screen that arranges the bar (step B2): the axe (the fifth slot) lifted and
			# held over the hoe's (the second), then set down there, and the game resumed.
			scene.call(&"open_pause_menu")
			var pause_menu: Node = scene.get(&"hud").get(&"pause_menu")
			if shot[5] == "bar_pause":
				for step: int in 5:
					pause_menu.call(&"move_cursor", 1)
			else:
				pause_menu.call(&"choose", &"bar")
				var bar_menu: Node = pause_menu.get(&"bar_menu")
				bar_menu.call(&"choose", 4)
				bar_menu.get(&"cursor").call(&"point", 1)
				bar_menu.call(&"_refresh")
				if shot[5] == "bar_swapped":
					bar_menu.call(&"choose", 1)
					bar_menu.call(&"back")
					pause_menu.call(&"resume")
			await _frames(4)
		elif shot[5] in ["pause", "settings", "skills_pause"]:
			scene.call(&"open_pause_menu")
			if shot[5] == "settings":
				scene.get(&"hud").get(&"pause_menu").call(&"choose", &"settings")
			await _frames(2)
		elif shot[5] == "bomb":
			scene.call(&"use_item")
			player.get(&"motor").call(&"place", shot[2] + Vector2i(0, 2))
			player.call(&"sync_from_motor")
			await _frames(40)
		elif tip_id != "":
			# The area's look for the moment, and the box laid out.
			await _frames(4)
		elif str(shot[5]).begins_with("n4:"):
			await _act_on_n4(scene, game_state, str(shot[5]).trim_prefix("n4:"))
		elif str(shot[5]).begins_with("n6:"):
			await _act_on_n6(scene, game_state, str(shot[5]).trim_prefix("n6:"))
		elif str(shot[5]).begins_with("n7:"):
			await _act_on_n7(scene, game_state, str(shot[5]).trim_prefix("n7:"))
		elif str(shot[5]).begins_with("n8:"):
			await _act_on_n8(scene, game_state, str(shot[5]).trim_prefix("n8:"))
		elif str(shot[5]).begins_with("n9:"):
			await _act_on_n9(scene, game_state, str(shot[5]).trim_prefix("n9:"))
		elif str(shot[5]).begins_with("n10:"):
			await _act_on_n10(scene, game_state, str(shot[5]).trim_prefix("n10:"))
		if shot[5] != "walk":
			_save(out_dir, shot[0])
		paused = false
		scene.queue_free()
		await _frames(2)
	quit()


## What an "n4:" shot (thirst and scarcity, the wasteland pivot's N4) needs before its area
## loads: the flask and what is in it, how thirsty he is, and what else he carries.
func _set_up_n4(game_state: Node, what: String) -> void:
	if what != "flask":
		game_state.call(&"add_item", &"flask", 1)
		game_state.call(&"set_flag", &"took_flask", true)
	match what:
		"bar", "well":
			game_state.call(&"add_item", &"sweet_water", 1)
			game_state.call(&"set_thirst", 58.0)
		"thirsty":
			game_state.call(&"add_item", &"sweet_water", 1)
			game_state.call(&"set_thirst", 31.0)
		"pond":
			game_state.call(&"set_thirst", 72.0)
		"boil":
			game_state.call(&"add_item", &"ditch_water", 3)
			game_state.call(&"add_item", &"sweet_water", 1)
			game_state.call(&"set_thirst", 44.0)
		"food":
			for item: Array in [[&"sweet_water", 2], [&"ditch_water", 2], [&"bread", 2], [&"wild_berries", 3], [&"vegetable_stew", 1]]:
				game_state.call(&"add_item", item[0], item[1])
			game_state.call(&"set_thirst", 52.0)
			game_state.call(&"set_energy", 140.0)
		"sold_out":
			game_state.call(&"add_item", &"coin", 60)
		"hungry":
			game_state.call(&"set_energy", 40.0)
			game_state.call(&"set_thirst", 66.0)
			game_state.call(&"set_time", float((game_state.call(&"day_clock") as RefCounted).call(&"in_day", "22:00")))


## What an "n4:" shot does once its area has stood a moment.
func _act_on_n4(scene: Node, game_state: Node, what: String) -> void:
	match what:
		"well", "pond":
			scene.call(&"interact")
			await _frames(6)
		"thirsty":
			# Crossing the line: the bar turns, and he is told.
			game_state.call(&"set_thirst", 24.0)
			await _frames(4)
		"boil":
			scene.call(&"interact")
			scene.get(&"hud").get(&"dialogue").call(&"move_cursor", 1)
			await _frames(2)
		"food":
			scene.call(&"open_item_menu")
			await _frames(2)
		"search":
			scene.call(&"interact")
			await _frames(8)
		"sold_out":
			scene.call(&"open_shop", &"tilda", &"buy")
			var counter: Node = scene.get(&"hud").get(&"shop_menu")
			counter.call(&"confirm")
			counter.call(&"move_cursor", 2)
			counter.call(&"confirm")
			counter.call(&"confirm")
			counter.call(&"confirm")
			await _frames(2)
		"hungry":
			# A night in bed with nothing eaten, on a slot of its own, caught at the morning's words.
			var saves: Node = root.get_node("SaveSystem")
			var own_slot: int = saves.get(&"current_slot")
			saves.set(&"current_slot", CAPTURE_SLOT)
			game_state.call(&"sleep")
			saves.call(&"erase_slot", CAPTURE_SLOT)
			saves.set(&"current_slot", own_slot)
			await _frames(110)
		_:
			await _frames(2)


## What an "n6:" shot (zones, part one: gather and dig) needs before its area loads: the shovel
## in hand, and for some a patch of dug earth or the makings of a shovel.
func _set_up_n6(game_state: Node, what: String) -> void:
	if what == "craft":
		for item: Array in [[&"scrap", 6], [&"wood", 9], [&"stone", 4]]:
			game_state.call(&"add_item", item[0], item[1])
		return
	game_state.call(&"add_item", &"shovel", 1)
	game_state.call(&"equip", &"shovel")
	if what == "dug" or what == "dusk":
		for cell: Vector2i in N6_DUG:
			game_state.call(&"dig", &"south_field", cell)
	if what == "dusk":
		game_state.call(&"set_time", float((game_state.call(&"day_clock") as RefCounted).call(&"in_day", "18:45")))


## What an "n6:" shot does once its area has stood a moment.
func _act_on_n6(scene: Node, game_state: Node, what: String) -> void:
	match what:
		"stroke":
			# The shovel raised over the cell he faces.
			scene.call(&"use_item")
			await _frames(7)
		"refuse":
			scene.call(&"use_item")
			await _frames(6)
		"found":
			# The first cell of the zone near him that holds clay, dug from the cell to its right
			# (from below, his head would hide it).
			var zone: RefCounted = scene.get(&"zone")
			var terrain: RefCounted = scene.get(&"terrain")
			var player: Node = scene.get(&"player")
			var here: Vector2i = player.get(&"motor").get(&"cell")
			for cell: Vector2i in zone.call(&"cells"):
				var found: Dictionary = game_state.call(&"dig_find", &"south_field", cell)
				if found.is_empty() or str(found["item"]) != "clay" or absi(cell.x - here.x) > 3 or absi(cell.y - here.y) > 3:
					continue
				if terrain.call(&"is_occupied", cell) or terrain.call(&"is_occupied", cell + Vector2i.RIGHT) or not zone.call(&"has", cell + Vector2i.RIGHT):
					continue
				player.get(&"motor").call(&"place", cell + Vector2i.RIGHT)
				player.call(&"face", Vector2.LEFT)
				player.call(&"sync_from_motor")
				await _frames(2)
				scene.call(&"use_item")
				break
			# By the clock, not frames (a fast screen draws many more a second): the stroke done,
			# the earth dug and what came up lying on it.
			await create_timer(0.8).timeout
		"craft":
			scene.call(&"open_craft")
			var bench: Node = scene.get(&"hud").get(&"craft_menu")
			for line: int in (bench.call(&"entries") as Array).size() - 1:
				bench.call(&"move_cursor", 1)
			await _frames(3)
		_:
			await _frames(3)


## What an "n7:" shot (zones, part two: build) needs before its area loads: the camp, whole or
## half built, things to build with, and for some the hour or the makings of the camp's five.
func _set_up_n7(game_state: Node, what: String) -> void:
	var clock: RefCounted = game_state.call(&"day_clock")
	match what:
		"village":
			game_state.call(&"add_item", &"clay_wall", 4)
			return
		"bench":
			for item: Array in [[&"clay", 8], [&"stone", 12], [&"wood", 16], [&"scrap", 6], [&"fibre", 4]]:
				game_state.call(&"add_item", item[0], item[1])
			return
		"crowd", "limit":
			game_state.call(&"add_item", &"clay_wall", 6)
			return
	# The rubble that stands on the camp's ground is cleared first, as he would.
	game_state.call(&"clear_debris", &"south_field", Vector2i(11, 5))
	if what == "dug":
		for cell: Vector2i in N6_DUG:
			game_state.call(&"dig", &"south_field", cell)
	if what == "walled":
		for cell: Vector2i in [Vector2i(12, 6), Vector2i(11, 7), Vector2i(13, 7), Vector2i(12, 8), Vector2i(11, 6), Vector2i(13, 6), Vector2i(11, 8), Vector2i(13, 8)]:
			game_state.call(&"add_item", &"clay_wall", 1)
			game_state.call(&"set_down", &"south_field", cell, &"clay_wall")
		return
	for row: Array in (N7_HALF if what in ["ghost", "red", "kit"] else N7_CAMP):
		for cell: Vector2i in row[1]:
			game_state.call(&"add_item", row[0], 1)
			game_state.call(&"set_down", &"south_field", cell, row[0])
	for item: Array in [[&"clay_wall", 9], [&"plate_wall", 4], [&"plank_door", 1], [&"field_chest", 1], [&"watch_fire", 1], [&"dirt_path", 6]]:
		game_state.call(&"add_item", item[0], item[1])
	match what:
		"kit":
			game_state.call(&"add_item", &"coop_kit", 1)
		"chest":
			var key: StringName = game_state.call(&"chest_key", &"south_field", Vector2i(11, 6))
			for item: Array in N7_CHEST:
				game_state.call(&"add_item", item[0], item[1])
				game_state.call(&"store_put", item[0], key)
			for item: Array in [[&"scrap", 3], [&"ditch_water", 2]]:
				game_state.call(&"add_item", item[0], item[1])
		"boil":
			game_state.call(&"add_item", &"ditch_water", 3)
		"night":
			game_state.call(&"set_time", float(clock.call(&"in_day", "22:00")))
		"dusk":
			game_state.call(&"set_time", float(clock.call(&"in_day", "18:45")))


## What an "n7:" shot does once its area has stood a moment.
func _act_on_n7(scene: Node, game_state: Node, what: String) -> void:
	var build: Node = scene.get(&"build")
	match what:
		"ghost", "red", "kit", "walled":
			scene.call(&"open_build")
			var want: StringName = {"ghost": &"clay_wall", "red": &"clay_wall", "kit": &"coop_kit", "walled": &"hand"}[what]
			for tries: int in 40:
				if build.get(&"chosen") == want:
					break
				build.call(&"step", 1)
			# Green in the gap of the south wall; red on open ground the zone leaves out; a kit
			# anywhere; the hand on the wall south of him.
			build.call(&"point_at", {"ghost": Vector2i(13, 9), "red": Vector2i(8, 7), "kit": Vector2i(12, 7), "walled": Vector2i(12, 8)}[what])
			await _frames(4)
		"chest", "boil":
			scene.call(&"interact")
			await _frames(4)
		"village":
			scene.call(&"open_build")
			await _frames(4)
		"bench":
			scene.call(&"open_craft")
			var bench: Node = scene.get(&"hud").get(&"craft_menu")
			bench.call(&"show_tab", "place")
			for line: int in (bench.call(&"entries") as Array).size() - 1:
				bench.call(&"move_cursor", 1)
			await _frames(3)
		"crowd", "limit":
			# One short of all the map holds, then the last: each set down as play sets it.
			var most: int = int(game_state.call(&"most_things", &"old_wood"))
			var filled: int = (load(CAMP_FILL) as GDScript).call(&"fill", game_state, scene, most)
			print("tools/capture: %d things set down in the Old Wood (it holds %d)." % [filled, most])
			await _frames(4)
			if what == "limit":
				# Stood by a cell whose only fault is that the map is full: the zone's nearest
				# such cell with open ground two cells south of it.
				var wall: Dictionary = root.get_node("DataRegistry").call(&"get_item", &"clay_wall")
				var grid: RefCounted = scene.get(&"grid")
				var size: Vector2i = grid.get(&"size")
				var from: Vector2i = scene.get(&"player").get(&"motor").get(&"cell")
				var best: Vector2i = from
				var nearest: int = 9999
				for y: int in size.y - 2:
					for x: int in size.x:
						var at: Vector2i = Vector2i(x, y)
						var stand: Vector2i = at + Vector2i(0, 2)
						var far: int = absi(x - from.x) + absi(y - from.y)
						if far < nearest and Placement.why_not(wall, build.call(&"site_at", at)) == Placement.FULL_WORDS \
								and not grid.call(&"is_solid", stand) and not scene.get(&"terrain").call(&"is_occupied", stand):
							best = at
							nearest = far
				var player: Node2D = scene.get(&"player")
				player.get(&"motor").call(&"place", best + Vector2i(0, 2))
				player.call(&"sync_from_motor")
				player.call(&"face", Vector2.UP)
				await _frames(6)
				scene.call(&"open_build")
				for tries: int in 40:
					if build.get(&"chosen") == &"clay_wall":
						break
					build.call(&"step", 1)
				build.call(&"point_at", best)
				print("tools/capture: the full map's words at %s: %s" % [best, build.call(&"why_not")])
				await _frames(4)
		_:
			await _frames(3)


## What an "n9:" shot (the scavenged weapons) needs before its area loads: the weapons and
## which is in hand, or only the Wooden Sword where they still lie, or the workbench's makings.
func _set_up_n9(game_state: Node, what: String) -> void:
	game_state.call(&"set_flag", &"took_wooden_sword", true)
	if what in ["lie", "take"]:
		game_state.call(&"add_item", &"wooden_sword", 1)
		return
	if N9_STOCK.has(what):
		game_state.call(&"add_item", &"wooden_sword", 1)
		for item: Array in N9_STOCK[what]:
			game_state.call(&"add_item", item[0], item[1])
		return
	for item: Array in N9_ARMS:
		game_state.call(&"add_item", item[0], item[1])
	var in_hand: Dictionary = {"plough": &"plough_blade", "pike": &"harrow_pike", "bow": &"spring_bow", "arrow": &"spring_bow",
		"bar": &"harrow_pike", "pack": &"plough_blade"}
	game_state.call(&"equip", in_hand.get(what, &""))


## What an "n10:" shot (settlements and the new story, the wasteland pivot's N10) needs before
## its area loads: the main quest's stage ("stage:<id>" and "log:<id>"), friendship with the new
## people, Oda's favour begun, the hour, or the flag the ending sets.
func _set_up_n10(game_state: Node, what: String) -> void:
	var clock: RefCounted = game_state.call(&"day_clock")
	var quests: Node = root.get_node("Quests")
	# "<what>@<stage>": the main quest stands at that stage, so the tracker shows where the
	# story would be when the shot's moment comes.
	var stage: String = what.get_slice("@", 1) if what.contains("@") else ""
	what = what.get_slice("@", 0)
	if what.begins_with("stage:") or what.begins_with("log:"):
		stage = what.get_slice(":", 1)
	if stage != "":
		game_state.call(&"add_item", &"flask", 1)
		for flag: StringName in [&"took_flask", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"planted_first_crop"]:
			game_state.call(&"set_flag", flag, true)
		if stage in ["keep", "rest", "crypt", "done"]:
			game_state.call(&"set_flag", &"keep_gate_open", true)
		if stage in ["rest", "crypt", "done"]:
			game_state.call(&"set_flag", &"keep_warden_beaten", true)
		game_state.call(&"set_quest_stage", &"a_place_of_your_own", StringName(stage))
		quests.call(&"refresh")
	if what.begins_with("stage:") or what.begins_with("log:"):
		return
	match what:
		"who":
			game_state.call(&"set_flag", &"met_gleaners", true)
		"nell":
			game_state.call(&"set_flag", &"met_gleaners", true)
			game_state.call(&"add_friendship", &"nell", 8)
		"trust":
			game_state.call(&"set_flag", &"met_gleaners", true)
			game_state.call(&"add_friendship", &"gleaner_maud", 8)
			game_state.call(&"add_friendship", &"nell", 8)
		"basket", "eggs":
			game_state.call(&"set_flag", &"met_gleaners", true)
			if what == "basket":
				(quests.get(&"runner") as RefCounted).call(&"start", &"eggs_for_tilda")
				quests.call(&"refresh")
		"hod":
			game_state.call(&"add_friendship", &"liftkeeper_hod", 8)
		"bram", "engine":
			game_state.call(&"set_flag", &"planted_first_crop", true)
		"lantern":
			game_state.call(&"add_item", &"lantern", 1)
		"dark", "lit":
			game_state.call(&"set_time", float(clock.call(&"in_day", "22:00")))
			if what == "lit":
				game_state.call(&"set_flag", &"crypt_shade_beaten", true)
		"friends":
			for friend: Array in [[&"gleaner_maud", 9], [&"nell", 13], [&"liftkeeper_hod", 5], [&"elder_bram", 12], [&"wenna", 20], [&"pip", 14]]:
				game_state.call(&"add_friendship", friend[0], friend[1])
		"favours":
			var runner: RefCounted = quests.get(&"runner")
			for quest_id: StringName in [&"eggs_for_tilda", &"market_day", &"lost_shuttle", &"slime_bounty"]:
				runner.call(&"start", quest_id)
			quests.call(&"refresh")


## What an "n10:" shot does once its area has stood a moment: nothing ("plain"), the quest log
## opened at the main quest, a right click on who or what he faces, and the answer that leads
## to the words the shot is of.
func _act_on_n10(scene: Node, _game_state: Node, what: String) -> void:
	var hud: Node = scene.get(&"hud")
	what = what.get_slice("@", 0)
	if what == "log" or what.begins_with("log:") or what == "favours":
		scene.call(&"open_pause_menu")
		hud.get(&"pause_menu").call(&"choose", &"quests")
		if what == "favours":
			hud.get(&"pause_menu").get(&"quest_log").call(&"move_cursor", 1)
		await _frames(2)
		return
	if what == "friends":
		scene.call(&"open_pause_menu")
		hud.get(&"pause_menu").call(&"choose", &"friends")
		await _frames(2)
		return
	if what == "last":
		# The crypt's closing words, at their second line (the first says the Pall is gone).
		scene.set(&"travel", func(_path: String) -> void: pass)
		scene.call(&"open_dialogue", &"ending_crypt")
		hud.get(&"dialogue").call(&"confirm")
		await _frames(4)
		return
	if what in ["plain", "dark", "lit"] or what.begins_with("stage:"):
		await _frames(4)
		return
	scene.call(&"interact")
	var answers: Dictionary = {"who": "Who are the gleaners?", "basket": "Eggs from Farmer Oda.", "engine": "What lamp?",
		"eggs": "Need a hand with anything?"}
	if answers.has(what):
		_answer_n10(hud.get(&"dialogue"), answers[what])
	await _frames(4)


## Picks the answer that reads `text` in the conversation showing (says so if it is not there).
func _answer_n10(box: Node, text: String) -> void:
	var options: PackedStringArray = box.call(&"shown_options")
	var index: int = options.find(text)
	if index < 0:
		push_error("tools/capture: no answer '%s' among %s" % [text, options])
		return
	box.call(&"move_cursor", index - int(box.get(&"selected")))
	box.call(&"confirm")


## What an "n9:" shot does once its area has stood a moment: a blade caught as it strikes, the
## Spring Bow at full draw (its loose is 0.25 s in) or its arrow in the air, the workbench's
## list at a line, the Pack, or the blade taken from where it lies.
func _act_on_n9(scene: Node, _game_state: Node, what: String) -> void:
	var player: Node = scene.get(&"player")
	match what:
		"plough", "pike":
			await _frames(4)
			player.call(&"swing")
			await create_timer(0.17).timeout
		"bow":
			await _frames(4)
			scene.call(&"use_item")
			await create_timer(0.2).timeout
		"arrow":
			await _frames(4)
			scene.call(&"use_item")
			await create_timer(0.42).timeout
		"bench", "short":
			scene.call(&"open_craft")
			var bench: Node = scene.get(&"hud").get(&"craft_menu")
			# The list shows six lines: at its last, the Shard Arrows, the four new ones are in sight.
			var wanted: String = "shard_arrows" if what == "bench" else "harrow_pike"
			var lines: Array = bench.call(&"entries")
			for line: int in lines.size():
				if str((lines[line] as Dictionary).get("id", "")) == wanted:
					bench.call(&"move_cursor", line)
					break
			await _frames(4)
		"pack":
			scene.call(&"open_item_menu")
			var pack: Node = scene.get(&"hud").get(&"item_menu")
			if str(pack.get(&"list")) != "pack":
				pack.call(&"switch_list")
			await _frames(4)
		"take":
			await _frames(4)
			scene.call(&"interact")
			await _frames(20)
		_:
			await _frames(6)


## What an "n8:" shot (the Ploughlands) needs before its area loads: the shovel and dug earth,
## or the camp, whole or wanting one wall, and for one the hour.
func _set_up_n8(game_state: Node, what: String) -> void:
	var clock: RefCounted = game_state.call(&"day_clock")
	match what:
		"sign", "search":
			return
		"limit":
			game_state.call(&"add_item", &"clay_wall", 6)
			return
		"dug":
			game_state.call(&"add_item", &"shovel", 1)
			game_state.call(&"equip", &"shovel")
			for cell: Vector2i in N8_DUG:
				game_state.call(&"dig", &"ploughlands", cell)
			return
	for row: Array in N8_CAMP:
		for cell: Vector2i in row[1]:
			if what == "ghost" and cell == Vector2i(9, 27):
				continue
			game_state.call(&"add_item", row[0], 1)
			game_state.call(&"set_down", &"ploughlands", cell, row[0])
	for item: Array in [[&"clay_wall", 9], [&"plate_wall", 4], [&"plank_door", 1], [&"dirt_path", 6]]:
		game_state.call(&"add_item", item[0], item[1])
	if what == "night":
		game_state.call(&"set_time", float(clock.call(&"in_day", "22:00")))


## What an "n8:" shot does once its area has stood a moment.
func _act_on_n8(scene: Node, game_state: Node, what: String) -> void:
	var build: Node = scene.get(&"build")
	match what:
		"sign", "search":
			scene.call(&"interact")
			await _frames(4)
		"dug":
			scene.call(&"use_item")
			await create_timer(0.8).timeout
		"ghost":
			scene.call(&"open_build")
			for tries: int in 40:
				if build.get(&"chosen") == &"clay_wall":
					break
				build.call(&"step", 1)
			build.call(&"point_at", Vector2i(9, 27))
			await _frames(4)
		"limit":
			# All the map holds, each set down as play sets it; then build mode at a cell whose
			# only fault is that the map is full.
			var most: int = int(game_state.call(&"most_things", &"ploughlands"))
			var filled: int = (load(CAMP_FILL) as GDScript).call(&"fill", game_state, scene, most)
			print("tools/capture: %d things set down on the Ploughlands (they hold %d)." % [filled, most])
			await _frames(4)
			var wall: Dictionary = root.get_node("DataRegistry").call(&"get_item", &"clay_wall")
			var grid: RefCounted = scene.get(&"grid")
			var size: Vector2i = grid.get(&"size")
			var from: Vector2i = scene.get(&"player").get(&"motor").get(&"cell")
			var best: Vector2i = from
			var nearest: int = 9999
			for y: int in size.y - 2:
				for x: int in size.x:
					var at: Vector2i = Vector2i(x, y)
					var stand: Vector2i = at + Vector2i(0, 2)
					var far: int = absi(x - from.x) + absi(y - from.y)
					if far < nearest and Placement.why_not(wall, build.call(&"site_at", at)) == Placement.FULL_WORDS \
							and not grid.call(&"is_solid", stand) and not scene.get(&"terrain").call(&"is_occupied", stand):
						best = at
						nearest = far
			var player: Node2D = scene.get(&"player")
			player.get(&"motor").call(&"place", best + Vector2i(0, 2))
			player.call(&"sync_from_motor")
			player.call(&"face", Vector2.UP)
			await _frames(6)
			scene.call(&"open_build")
			for tries: int in 40:
				if build.get(&"chosen") == &"clay_wall":
					break
				build.call(&"step", 1)
			build.call(&"point_at", best)
			print("tools/capture: the full map's words at %s: %s" % [best, build.call(&"why_not")])
			await _frames(4)
		_:
			await _frames(3)


## What a "b:" shot needs before its area loads: ground cleared, materials, the buildings set
## down (and a morning, so they stand), and what is in them.
func _set_up_buildings(game_state: Node, action: String) -> void:
	for patch: Rect2i in BUILT_CLEARED:
		for x: int in range(patch.position.x, patch.end.x):
			for y: int in range(patch.position.y, patch.end.y):
				game_state.call(&"clear_debris", &"homestead", Vector2i(x, y))
	if action == "b:tab":
		# Farming 3 and a copper bar found: every plan is known; enough for the Well and the Silo.
		(game_state.get(&"skill_points") as Dictionary)[&"farming"] = 25
		for item: Array in [[&"stone", 50], [&"wood", 30], [&"fibre", 20], [&"copper_bar", 3], [&"coin", 300]]:
			game_state.call(&"add_item", item[0], item[1])
		return
	if action.begins_with("b:ghost"):
		game_state.call(&"add_item", &"coop_kit", 1)
		return
	if action == "b:site":
		game_state.call(&"add_item", &"coop_kit", 1)
		game_state.call(&"set_down_kit", &"homestead", Vector2i(33, 10), &"coop_kit")
		return
	if action == "b:room":
		return
	if action == "b:shed":
		for flag: StringName in [&"shed/furnace", &"shed/chest_a", &"shed/chest_b"]:
			game_state.call(&"set_flag", flag, true)
		game_state.call(&"light_furnace", &"iron_bar", 3, &"shed")
		return
	for id: StringName in BUILT:
		var kit: StringName = StringName("%s_kit" % id)
		game_state.call(&"add_item", kit, 1)
		game_state.call(&"set_down_kit", &"homestead", BUILT[id], kit)
	game_state.call(&"start_next_day")
	game_state.call(&"set_time", float((game_state.call(&"day_clock") as RefCounted).call(&"in_day", "22:00")) if action == "b:night" else NOON)
	if action == "b:big":
		var land: RefCounted = game_state.call(&"homestead")
		for id: StringName in [&"coop", &"barn"]:
			land.call(&"upgrade", id, game_state.get(&"day"))
		game_state.call(&"start_next_day")
		game_state.call(&"set_time", NOON)
	if action == "b:moved":
		game_state.call(&"move_building", &"homestead", &"shed", SHED_MOVED)
	if action == "b:fill":
		for item: Array in [[&"watering_can", 1], [&"water", 2]]:
			game_state.call(&"add_item", item[0], item[1])
		game_state.call(&"equip", &"watering_can")
	if action == "b:hay":
		game_state.call(&"add_item", &"hay", 12)
	if action == "b:demolish":
		game_state.call(&"add_item", &"wood", 30)
	# The morning's news is not what these shots show.
	game_state.set(&"morning_news", PackedStringArray())


## What a "b:" shot does once its area has loaded.
## A stone lying on a cell of grass that has a detail, and build mode's ghost on another, near
## the hero (the warm-ground plan, step 3): neither shows the detail under it.
func _show_ground_detail(scene: Node) -> void:
	var detail: Node = scene.get(&"ground_detail")
	var height: TileMapLayer = scene.get(&"height_layer")
	var hero: Vector2i = Vector2i(30, 15)
	# Grass with details, below the road and west of the field, nearest the hero first.
	var shown: Array[Vector2i] = []
	for y: int in range(hero.y + 2, hero.y + 8):
		for x: int in range(hero.x - 12, hero.x - 8):
			if height.get_cell_atlas_coords(Vector2i(x, y)) == Vector2i.ZERO and detail.call(&"shown_at", Vector2i(x, y)) != &"":
				shown.append(Vector2i(x, y))
	if shown.size() < 2:
		push_warning("capture: too few ground details near the hero")
		return
	var ghost: Vector2i = shown[1]
	for cell: Vector2i in shown:
		if absi(cell.x - shown[0].x) + absi(cell.y - shown[0].y) >= 2:
			ghost = cell
			break
	var drop: Node2D = load("res://gameplay/interactables/item_drop.gd").new()
	drop.set(&"item_id", &"stone")
	drop.position = Vector2(shown[0] * 16)
	scene.get(&"interactables").add_child(drop)
	scene.call(&"open_build")
	scene.get(&"build").call(&"point_at", ghost)
	await _frames(3)


func _act_on_buildings(scene: Node, action: String) -> void:
	if action == "b:tab":
		# The "Build" tab, the cursor on the Coop, whose needs show what is short.
		scene.call(&"open_craft")
		var bench: Node = scene.get(&"hud").get(&"craft_menu")
		bench.call(&"show_tab", "build")
		bench.call(&"move_cursor", 2)
		await _frames(2)
	elif action.begins_with("b:ghost"):
		var at: PackedStringArray = action.trim_prefix("b:ghost:").split(",")
		scene.call(&"open_build")
		var mode: Node = scene.get(&"build")
		while mode.get(&"chosen") != &"coop_kit":
			mode.call(&"step", 1)
		_point(mode, Vector2i(int(at[0]), int(at[1])))
		await _frames(3)
		_point(mode, Vector2i(int(at[0]), int(at[1])))
		await _frames(1)
	elif action == "b:fill":
		scene.call(&"use_item")
		await _frames(7)
	elif action == "b:hay":
		scene.call(&"interact")
		await _frames(3)
	elif action == "b:demolish":
		scene.call(&"open_build")
		var hand: Node = scene.get(&"build")
		while hand.get(&"chosen") != &"hand":
			hand.call(&"step", 1)
		_point(hand, BUILT[&"coop"] + Vector2i(1, 1))
		await _frames(2)
		_point(hand, BUILT[&"coop"] + Vector2i(1, 1))
		hand.call(&"take_up")
		hand.call(&"take_up")
		await _frames(3)
	else:
		await _frames(2)


## What an "f:" shot needs before its area loads: three marks with Tilda or Oda, what each
## teaches or asks at two done with, and for "done" the favour taken and its want met (six eggs;
## a coop set down yesterday, standing this morning), at noon.
func _set_up_favour(game_state: Node, action: String) -> void:
	var parts: PackedStringArray = action.split(":")
	var who: StringName = StringName(parts[2])
	game_state.call(&"add_friendship", who, 12)
	game_state.call(&"set_flag", &"recipe/carrot_cake", true)
	# Oda's wheat was brought long ago: finished, and nothing said of it now.
	(game_state.get(&"quests") as Dictionary)[&"seed_stock"] = &"done"
	(game_state.get(&"flags") as Dictionary)[&"quest/seed_stock/complete"] = true
	if parts[1] == "done" and who == &"tilda":
		(game_state.get(&"quests") as Dictionary)[&"market_day"] = &"bring"
		game_state.call(&"add_item", &"egg", 6)
	if parts[1] == "done" and who == &"farmer_oda":
		(game_state.get(&"quests") as Dictionary)[&"a_roof_for_the_flock"] = &"build"
		game_state.call(&"add_item", &"coop_kit", 1)
		game_state.call(&"set_down_kit", &"homestead", Vector2i(32, 10), &"coop_kit")
		game_state.call(&"start_next_day")
	var clock: Object = game_state.call(&"day_clock")
	game_state.call(&"set_time", float(clock.call(&"in_day", "12:00")))


## What an "a:" shot needs before its area loads: the farm of ANIMALS, its herd and what each
## has ready, the hour, and what he carries.
func _set_up_animals(game_state: Node, action: String) -> void:
	for patch: Rect2i in ANIMALS["cleared"]:
		for x: int in range(patch.position.x, patch.end.x):
			for y: int in range(patch.position.y, patch.end.y):
				game_state.call(&"clear_debris", &"homestead", Vector2i(x, y))
	var standing: Dictionary = ANIMALS["standing"]
	for building: StringName in standing:
		var kit: StringName = StringName("%s_kit" % building)
		game_state.call(&"add_item", kit, 1)
		game_state.call(&"set_down_kit", &"homestead", standing[building], kit)
	game_state.call(&"start_next_day")
	game_state.set(&"morning_news", PackedStringArray())
	var homestead: RefCounted = game_state.call(&"homestead")
	for pen: Array in ANIMALS["pens"]:
		var ground: Rect2i = pen[0]
		var ring: Rect2i = ground.grow(1)
		for x: int in range(ring.position.x, ring.end.x):
			for y: int in range(ring.position.y, ring.end.y):
				var at: Vector2i = Vector2i(x, y)
				if not ground.has_point(at) and game_state.call(&"building_covering", &"homestead", at) == &"":
					homestead.call(&"set_down", at, &"standing", &"gate" if at == pen[1] else &"fence")
	# Oda's list buys a hen: the coop has room for one more.
	for kind: StringName in (ANIMALS["herd"] as Array).slice(1 if action == "a:oda" else 0):
		homestead.call(&"add_animal", kind)
	for index: int in ANIMALS["ready"]:
		(homestead.call(&"animal", index) as Dictionary)["ready"] = true
	homestead.set(&"hay", 24)
	var clock: RefCounted = game_state.call(&"day_clock")
	game_state.call(&"set_time", float(clock.call(&"in_day", "21:00" if action == "a:night" else "12:00")))
	match action:
		"a:oda":
			game_state.call(&"add_item", &"coin", 300)
		"a:silo":
			game_state.call(&"add_item", &"hay", 12)
		"a:hearth":
			for item: Array in [[&"egg", 4], [&"milk", 1], [&"mushroom", 1]]:
				game_state.call(&"add_item", item[0], item[1])
		"a:dishes":
			for item: Array in [[&"fried_egg", 2], [&"omelette", 1], [&"custard", 1], [&"egg", 3], [&"milk", 1]]:
				game_state.call(&"add_item", item[0], item[1])
			game_state.call(&"set_energy", 40.0)
		"a:tilda":
			for item: Array in [[&"coin", 20], [&"egg", 6], [&"milk", 2], [&"wool", 3], [&"cloth", 2], [&"turnip", 2]]:
				game_state.call(&"add_item", item[0], item[1])
		"a:blanket":
			game_state.call(&"set_flag", &"home/blanket", true)
			game_state.call(&"set_flag", &"home/rug", true)
		"a:weave":
			game_state.call(&"add_item", &"wool", 5)


## What an "a:" shot does once its area has loaded.
func _act_on_animals(scene: Node, action: String) -> void:
	if action == "a:oda":
		scene.call(&"open_shop", &"oda", &"buy")
		scene.get(&"hud").get(&"shop_menu").call(&"confirm")
		await _frames(2)
	elif action in ["a:farm", "a:night"]:
		# Long enough for some of them to wander off where they were put.
		await create_timer(2.5).timeout
	elif action == "a:sheep":
		var herd: Node = scene.get(&"animals")
		var sheep: Node2D = herd.call(&"animal", 4)
		var motion: RefCounted = sheep.get(&"motion")
		motion.set(&"position", Vector2(7 * 16 + 8, 13 * 16 + 8))
		sheep.position = motion.get(&"position")
		herd.set_process(false)
		await _frames(3)
	elif action == "a:silo":
		scene.call(&"interact")
		await _frames(3)
	elif action == "a:hearth":
		scene.call(&"interact")
		# The cursor on the Custard, so the Fried Egg shows beneath it.
		scene.get(&"hud").get(&"dialogue").call(&"move_cursor", 2)
		await _frames(2)
	elif action == "a:dishes":
		scene.call(&"open_item_menu")
		await _frames(2)
	elif action == "a:tilda":
		scene.call(&"open_shop", &"tilda", &"sell")
		var counter: Node = scene.get(&"hud").get(&"shop_menu")
		# A bolt of cloth sold, so the line that says so shows.
		counter.call(&"move_cursor", 4)
		counter.call(&"confirm")
		await _frames(2)
	elif action == "a:weave":
		scene.call(&"open_craft")
		var bench: Node = scene.get(&"hud").get(&"craft_menu")
		bench.call(&"move_cursor", 13)
		bench.call(&"confirm")
		await _frames(2)
	else:
		await _frames(3)


## Puts build mode's ghost on `cell`, and the window's own mouse pointer there too: in a window
## the pointer is real, and wherever it is over the game the ghost goes.
func _point(mode: Node, cell: Vector2i) -> void:
	mode.call(&"point_at", cell)
	var screen: Vector2 = (mode as Node2D).get_global_transform_with_canvas() * (Vector2(cell * 16) + Vector2(8, 8))
	root.warp_mouse(screen)
	mode.call(&"point_at", cell)


## The film shots (FILMS), or only those named.
func _film(out_dir: String, names: PackedStringArray) -> void:
	var game_state: Node = root.get_node("GameState")
	for film: Array in FILMS:
		if not names.is_empty() and not names.has(film[0]):
			continue
		game_state.call(&"clear")
		game_state.call(&"new_game")
		(game_state.call(&"mine") as RefCounted).set(&"number", 1)
		game_state.call(&"set_time", NOON)
		root.get_node("Quests").call(&"refresh")
		_set_up_film(game_state, str(film[3]))
		var scene: Node = (load(WorldPaths.scene_for(&"homestead")) as PackedScene).instantiate()
		root.add_child(scene)
		var player: Node2D = scene.get(&"player")
		(player.get(&"motor") as PlayerMotor).place(film[1])
		player.call(&"face", film[2])
		# The new hero's camera is the one that shows, whatever was there before.
		player.get_node("Camera2D").call(&"make_current")
		# An animal of the herd put before him (a sheep with wool, a hen with nothing), held still.
		if str(film[3]) in ["a:sheep", "a:hen"]:
			var herd: Node = scene.get(&"animals")
			var animal: Node2D = herd.call(&"animal", 4 if film[3] == "a:sheep" else 1)
			var motion: RefCounted = animal.get(&"motion")
			motion.set(&"position", Vector2((film[1] + Vector2i(1, 0)) * 16) + Vector2(8, 8))
			animal.position = motion.get(&"position")
			herd.set_process(false)
		await _frames(30)
		var pictures: Array[Image] = []
		for blow: int in int(film[5]):
			if MOVE_FILMS.has(str(film[4])):
				pictures.append_array(await _move_film(player, str(film[4]), film[2]))
				continue
			if ATTACK_FILMS.has(str(film[4])):
				pictures.append_array(await _attack_film(player, str(film[4]), film[2]))
				continue
			if str(film[4]) == "facings":
				pictures.append_array(await _facings_film(scene, player, str(film[3])))
				continue
			match str(film[4]):
				"use":
					scene.call(&"use_item")
				"swing":
					player.call(&"swing")
				"interact":
					scene.call(&"interact")
			for i: int in int(LONG_FILMS.get(str(film[3]), FILM_PICTURES)):
				await create_timer(FILM_EVERY).timeout
				pictures.append(_film_picture(player))
			await create_timer(0.15).timeout
		_save_film(pictures, out_dir.path_join("film_%s.png" % film[0]))
		scene.queue_free()
		await _frames(3)
	for what: String in CHARGER_FILMS:
		if not names.is_empty() and not names.has("charger_" + what):
			continue
		var set_up: Array = await _charger_scene(game_state, what)
		var pictures: Array[Image] = []
		var view: Rect2 = Rect2(GridBody.cell_center(CHARGER_FILMS[what][4]) - Vector2(CHARGER_VIEW) / 2.0, Vector2(CHARGER_VIEW))
		await _charger_play(what, set_up, float(CHARGER_FILMS[what][3]), func() -> void: pictures.append(_area_picture(set_up[0], view)))
		_save_grid(pictures, out_dir.path_join("film_charger_%s.png" % what), Vector2i(CHARGER_VIEW) * CHARGER_ZOOM, CHARGER_COLUMNS)
		(set_up[0] as Node).queue_free()
		await _frames(3)


## Floor 5 with a Cragboar (CHARGER_FILMS[what]), the hero carrying the sword and the Wooden
## Shield, the floor's own monsters taken out; or (a film naming its floor) that floor as it
## stands, with its own Cragboar. The Cragboar waits (its thinking stopped) until
## _charger_play(). Returns [area, hero, Cragboar].
func _charger_scene(game_state: Node, what: String) -> Array:
	var film: Array = CHARGER_FILMS[what]
	game_state.call(&"clear")
	game_state.call(&"new_game")
	(game_state.call(&"mine") as RefCounted).set(&"number", 1)
	game_state.call(&"set_time", NOON)
	root.get_node("Quests").call(&"refresh")
	for item: StringName in [&"wooden_sword", &"wooden_shield"]:
		game_state.call(&"add_item", item, 1)
	game_state.call(&"set_flag", &"took_wooden_sword", true)
	var place: StringName = film[5] if film.size() > 5 else &"quarry_5"
	game_state.call(&"update_player", place, film[0])
	var scene: Node = (load(WorldPaths.scene_for(place)) as PackedScene).instantiate()
	var interactables: Node = scene.get_node(^"Interactables")
	var boar: Node2D = interactables.get_node_or_null(^"Cragboar")
	if film.size() <= 5:
		for monster: String in FLOOR_5_MONSTERS:
			var node: Node = interactables.get_node_or_null(NodePath(monster))
			if node != null:
				interactables.remove_child(node)
				node.free()
		boar = (load("res://gameplay/enemies/enemy.tscn") as PackedScene).instantiate()
		boar.set(&"enemy_id", &"cragboar")
		boar.name = "Cragboar"
		boar.position = GridBody.cell_center(film[2])
		interactables.add_child(boar)
	root.add_child(scene)
	var player: Node2D = scene.get(&"player")
	(player.get(&"motor") as PlayerMotor).place(film[0])
	player.call(&"face", film[1])
	player.get_node("Camera2D").call(&"make_current")
	boar.set_physics_process(false)
	await _frames(30)
	return [scene, player, boar]


## Lets the Cragboar go and plays `seconds`, the hero doing what the film `what` asks; `picture`
## is called every CHARGER_EVERY seconds (and once at the end).
func _charger_play(what: String, set_up: Array, seconds: float, picture: Callable) -> void:
	var player: Node2D = set_up[1]
	var boar: Node2D = set_up[2]
	var brain: RefCounted = boar.get(&"brain")
	var done: Dictionary = {}
	if what == "shield":
		Input.action_press(&"block")
		await _frames(6)
	boar.set_physics_process(true)
	var elapsed: float = 0.0
	while elapsed < seconds:
		# The floors' films are played as the dodge is.
		match "dodge" if what.begins_with("floor") else what:
			"dodge":
				if elapsed >= 0.2 and not done.has("up"):
					done["up"] = true
					Input.action_press(&"move_up")
				if elapsed >= 0.4 and not done.has("still"):
					done["still"] = true
					Input.action_release(&"move_up")
					player.call(&"face", Vector2.LEFT)
				if bool(brain.call(&"is_open")) and not done.has("struck"):
					done["struck"] = elapsed
					player.call(&"swing")
			"shield":
				if bool(brain.call(&"is_dazed")) and not done.has("dazed"):
					done["dazed"] = elapsed
					Input.action_release(&"block")
				if done.has("dazed") and elapsed >= float(done["dazed"]) + 0.15 and not done.has("first"):
					done["first"] = true
					player.call(&"swing")
				if done.has("dazed") and elapsed >= float(done["dazed"]) + 0.75 and not done.has("second"):
					done["second"] = true
					player.call(&"swing")
		picture.call()
		await create_timer(CHARGER_EVERY).timeout
		elapsed += CHARGER_EVERY
	Input.action_release(&"block")
	Input.action_release(&"move_up")


## The picture on screen of `view` (area px), enlarged CHARGER_ZOOM times.
func _area_picture(scene: Node, view: Rect2) -> Image:
	var image: Image = root.get_texture().get_image()
	var scale: float = image.get_width() / 640.0
	var canvas: Transform2D = (scene as Node2D).get_viewport().get_canvas_transform()
	var corner: Vector2i = Vector2i((canvas * view.position * scale).round())
	var size: Vector2i = Vector2i((view.size * canvas.get_scale() * scale).round())
	corner.x = clampi(corner.x, 0, image.get_width() - size.x)
	corner.y = clampi(corner.y, 0, image.get_height() - size.y)
	var part: Image = image.get_region(Rect2i(corner, size))
	part.resize(int(view.size.x) * CHARGER_ZOOM, int(view.size.y) * CHARGER_ZOOM, Image.INTERPOLATE_NEAREST)
	part.convert(Image.FORMAT_RGBA8)
	return part


func _save_grid(pictures: Array[Image], path: String, side: Vector2i, columns: int) -> void:
	var grid: Image = Image.create(columns * (side.x + 4), ceili(pictures.size() / float(columns)) * (side.y + 4), false, Image.FORMAT_RGBA8)
	grid.fill(Color(0.1, 0.1, 0.1))
	for i: int in pictures.size():
		grid.blit_rect(pictures[i], Rect2i(Vector2i.ZERO, side), Vector2i((i % columns) * (side.x + 4), (i / columns) * (side.y + 4)))
	print("tools/capture: %s (%s)" % [path, error_string(grid.save_png(path))])


## Presses the sword's button as `what` (a key of ATTACK_FILMS) wants, facing `facing`, and takes
## its pictures, FILM_EVERY seconds apart.
func _attack_film(player: Node2D, what: String, facing: Vector2) -> Array[Image]:
	var pictures: Array[Image] = []
	var move: StringName = &"move_up"
	if facing.x != 0.0:
		move = &"move_right" if facing.x > 0.0 else &"move_left"
	elif facing.y > 0.0:
		move = &"move_down"
	match what:
		"lunge":
			Input.action_press(&"sprint")
			Input.action_press(move)
			await _frames(8)
			player.call(&"swing")
			Input.action_release(move)
			Input.action_release(&"sprint")
		"spin":
			Input.action_press(&"attack")
		"block", "block_behind":
			# F held (on a game before the shield there is no such key), then an arrow shot at
			# him from three cells off: before him, or behind him for "block_behind".
			if InputMap.has_action(&"block"):
				Input.action_press(&"block")
			await _frames(6)
			var from: Vector2 = facing * (-1.0 if what == "block_behind" else 1.0)
			var arrow: Node2D = (load("res://gameplay/enemies/arrow.gd") as GDScript).new()
			var area: Node = player.get_parent()
			arrow.call(&"setup", area.get(&"terrain"), -from, 1, 120.0)
			arrow.position = (player.get(&"motor") as PlayerMotor).position + from * 48.0
			(area.get(&"interactables") as Node).add_child(arrow)
		_:
			player.call(&"swing")
	for i: int in int(ATTACK_FILMS[what]):
		if what == "heavy" and i == 5:
			player.call(&"swing")
		if what == "spin" and i == 25:
			Input.action_release(&"attack")
		await create_timer(FILM_EVERY).timeout
		pictures.append(_film_picture(player))
	Input.action_release(&"attack")
	if InputMap.has_action(&"block"):
		Input.action_release(&"block")
	return pictures


## A blade or a bow in his paws each way he faces (N9): a slash, or a shot, down, up, left and
## right, FILM_COLUMNS pictures of each FACING_EVERY[what] apart, so a row of the grid is a
## facing from the stroke's start to its end.
func _facings_film(scene: Node, player: Node2D, what: String) -> Array[Image]:
	var pictures: Array[Image] = []
	for facing: Vector2 in [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]:
		player.call(&"face", facing)
		await _frames(6)
		if what == "spring":
			scene.call(&"use_item")
		else:
			player.call(&"swing")
		for i: int in FILM_COLUMNS:
			await create_timer(float(FACING_EVERY[what])).timeout
			pictures.append(_film_picture(player))
		await create_timer(0.6).timeout
	return pictures


## The hero walking, running or standing the way he faces (MOVE_FILMS[what]).
func _move_film(player: Node2D, what: String, facing: Vector2) -> Array[Image]:
	var pictures: Array[Image] = []
	var move: StringName = &"move_up"
	if facing.x != 0.0:
		move = &"move_right" if facing.x > 0.0 else &"move_left"
	elif facing.y > 0.0:
		move = &"move_down"
	if what == "run":
		Input.action_press(&"sprint")
	if what != "stand":
		Input.action_press(move)
	for i: int in int(MOVE_FILMS[what][0]):
		await create_timer(float(MOVE_FILMS[what][1])).timeout
		pictures.append(_film_picture(player))
	Input.action_release(move)
	Input.action_release(&"sprint")
	return pictures


## What a film's hero carries and the plot he works: the plot's clear corner tilled where he
## faces it, a ripe turnip for "ripe".
func _set_up_film(game_state: Node, what: String) -> void:
	if what.begins_with("a:"):
		_set_up_animals(game_state, "a:silo" if what == "a:silo" else "a:farm")
		return
	match what:
		"hoe":
			game_state.call(&"add_item", &"hoe", 1)
			game_state.call(&"equip", &"hoe")
		"pick", "copper_pick":
			var pick: StringName = &"pickaxe" if what == "pick" else &"copper_pickaxe"
			game_state.call(&"add_item", pick, 1)
			game_state.call(&"equip", pick)
		"sword", "shield":
			game_state.call(&"add_item", &"wooden_sword", 1)
			game_state.call(&"set_flag", &"took_wooden_sword", true)
			if what == "shield":
				game_state.call(&"add_item", &"wooden_shield", 1)
		"axe":
			game_state.call(&"add_item", &"axe", 1)
			game_state.call(&"equip", &"axe")
		"bow":
			game_state.call(&"add_item", &"bow", 1)
			game_state.call(&"add_item", &"arrow", 10)
			game_state.call(&"equip", &"bow")
		"plough", "pike":
			# A scavenged blade in hand (N9), the Wooden Sword in his pack as in play.
			var blade: StringName = &"plough_blade" if what == "plough" else &"harrow_pike"
			game_state.call(&"add_item", &"wooden_sword", 1)
			game_state.call(&"set_flag", &"took_wooden_sword", true)
			game_state.call(&"add_item", blade, 1)
			game_state.call(&"equip", blade)
		"spring":
			game_state.call(&"add_item", &"spring_bow", 1)
			game_state.call(&"add_item", &"shard_arrow", 20)
			game_state.call(&"equip", &"spring_bow")
		_:
			for item: Array in [[&"hoe", 1], [&"watering_can", 1], [&"turnip_seeds", 3], [&"sprinkler", 1]]:
				game_state.call(&"add_item", item[0], item[1])
			if what == "can":
				game_state.call(&"add_item", &"water", 5)
			for cell: Vector2i in [Vector2i(3, 1), Vector2i(2, 0), Vector2i(2, 1), Vector2i(4, 1), Vector2i(4, 2)]:
				game_state.call(&"till_soil", cell)
			if what == "ripe":
				(game_state.call(&"farm") as Farm).load_saved({"cells": {"3,1": {"watered": true, "crop": "turnip", "stage": 3}}})
				root.get_node("EventBus").emit_signal(&"farm_changed")
			var equip: Dictionary = {"can": &"watering_can", "can_empty": &"watering_can", "seed": &"turnip_seeds", "sprinkler": &"sprinkler", "ripe": &"hoe"}
			game_state.call(&"equip", equip[what])


## The picture on screen round the hero, enlarged FILM_ZOOM times.
func _film_picture(player: Node2D) -> Image:
	var image: Image = root.get_texture().get_image()
	var scale: int = maxi(1, image.get_width() / 640)
	var size: int = FILM_CROP * scale
	var corner: Vector2i = Vector2i(player.get_global_transform_with_canvas().origin * scale) - Vector2i(size / 2, size * 5 / 8)
	corner.x = clampi(corner.x, 0, image.get_width() - size)
	corner.y = clampi(corner.y, 0, image.get_height() - size)
	var part: Image = image.get_region(Rect2i(corner, Vector2i(size, size)))
	part.resize(FILM_CROP * FILM_ZOOM, FILM_CROP * FILM_ZOOM, Image.INTERPOLATE_NEAREST)
	part.convert(Image.FORMAT_RGBA8)
	return part


func _save_film(pictures: Array[Image], path: String) -> void:
	var side: int = FILM_CROP * FILM_ZOOM
	var grid: Image = Image.create(FILM_COLUMNS * (side + 4), ceili(pictures.size() / float(FILM_COLUMNS)) * (side + 4), false, Image.FORMAT_RGBA8)
	grid.fill(Color(0.1, 0.1, 0.1))
	for i: int in pictures.size():
		grid.blit_rect(pictures[i], Rect2i(Vector2i.ZERO, Vector2i(side, side)), Vector2i((i % FILM_COLUMNS) * (side + 4), (i / FILM_COLUMNS) * (side + 4)))
	print("tools/capture: %s (%s)" % [path, error_string(grid.save_png(path))])


func _save(out_dir: String, shot_name: String) -> void:
	var path: String = out_dir.path_join("%s.png" % shot_name)
	var error: Error = root.get_texture().get_image().save_png(path)
	print("tools/capture: %s (%s)" % [path, error_string(error)])


## Stands the hero beside the first rock of Ember Ore that has open ground beside it, facing it
## (the lava cavern plan's step 2: which rocks hold it is the day's roll).
func _face_ember_ore(scene: Node) -> void:
	var grid: RefCounted = scene.get(&"grid")
	var terrain: RefCounted = scene.get(&"terrain")
	for rock: Node2D in scene.call(&"rocks"):
		if rock.get(&"kind") != &"ember_ore":
			continue
		var cell: Vector2i = rock.call(&"cell")
		for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.UP]:
			var at: Vector2i = cell + side
			if grid.call(&"in_bounds", at) and not grid.call(&"is_solid", at) and not terrain.call(&"is_occupied", at):
				var player: Node = scene.get(&"player")
				player.get(&"motor").call(&"place", at)
				player.call(&"face", Vector2(-side))
				player.call(&"sync_from_motor")
				await _frames(4)
				return


func _frames(count: int) -> void:
	for i: int in count:
		await process_frame
