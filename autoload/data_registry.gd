extends Node
## Loads and validates every JSON file under res://data (docs/TECH_DESIGN.md §2, §10).
##
## The directory a file sits in decides what kind of content it holds, so adding content
## never means touching this script. Only a new *kind* of content, or a new condition or
## effect type, does.
##
## Validation runs in two passes: required fields while loading, then cross-references
## once everything is registered. Problems are collected in `errors` instead of thrown, so
## tests can load bad fixtures; `_ready()` reports them and stops a debug build.
##
## Lookups return the stored dictionaries directly. Treat them as read-only.

const DATA_ROOT: String = "res://data"

const KIND_ITEMS: StringName = &"items"
const KIND_QUEST: StringName = &"quest"
const KIND_DIALOGUE: StringName = &"dialogue"
const KIND_ENEMY: StringName = &"enemy"
const KIND_BREAKABLE: StringName = &"breakable"
const KIND_RULES: StringName = &"rules"
const KIND_RECIPE: StringName = &"recipe"
const KIND_CROP: StringName = &"crop"
const KIND_SHOP: StringName = &"shop"
const KIND_VILLAGER: StringName = &"villager"
const KIND_CRAFTING: StringName = &"crafting"
const KIND_BUILDING: StringName = &"building"
const KIND_ANIMAL: StringName = &"animal"
## A topic of the How to play page (data/help/<id>.json; the UI plan's step 3).
const KIND_HELP: StringName = &"help"
## The tips shown the first time their moment comes (data/tips/tips.json, a list; the UI plan's
## step 4).
const KIND_TIPS: StringName = &"tips"
## A kind of thing to search (data/searchables/<id>.json; the wasteland pivot, N4).
const KIND_SEARCHABLE: StringName = &"searchable"

## Directory under DATA_ROOT -> the kind of file it holds.
const DIRECTORY_KINDS: Dictionary = {
	"items": KIND_ITEMS,
	"quests": KIND_QUEST,
	"dialogue": KIND_DIALOGUE,
	"enemies": KIND_ENEMY,
	"breakables": KIND_BREAKABLE,
	"rules": KIND_RULES,
	"recipes": KIND_RECIPE,
	"crops": KIND_CROP,
	"shops": KIND_SHOP,
	"villagers": KIND_VILLAGER,
	"crafting": KIND_CRAFTING,
	"buildings": KIND_BUILDING,
	"animals": KIND_ANIMAL,
	"help": KIND_HELP,
	"tips": KIND_TIPS,
	"searchables": KIND_SEARCHABLE,
}

const REQUIRED_FIELDS: Dictionary = {
	&"item": ["id", "name", "type"],
	&"quest": ["id", "title", "start_stage", "stages"],
	&"stage": ["journal"],
	&"objective": ["id", "text", "complete_when"],
	&"transition": ["when", "to"],
	&"dialogue": ["id", "start", "nodes"],
	&"dialogue_node": ["speaker", "text", "options"],
	&"enemy": ["id", "name", "behaviour", "health", "speed", "contact_damage"],
	&"breakable": ["id", "name", "breaks_on", "drops"],
	&"rules": ["id"],
	&"recipe": ["id", "makes", "needs"],
	&"crop": ["id", "name", "days", "seed", "gives", "seed_price", "sells_for"],
	&"shop": ["id", "name", "sells"],
	&"villager": ["id", "name", "dialogue", "likes", "thanks"],
	&"crafting": ["id", "needs", "makes"],
	&"building": ["id", "name", "size", "look"],
	&"animal": ["id", "name", "lives_in", "gives", "every", "grazes"],
	&"help": ["id", "title", "order", "text"],
	&"tip": ["id", "words", "order", "when"],
	&"searchable": ["id", "name", "table"],
}
## The sets of rules the game knows (data/rules/<id>.json), by id.
const RULES_TIME: StringName = &"time"
const RULES_ENERGY: StringName = &"energy"
const RULES_HOURS: StringName = &"hours"
const RULES_NIGHT: StringName = &"night"
const RULES_FARM: StringName = &"farm"
const RULES_SKILLS: StringName = &"skills"
const RULES_FRIENDSHIP: StringName = &"friendship"
const RULES_MINE: StringName = &"mine"
const RULES_CRAFTING: StringName = &"crafting"
const RULES_HOMESTEAD: StringName = &"homestead"
const RULES_DUNGEON: StringName = &"dungeon"
const RULES_GROUND_DETAIL: StringName = &"ground_detail"
const RULES_ATTACKS: StringName = &"attacks"
const RULES_SHIELD: StringName = &"shield"
const RULES_MUSIC: StringName = &"music"
const RULES_SCREEN: StringName = &"screen"
const RULES_THIRST: StringName = &"thirst"
const RULES_LAMPS: StringName = &"lamps"
const RULES_ZONES: StringName = &"zones"
const RULE_SETS: Array[StringName] = [RULES_TIME, RULES_ENERGY, RULES_HOURS, RULES_NIGHT, RULES_FARM, RULES_SKILLS, RULES_FRIENDSHIP, RULES_MINE, RULES_CRAFTING, RULES_HOMESTEAD, RULES_DUNGEON, RULES_GROUND_DETAIL, RULES_ATTACKS, RULES_SHIELD, RULES_MUSIC, RULES_SCREEN, RULES_THIRST, RULES_LAMPS, RULES_ZONES]

