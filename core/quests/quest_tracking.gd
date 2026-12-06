class_name QuestTracking
extends RefCounted
## Which quest the HUD's tracker shows, and which of its objectives (the UI plan's step 2, T2;
## docs/progress/ui-help-quests-plan.md). Pure: it is given the quests as the quest log lists
## them (QuestRunner.started_quests(): active ones first, then finished ones) and decides.

## How many lines the tracker has, its title's among them.
const LINES: int = 4
## How many of those are a stage's objectives.
const OBJECTIVE_LINES: int = LINES - 1


## The quest the tracker shows, of `quests` (QuestRunner.started_quests() entries):
## 1. `chosen` (the player's choice in the quest log), while it is active;
## 2. else `main` (the quest that begins by itself), while it is active;
## 3. else the first active quest in the quest log's order;
## 4. else none (&""), and the tracker hides.
static func shown(chosen: StringName, quests: Array[Dictionary], main: StringName) -> StringName:
	for wanted: StringName in [chosen, main]:
		if wanted != &"" and is_active(wanted, quests):
			return wanted
	for entry: Dictionary in quests:
		if entry.get("status", &"") == QuestState.ACTIVE:
			return StringName(str(entry.get("id", "")))
	return &""


## The entry of `quest_id` in `quests`, or {} when it isn't there.
static func entry_of(quest_id: StringName, quests: Array[Dictionary]) -> Dictionary:
	if quest_id == &"":
		return {}
	for entry: Dictionary in quests:
		if StringName(str(entry.get("id", ""))) == quest_id:
			return entry
	return {}


## Whether `quest_id` is started and not finished, by `quests`.
static func is_active(quest_id: StringName, quests: Array[Dictionary]) -> bool:
	return entry_of(quest_id, quests).get("status", &"") == QuestState.ACTIVE


## Whether the player may choose `entry` (a started_quests() entry) for the screen: an active
## quest may be, a finished one may not.
static func can_track(entry: Dictionary) -> bool:
	return entry.get("status", &"") == QuestState.ACTIVE


## The objectives the tracker has room for (`room` lines), in their order: all of them when
## they fit; when they don't, those done give way first, then the last ones.
static func objectives_shown(objectives: Array, room: int = OBJECTIVE_LINES) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if room <= 0:
		return out
	var dropping: int = maxi(objectives.size() - room, 0)
	for objective: Variant in objectives:
		if typeof(objective) != TYPE_DICTIONARY:
			continue
		if dropping > 0 and bool((objective as Dictionary).get("done", false)):
			dropping -= 1
			continue
		out.append(objective)
	return out.slice(0, room)


## An objective's words as the quest log and the tracker show them.
static func objective_words(objective: Dictionary) -> String:
	var text: String = str(objective.get("text", ""))
	return text + " (optional)" if bool(objective.get("optional", false)) else text
