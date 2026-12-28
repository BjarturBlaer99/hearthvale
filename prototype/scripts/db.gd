class_name Db
extends RefCounted
## The game's data, read once from data/*.json.

static var _cache: Dictionary = {}


static func table(name: String) -> Dictionary:
	if not _cache.has(name):
		var text: String = FileAccess.get_file_as_string("res://data/%s.json" % name)
		_cache[name] = JSON.parse_string(text)
	return _cache[name]


static func item(id: String) -> Dictionary:
	return table("items").get(id, {})


static func item_name(id: String) -> String:
	return item(id).get("name", id)


static func rules(section: String) -> Variant:
	return table("rules")[section]


static func recipes(kind: String) -> Array:
	return table("recipes")[kind]


static func quest(id: String) -> Dictionary:
	return table("quests")[id]


static func person(id: String) -> Dictionary:
	return table("talk")[id]


## What one of the crew does at home, and how they fight if they go out; what they say is in person().
static func crew(id: String) -> Dictionary:
	return table("crew")["cats"][id]