## Enemy behaviour ids (EnemyBrains makes one brain per id) and drop-table entry types.
const ENEMY_BEHAVIOURS: Array[String] = ["hopper", "archer", "flier", "warden", "shade", "wisp", "charger"]
## When an enemy may be there at all, if its data says ("appears"): only by night.
const ENEMY_APPEARS: Array[String] = ["night"]
const DROP_TYPES: Array[String] = ["heart", "item", "nothing"]
## What a boss's weak point can take (Hit kinds dealt by the hero's weapons).
const WEAK_POINTS: Array[String] = ["sword", "arrow", "bomb"]
## What can cut or break a breakable: those, and the axe (icons-axe-bar plan, step A2).
const BREAKS_ON: Array[String] = ["sword", "arrow", "bomb", "axe"]
## The bursts a breakable can throw up (Burst kinds).
const BREAK_BURSTS: Array[String] = ["leaves", "shards", "dust", "spark", "sparkle", "splinters"]

## Condition type -> required fields (docs/data/CONDITIONS_AND_EFFECTS.md).
const CONDITION_FIELDS: Dictionary = {
	"flag": ["flag", "value"],
	"has_item": ["item", "count"],
	"found": ["item"],
	"quest_stage": ["quest", "stage"],
	"quest_status": ["quest", "status"],
	"days_since": ["flag", "days"],
	"friendship": ["villager", "marks"],
	"all": ["of"],
	"any": ["of"],
	"not": ["condition"],
}

## Effect type -> required fields (docs/data/CONDITIONS_AND_EFFECTS.md).
const EFFECT_FIELDS: Dictionary = {
	"set_flag": ["flag", "value"],
	"give_item": ["item", "count"],
	"take_item": ["item", "count"],
	"set_quest_stage": ["quest", "stage"],
	"complete_quest": [],
	"sleep": [],
	"shop": ["shop", "mode"],
	"practise": ["skill", "deed"],
	"gift": ["villager"],
	"teach_recipe": ["recipe"],
	"travel": ["area", "entry"],
	"light_furnace": ["item", "count"],
	"empty_furnace": [],
}

## A field with one of these names, inside a condition or effect, must name an id
## registered in the given collection.
const REFERENCE_FIELDS: Dictionary = {
	"item": &"items",
	"quest": &"quests",
	"shop": &"shops",
	"villager": &"villagers",
	"recipe": &"recipes",
}

## Problems found by the last load_all(), as "file: what is wrong" lines.
var errors: PackedStringArray = []

var _collections: Dictionary[StringName, Dictionary] = {}
## Each collection's ids and entries in id order, worked out once and kept until the data
## changes (load_all, _register): the area asks for every item many times a frame, and
## sorting them each time was most of the dungeons' lag (2026-11-25).
var _sorted_ids: Dictionary[StringName, Array] = {}
var _sorted_entries: Dictionary[StringName, Array] = {}


func _ready() -> void:
	load_all()
	if errors.is_empty():
		return
	for message: String in errors:
		push_error("[DataRegistry] " + message)
	assert(false, "DataRegistry: %d problem(s) in %s; see the errors above." % [errors.size(), DATA_ROOT])


# --- Lookups ---------------------------------------------------------------

## The entry with `id` in `collection` (e.g. &"items"), or an empty dictionary.
func get_entry(collection: StringName, id: StringName) -> Dictionary:
	return _collections.get(collection, {}).get(id, {})


func has_entry(collection: StringName, id: StringName) -> bool:
	return _collections.get(collection, {}).has(id)


## Every id in `collection`, sorted alphabetically, for stable iteration.
## A copy each time, so the caller may change it.
func ids(collection: StringName) -> Array[StringName]:
	if not _sorted_ids.has(collection):
		var sorted: Array[StringName] = []
		sorted.assign(_collections.get(collection, {}).keys())
		# StringName's own ordering is by internal pointer, not text, so compare as String.
		sorted.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
		_sorted_ids[collection] = sorted
	var out: Array[StringName] = []
	out.assign(_sorted_ids[collection])
	return out


## Every entry in `collection`, ordered by id. A new array each time (the entries in it are
## the stored dictionaries, as get_entry's are).
func entries(collection: StringName) -> Array[Dictionary]:
	if not _sorted_entries.has(collection):
		var sorted: Array[Dictionary] = []
		var source: Dictionary = _collections.get(collection, {})
		for id: StringName in ids(collection):
			sorted.append(source[id])
		_sorted_entries[collection] = sorted
	var out: Array[Dictionary] = []
	out.assign(_sorted_entries[collection])
	return out


## Forgets the sorted lists: the collections have changed.
func _forget_order() -> void:
	_sorted_ids.clear()
	_sorted_entries.clear()


func get_item(id: StringName) -> Dictionary:
	return get_entry(&"items", id)


func get_quest(id: StringName) -> Dictionary:
	return get_entry(&"quests", id)


func get_dialogue(id: StringName) -> Dictionary:
	return get_entry(&"dialogues", id)


func get_enemy(id: StringName) -> Dictionary:
	return get_entry(&"enemies", id)


func get_breakable(id: StringName) -> Dictionary:
	return get_entry(&"breakables", id)


## What a dish needs and what it makes (data/recipes/<id>.json).
func get_recipe(id: StringName) -> Dictionary:
	return get_entry(&"recipes", id)


## What grows from a seed, how long it takes and what it gives (data/crops/<id>.json).
func get_crop(id: StringName) -> Dictionary:
	return get_entry(&"crops", id)


## What a shop sells and buys (data/shops/<id>.json).
func get_shop(id: StringName) -> Dictionary:
	return get_entry(&"shops", id)


## A villager (data/villagers/<id>.json): their name, their conversation and what they like.
func get_villager(id: StringName) -> Dictionary:
	return get_entry(&"villagers", id)


## A crafting recipe (data/crafting/<id>.json): what the workbench makes or the furnace smelts.
func get_crafting(id: StringName) -> Dictionary:
	return get_entry(&"crafting", id)


## A building of the hero's land (data/buildings/<id>.json; the Homestead): its size, its
## door and room, what it does, and how it looks.
func get_building(id: StringName) -> Dictionary:
	return get_entry(&"buildings", id)


