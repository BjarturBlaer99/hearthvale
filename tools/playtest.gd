extends SceneTree
## Starts the game partway through, for trying one part by hand without playing up to it.
## Needs a window:
##   godot --path . -s res://tools/playtest.gd -- <scenario>
## Scenarios are below. Saving in a scenario goes to a slot of its own, emptied at each
## start, so it never overwrites the player's own game. A -s script compiles before the
## autoloads exist, so GameState and SaveSystem are looked up at runtime.

##
## "full" is the whole game for a playtest (docs/progress/H15-playtest.md):
##   godot --path . -s res://tools/playtest.gd -- full [fresh]
## It opens the title screen on a save slot of its own, so there's no Continue until this
## playtest has saved, and the slot is kept between runs so a session can stop and go on
## ("fresh" empties it first). It writes down when things happen (areas entered, items first
## held, flags, quests, falls) with the time since the run began and the game's own clock, to
## the console and to user://playtests/playtest_<date and time>.log.

## The save slot scenarios use (the game's own is SaveSystem.GAME_SLOT; tests use 990 and up).
const PLAYTEST_SLOT: int = 900
## The whole-game playtest: its name on the command line, its save slot and where its logs go.
const FULL: String = "full"
const FULL_SLOT: int = 901
const TITLE_SCENE: String = "res://ui/title_screen.tscn"
## What fills a zone with things for a scenario that says "fill" (N7).
const CAMP_FILL: String = "res://tools/camp_fill.gd"
const ENEMY_SCENE: String = "res://gameplay/enemies/enemy.tscn"
const LOG_DIR: String = "user://playtests"
## Add this word to print every key pressed and what the words on screen were (to chase input bugs).
const KEYS: String = "keys"

