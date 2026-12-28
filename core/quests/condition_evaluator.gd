class_name ConditionEvaluator
extends RefCounted
## Evaluates the shared condition vocabulary (docs/data/CONDITIONS_AND_EFFECTS.md) against a
## game-state snapshot in GameState.to_dict() shape. Pure: build one per check from a fresh
## snapshot. DataRegistry has already validated the conditions' shape and ids, so anything
## unrecognised here simply counts as not met.

## What days_since() gives for a flag that came true before days were kept (an older save).
const LONG_AGO: int = 1000000

var _state: Dictionary
## The rules of friendship, for the `friendship` condition: points are in the snapshot, but how
## many make a mark is a rule. Without them no friendship condition is met.
var _friendship: Friendship


func _init(state: Dictionary, friendship: Friendship = null) -> void:
	_state = state
	_friendship = friendship


## An evaluator for `state` as it stands (GameState, or a stand-in with to_dict()): what
## conditions read of it (its condition_state() if it has one, else its whole snapshot), and its
## rules of friendship if it has any.
static func for_state(state: Object) -> ConditionEvaluator:
	var rules: Friendship = state.call(&"friendship") as Friendship if state.has_method(&"friendship") else null
	var snapshot: Dictionary = state.call(&"condition_state") if state.has_method(&"condition_state") else state.call(&"to_dict")
	return ConditionEvaluator.new(snapshot, rules)


func is_met(condition: Dictionary) -> bool:
	match str(condition.get("type", "")):
		"flag":
			return _same(_section("flags").get(str(condition["flag"]), false), condition["value"])
		"has_item":
			return item_count(str(condition["item"])) >= int(condition["count"])
		"found":
			return has_found(str(condition["item"]))
		"quest_stage":
			return str(_section("quests").get(str(condition["quest"]), "")) == str(condition["stage"])
		"quest_status":
			return String(QuestState.status_in(_section("quests"), _section("flags"), str(condition["quest"]))) == str(condition["status"])
		"days_since":
			return days_since(str(condition["flag"])) >= int(condition["days"])
		"friendship":
			return friend_marks(str(condition["villager"])) >= int(condition["marks"])
		"all":
			return all_met(condition["of"])
		"any":
			for inner: Variant in condition["of"]:
				if is_met(inner):
					return true
			return false
		"not":
			return not is_met(condition["condition"])
	return false


func all_met(conditions: Array) -> bool:
	return unmet(conditions).is_empty()


## The conditions in `conditions` that aren't met, in order.
func unmet(conditions: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for condition: Variant in conditions:
		if not is_met(condition):
			out.append(condition)
	return out


## How many dawns have passed since `flag` came true: 0 on the day itself, -1 if it isn't
## true. A flag with no day kept counts as LONG_AGO.
func days_since(flag: String) -> int:
	var value: Variant = _section("flags").get(flag, false)
	if typeof(value) != TYPE_BOOL or not value:
		return -1
	var days: Dictionary = _section("flag_days")
	if not days.has(flag):
		return LONG_AGO
	return maxi(int(_state.get("day", 1)) - int(days[flag]), 0)


## The marks of friendship with `villager` (a villager id): 0 for a stranger, or with no rules
## of friendship to count by.
func friend_marks(villager: String) -> int:
	var friend: Variant = _section("friends").get(villager)
	if _friendship == null or typeof(friend) != TYPE_DICTIONARY:
		return 0
	return _friendship.marks_at(int((friend as Dictionary).get("points", 0)))


## Whether he has ever held `item_id` (the snapshot's "found", and whatever he carries now): it
## stays true when the last of it is used up, set down or given away.
func has_found(item_id: String) -> bool:
	var held: Variant = _state.get("found", [])
	if typeof(held) == TYPE_ARRAY and (held as Array).has(item_id):
		return true
	return item_count(item_id) > 0


func item_count(item_id: String) -> int:
	for stack: Variant in _state.get("inventory", []):
		if str((stack as Dictionary).get("id", "")) == item_id:
			return int((stack as Dictionary).get("count", 0))
	return 0


func _section(key: String) -> Dictionary:
	var value: Variant = _state.get(key, {})
	return value if typeof(value) == TYPE_DICTIONARY else {}


## Equality that never errors across types: numbers compare by value, anything else must
## also share a type.
static func _same(a: Variant, b: Variant) -> bool:
	var a_number: bool = typeof(a) == TYPE_INT or typeof(a) == TYPE_FLOAT
	var b_number: bool = typeof(b) == TYPE_INT or typeof(b) == TYPE_FLOAT
	if a_number and b_number:
		return is_equal_approx(float(a), float(b))
	return typeof(a) == typeof(b) and a == b