## The numbers a system runs on (data/rules/<id>.json), e.g. &"time" for the day's clock.
func get_rules(id: StringName) -> Dictionary:
	return get_entry(&"rules", id)


# --- Loading ---------------------------------------------------------------

## A kind of animal of the hero's land (data/animals/<id>.json; the Homestead, phase 4): where
## it lives, what it gives, how often, and the grass it eats.
func get_animal(id: StringName) -> Dictionary:
	return get_entry(&"animals", id)


## A topic of the How to play page (data/help/<id>.json; the UI plan's step 3): its title, its
## place in the list and its words.
func get_help(id: StringName) -> Dictionary:
	return get_entry(&"help", id)


## A kind of thing to search (data/searchables/<id>.json; the wasteland pivot, N4): its name,
## how many finds a search gives, when it comes back and the table it is rolled from.
func get_searchable(id: StringName) -> Dictionary:
	return get_entry(&"searchables", id)


## Clears everything and loads all JSON under `root`. Returns the problems found;
## an empty result means every file is valid and every reference resolves.
func load_all(root: String = DATA_ROOT) -> PackedStringArray:
	errors = []
	_forget_order()
	_collections = {&"items": {}, &"quests": {}, &"dialogues": {}, &"enemies": {}, &"breakables": {}, &"rules": {}, &"recipes": {}, &"crops": {}, &"shops": {}, &"crafting": {}, &"villagers": {}, &"buildings": {}, &"animals": {}, &"help": {}, &"tips": {}, &"searchables": {}}
	if not DirAccess.dir_exists_absolute(root):
		errors.append("%s: data directory does not exist." % root)
		return errors
	for stray: String in DirAccess.get_files_at(root):
		if stray.ends_with(".json"):
			errors.append("%s: JSON must live in a kind directory (%s)." % [root.path_join(stray), ", ".join(DIRECTORY_KINDS.keys())])
	for dir_name: String in DirAccess.get_directories_at(root):
		var dir_path: String = root.path_join(dir_name)
		if not DIRECTORY_KINDS.has(dir_name):
			errors.append("%s: unknown data directory. Known: %s." % [dir_path, ", ".join(DIRECTORY_KINDS.keys())])
			continue
		for file_name: String in DirAccess.get_files_at(dir_path):
			if file_name.ends_with(".json"):
				_load_file(dir_path.path_join(file_name), DIRECTORY_KINDS[dir_name])
	_validate_references()
	return errors


func _load_file(path: String, kind: StringName) -> void:
	var text: String = FileAccess.get_file_as_string(path)
	if text.is_empty():
		errors.append("%s: file is empty or unreadable." % path)
		return
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		errors.append("%s:%d: invalid JSON: %s" % [path, json.get_error_line(), json.get_error_message()])
		return
	if typeof(json.data) != TYPE_DICTIONARY:
		errors.append("%s: the top level must be a JSON object." % path)
		return
	var data: Dictionary = json.data
	match kind:
		KIND_ITEMS:
			_load_list(path, data, "items", &"item", &"items")
		KIND_QUEST:
			_register(path, data, &"quest", &"quests")
		KIND_DIALOGUE:
			_register(path, data, &"dialogue", &"dialogues")
		KIND_ENEMY:
			_register(path, data, &"enemy", &"enemies")
		KIND_BREAKABLE:
			_register(path, data, &"breakable", &"breakables")
		KIND_RULES:
			_register(path, data, &"rules", &"rules")
		KIND_RECIPE:
			_register(path, data, &"recipe", &"recipes")
		KIND_CROP:
			_register(path, data, &"crop", &"crops")
		KIND_SHOP:
			_register(path, data, &"shop", &"shops")
		KIND_VILLAGER:
			_register(path, data, &"villager", &"villagers")
		KIND_CRAFTING:
			_register(path, data, &"crafting", &"crafting")
		KIND_BUILDING:
			_register(path, data, &"building", &"buildings")
		KIND_ANIMAL:
			_register(path, data, &"animal", &"animals")
		KIND_HELP:
			_register(path, data, &"help", &"help")
		KIND_TIPS:
			_load_list(path, data, "tips", &"tip", &"tips")
		KIND_SEARCHABLE:
			_register(path, data, &"searchable", &"searchables")


## Registers every object in the array `data[key]`.
func _load_list(path: String, data: Dictionary, key: String, kind: StringName, collection: StringName) -> void:
	if not data.has(key):
		return
	if typeof(data[key]) != TYPE_ARRAY:
		errors.append("%s: '%s' must be an array." % [path, key])
		return
	for element: Variant in (data[key] as Array):
		if typeof(element) != TYPE_DICTIONARY:
			errors.append("%s: every entry in '%s' must be an object." % [path, key])
			continue
		_register(path, element, kind, collection)


## Checks required fields and id uniqueness, then stores the entry. Returns success.
func _register(path: String, entry: Dictionary, kind: StringName, collection: StringName) -> bool:
	if not _has_required(path, entry, kind, str(entry.get("id", "?"))):
		return false
	var id: StringName = StringName(str(entry["id"]))
	if _collections[collection].has(id):
		errors.append("%s: duplicate %s id '%s' (also in %s)." % [path, kind, id, _collections[collection][id]["_source"]])
		return false
	entry["_source"] = path
	_collections[collection][id] = entry
	_forget_order()
	return true


func _has_required(path: String, entry: Dictionary, kind: StringName, label: String) -> bool:
	var ok: bool = true
	for field: String in REQUIRED_FIELDS[kind]:
		if not entry.has(field):
			errors.append("%s: %s '%s' is missing required field '%s'." % [path, kind, label, field])
			ok = false
	return ok


# --- Cross-references ------------------------------------------------------