## Each scenario: the area and cell to start in, items to hold, and flags to set. An hour
## after the scenario's name starts it at that time of day, energy=<n> with that much energy,
## skills=<level> with every skill at that level, and thirst=<n> with that much of the thirst
## bar (100 is full): -- village 19:30 energy=12 skills=3 thirst=20
## A scenario's "flags" came true long ago (no day is kept for them); its "today" flags came
## true this very day, for what waits a day on them (the crypt's bars). "day" is the day it is
## (the plot wakes that many mornings), "friends" the points of friendship with villagers, and
## "skills" the level of each skill it names (the rest begin at 1). "cleared" are rectangles of
## its area's cells whose overgrowth is gone already (the homestead's).
## "quests" are quests begun already, each at the stage it names.
const SCENARIOS: Dictionary = {
	# A late day: the sixth morning at home, the keep quiet and the crypt open, every villager
	# one liked gift short of two marks (when four ask a favour and three teach a recipe), and a
	# pack to give, cook and fight with. Add skills=3 for skills to match.
	"late": {
		"area": &"home",
		"cell": Vector2i(5, 5),
		"day": 6,
		"items": [[&"wooden_sword", 1], [&"bow", 1], [&"arrow", 20], [&"bomb", 5], [&"lantern", 1], [&"hoe", 1], [&"watering_can", 1],
			[&"coin", 60], [&"wild_berries", 6], [&"bread", 4], [&"pumpkin_pie", 2], [&"vegetable_stew", 2], [&"blossom_tea", 2],
			[&"cherry_blossom", 4], [&"mushroom_soup", 2], [&"carrot", 4], [&"wheat", 6], [&"pumpkin", 2], [&"potato", 2],
			[&"turnip", 3], [&"mushroom", 2]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"planted_first_crop",
			&"promised_elder_keep", &"keep_gate_open", &"keep_warden_beaten"],
		"friends": {&"elder_bram": 5, &"wenna": 5, &"tilda": 5, &"farmer_oda": 5, &"pip": 5, &"guard_rolf": 5, &"shepherd_edda": 5},
	},
	# In Hearthvale beside Pip, with a pack of things to give: something each villager likes and
	# plenty they don't. Elder Bram, Wenna and Tilda are indoors; Oda and Rolf stand in the
	# village; Edda is in the North Fields. One gift a villager a day: the bed at home ends one.
	"gifts": {
		"area": &"village",
		"cell": Vector2i(27, 26),
		"items": [[&"wooden_sword", 1], [&"wild_berries", 5], [&"bread", 3], [&"pumpkin_pie", 2], [&"vegetable_stew", 1],
			[&"blossom_tea", 2], [&"cherry_blossom", 4], [&"mushroom_soup", 2], [&"carrot", 3], [&"wheat", 3], [&"pumpkin", 1],
			[&"turnip", 4]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"planted_first_crop"],
	},
	# In Elder Bram's house with the tools taken and a first seed counted as planted: his quest
	# opens. The promise takes the chain off the keep's gate.
	"bram": {
		"area": &"elder_house",
		"cell": Vector2i(5, 6),
		"items": [[&"hoe", 1], [&"watering_can", 1], [&"turnip_seeds", 4]],
		"flags": [&"took_hoe", &"took_watering_can", &"took_first_seeds", &"planted_first_crop"],
	},
	# In the Old Wood below the keep's gate, with a sword but without Elder Bram's word: the
	# gate is chained.
	"gate": {
		"area": &"old_wood",
		"cell": Vector2i(19, 7),
		"items": [[&"wooden_sword", 1]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"planted_first_crop"],
	},
	# The Old Wood with 499 things set down across its zone, one short of all a map holds (the
	# wasteland pivot, N7; the measure sets the five hundredth down and takes it up):
	# 360 standing (fences, hedges, gates, benches, twenty lamp posts) and paths for the rest,
	# for the measure (`tools/perf.gd -- <dir> old_wood_500`) and a walk through a crowded map.
	"crowd": {
		"area": &"old_wood",
		"cell": Vector2i(19, 7),
		"items": [[&"wooden_sword", 1], [&"fence", 6]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"planted_first_crop"],
		"fill": 499,
	},
	# The same, with the costliest things: 120 watch fires, 20 lamp posts and 20 field chests
	# among walls and doors (`tools/perf.gd -- <dir> old_wood_fires`).
	"fires": {
		"area": &"old_wood",
		"cell": Vector2i(19, 7),
		"items": [[&"wooden_sword", 1], [&"clay_wall", 6]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"planted_first_crop"],
		"fill": 499,
		"lit": true,
	},
	# By the chapel's door on the day the Warden fell: the bars are down until he has slept (his
	# farmhouse is out the lane's west end, on his own land).
	"rest": {
		"area": &"village",
		"cell": Vector2i(23, 8),
		"items": [[&"wooden_sword", 1], [&"bow", 1], [&"arrow", 20], [&"bomb", 5]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"planted_first_crop",
			&"promised_elder_keep", &"keep_gate_open"],
		"today": [&"keep_warden_beaten"],
	},
	# At home by the hearth, a little tired, with bread, berries and the makings of tea: for
	# trying food and cooking.
	"kitchen": {
		"area": &"home",
		"cell": Vector2i(5, 3),
		"items": [[&"cherry_blossom", 4], [&"bread", 2], [&"wild_berries", 4], [&"coin", 20], [&"turnip", 3], [&"carrot", 1],
			[&"wheat", 3], [&"potato", 2], [&"pumpkin", 1], [&"mushroom", 2]],
		"flags": [],
	},
	# On the homestead's road above the field's clear corner, with the hoe, the watering can
	# (empty: the pond is in the south-west corner of the land), seeds of every crop, a sword and
	# the axe: for trying the farm. The bed in the farmhouse, up the path, ends a day.
	"farm": {
		"area": &"homestead",
		"cell": Vector2i(25, 15),
		"items": [[&"wooden_sword", 1], [&"hoe", 1], [&"watering_can", 1], [&"axe", 1], [&"turnip_seeds", 5], [&"carrot_seeds", 3],
			[&"wheat_seeds", 3], [&"potato_seeds", 3], [&"pumpkin_seeds", 2], [&"coin", 30]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"took_axe"],
	},
	# Arriving on the homestead by the lane from Hearthvale, with a sword, the axe (for logs and
	# stumps) and all three pickaxes (the plain one for rocks, the Copper for boulders, the Iron
	# for great boulders), the hoe, the can and a few seeds: for trying the land, clearing it, and
	# the farm's two tunes (add an hour for the night's: -- homestead 20:30).
	"homestead": {
		"area": &"homestead",
		"cell": Vector2i(37, 14),
		"items": [[&"wooden_sword", 1], [&"axe", 1], [&"pickaxe", 1], [&"copper_pickaxe", 1], [&"iron_pickaxe", 1], [&"hoe", 1],
			[&"watering_can", 1], [&"turnip_seeds", 5], [&"bread", 3], [&"coin", 30]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"took_axe"],
	},
	# On the homestead east of the farmhouse's door, where the ground is cleared (columns 29 to
	# 37, rows 8 to 13, and the strip below the road), with a stock of everything that can be set
	# down: for trying build mode. B opens it; the mouse points at a cell and the movement keys
	# move the ghost; a left click sets down and a right click takes up; the wheel and 1 to 9
	# choose (the hand, the bar's first slot, lifts a thing to move it); B, Tab or Esc leave.
	# A sword and the axe too, to clear more ground; wood, stone and coins for the workbench's "Place" tab
	# (in the farmhouse) and Tilda's hedges, flower beds and saplings. A lamp post lights at
	# 18:30 (-- build 18:20), and a sapling grows a stage with the bed's mornings.
	"build": {
		"area": &"homestead",
		"cell": Vector2i(30, 13),
		"items": [[&"wooden_sword", 1], [&"axe", 1], [&"fence", 40], [&"gate", 4], [&"dirt_path", 20], [&"stone_path", 20], [&"wood_path", 20],
			[&"wooden_flooring", 20], [&"stone_flooring", 20], [&"hedge", 12], [&"lamp_post", 4], [&"bench", 2],
			[&"flower_bed_red", 4], [&"flower_bed_yellow", 4], [&"flower_bed_blue", 4], [&"oak_sapling", 3], [&"cherry_sapling", 2],
			[&"wood", 20], [&"stone", 20], [&"coin", 60]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"took_axe"],
		"cleared": [Rect2i(29, 8, 9, 6), Rect2i(20, 16, 18, 1)],
	},
	# On the homestead with the coins, materials and skill to buy every building's plan at the
	# workbench (in the farmhouse, up the path), and the yard east of the house and the land west
	# of it cleared for them (the Homestead, phase 3). A pack's stack holds only so much (wood 30,
	# stone and fibre 50): the farmhouse's chest holds the rest. Bought, a plan is a kit: B opens
	# build mode, where it is set down; the bed brings the morning that finishes it. The hand
	# lifts a building to move it; a right click on one asks, and a second pulls it down. A sword,
	# and the hay the Silo takes, from the meadow's tall grass in the north-west.
	"buildings": {
		"area": &"homestead",
		"cell": Vector2i(30, 13),
		"items": [[&"wooden_sword", 1], [&"wood", 30], [&"stone", 50], [&"fibre", 50], [&"copper_bar", 10], [&"iron_bar", 10],
			[&"gold_bar", 4], [&"copper_ore", 10], [&"coin", 999]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"home/chest"],
		"chest": [[&"wood", 30], [&"wood", 30], [&"wood", 30], [&"wood", 30], [&"stone", 50], [&"stone", 50], [&"stone", 50], [&"fibre", 20]],
		"skills": {&"farming": 3},
		"cleared": [Rect2i(29, 8, 9, 6), Rect2i(3, 6, 23, 8), Rect2i(3, 14, 17, 6), Rect2i(20, 16, 18, 1)],
	},
	# The same farm the morning after every building was set down: the Coop and the Silo east of
	# the farmhouse, the Barn, the Shed and the Well west of it (the Homestead, phase 3). Their
	# doors lead into their rooms; the shed's chests and furnace are on the workbench's "Build"
	# tab; the can fills at the Well and the Silo takes hay. Materials and coins for the two
	# upgrades and the shed's furnishings.
	"built": {
		"area": &"homestead",
		"cell": Vector2i(28, 13),
		"items": [[&"wooden_sword", 1], [&"watering_can", 1], [&"hay", 12], [&"wood", 30], [&"stone", 50], [&"fibre", 20],
			[&"copper_bar", 4], [&"iron_bar", 4], [&"gold_bar", 2], [&"copper_ore", 10], [&"coin", 999]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds"],
		"cleared": [Rect2i(29, 8, 9, 6), Rect2i(3, 6, 23, 8), Rect2i(3, 14, 17, 6), Rect2i(20, 16, 18, 1)],
		"standing": {&"coop": Vector2i(32, 9), &"silo": Vector2i(36, 10), &"barn": Vector2i(8, 7), &"shed": Vector2i(16, 7), &"well": Vector2i(21, 11)},
	},
	# On a farm with animals (the Homestead, phase 4): the Coop and the Barn west of the farmhouse,
	# each with a fenced pasture before its door and a gate in it, the Silo east of the house with
	# hay in it. Four hens, two sheep and two cows, out in their pastures by day and in their
	# rooms from 20:00 (-- animals 21:00); one of each kind has its egg, wool or milk ready. A
	# right click pets an animal and takes what it has. Farmer Oda's stall (in the village, by
	# her field) sells more; the hearth cooks the eggs and milk, and Tilda buys them.
	"animals": {
		"area": &"homestead",
		"cell": Vector2i(16, 15),
		"items": [[&"wooden_sword", 1], [&"hay", 12], [&"mushroom", 4], [&"fence", 10], [&"gate", 2], [&"coin", 600]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds"],
		"cleared": [Rect2i(29, 8, 9, 6), Rect2i(2, 6, 18, 11), Rect2i(20, 16, 18, 1)],
		"standing": {&"coop": Vector2i(14, 7), &"barn": Vector2i(4, 7), &"silo": Vector2i(36, 10)},
		"pens": [[Rect2i(13, 10, 6, 4), Vector2i(16, 14)], [Rect2i(3, 11, 8, 5), Vector2i(7, 16)]],
		"animals": [&"chicken", &"chicken", &"chicken", &"chicken", &"sheep", &"sheep", &"cow", &"cow"],
		"ready": [0, 4, 6],
		"hay": 30,
	},
	# In Tilda's shop at her counter, with coins and a harvest: for trying her list. (Start it by
	# day: the shop is shut from 18:00 to 08:00, and he could not get back in.)
	"market": {
		"area": &"shop",
		"cell": Vector2i(5, 4),
		"items": [[&"wooden_sword", 1], [&"hoe", 1], [&"watering_can", 1], [&"coin", 40], [&"turnip", 6], [&"carrot", 3],
			[&"wheat", 4], [&"potato", 2], [&"pumpkin", 1]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds"],
	},
	# At home, by the door: for trying the bed.
	"home": {
		"area": &"home",
		"cell": Vector2i(5, 6),
		"items": [],
		"flags": [],
	},
	# In the training yard two cells west of the dummy, with the Wooden Sword and the Wooden
	# Shield: for trying the sword's four attacks (attacks-shield-bow plan, steps A and B). Press
	# for a slash, again as it finishes for a heavy blow; hold through a slash and let go once the
	# blade glints for a spin; attack while sprinting for a lunge. Hold F to raise the shield.
	"attacks": {
		"area": &"village",
		"cell": Vector2i(8, 29),
		"items": [[&"wooden_sword", 1], [&"wooden_shield", 1]],
		"flags": [&"took_wooden_sword", &"took_wooden_shield"],
	},
	# In the North Fields between a slime (seven cells west) and the goblin archer on its plateau
	# (seven east), with the sword and the Wooden Shield: for trying the block (step C). Hold F
	# facing a blow: from the front it costs no hearts.
	"shield": {
		"area": &"north_fields",
		"cell": Vector2i(24, 19),
		"items": [[&"wooden_sword", 1], [&"wooden_shield", 1]],
		"flags": [&"took_wooden_sword", &"took_wooden_shield", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"planted_first_crop"],
	},
	# In the village square at the start of the game, with nothing: for watching a day go by.
	"village": {
		"area": &"village",
		"cell": Vector2i(23, 20),
		"items": [],
		"flags": [],
	},
	# In Willowmere, just off the walk from Hearthvale, with a sword and the Lantern, a bowl of
	# stew, and room for what grows there. Old Henrik is one liked gift short of two marks, when
	# he asks his favour. Add an hour for the marsh after dark: -- marsh 19:30
	"marsh": {
		"area": &"willowmere",
		"cell": Vector2i(3, 14),
		"items": [[&"wooden_sword", 1], [&"lantern", 1], [&"marsh_stew", 1], [&"bread", 2]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"planted_first_crop"],
		"friends": {&"old_henrik": 5},
	},
	# In the Old Quarry's entrance hall with a Pickaxe, a sword and bread: for trying the mine
	# from the top. (The lift has been nowhere yet.)
	"quarry": {
		"area": &"quarry",
		"cell": Vector2i(2, 3),
		"items": [[&"wooden_sword", 1], [&"pickaxe", 1], [&"bread", 5], [&"coin", 20]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"planted_first_crop"],
	},
	# On floor 5 of the quarry, at the west end of its long middle row, with the floor's own
	# Cragboar at the row's east end (the quarry charger plan; since its step 3 one stands on each
	# of floors 4 to 6, and the lift goes to 4). The sword, the Wooden Shield (F holds it up), the
	# bow and arrows, a pickaxe and bread.
	"charger": {
		"area": &"quarry_5",
		"cell": Vector2i(2, 6),
		"items": [[&"wooden_sword", 1], [&"wooden_shield", 1], [&"bow", 1], [&"arrow", 20], [&"pickaxe", 1], [&"bread", 5]],
		"flags": [&"took_wooden_sword", &"took_wooden_shield", &"took_hoe", &"took_watering_can", &"took_first_seeds",
			&"planted_first_crop", &"quarry/lift/4"],
	},
	# On floor 7 of the quarry by its ladder, where the dark begins, with the Lantern, food, and
	# the lift open to floors 4 and 7: for trying the deep floors and their Bogwisps.
	"deep": {
		"area": &"quarry_7",
		"cell": Vector2i(8, 1),
		"items": [[&"wooden_sword", 1], [&"pickaxe", 1], [&"lantern", 1], [&"bread", 5], [&"vegetable_stew", 2]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"planted_first_crop",
			&"quarry/lift/4", &"quarry/lift/7"],
	},
	# At home by the workbench, with what the mine and the fields give: stone and copper ore for the
	# furnace, ore and coal to smelt, bars for the chest, the lamp, a sprinkler and the first tool
	# upgrades, wheat and blossoms for the rug, and the Lantern, a gold bar and a crystal for the
	# Miner's Lantern. Farming 2 and Mining 3, so every recipe is on the list. The furnace takes a
	# night: the bed is by the west wall. The field is out of the door and across the road.
	"craft": {
		"area": &"home",
		"cell": Vector2i(8, 3),
		"items": [[&"wooden_sword", 1], [&"hoe", 1], [&"watering_can", 1], [&"pickaxe", 1], [&"lantern", 1],
			[&"stone", 30], [&"copper_ore", 14], [&"coal", 10], [&"iron_ore", 9], [&"wood", 14],
			[&"copper_bar", 6], [&"iron_bar", 3], [&"gold_bar", 1], [&"crystal", 1],
			[&"wheat", 8], [&"cherry_blossom", 3], [&"turnip_seeds", 4], [&"bread", 3], [&"coin", 20]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"planted_first_crop"],
	# On floor 10 of the quarry, the Ember Hollow, by its ladder (the lava cavern plan, step 1),
	# with the Iron Pickaxe, the Lantern, food, and the lift open to floors 4, 7 and 10: for
	# walking the cavern round its lava and breaking its rocks.
	"ember": {
		"area": &"quarry_10",
		"cell": Vector2i(8, 1),
		"items": [[&"wooden_sword", 1], [&"iron_pickaxe", 1], [&"lantern", 1], [&"bread", 5], [&"vegetable_stew", 2]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"planted_first_crop",
			&"quarry/lift/4", &"quarry/lift/7", &"quarry/lift/10"],
	},
		"skills": {&"farming": 2, &"mining": 3},
	},
	# At the keep's entrance, with Elder Bram's word given: the wooden sword and nothing else, as a
	# hero first walks in (harder dungeons, 2026-11-23: for trying its rooms from the start).
	"keep": {
		"area": &"keep",
		"cell": Vector2i(22, 42),
		"items": [[&"wooden_sword", 1], [&"bread", 3]],
		"flags": [&"took_wooden_sword", &"planted_first_crop", &"promised_elder_keep", &"keep_gate_open"],
	},
	# Outside the Iron Warden's hall: sword, bow, 20 arrows, the boss door already open.
	"warden": {
		"area": &"keep",
		"cell": Vector2i(22, 24),
		"items": [[&"wooden_sword", 1], [&"bow", 1], [&"arrow", 20]],
		"flags": [&"took_wooden_sword", &"planted_first_crop", &"promised_elder_keep", &"keep_gate_open",
			&"dungeon/keep/big_key", &"dungeon/keep/door/boss_door"],
	},
	# At the top of the crypt's stairs, as after the keep: sword, bow, arrows and bombs.
	"crypt": {
		"area": &"crypt",
		"cell": Vector2i(22, 42),
		"items": [[&"wooden_sword", 1], [&"bow", 1], [&"arrow", 20], [&"bomb", 5]],
		"flags": [&"took_wooden_sword", &"planted_first_crop", &"promised_elder_keep", &"keep_gate_open", &"keep_warden_beaten"],
	},
	# In the Shade's hall with the Shade beaten: step up to the heart container for the ending.
	"ending": {
		"area": &"crypt",
		"cell": Vector2i(22, 16),
		"items": [[&"wooden_sword", 1], [&"iron_sword", 1], [&"bow", 1], [&"arrow", 20], [&"lantern", 1]],
		"flags": [&"took_wooden_sword", &"planted_first_crop", &"promised_elder_keep", &"keep_gate_open", &"keep_warden_beaten",
			&"crypt_shade_beaten", &"dungeon/crypt/big_key", &"dungeon/crypt/door/boss_door"],
	},
	# Outside the Crypt Shade's hall: the Lantern and the Iron Sword, the boss door already open.
	"shade": {
		"area": &"crypt",
		"cell": Vector2i(22, 24),
		"items": [[&"wooden_sword", 1], [&"iron_sword", 1], [&"bow", 1], [&"arrow", 20], [&"lantern", 1]],
		"flags": [&"took_wooden_sword", &"planted_first_crop", &"promised_elder_keep", &"keep_gate_open", &"keep_warden_beaten",
			&"dungeon/crypt/big_key", &"dungeon/crypt/door/boss_door"],
	},
	# Thirst (the wasteland pivot, N4): in Hearthvale west of its well, thirsty, with a flask of
	# pond water and a little food. A right click at the well drinks and fills the flask; R drinks
	# from it; the pond is east of the square, and the hearth to boil at is in the farmhouse.
	"thirst": {
		"area": &"village",
		"cell": Vector2i(17, 19),
		"thirst": 24.0,
		"water": [[&"ditch_water", 2]],
		"items": [[&"wooden_sword", 1], [&"hoe", 1], [&"watering_can", 1], [&"axe", 1], [&"bread", 2], [&"wild_berries", 3], [&"coin", 20]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"took_axe"],
	},
	# Searching (N4): in Hearthvale before the locked cottage, whose yard has an old trunk and a
	# scrap heap along its wall. A right click searches; the heap is worth another look after
	# three mornings.
	"search": {
		"area": &"village",
		"cell": Vector2i(6, 15),
		"items": [[&"wooden_sword", 1], [&"hoe", 1], [&"watering_can", 1], [&"axe", 1], [&"bread", 2], [&"coin", 20]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"took_axe"],
	},
	# Digging and gathering (the wasteland pivot, N6): in the south field's north-west corner, on
	# the open ground of its zone, with the shovel, the sword, the axe and the pickaxe. A left
	# click with the shovel in hand digs the cell he faces (three energy; dug earth stays dug, and
	# what comes up lies there). Dead scrub and thorn fall to the sword, rubble to the pickaxe,
	# all for good; old timber (east, by the road) to the axe, back after four mornings. The
	# road, its verge and the ground round anything that stands are kept clear and can't be dug.
	"dig": {
		"area": &"south_field",
		"cell": Vector2i(6, 4),
		"items": [[&"wooden_sword", 1], [&"shovel", 1], [&"axe", 1], [&"pickaxe", 1], [&"bread", 3], [&"scrap", 4], [&"wood", 2], [&"coin", 20]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"took_axe"],
	},
	# The wasteland pivot's N7, building in the zones: the south field by a half-made camp on
	# its zone (clay walls north and west, plate walls east, a field chest with things in it and
	# a watch fire inside), with walls, a door, paths and a lamp post to finish it, the makings
	# of more at a workbench, a shovel, ditch water to boil at the fire, and the three tools.
	# B opens build mode; a right click opens the chest and uses the fire. `-- camp 21:00` for
	# the fire by night.
	"camp": {
		"area": &"south_field",
		"cell": Vector2i(12, 11),
		"items": [[&"wooden_sword", 1], [&"shovel", 1], [&"axe", 1], [&"pickaxe", 1], [&"bread", 3], [&"clay_wall", 12], [&"plate_wall", 6],
			[&"plank_door", 2], [&"field_chest", 1], [&"watch_fire", 1], [&"dirt_path", 10], [&"lamp_post", 1], [&"fence", 6], [&"gate", 1],
			[&"ditch_water", 4], [&"clay", 8], [&"scrap", 6], [&"wood", 10], [&"stone", 8], [&"fibre", 4], [&"coin", 20]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"took_axe"],
		"camp": {
			"area": &"south_field",
			"cleared": [Vector2i(11, 5)],
			"standing": [
				[&"clay_wall", [Vector2i(10, 5), Vector2i(11, 5), Vector2i(12, 5), Vector2i(13, 5), Vector2i(14, 5), Vector2i(10, 6), Vector2i(10, 7),
					Vector2i(10, 8), Vector2i(10, 9), Vector2i(11, 9)]],
				[&"plate_wall", [Vector2i(14, 6), Vector2i(14, 7), Vector2i(14, 8)]],
				[&"field_chest", [Vector2i(11, 6)]],
				[&"watch_fire", [Vector2i(13, 7)]],
			],
			"chest": [Vector2i(11, 6), [[&"scrap", 8], [&"clay", 12], [&"wood", 20], [&"fibre", 6]]],
		},
	},
	# The Ploughlands (the wasteland pivot, N8): on the old road just inside its west gate, by the
	# sign, with what a camp needs (walls, a door, a chest, a fire, paths, a lamp post), a shovel,
	# the three tools, a bow, water and food. The road runs east to the Great Plough; tracks leave
	# it for the far steading (north), the Sump (south), the Lookout, the breaking yard and the
	# dry tower. `-- ploughlands 21:00` for its night.
	"ploughlands": {
		"area": &"ploughlands",
		"cell": Vector2i(3, 21),
		"items": [[&"wooden_sword", 1], [&"shovel", 1], [&"axe", 1], [&"pickaxe", 1], [&"bow", 1], [&"arrow", 20], [&"bread", 4],
			[&"clay_wall", 16], [&"plate_wall", 8], [&"plank_door", 2], [&"field_chest", 1], [&"watch_fire", 1], [&"dirt_path", 12],
			[&"lamp_post", 1], [&"fence", 8], [&"gate", 1], [&"sweet_water", 2], [&"ditch_water", 2], [&"clay", 8], [&"scrap", 6],
			[&"wood", 10], [&"stone", 8], [&"fibre", 4], [&"coin", 20]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"took_axe"],
		"cross": [Vector2i(2, 3), Vector2i(77, 41)],
	},
	# The same map holding one thing short of all it may (the measure sets the last down and
	# takes it up): fences, hedges, gates, benches and lamp posts, and paths for the rest
	# (`tools/perf.gd -- <dir> ploughlands_full`), and the same with the costliest things, fires
	# among walls (`ploughlands_fires`).
	"plough_full": {
		"area": &"ploughlands",
		"cell": Vector2i(3, 21),
		"items": [[&"wooden_sword", 1], [&"fence", 6]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"took_axe"],
		"fill": 999,
		"cross": [Vector2i(2, 3), Vector2i(77, 41)],
	},
	"plough_fires": {
		"area": &"ploughlands",
		"cell": Vector2i(3, 21),
		"items": [[&"wooden_sword", 1], [&"clay_wall", 6]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"took_axe"],
		"fill": 999,
		"lit": true,
		"cross": [Vector2i(2, 3), Vector2i(77, 41)],
	},
	# The scavenged weapons (the wasteland pivot, N9): in the village's training yard, two steps
	# west of the dummy, with the Plough Blade, the Harrow Pike and the Spring Bow with thirty
	# Shard Arrows, each in a slot of the item bar (the wheel or a number key chooses; the left
	# click swings or shoots what is in hand, Space swings the blade in hand, else the sword);
	# the Wooden Sword, the Bow and its arrows to set them beside; the shield; and scrap, wire,
	# glass, wood and iron bars, so the workbench at home shows their four lines. The three that
	# lie in the Ploughlands are counted taken (the Shard Arrows by the watch engine still lie
	# there).
	"weapons": {
		"area": &"village",
		"cell": Vector2i(8, 29),
		"items": [[&"wooden_sword", 1], [&"plough_blade", 1], [&"harrow_pike", 1], [&"spring_bow", 1], [&"shard_arrow", 30],
			[&"bow", 1], [&"arrow", 20], [&"wooden_shield", 1], [&"bread", 4], [&"sweet_water", 2], [&"scrap", 15], [&"wire", 7],
			[&"glass", 4], [&"wood", 12], [&"iron_bar", 3]],
		"flags": [&"took_wooden_sword", &"took_wooden_shield", &"took_hoe", &"took_watering_can", &"took_first_seeds",
			&"took_plough_blade", &"took_harrow_pike", &"took_spring_bow"],
	},
	# The gleaners (the wasteland pivot, N10): on the Ploughlands' old road below the waystation,
	# by day, a first crop in and the journal at "road". Gleaner Maud and Nell stand inside the
	# walls: a right click on Maud is the first meeting, which sends him to Elder Bram. Each is
	# one liked gift short of two marks (bread or a fried egg for Maud, berry jam or wild berries
	# for Nell): with two marks Nell tells of the Spring Bow, and with two marks with both, Maud
	# tells of the Plough Blade. Oda's basket of eggs is in the pack, his favour begun.
	"gleaners": {
		"area": &"ploughlands",
		"cell": Vector2i(18, 21),
		"items": [[&"wooden_sword", 1], [&"shovel", 1], [&"bread", 4], [&"fried_egg", 2], [&"berry_jam", 2],
			[&"wild_berries", 4], [&"scrap", 4], [&"clay", 2], [&"coin", 20]],
		"flags": [&"took_flask", &"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"took_axe", &"planted_first_crop"],
		"friends": {&"gleaner_maud": 5, &"nell": 5},
		"quests": {&"a_place_of_your_own": &"road", &"eggs_for_tilda": &"deliver"},
	},
	# Liftkeeper Hod (N10): in the Old Quarry's entrance hall, two steps from him and the lift,
	# with a pickaxe and what he likes (mushroom soup, a roast turnip), one liked gift short of
	# two marks, when he tells how a Ram Engine is beaten.
	"liftkeeper": {
		"area": &"quarry",
		"cell": Vector2i(9, 4),
		"items": [[&"wooden_sword", 1], [&"pickaxe", 1], [&"mushroom_soup", 2], [&"roast_turnip", 2], [&"bread", 3],
			[&"coin", 20]],
		"flags": [&"took_wooden_sword", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"planted_first_crop"],
		"friends": {&"liftkeeper_hod": 5},
	},
}


## The whole-game playtest's log, while one runs (null in a scenario).
var _log: FileAccess
var _game_state: Node
var _started_msec: int = 0
var _game_clock: float = 0.0
var _area: String = ""
var _fallen: bool = false
var _held: Dictionary = {}


func _initialize() -> void:
	_start.call_deferred()


func _start() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var scenario_name: String = args[0] if args.size() > 0 else ""
	if args.has(KEYS):
		root.add_child(KeyWatch.new())
	if scenario_name == FULL:
		_start_full(args.has("fresh"))
		return
	if not SCENARIOS.has(scenario_name):
		push_error("tools/playtest: no scenario '%s'. Scenarios: %s, %s" % [scenario_name, ", ".join(SCENARIOS.keys()), FULL])
		quit(1)
		return
	var scenario: Dictionary = SCENARIOS[scenario_name]
	var saves: Node = root.get_node("SaveSystem")
	saves.set(&"current_slot", PLAYTEST_SLOT)
	# The save, its backup and anything half written: a scenario starts with none of them.
	saves.call(&"erase_slot", PLAYTEST_SLOT)
	print("tools/playtest: '%s'. Saving here goes to slot %d, not your own game." % [scenario_name, PLAYTEST_SLOT])
	var game_state: Node = root.get_node("GameState")
	game_state.call(&"new_game")
	for item: Array in scenario["items"]:
		game_state.call(&"add_item", item[0], item[1])
	# Every scenario carries the flask (the wasteland pivot, N4), full of sweet water unless the
	# scenario says what is in it, and starts as thirsty as it says (else not at all).
	game_state.call(&"add_item", &"flask", 1)
	game_state.call(&"set_flag", &"took_flask", true)
	for water: Array in scenario.get("water", [[&"sweet_water", 4]]):
		game_state.call(&"add_item", water[0], water[1])
	for day: int in int(scenario.get("day", 1)) - 1:
		game_state.call(&"start_next_day")
	var friends: Dictionary = scenario.get("friends", {})
	for villager: StringName in friends:
		game_state.call(&"add_friendship", villager, friends[villager])
	for flag: StringName in scenario["flags"]:
		game_state.call(&"set_flag", flag, true)
	# Quests begun already, each at the stage named (N10): the stage is entered at the first
	# refresh, as in play, so what it hands over is in his pack (Oda's basket of eggs).
	var begun: Dictionary = scenario.get("quests", {})
	for quest: StringName in begun:
		game_state.call(&"set_quest_stage", quest, begun[quest])
	# Ground cleared before he came: its weeds, logs and rocks are gone for good.
	for patch: Rect2i in scenario.get("cleared", []):
		for x: int in range(patch.position.x, patch.end.x):
			for y: int in range(patch.position.y, patch.end.y):
				game_state.call(&"clear_debris", scenario["area"], Vector2i(x, y))
	# What the farmhouse's chest holds, and buildings that stood before he came (the Homestead):
	# each set down, and a morning come.
	for stack: Array in scenario.get("chest", []):
		(game_state.call(&"store") as RefCounted).call(&"put", String(stack[0]), int(stack[1]), int(stack[1]))
	var standing: Dictionary = scenario.get("standing", {})
	for building: StringName in standing:
		var kit: StringName = StringName("%s_kit" % building)
		game_state.call(&"add_item", kit, 1)
		game_state.call(&"set_down_kit", scenario["area"], standing[building], kit)
	if not standing.is_empty():
		game_state.call(&"start_next_day")
		game_state.set(&"morning_news", PackedStringArray())
	# Pastures fenced before he came, each a ring of fences round its ground (but where a
	# building stands) with a gate; the animals, the silo's hay, and what each has ready (the
	# Homestead, phase 4).
	var homestead: RefCounted = game_state.call(&"homestead")
	for pen: Array in scenario.get("pens", []):
		var ground: Rect2i = pen[0]
		var ring: Rect2i = ground.grow(1)
		for x: int in range(ring.position.x, ring.end.x):
			for y: int in range(ring.position.y, ring.end.y):
				var at: Vector2i = Vector2i(x, y)
				if ground.has_point(at) or game_state.call(&"building_covering", scenario["area"], at) != &"":
					continue
				homestead.call(&"set_down", at, &"standing", &"gate" if at == pen[1] else &"fence")
	for kind: StringName in scenario.get("animals", []):
		homestead.call(&"add_animal", kind)
	for index: int in scenario.get("ready", []):
		(homestead.call(&"animal", index) as Dictionary)["ready"] = true
	if scenario.has("hay"):
		homestead.set(&"hay", int(scenario["hay"]))
	# Those came true long ago: no day is kept for them, so nothing waits a day on them.
	(game_state.get(&"flag_days") as Dictionary).clear()
	for flag: StringName in scenario.get("today", []):
		game_state.call(&"set_flag", flag, true)
	# A scenario's own skills: each at the level named, with just the points that level begins at.
	var levels: Dictionary = scenario.get("skills", {})
	for skill: StringName in levels:
		var rules: Skills = game_state.call(&"skills")
		(game_state.get(&"skill_points") as Dictionary)[skill] = rules.thresholds[clampi(int(levels[skill]), 1, rules.top_level()) - 1]
	# Mornings set up above took a little of the thirst bar each: a scenario starts with it full,
	# or as thirsty as it says, and having eaten.
	game_state.call(&"set_thirst", float(scenario.get("thirst", 100.0)))
	# A camp begun in a zone (N7): its ground cleared, its things set down through GameState as
	# play sets them, and things put in its chest.
	var camp: Dictionary = scenario.get("camp", {})
	if not camp.is_empty():
		for cell: Vector2i in camp.get("cleared", []):
			game_state.call(&"clear_debris", camp["area"], cell)
		for row: Array in camp.get("standing", []):
			for cell: Vector2i in row[1]:
				game_state.call(&"add_item", row[0], 1)
				game_state.call(&"set_down", camp["area"], cell, row[0])
		var chest: Array = camp.get("chest", [])
		if chest.size() == 2:
			var key: StringName = game_state.call(&"chest_key", camp["area"], chest[0])
			# Only what the chest is to hold goes in: what he carries of the same thing is
			# set aside while its stack is put away (store_put moves the whole stack).
			for stack: Array in chest[1]:
				var carried: int = game_state.call(&"item_count", stack[0])
				game_state.call(&"add_item", stack[0], stack[1] - carried)
				game_state.call(&"store_put", stack[0], key)
				game_state.call(&"add_item", stack[0], carried)
		var land: RefCounted = game_state.call(&"land_of", camp["area"])
		print("tools/playtest: a camp of %d things stands on its zone; B opens build mode." % int(land.call(&"placed_count")))
	game_state.set(&"ate_today", true)
	for arg: String in args.slice(1):
		if arg.begins_with("thirst=") and arg.trim_prefix("thirst=").is_valid_float():
			game_state.call(&"set_thirst", float(arg.trim_prefix("thirst=")))
			print("tools/playtest: starting with %s of the thirst bar." % arg.trim_prefix("thirst="))
		elif DayClock.parse(arg) >= 0:
			game_state.call(&"set_time", float((game_state.call(&"day_clock") as DayClock).in_day(arg)))
			print("tools/playtest: starting at %s." % arg)
		elif arg.begins_with("energy=") and arg.trim_prefix("energy=").is_valid_float():
			game_state.call(&"set_energy", float(arg.trim_prefix("energy=")))
			print("tools/playtest: starting with %s energy." % arg.trim_prefix("energy="))
		elif arg.begins_with("skills=") and arg.trim_prefix("skills=").is_valid_int():
			# Every skill at that level: each has just the points the level begins at.
			var skills: Skills = game_state.call(&"skills")
			var level: int = clampi(int(arg.trim_prefix("skills=")), 1, skills.top_level())
			for skill: StringName in skills.ids():
				(game_state.get(&"skill_points") as Dictionary)[skill] = skills.thresholds[level - 1]
			print("tools/playtest: starting with every skill at level %d." % level)
	game_state.call(&"update_player", scenario["area"], scenario["cell"])
	var scene_path: String = "res://world/areas/%s/%s.tscn" % [scenario["area"], scenario["area"]]
	if scenario.has("fill"):
		# A zone filled with things (N7): the area is loaded once to ask where each may stand,
		# then loaded again as he would find it.
		change_scene_to_file(scene_path)
		await process_frame
		await process_frame
		var filled: int = (load(CAMP_FILL) as GDScript).call(&"fill", game_state, current_scene, int(scenario["fill"]), bool(scenario.get("lit", false)))
		print("tools/playtest: %d things set down across the zone." % filled)
		game_state.call(&"update_player", scenario["area"], scenario["cell"])
		change_scene_to_file(scene_path)
		return
	if not scenario.has("enemies") and not scenario.has("without"):
		change_scene_to_file(scene_path)
		return
	# Monsters put in (or taken out) for the scenario only, before the area sets them up: one
	# that is on no floor yet (the Cragboar).
	var area: Node = (load(scene_path) as PackedScene).instantiate()
	var interactables: Node = area.get_node(^"Interactables")
	for gone: StringName in scenario.get("without", []):
		var node: Node = interactables.get_node_or_null(NodePath(String(gone)))
		if node != null:
			interactables.remove_child(node)
			node.free()
	for extra: Array in scenario.get("enemies", []):
		var enemy: Node2D = (load(ENEMY_SCENE) as PackedScene).instantiate()
		enemy.set(&"enemy_id", extra[0])
		enemy.name = String(extra[0]).capitalize().replace(" ", "")
		enemy.position = (Vector2(extra[1]) + Vector2(0.5, 0.5)) * 16.0
		interactables.add_child(enemy)
	change_scene_to_node(area)


## The whole game, from the title screen, on its own save slot, with a log of what happens.
func _start_full(fresh: bool) -> void:
	var saves: Node = root.get_node("SaveSystem")
	saves.set(&"current_slot", FULL_SLOT)
	var save_path: String = str(saves.call(&"slot_path", FULL_SLOT))
	if fresh:
		saves.call(&"erase_slot", FULL_SLOT)
	_game_state = root.get_node("GameState")
	_game_state.call(&"clear")
	_started_msec = Time.get_ticks_msec()
	DirAccess.make_dir_recursive_absolute(LOG_DIR)
	var log_path: String = LOG_DIR.path_join("playtest_%s.log" % Time.get_datetime_string_from_system().replace(":", "-"))
	_log = FileAccess.open(log_path, FileAccess.WRITE)
	var bus: Node = root.get_node("EventBus")
	bus.connect(&"flag_set", _on_flag_set)
	bus.connect(&"item_added", _on_item_added)
	bus.connect(&"health_changed", _on_health_changed)
	bus.connect(&"quest_announced", _on_quest_announced)
	# Keys pressed while words are on screen go in the log too (run 3's closing words got stuck).
	var watch: KeyWatch = KeyWatch.new()
	watch.words_only = true
	watch.report = _note
	root.add_child(watch)
	print("tools/playtest: the whole game. Saves go to slot %d, not your own game. Log: %s" % [FULL_SLOT, ProjectSettings.globalize_path(log_path)])
	_note("run started (%s)" % ("carrying on from this playtest's save" if FileAccess.file_exists(save_path) else "no save yet"))
	change_scene_to_file(TITLE_SCENE)


## Watches for the hero changing area (nothing announces it) while a whole-game playtest runs.
func _process(_delta: float) -> bool:
	if _log == null or not is_instance_valid(_game_state):
		return false
	_game_clock = float(_game_state.get(&"play_time"))
	var where: Variant = _game_state.get(&"player")
	var area: String = str((where as Dictionary).get("area", "")) if typeof(where) == TYPE_DICTIONARY else ""
	if area != _area:
		_area = area
		if area != "":
			_note("entered %s" % area)
	return false


func _finalize() -> void:
	if _log != null:
		_note("run ended")
		_log.close()
		_log = null


func _on_flag_set(flag: StringName, value: Variant) -> void:
	_note("flag %s = %s" % [flag, value])


## The first time each kind of item is held (coins and arrows come by the dozen).
func _on_item_added(item_id: StringName, _count: int) -> void:
	if not _held.has(item_id):
		_held[item_id] = true
		_note("first %s" % item_id)


func _on_health_changed(current: int, _maximum: int) -> void:
	if current <= 0 and not _fallen:
		_note("fell (out of hearts)")
	_fallen = current <= 0


func _on_quest_announced(quest_id: StringName, what: StringName) -> void:
	_note("quest %s: %s" % [quest_id, what])


## One line of the log: the time since the run began, the game's own clock, and what happened.
func _note(what: String) -> void:
	# As the game closes the autoloads may already be gone: the last clock read is used then.
	if is_instance_valid(_game_state):
		_game_clock = float(_game_state.get(&"play_time"))
	var line: String = "%s  game %s  %s" % [_clock((Time.get_ticks_msec() - _started_msec) / 1000.0), _clock(_game_clock), what]
	print("[playtest] " + line)
	if _log != null:
		_log.store_line(line)
		_log.flush()


## Seconds as h:mm:ss.
static func _clock(seconds: float) -> String:
	var whole: int = int(seconds)
	@warning_ignore("integer_division")
	return "%d:%02d:%02d" % [whole / 3600, (whole / 60) % 60, whole % 60]


## Prints each key or button pressed, with the conversation showing (if any) and its answers.
class KeyWatch:
	extends Node

	## Only presses made while a conversation shows.
	var words_only: bool = false
	## Where each line goes (default: printed).
	var report: Callable = func(line: String) -> void: print("[keys] " + line)

	func _init() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _input(event: InputEvent) -> void:
		if not event.is_pressed() or event.is_echo() or not (event is InputEventKey or event is InputEventJoypadButton):
			return
		var scene: Node = get_tree().current_scene
		var hud: Variant = scene.get(&"hud") if scene != null else null
		var box: Variant = (hud as Node).get(&"dialogue") if hud is Node else null
		var words: String = ""
		if box is Node and (box as Node).call(&"is_open"):
			words = "words: '%s...' answers: %s" % [str((box as Node).call(&"shown_text")).left(24), (box as Node).call(&"shown_options")]
		if words == "" and words_only:
			return
		report.call("key %s  paused: %s  %s" % [event.as_text(), get_tree().paused, words if words != "" else "no words showing"])