func _validate_references() -> void:
	for quest: Dictionary in _collections[&"quests"].values():
		_check_quest(quest)
	for dialogue: Dictionary in _collections[&"dialogues"].values():
		_check_dialogue(dialogue)
	for enemy: Dictionary in _collections[&"enemies"].values():
		_check_enemy(enemy)
	for breakable: Dictionary in _collections[&"breakables"].values():
		_check_breakable(breakable)
	for rules: Dictionary in _collections[&"rules"].values():
		_check_rules(rules)
	var known: Callable = func(id: String) -> bool: return _collections[&"items"].has(StringName(id))
	for recipe: Dictionary in _collections[&"recipes"].values():
		for problem: String in Cooking.problems(recipe, known):
			errors.append("%s: recipe '%s': %s" % [recipe["_source"], recipe["id"], problem])
	var item_of: Callable = func(id: String) -> Dictionary: return _collections[&"items"].get(StringName(id), {})
	var is_crop: Callable = func(id: String) -> bool: return _collections[&"crops"].has(StringName(id))
	for crop: Dictionary in _collections[&"crops"].values():
		for problem: String in Crops.problems(crop, item_of):
			errors.append("%s: crop '%s': %s" % [crop["_source"], crop["id"], problem])
	var animal_of: Callable = func(id: String) -> Dictionary: return _collections[&"animals"].get(StringName(id), {})
	for shop: Dictionary in _collections[&"shops"].values():
		for problem: String in Shop.problems(shop, item_of, animal_of):
			errors.append("%s: shop '%s': %s" % [shop["_source"], shop["id"], problem])
	# Crafting recipes: each can be used, and names only furnishings, skills and buildings the
	# game has.
	var furnishings: Variant = get_rules(RULES_CRAFTING).get("furnishings", [])
	var rooms: Variant = get_rules(RULES_CRAFTING).get("rooms", {})
	var skill_ids: Array = []
	for skill: StringName in Skills.new(get_rules(RULES_SKILLS)).ids():
		skill_ids.append(String(skill))
	var building_ids: Array = []
	for id: StringName in ids(&"buildings"):
		building_ids.append(String(id))
	for crafted: Dictionary in _collections[&"crafting"].values():
		for problem: String in Crafting.problems(crafted, item_of, furnishings if typeof(furnishings) == TYPE_ARRAY else [], skill_ids,
				rooms if typeof(rooms) == TYPE_DICTIONARY else {}, building_ids):
			errors.append("%s: crafting recipe '%s': %s" % [crafted["_source"], crafted["id"], problem])
	_check_buildings(item_of)
	_check_help()
	_check_tips()
	# The kinds of thing to search (N4): each can be used.
	for searchable: Dictionary in _collections[&"searchables"].values():
		for problem: String in Scavenge.problems(searchable, item_of):
			errors.append("%s: searchable '%s': %s" % [searchable["_source"], searchable["id"], problem])
	# The animals of the hero's land (the Homestead, phase 4): each can be used.
	var building_of: Callable = func(id: String) -> Dictionary: return _collections[&"buildings"].get(StringName(id), {})
	for animal: Dictionary in _collections[&"animals"].values():
		for problem: String in Herd.problems(animal, item_of, building_of):
			errors.append("%s: animal '%s': %s" % [animal["_source"], animal["id"], problem])
	# Villagers: each can be used, and no two share a conversation (it is how one is known).
	var friendship: Friendship = Friendship.new(get_rules(RULES_FRIENDSHIP))
	var has_dialogue: Callable = func(id: String) -> bool: return _collections[&"dialogues"].has(StringName(id))
	var spoken_for: Dictionary = {}
	for villager: Dictionary in _collections[&"villagers"].values():
		for problem: String in friendship.villager_problems(villager, item_of, has_dialogue):
			errors.append("%s: villager '%s': %s" % [villager["_source"], villager["id"], problem])
		var theirs: String = str(villager["dialogue"])
		if spoken_for.has(theirs):
			errors.append("%s: villager '%s' has the conversation '%s', which villager '%s' has already." % [villager["_source"], villager["id"], theirs, spoken_for[theirs]])
		spoken_for[theirs] = villager["id"]
	for item: Dictionary in _collections[&"items"].values():
		var stats: Variant = item.get("stats", {})
		if Crops.is_seed(item):
			for problem: String in Crops.seed_problems(item, is_crop):
				errors.append("%s: item '%s': %s" % [item["_source"], item["id"], problem])
		if typeof(stats) == TYPE_DICTIONARY and (stats as Dictionary).has("ammo"):
			_check_id(item["_source"], "item '%s' ammo" % item["id"], &"items", str(stats["ammo"]))
		# A weapon's own length, effort and slot (the wasteland pivot, N9).
		if str(item.get("type", "")) == Inventory.MELEE_TYPE:
			for problem: String in CombatRules.weapon_problems(item):
				errors.append("%s: item '%s': %s" % [item["_source"], item["id"], problem])
		if Food.is_food(item):
			for problem: String in Food.problems(item):
				errors.append("%s: item '%s': %s" % [item["_source"], item["id"], problem])
		if ToolUse.is_farm_tool(item):
			for problem: String in ToolUse.problems(item):
				errors.append("%s: item '%s': %s" % [item["_source"], item["id"], problem])
		# What is set down on the hero's land (the Homestead): its stats say what it is there.
		if Placement.is_placeable(item):
			for problem: String in Placement.problems(item, SceneryAtlas.KINDS):
				errors.append("%s: item '%s': %s" % [item["_source"], item["id"], problem])


## The buildings of the hero's land (the Homestead): each can be used, has its room's scene if
## it names one, and has one kit that sets it down; and every kit sets down a building.
func _check_buildings(item_of: Callable) -> void:
	var is_tile: Callable = func(kind: String) -> bool: return GreyboxTiles.is_known_kind(kind)
	var is_room: Callable = func(room: String) -> bool: return ResourceLoader.exists(WorldPaths.scene_for(StringName(room)))
	var kits: Dictionary = {}
	for item: Dictionary in _collections[&"items"].values():
		if not Buildings.is_kit(item):
			continue
		var building: StringName = Buildings.building_of_kit(item)
		if not _collections[&"buildings"].has(building):
			errors.append("%s: item '%s': a kit's stats name its 'building', one of data/buildings (got '%s')." % [item["_source"], item["id"], building])
		elif kits.has(building):
			errors.append("%s: item '%s': building '%s' has a kit already ('%s')." % [item["_source"], item["id"], building, kits[building]])
		kits[building] = item["id"]
		if bool(item.get("stackable", false)):
			errors.append("%s: item '%s': a kit doesn't stack (one of each building)." % [item["_source"], item["id"]])
	for building: Dictionary in _collections[&"buildings"].values():
		for problem: String in Buildings.problems(building, is_tile, is_room):
			errors.append("%s: building '%s': %s" % [building["_source"], building["id"], problem])
		if not kits.has(StringName(str(building["id"]))):
			errors.append("%s: building '%s' has no kit (an item of type 'kit' naming it) to set it down." % [building["_source"], building["id"]])
		var held: Dictionary = Buildings.holds(building)
		if not held.is_empty() and (item_of.call(String(held["item"])) as Dictionary).is_empty():
			errors.append("%s: building '%s' holds '%s', which is no item." % [building["_source"], building["id"], held["item"]])


## The How to play page's topics (the UI plan's step 3): a title and words, a whole number for
## their place, and braces that name only keys the input map has (HelpText).
func _check_help() -> void:
	var actions: Array = InputMap.get_actions()
	for topic: Dictionary in _collections[&"help"].values():
		var path: String = topic["_source"]
		for field: String in ["title", "text"]:
			if typeof(topic[field]) != TYPE_STRING or str(topic[field]).is_empty():
				errors.append("%s: help '%s': '%s' must be words." % [path, topic["id"], field])
		if typeof(topic["order"]) not in [TYPE_INT, TYPE_FLOAT] or float(topic["order"]) != floorf(float(topic["order"])):
			errors.append("%s: help '%s': 'order' must be a whole number." % [path, topic["id"]])
		for name: String in HelpText.braces(str(topic["text"])):
			if not HelpText.is_known(name, actions):
				errors.append("%s: help '%s': {%s} names no key of the input map." % [path, topic["id"], name])


## The tips (the UI plan's step 4): their words, order and checks (Tips.problems), the
## condition as every condition is checked, and braces that name only keys the input map has.
func _check_tips() -> void:
	var actions: Array = InputMap.get_actions()
	var types: Dictionary = {}
	for item: Dictionary in _collections[&"items"].values():
		types[str(item.get("type", ""))] = true
	var known_item: Callable = func(name: String) -> bool: return _collections[&"items"].has(StringName(name)) or types.has(name)
	var known_area: Callable = func(name: String) -> bool: return ResourceLoader.exists(WorldPaths.scene_for(StringName(name)))
	for tip: Dictionary in _collections[&"tips"].values():
		var path: String = tip["_source"]
		for problem: String in Tips.problems(tip, known_area, known_item):
			errors.append("%s: tip '%s': %s" % [path, tip["id"], problem])
		var when: Variant = tip["when"]
		if typeof(when) == TYPE_DICTIONARY and (when as Dictionary).has("condition"):
			_check_condition(path, "tip '%s' condition" % tip["id"], when["condition"])
		for name: String in HelpText.braces(str(tip["words"])):
			if not HelpText.is_known(name, actions):
				errors.append("%s: tip '%s': {%s} names no key of the input map." % [path, tip["id"], name])


func _check_quest(quest: Dictionary) -> void:
	var path: String = quest["_source"]
	var label: String = "quest '%s'" % quest["id"]
	if typeof(quest["stages"]) != TYPE_DICTIONARY or (quest["stages"] as Dictionary).is_empty():
		errors.append("%s: %s needs a non-empty 'stages' object." % [path, label])
		return
	var stages: Dictionary = quest["stages"]
	var completes: bool = false
	if quest.has("auto_start") and typeof(quest["auto_start"]) != TYPE_BOOL:
		errors.append("%s: %s 'auto_start' must be true or false." % [path, label])
	if not stages.has(str(quest["start_stage"])):
		errors.append("%s: %s start_stage '%s' is not a stage." % [path, label, quest["start_stage"]])
	for stage_id: Variant in stages:
		var where: String = "%s stage '%s'" % [label, stage_id]
		if typeof(stages[stage_id]) != TYPE_DICTIONARY:
			errors.append("%s: %s must be an object." % [path, where])
			continue
		var stage: Dictionary = stages[stage_id]
		_has_required(path, stage, &"stage", "%s/%s" % [quest["id"], stage_id])
		for element: Variant in _array_field(path, where, stage, "objectives"):
			var objective: Dictionary = element if typeof(element) == TYPE_DICTIONARY else {}
			if _has_required(path, objective, &"objective", "%s/%s" % [stage_id, objective.get("id", "?")]):
				_check_condition(path, "%s objective '%s'" % [where, objective["id"]], objective["complete_when"])
		var transitions: Array = _array_field(path, where, stage, "transitions")
		for i: int in transitions.size():
			var transition: Dictionary = transitions[i] if typeof(transitions[i]) == TYPE_DICTIONARY else {}
			var t_where: String = "%s transition %d" % [where, i]
			if not _has_required(path, transition, &"transition", "%s/%d" % [stage_id, i]):
				continue
			_check_condition(path, t_where, transition["when"])
			if not stages.has(str(transition["to"])):
				errors.append("%s: %s goes to unknown stage '%s'." % [path, t_where, transition["to"]])
		_check_effect_list(path, where + " on_enter", stage.get("on_enter", []))
		var on_enter: Variant = stage.get("on_enter", [])
		if typeof(on_enter) == TYPE_ARRAY:
			for effect: Variant in on_enter:
				if typeof(effect) == TYPE_DICTIONARY and str((effect as Dictionary).get("type", "")) == "complete_quest":
					completes = true
	if not completes:
		errors.append("%s: %s can never finish: no stage's on_enter has a 'complete_quest' effect." % [path, label])


func _check_dialogue(dialogue: Dictionary) -> void:
	var path: String = dialogue["_source"]
	var label: String = "dialogue '%s'" % dialogue["id"]
	if typeof(dialogue["nodes"]) != TYPE_DICTIONARY or (dialogue["nodes"] as Dictionary).is_empty():
		errors.append("%s: %s needs a non-empty 'nodes' object." % [path, label])
		return
	var nodes: Dictionary = dialogue["nodes"]
	if dialogue.has("speakers") and typeof(dialogue["speakers"]) != TYPE_DICTIONARY:
		errors.append("%s: %s 'speakers' must be an object (speaker id -> display name)." % [path, label])
	if not nodes.has(str(dialogue["start"])):
		errors.append("%s: %s start '%s' is not a node." % [path, label, dialogue["start"]])
	var openings: Array = _array_field(path, label, dialogue, "openings")
	for i: int in openings.size():
		var where_open: String = "%s opening %d" % [label, i]
		var opening: Dictionary = openings[i] if typeof(openings[i]) == TYPE_DICTIONARY else {}
		if not opening.has("node") or not nodes.has(str(opening["node"])):
			errors.append("%s: %s needs 'node', one of the dialogue's nodes (got '%s')." % [path, where_open, opening.get("node", "")])
		if not opening.has("conditions"):
			errors.append("%s: %s needs 'conditions' (without any it would always be used: change 'start' instead)." % [path, where_open])
		else:
			_check_condition_list(path, where_open + " conditions", opening["conditions"])
	for node_id: Variant in nodes:
		var where: String = "%s node '%s'" % [label, node_id]
		var node: Dictionary = nodes[node_id] if typeof(nodes[node_id]) == TYPE_DICTIONARY else {}
		if not _has_required(path, node, &"dialogue_node", "%s/%s" % [dialogue["id"], node_id]):
			continue
		_check_effect_list(path, where + " on_enter", node.get("on_enter", []))
		var options: Array = node["options"] if typeof(node["options"]) == TYPE_ARRAY else []
		for i: int in options.size():
			var o_where: String = "%s option %d" % [where, i]
			var option: Dictionary = options[i] if typeof(options[i]) == TYPE_DICTIONARY else {}
			if not option.has("text"):
				errors.append("%s: %s needs 'text'." % [path, o_where])
			_check_condition_list(path, o_where + " conditions", option.get("conditions", []))
			_check_effect_list(path, o_where + " effects", option.get("effects", []))
			if not option.has("next"):
				errors.append("%s: %s needs 'next' (a node id, or null to end)." % [path, o_where])
			elif option["next"] != null and not nodes.has(str(option["next"])):
				errors.append("%s: %s 'next' points to unknown node '%s'." % [path, o_where, option["next"]])


func _check_enemy(enemy: Dictionary) -> void:
	var path: String = enemy["_source"]
	var label: String = "enemy '%s'" % enemy["id"]
	if not ENEMY_BEHAVIOURS.has(str(enemy["behaviour"])):
		errors.append("%s: %s has unknown behaviour '%s'. Known: %s." % [path, label, enemy["behaviour"], ", ".join(ENEMY_BEHAVIOURS)])
	for field: String in ["health", "speed", "contact_damage"]:
		var value: Variant = enemy[field]
		if (typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT) or float(value) < 0.0:
			errors.append("%s: %s '%s' must be a number of 0 or more." % [path, label, field])
	if enemy.has("boss"):
		var boss: Variant = enemy["boss"]
		if typeof(boss) != TYPE_DICTIONARY:
			errors.append("%s: %s 'boss' must be an object." % [path, label])
		elif not WEAK_POINTS.has(str((boss as Dictionary).get("weak_point", "arrow"))):
			errors.append("%s: %s has unknown weak_point '%s'. Known: %s." % [path, label, boss["weak_point"], ", ".join(WEAK_POINTS)])
	# What its touch takes from the hero's energy, and when it is there at all (the Bogwisp).
	if enemy.has("energy_drain"):
		var drain: Variant = enemy["energy_drain"]
		if (typeof(drain) != TYPE_INT and typeof(drain) != TYPE_FLOAT) or float(drain) < 0.0:
			errors.append("%s: %s 'energy_drain' must be a number of 0 or more." % [path, label])
	if enemy.has("appears") and not ENEMY_APPEARS.has(str(enemy["appears"])):
		errors.append("%s: %s has unknown 'appears' '%s'. Known: %s." % [path, label, enemy["appears"], ", ".join(ENEMY_APPEARS)])
	if enemy.has("wisp"):
		var wisp: Variant = enemy["wisp"]
		if typeof(wisp) != TYPE_DICTIONARY:
			errors.append("%s: %s 'wisp' must be an object." % [path, label])
		else:
			for number: String in WispBrain.DEFAULTS:
				var value: Variant = (wisp as Dictionary).get(number, WispBrain.DEFAULTS[number])
				if (typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT) or float(value) <= 0.0:
					errors.append("%s: %s 'wisp' needs '%s' to be a number above 0." % [path, label, number])
	if enemy.has("charge"):
		var charge: Variant = enemy["charge"]
		if typeof(charge) != TYPE_DICTIONARY:
			errors.append("%s: %s 'charge' must be an object." % [path, label])
		else:
			for number: String in ChargerBrain.DEFAULTS:
				var value: Variant = (charge as Dictionary).get(number, ChargerBrain.DEFAULTS[number])
				if (typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT) or float(value) <= 0.0:
					errors.append("%s: %s 'charge' needs '%s' to be a number above 0." % [path, label, number])
	_check_drops(path, label, enemy)


## A set of rules must be one the game knows, and usable by the class that reads it.
func _check_rules(rules: Dictionary) -> void:
	var path: String = rules["_source"]
	var id: StringName = StringName(str(rules["id"]))
	if not RULE_SETS.has(id):
		errors.append("%s: unknown rules '%s'. Known: %s." % [path, id, ", ".join(RULE_SETS)])
		return
	var problems: PackedStringArray = []
	match id:
		RULES_TIME:
			problems = DayClock.problems(rules)
		RULES_ENERGY:
			problems = EnergyRules.problems(rules)
		RULES_HOURS:
			problems = Hours.problems(rules)
		RULES_NIGHT:
			problems = NightRules.problems(rules)
		RULES_DUNGEON:
			problems = DungeonRules.problems(rules, func(place: String) -> bool: return ResourceLoader.exists(WorldPaths.scene_for(StringName(place))))
		RULES_FARM:
			problems = Farm.problems(rules)
		RULES_SKILLS:
			problems = Skills.problems(rules, EnergyRules.COSTS)
		RULES_FRIENDSHIP:
			var item_types: Array = []
			for item: Dictionary in _collections[&"items"].values():
				if not item_types.has(str(item["type"])):
					item_types.append(str(item["type"]))
			problems = Friendship.problems(rules, item_types)
		RULES_MINE:
			problems = MineRules.problems(rules, func(item_id: String) -> Dictionary: return _collections[&"items"].get(StringName(item_id), {}))
		RULES_CRAFTING:
			problems = Crafting.rules_problems(rules)
		RULES_HOMESTEAD:
			problems = HomesteadRules.problems(rules, func(item_id: String) -> Dictionary: return _collections[&"items"].get(StringName(item_id), {}))
		RULES_GROUND_DETAIL:
			problems = GroundDetails.problems(rules)
		RULES_ATTACKS:
			problems = AttackRules.problems(rules, EnergyRules.COSTS)
		RULES_SHIELD:
			problems = BlockRules.problems(rules)
		RULES_MUSIC:
			problems = MusicTracks.problems(rules)
		RULES_SCREEN:
			problems = ScreenLook.problems(rules)
		RULES_THIRST:
			problems = ThirstRules.problems(rules)
		RULES_LAMPS:
			problems = LampRules.problems(rules, func(place: String) -> bool: return ResourceLoader.exists(WorldPaths.scene_for(StringName(place))))
		RULES_ZONES:
			problems = ZoneRules.problems(rules, func(item_id: String) -> Dictionary: return _collections[&"items"].get(StringName(item_id), {}),
				func(place: String) -> bool: return ResourceLoader.exists(WorldPaths.scene_for(StringName(place))))
	for problem: String in problems:
		errors.append("%s: rules '%s': %s" % [path, id, problem])


func _check_breakable(breakable: Dictionary) -> void:
	var path: String = breakable["_source"]
	var label: String = "breakable '%s'" % breakable["id"]
	var breaks_on: Array = _array_field(path, label, breakable, "breaks_on")
	if breaks_on.is_empty():
		errors.append("%s: %s needs something in 'breaks_on' that can break it." % [path, label])
	for kind: Variant in breaks_on:
		if not BREAKS_ON.has(str(kind)):
			errors.append("%s: %s 'breaks_on' has unknown '%s'. Known: %s." % [path, label, kind, ", ".join(BREAKS_ON)])
	if breakable.has("burst") and not BREAK_BURSTS.has(str(breakable["burst"])):
		errors.append("%s: %s has unknown burst '%s'. Known: %s." % [path, label, breakable["burst"], ", ".join(BREAK_BURSTS)])
	var hits: Variant = breakable.get("hits", 1)
	if (typeof(hits) != TYPE_INT and typeof(hits) != TYPE_FLOAT) or float(hits) != floorf(float(hits)) or int(hits) < 1:
		errors.append("%s: %s 'hits' must be a whole number of 1 or more." % [path, label])
	if breakable.has("returns") and not BreakableReturns.is_valid(breakable["returns"]):
		errors.append("%s: %s 'returns' must be 'daily', 'never' or a whole number of days, 2 or more (left out, it is back on every visit)." % [path, label])
	_check_drops(path, label, breakable)


## A weighted drop table (enemies, breakables): known types, weights above 0, real items.
func _check_drops(path: String, label: String, entry: Dictionary) -> void:
	var drops: Array = _array_field(path, label, entry, "drops")
	for i: int in drops.size():
		var where: String = "%s drop %d" % [label, i]
		if typeof(drops[i]) != TYPE_DICTIONARY:
			errors.append("%s: %s must be an object." % [path, where])
			continue
		var drop: Dictionary = drops[i]
		if not DROP_TYPES.has(str(drop.get("type", ""))):
			errors.append("%s: %s has unknown type '%s'. Known: %s." % [path, where, drop.get("type", ""), ", ".join(DROP_TYPES)])
		var weight: Variant = drop.get("weight")
		if (typeof(weight) != TYPE_INT and typeof(weight) != TYPE_FLOAT) or float(weight) <= 0.0:
			errors.append("%s: %s needs a 'weight' above 0." % [path, where])
		if str(drop.get("type", "")) == "item":
			if not drop.has("item"):
				errors.append("%s: %s of type 'item' needs 'item'." % [path, where])
			else:
				_check_id(path, where + " item", &"items", str(drop["item"]))


# --- Conditions & effects --------------------------------------------------

func _check_condition_list(path: String, where: String, list: Variant) -> void:
	if typeof(list) != TYPE_ARRAY:
		errors.append("%s: %s must be an array of conditions." % [path, where])
		return
	for i: int in (list as Array).size():
		_check_condition(path, "%s[%d]" % [where, i], list[i])


func _check_condition(path: String, where: String, raw: Variant) -> void:
	if typeof(raw) != TYPE_DICTIONARY:
		errors.append("%s: %s: a condition must be an object." % [path, where])
		return
	var condition: Dictionary = raw
	var type_name: String = str(condition.get("type", ""))
	if not CONDITION_FIELDS.has(type_name):
		errors.append("%s: %s: unknown condition type '%s'. Known: %s." % [path, where, type_name, ", ".join(CONDITION_FIELDS.keys())])
		return
	if not _has_fields(path, where, "condition", type_name, condition, CONDITION_FIELDS[type_name]):
		return
	_check_reference_fields(path, where, condition)
	match type_name:
		"all", "any":
			_check_condition_list(path, "%s %s" % [where, type_name], condition["of"])
		"not":
			_check_condition(path, where + " not", condition["condition"])
		"quest_stage":
			_check_stage(path, where, str(condition["quest"]), str(condition["stage"]))
		"quest_status":
			if not QuestState.STATUSES.has(StringName(str(condition["status"]))):
				errors.append("%s: %s: unknown quest status '%s'. Known: %s." % [path, where, condition["status"], ", ".join(QuestState.STATUSES)])
		"friendship":
			var marks: Variant = condition["marks"]
			var most: int = Friendship.new(get_rules(RULES_FRIENDSHIP)).marks
			var counted: bool = typeof(marks) == TYPE_INT or (typeof(marks) == TYPE_FLOAT and float(marks) == roundf(float(marks)))
			if not counted or int(marks) < 1 or int(marks) > most:
				errors.append("%s: %s: 'marks' must be a whole number from 1 to %d, not '%s'." % [path, where, most, marks])
		"days_since":
			var days: Variant = condition["days"]
			var whole: bool = typeof(days) == TYPE_INT or (typeof(days) == TYPE_FLOAT and float(days) == roundf(float(days)))
			if not whole or int(days) < 1:
				errors.append("%s: %s: 'days' must be a whole number, 1 or more, not '%s'." % [path, where, days])


func _check_effect_list(path: String, where: String, list: Variant) -> void:
	if typeof(list) != TYPE_ARRAY:
		errors.append("%s: %s must be an array of effects." % [path, where])
		return
	for i: int in (list as Array).size():
		var w: String = "%s[%d]" % [where, i]
		if typeof(list[i]) != TYPE_DICTIONARY:
			errors.append("%s: %s: an effect must be an object." % [path, w])
			continue
		var effect: Dictionary = list[i]
		var type_name: String = str(effect.get("type", ""))
		if not EFFECT_FIELDS.has(type_name):
			errors.append("%s: %s: unknown effect type '%s'. Known: %s." % [path, w, type_name, ", ".join(EFFECT_FIELDS.keys())])
			continue
		if not _has_fields(path, w, "effect", type_name, effect, EFFECT_FIELDS[type_name]):
			continue
		_check_reference_fields(path, w, effect)
		if type_name == "set_quest_stage":
			_check_stage(path, w, str(effect["quest"]), str(effect["stage"]))
		if type_name == "practise" and not Skills.new(get_rules(RULES_SKILLS)).has_deed(StringName(str(effect["skill"])), StringName(str(effect["deed"]))):
			errors.append("%s: %s: no skill '%s' grows by a deed '%s' (data/rules/skills.json)." % [path, w, effect["skill"], effect["deed"]])
		if type_name == "teach_recipe":
			var recipe: Dictionary = get_recipe(StringName(str(effect["recipe"])))
			if not recipe.is_empty() and not Cooking.is_taught(recipe):
				errors.append("%s: %s: the recipe '%s' is known from the start: there is nothing to teach (mark it \"taught\": true)." % [path, w, effect["recipe"]])
		if type_name == "shop" and not Shop.MODES.has(StringName(str(effect["mode"]))):
			errors.append("%s: %s: a shop's 'mode' must be 'buy' or 'sell', not '%s'." % [path, w, effect["mode"]])


func _has_fields(path: String, where: String, what: String, type_name: String,
		entry: Dictionary, fields: Array) -> bool:
	var ok: bool = true
	for field: String in fields:
		if not entry.has(field):
			errors.append("%s: %s: %s '%s' is missing '%s'." % [path, where, what, type_name, field])
			ok = false
	return ok


## Every field named in REFERENCE_FIELDS must point at a registered id.
func _check_reference_fields(path: String, where: String, entry: Dictionary) -> void:
	for field: String in REFERENCE_FIELDS:
		if entry.has(field):
			_check_id(path, "%s %s" % [where, field], REFERENCE_FIELDS[field], str(entry[field]))


func _check_id(path: String, where: String, collection: StringName, id: String) -> bool:
	if _collections[collection].has(StringName(id)):
		return true
	errors.append("%s: %s refers to unknown %s id '%s'." % [path, where, String(collection).trim_suffix("s"), id])
	return false


## `entry[key]` as an array; missing means empty, anything else is reported.
func _array_field(path: String, where: String, entry: Dictionary, key: String) -> Array:
	var value: Variant = entry.get(key, [])
	if typeof(value) == TYPE_ARRAY:
		return value
	errors.append("%s: %s '%s' must be an array." % [path, where, key])
	return []


## Missing quests are reported by _check_reference_fields; this only checks the stage.
func _check_stage(path: String, where: String, quest_id: String, stage_id: String) -> void:
	var quest: Dictionary = get_quest(StringName(quest_id))
	if quest.is_empty() or typeof(quest.get("stages")) != TYPE_DICTIONARY:
		return
	if not (quest["stages"] as Dictionary).has(stage_id):
		errors.append("%s: %s: quest '%s' has no stage '%s'." % [path, where, quest_id, stage_id])
