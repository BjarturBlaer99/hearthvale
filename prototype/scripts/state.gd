class_name State
extends RefCounted
## Everything the game remembers, and its rules. It knows nothing of scenes, so the tests can run it
## alone. What it wants to tell the player goes out by signal.

signal news(text: String, kind: String)
signal sound(id: String)
signal screen(id: String)
signal dropped(id: String, n: int)

const VERSION := 5
const BEDS := 14
const CELL := 24
## A slot for everything that can be held: a blade, five tools, the bow, bombs and three kinds of seed.
const SLOTS := 11

var day: int = 1
var minute: float = 360.0
var hp: int = 8
var hp_max: int = 8
var energy: float = 300.0
var thirst: float = 100.0
var pack: Dictionary = {}
var bar: Array = []
var hand: int = 0
var can_water: int = 0
var flags: Dictionary = {}
var tally: Dictionary = {}
var quests: Dictionary = {}
var tracked: String = "main"
var skills: Dictionary = {"fight": 0, "farm": 0, "scav": 0, "cook": 0}
var friends: Dictionary = {}
var beds: Array = []
var built: Dictionary = {}
var dug: Dictionary = {}
var gone: Dictionary = {}
var stores: Dictionary = {"home": {}, "yard": {}}
var furnace: Dictionary = {}
var hens: Array = []
var seed_number: int = 1
var zone: String = "bunker"
var seen_tips: Dictionary = {}
## What was left lying in each zone: [item, how many, x, y].
var lying: Dictionary = {}
## Who of the crew is out with him, and how much they can take before they sit down.
var mate: String = ""
var mate_hp: int = 0
## Who has been out with him today: whoever was, did no work.
var out: Array = []
## What each of them is asked to do at home, where it isn't what they would do anyway.
var work: Dictionary = {}
## What they have made or found for him, in the box by his bunk.
var box: Dictionary = {}
## Portions in the pot by the stove: everybody at home eats one each night.
var pot: int = int(Db.rules("pot")["start"])
## Last night there was not enough for everybody, and nobody works until they have eaten.
var hungry: bool = false
## What he has chosen to build next at the plan table.
var plan: String = ""


func _init() -> void:
	bar.resize(SLOTS)
	bar.fill("")
	for i: int in BEDS:
		beds.append({"soil": "wild", "kind": i % 4, "wet": false, "crop": "", "age": 0, "dry": 0})


static func fresh() -> State:
	var s: State = State.new()
	s.seed_number = randi() % 100000
	s.add("water", 2)
	s.add("tin", 2)
	s.start_auto_quests()
	return s


# ---------------------------------------------------------------- the pack

func count(id: String) -> int:
	return int(pack.get(id, 0))


func room(id: String) -> int:
	return int(Db.item(id).get("stack", 99)) - count(id)


## Puts things in the pack and gives back how many did not fit.
func add(id: String, n: int = 1) -> int:
	var fits: int = mini(n, room(id))
	if fits > 0:
		pack[id] = count(id) + fits
		_settle(id)
		if Db.item(id).get("type") == "food":
			flags["first_food"] = true
		if Db.item(id).get("type") == "placeable":
			flags["has_place"] = true
		if id == "heart_piece":
			pack.erase(id)
			_one_more_heart()
	return n - fits


func _one_more_heart() -> void:
	hp_max += 2
	hp = hp_max
	news.emit("You have one more heart.", "heart")
	sound.emit("heart_get")


## Something given to him: what does not fit is laid at his feet.
func give(id: String, n: int = 1) -> void:
	var left: int = add(id, n)
	if id != "heart_piece":
		news.emit("+%d %s" % [n, Db.item_name(id)] if n > 1 else "+ %s" % Db.item_name(id), id)
	if left > 0:
		dropped.emit(id, left)


func take(id: String, n: int = 1) -> bool:
	if count(id) < n:
		return false
	pack[id] = count(id) - n
	if pack[id] <= 0:
		pack.erase(id)
	return true


func has_all(needs: Dictionary) -> bool:
	for id: String in needs:
		if count(id) < int(needs[id]):
			return false
	return true


func shortage(needs: Dictionary) -> String:
	var words: Array[String] = []
	for id: String in needs:
		var short: int = int(needs[id]) - count(id)
		if short > 0:
			words.append("%d %s" % [short, Db.item_name(id)])
	return "" if words.is_empty() else "You are short of %s." % " and ".join(words)


# ---------------------------------------------------------------- the item bar

static func goes_in_hand(id: String) -> bool:
	return Db.item(id).get("type", "") in ["sword", "tool", "bow", "bomb", "seed"]


func _settle(id: String) -> void:
	if not goes_in_hand(id) or bar.has(id):
		return
	if id == "iron_sword" and bar.has("rusty_sword"):
		bar[bar.find("rusty_sword")] = id
		return
	var free: int = bar.find("")
	if free >= 0:
		bar[free] = id


func in_hand() -> String:
	var id: String = bar[hand]
	return id if id != "" and count(id) > 0 else ""


func step_hand(by: int) -> void:
	for i: int in range(1, bar.size() + 1):
		var k: int = posmod(hand + by * i, bar.size())
		if bar[k] != "" and count(bar[k]) > 0:
			hand = k
			return


func choose_hand(k: int) -> bool:
	if k < 0 or k >= bar.size() or bar[k] == "" or count(bar[k]) <= 0:
		return false
	hand = k
	return true


func swap_bar(a: int, b: int) -> void:
	var held: String = bar[a]
	bar[a] = bar[b]
	bar[b] = held


# ---------------------------------------------------------------- the body

func cost(action: String) -> float:
	var c: float = Db.rules("energy").get(action, 0.0)
	var skill: String = {"hoe": "farm", "can": "farm", "pick": "scav", "axe": "scav", "shovel": "scav"}.get(action, "fight")
	if action != "sprint":
		c *= 1.0 - float(Db.rules("skills")["ease"]) * level(skill)
	var t: Dictionary = Db.rules("thirst")
	if thirst <= 0.0:
		c *= float(t["parched_cost"])
	elif thirst < float(t["thirsty"]):
		c *= float(t["thirsty_cost"])
	return c


func spend(action: String, times: float = 1.0) -> void:
	energy = maxf(0.0, energy - cost(action) * times)


func can_run() -> bool:
	return energy > float(Db.rules("energy")["no_run_below"])


func pace() -> float:
	return 0.82 if energy < float(Db.rules("energy")["slow_below"]) else 1.0


func hurt(halves: int) -> void:
	hp = maxi(0, hp - halves)


func heal(halves: int) -> void:
	hp = mini(hp_max, hp + halves)


func eat(id: String) -> bool:
	var it: Dictionary = Db.item(id)
	if it.get("type") != "food" or not take(id):
		return false
	var more: float = 1.0 + 0.08 * level("cook") if is_dish(id) else 1.0
	energy = minf(300.0, energy + float(it["energy"]) * more)
	thirst = clampf(thirst + float(it["thirst"]), 0.0, 100.0)
	heal(int(it["hearts"]))
	count_deed("eat")
	return true


static func is_dish(id: String) -> bool:
	for r: Dictionary in Db.recipes("cook"):
		if r["makes"] == id:
			return true
	return false


## Drinks from the flask, sweet water first. Returns what he drank, or "".
func drink() -> String:
	for id: String in ["water", "ditch_water"]:
		if count(id) > 0:
			if thirst >= 98.0:
				return "full"
			take(id)
			thirst = minf(100.0, thirst + float(Db.item(id)["thirst"]))
			energy = maxf(1.0, energy + float(Db.item(id).get("energy", 0)))
			return id
	return ""


## Fills the flask and the can. What the flask holds, sweet and foul together, is four drinks.
func fill(id: String) -> int:
	var free: int = 4 - count("water") - count("ditch_water")
	if free > 0:
		pack[id] = count(id) + free
	if count("watering_can") > 0:
		can_water = 10
	return maxi(0, free)


# ---------------------------------------------------------------- the clock

func is_night() -> bool:
	return minute >= float(Db.rules("clock")["night"]) or minute < float(Db.rules("clock")["wake"])


func lamps_lit() -> bool:
	return minute >= float(Db.rules("clock")["dusk"]) or minute < float(Db.rules("clock")["dawn"])


## How dark it is outside: 0 by day, 1 at night.
func darkness() -> float:
	if minute < 420.0:
		return clampf((420.0 - minute) / 60.0, 0.0, 1.0) * 0.6
	return clampf((minute - 1080.0) / 150.0, 0.0, 1.0)


func hour_text() -> String:
	var m: int = int(minute) % 1440
	return "%02d:%02d" % [m / 60, (m % 60) / 10 * 10]


## Lets time pass. Returns true when the day is over and he can stay up no longer.
func tick(seconds: float) -> bool:
	var c: Dictionary = Db.rules("clock")
	var before: int = int(minute / 60.0)
	var minutes: float = seconds * float(c["minutes_per_second"])
	minute += minutes
	thirst = maxf(0.0, thirst - minutes / 60.0 * float(Db.rules("thirst")["per_hour"]))
	if int(minute / 60.0) != before:
		count_deed("hours")
		if minute >= 480.0 and not hungry and spot_of("pip") == "work" and job("pip").get("garden", false):
			_mind_garden()
	return minute >= float(c["end"])


## A night's sleep, or the morning after a collapse. Returns the lines to show on waking.
func sleep(collapsed: bool = false) -> Array[String]:
	var lines: Array[String] = []
	day += 1
	minute = float(Db.rules("clock")["wake"])
	thirst = maxf(0.0, thirst - float(Db.rules("thirst")["night"]))
	if collapsed:
		var lost: int = mini(30, int(count("coin") * 0.1))
		if lost > 0:
			take("coin", lost)
		energy = 150.0
		hp = maxi(hp, hp_max / 2)
		lines.append("You dropped where you stood. %s carried you home." % ("Someone" if mate == "" else str(Db.person(mate)["name"])) + (" %d chits are gone." % lost if lost > 0 else ""))
	else:
		energy = 300.0
		hp = hp_max
	thirst = maxf(thirst, 20.0)
	lines.append_array(_crew_night())
	lines.append_array(_supper())
	lines.append_array(_newcomers())
	lines.append_array(_new_day())
	return lines


func _new_day() -> Array[String]:
	var lines: Array[String] = []
	var ripe: int = 0
	var dead: int = 0
	for bed: Dictionary in beds:
		if bed["crop"] != "" and bed["age"] >= 0 and bed["age"] < days_of(bed["crop"], is_built("sun")):
			if bed["wet"]:
				bed["age"] += 1
				bed["dry"] = 0
				ripe += 1 if bed["age"] >= days_of(bed["crop"], is_built("sun")) else 0
			else:
				bed["dry"] += 1
				if bed["dry"] >= 2:
					bed["age"] = -1
					dead += 1
		bed["wet"] = is_built("water") and bed["soil"] == "tilled"
	if ripe > 0:
		lines.append("Something in the garden is ripe.")
	if dead > 0:
		lines.append("Something in the garden has withered.")
	for h: Dictionary in hens:
		if h["petted"]:
			h["egg"] = true
		h["petted"] = false
	if hens.any(func(h: Dictionary) -> bool: return h["egg"]):
		lines.append("There is an egg in the nest.")
	for key: String in built:
		built[key]["age"] = int(built[key].get("age", 0)) + 1
	for id: String in gone.keys():
		if int(gone[id]) > 0 and day >= int(gone[id]):
			gone.erase(id)
	if not furnace.is_empty() and not furnace["ready"]:
		furnace["ready"] = true
		lines.append("The furnace has gone quiet: the bars are ready.")
	return lines


# ---------------------------------------------------------------- the pot

## Who lives here besides him: the first three, and whoever has come since.
func cats() -> Array:
	return Db.table("crew")["cats"].keys().filter(func(who: String) -> bool: return not Db.crew(who).has("comes") or flags.has("came_" + who))


## How many eat, himself among them.
func mouths() -> int:
	return cats().size() + 1


static func fills(id: String) -> int:
	return int(Db.item(id).get("fills", 0))


## Puts food in the pot and gives back how many went in. If they went hungry they eat as soon as there is enough.
func put_in_pot(id: String, n: int = 1) -> int:
	var each: int = fills(id)
	if each <= 0:
		return 0
	n = mini(mini(n, count(id)), ceili((int(Db.rules("pot")["most"]) - pot) / float(each)))
	if n <= 0:
		return 0
	take(id, n)
	pot = mini(int(Db.rules("pot")["most"]), pot + n * each)
	count_deed("pot", n)
	if hungry and pot >= mouths():
		pot -= mouths()
		hungry = false
		news.emit("Everybody has eaten. Back to work!", "friend")
		sound.emit("friend")
	return n


## The end of the day: everybody eats, or there isn't enough and what there was is gone. After the feast nobody touches
## the pot.
func _supper() -> Array[String]:
	var lines: Array[String] = []
	if int(flags.get("feast_day", 0)) == day - 1 and flags.has("feast_day"):
		hungry = false
		lines.append("You slept late, all nine of you. Somebody had put the plates away.")
	else:
		hungry = pot < mouths()
		pot = 0 if hungry else pot - mouths()
	if hungry:
		lines.append("There was not enough in the pot for everybody. Nobody will work until you have filled it.")
	elif pot < mouths():
		lines.append("The pot by the stove won't feed everybody tonight.")
	return lines


# ---------------------------------------------------------------- the works

static func work_data(id: String) -> Dictionary:
	return Db.table("works")["works"][id]


## Every work, in the order of the plan.
static func all_works() -> Array:
	var list: Array = []
	for p: Dictionary in Db.table("works")["parts"]:
		list.append_array(p["works"])
	return list


func is_built(id: String) -> bool:
	return flags.has(work_data(id).get("flag", "built_" + id))


## Why he can't build it now, apart from what he is short of; "" when he could.
func why_not_work(id: String) -> String:
	var w: Dictionary = work_data(id)
	if is_built(id):
		return "It stands already."
	if w.has("hand"):
		return w["hand"]
	if id != "table" and not is_built("table"):
		return "Mend the plan table first."
	var before: Dictionary = part_before(id)
	if not w.get("open", false) and not before["works"].all(is_built):
		return "First comes the rest of \"%s\"." % before["name"]
	if w.get("all", false):
		if mouths() < int(Db.table("works")["most"]):
			return "There are nine places at it, and %d of you. Somebody out there hasn't seen a light yet." % mouths()
		if cats().any(is_new):
			return "Somebody is still standing by the great door. Ask them in first."
	return ""


## The part of the plan that must stand before this work can be begun.
static func part_before(id: String) -> Dictionary:
	var last: Dictionary = {"name": "", "works": []}
	for p: Dictionary in Db.table("works")["parts"]:
		if id in p["works"]:
			return last
		last = p
	return last


## Builds it out of what is in his pack. Returns "" when it stands, or why not.
func build_work(id: String) -> String:
	var why: String = why_not_work(id)
	if why == "":
		why = shortage(work_data(id)["needs"])
	if why == "":
		_stands(id)
	return why


## Sets the core in the machine sun, with his own paws and not at the table. Returns "" when it shines, or why not.
func light_sun() -> String:
	var why: String = "It shines already." if is_built("sun") else shortage(work_data("sun")["needs"])
	if why == "":
		_stands("sun")
	elif plan == "" and is_built("table") and not is_built("sun"):
		plan = "sun"
	return why


func _stands(id: String) -> void:
	var w: Dictionary = work_data(id)
	for i: String in w["needs"]:
		take(i, int(w["needs"][i]))
	flags[w.get("flag", "built_" + id)] = true
	if plan == id:
		plan = ""
	if w.get("heart", false):
		_one_more_heart()
	if id == "forge" and not furnace.is_empty():
		# what still lay in the old furnace is done, and he takes it out of the new one
		furnace["ready"] = true
	if w.get("all", false):
		# everybody is at the table, whoever was out with him as well, and nobody is hungry
		mate = ""
		hungry = false
		flags["feast_day"] = day
	count_deed("works")


## Whoever has heard, or smelled, that there is a home here.
func _newcomers() -> Array[String]:
	var lines: Array[String] = []
	for who: String in Db.table("crew")["cats"]:
		var c: Dictionary = Db.crew(who).get("comes", {})
		if not c.is_empty() and is_built(c["after"]) and not flags.has("came_" + who):
			flags["came_" + who] = true
			lines.append(c["line"])
	return lines


## Somebody who has come to the door and not been spoken to yet.
func is_new(who: String) -> bool:
	return Db.crew(who).has("door") and not flags.has("met_" + who)


# ---------------------------------------------------------------- the crew

## The work one of them was asked to do, or does anyway.
func asked_of(who: String) -> String:
	return work.get(who, Db.crew(who)["job"])


## What they do just now: that, or else what the school has for them at this hour.
func job_of(who: String) -> String:
	var l: Dictionary = Db.crew(who).get("lessons", {})
	if not l.is_empty() and is_built("school") and minute >= float(l.get("from", 0)) and minute < float(l.get("to", 9999)):
		return l["job"]
	return asked_of(who)


func job(who: String) -> Dictionary:
	return Db.crew(who)["jobs"][job_of(who)]


## What one of them is about at this hour: "mate", "work", "stove" or "tree" of an evening, "bed", or "door" for
## somebody who has just come and waits to be spoken to.
func spot_of(who: String) -> String:
	var hours: Dictionary = Db.table("crew")["hours"]
	if mate == who:
		return "mate"
	if minute >= float(hours["bed"]) or minute < float(Db.rules("clock")["wake"]):
		return "bed"
	if is_new(who):
		return "door"
	if hungry and flags.has("plate"):
		return "stove"
	if minute >= float(hours["supper"]):
		if flags.has("sun_wound"):
			return "tree"
		# until the crate has been pushed away there is no room round the stove
		return "stove" if flags.has("plate") else "work"
	return "work"


## Where that is: the zone, the place, and which way they face.
func place_of(who: String) -> Array:
	var s: String = spot_of(who)
	return job(who)["at"] if s == "work" else (bed_of(who)["bed"] if s == "bed" else Db.crew(who).get(s, []))


## Where one of them sleeps: "bed", where they stand before they lie down, "lies", where their picture goes, and
## "asleep", which picture. Whoever came before there was a bed for them sleeps somewhere else until there is.
func bed_of(who: String) -> Dictionary:
	var c: Dictionary = Db.crew(who)
	var until: Dictionary = c.get("until", {})
	var b: Dictionary = c if until.is_empty() or is_built(until["work"]) else until
	return {"bed": b["bed"], "lies": b["lies"], "asleep": b.get("asleep", who + "_asleep")}


## How long one who has had enough in a fight sits before they get up by themselves.
func down_time() -> float:
	return float(Db.table("crew")["down"]) * (0.5 if is_built("room") else 1.0)


## One of them comes along. Whoever was out with him before goes home.
func take_along(who: String) -> void:
	mate = who
	mate_hp = int(Db.crew(who)["hp"])
	if who not in out:
		out.append(who)
	news.emit("%s comes with you." % Db.person(who)["name"], "friend")
	sound.emit("friend")


func send_home() -> void:
	if mate != "":
		news.emit("%s goes home." % Db.person(mate)["name"], "")
	mate = ""


## Water for every bed with something in it, and a word for each hen.
func _mind_garden() -> void:
	for bed: Dictionary in beds:
		if bed["crop"] != "" and bed["age"] >= 0:
			bed["wet"] = true
	for h: Dictionary in hens:
		h["petted"] = true


## The end of their day: what the ones who stayed at home have to show for it, and everybody home.
func _crew_night() -> Array[String]:
	var made: bool = false
	for who: String in cats():
		if who in out or hungry or is_new(who):
			continue
		var j: Dictionary = Db.crew(who)["jobs"][asked_of(who)]
		var got: Array = []
		if j.get("garden", false):
			_mind_garden()
		if j.has("finds"):
			got = roll(j["finds"], "crew " + who)
		for g: Array in j.get("gives", []):
			var r: RandomNumberGenerator = RandomNumberGenerator.new()
			r.seed = hash("%d/%d/%s" % [seed_number, day, g[0]])
			got.append([g[0], r.randi_range(int(g[1]), int(g[2]))])
		for g: Array in got:
			box[g[0]] = int(box.get(g[0], 0)) + int(g[1])
			made = true
	mate = ""
	mate_hp = 0
	out = []
	var lines: Array[String] = []
	if made:
		lines.append("The crew have put something in the box by your bunk.")
	return lines


## Takes what the box holds. What he can't carry stays in it.
func empty_box() -> void:
	for id: String in box.keys():
		var left: int = add(id, int(box[id]))
		if left < int(box[id]):
			news.emit("+%d %s" % [int(box[id]) - left, Db.item_name(id)], id)
		if left > 0:
			box[id] = left
		else:
			box.erase(id)
	count_deed("box")


# ---------------------------------------------------------------- the garden

## How long a crop takes. Under the sun it is ripe a day sooner.
static func days_of(crop: String, sun: bool) -> int:
	return maxi(1, int(Db.rules("crops")[crop]["days"]) - (1 if sun else 0))


func is_ripe(i: int) -> bool:
	var b: Dictionary = beds[i]
	return b["crop"] != "" and b["age"] >= days_of(b["crop"], is_built("sun"))


## Which of the five pictures a crop shows.
func crop_stage(i: int) -> int:
	var b: Dictionary = beds[i]
	if b["age"] < 0:
		return 4
	if is_ripe(i):
		return 3
	if b["age"] == 0:
		return 0
	return 1 if float(b["age"]) / days_of(b["crop"], is_built("sun")) < 0.5 else 2


## Works the bed with what is in his hand. Returns "" when it is done, or why not.
func work_bed(i: int, id: String) -> String:
	var b: Dictionary = beds[i]
	var it: Dictionary = Db.item(id)
	match it.get("tool", it.get("type", "")):
		"hoe":
			if b["soil"] == "wild":
				b["soil"] = "bare"
				give("fibre", 1 + (i % 2))
				if not flags.has("first_seeds"):
					flags["first_seeds"] = true
					give("turnip_seeds", 6)
				elif (i * 7 + day) % 3 == 0:
					give("turnip_seeds", 1)
			elif b["age"] < 0:
				b["crop"] = ""
				b["age"] = 0
				b["dry"] = 0
			elif b["soil"] == "bare":
				b["soil"] = "tilled"
				count_deed("till")
			elif b["crop"] != "":
				return "Something is growing here."
			else:
				return "It is tilled already."
			practise("farm")
			return ""
		"can":
			if b["soil"] != "tilled":
				return "Till it first."
			if can_water <= 0:
				return "The can is empty."
			if b["wet"]:
				return "It is wet already."
			can_water -= 1
			b["wet"] = true
			if b["crop"] != "":
				count_deed("water")
				practise("farm")
			return ""
		"seed":
			if b["soil"] == "wild":
				return "Clear it with the hoe first."
			if b["soil"] != "tilled":
				return "Till it first."
			if b["crop"] != "":
				return "Something is growing here."
			take(id)
			b["crop"] = it["crop"]
			b["age"] = 0
			b["dry"] = 0
			count_deed("sow")
			return ""
	return "no"


func harvest(i: int) -> bool:
	if not is_ripe(i):
		return false
	var crop: String = beds[i]["crop"]
	var n: int = int(Db.rules("crops")[crop]["gives"]) + (1 if level("farm") >= 3 else 0)
	if room(crop) < n:
		news.emit("Your pack is full of those.", "")
		return false
	give(crop, n)
	beds[i]["crop"] = ""
	beds[i]["age"] = 0
	count_deed("harvest")
	practise("farm", 2)
	return true


# ---------------------------------------------------------------- making things

func known(recipe: Dictionary) -> bool:
	return holds(recipe.get("known", ""))


func recipe_list(kind: String) -> Array:
	return Db.recipes(kind).filter(func(r: Dictionary) -> bool: return known(r) and not (r.has("flag") and flags.has(r["flag"])))


## Makes a thing. Returns "" when it is made, or why not.
func make(kind: String, recipe: Dictionary) -> String:
	var short: String = shortage(recipe["needs"])
	if short != "":
		return short
	var n: int = int(recipe.get("n", 1))
	if kind == "smelt" and not is_built("forge"):
		if not furnace.is_empty():
			return "The furnace is busy."
		for id: String in recipe["needs"]:
			take(id, int(recipe["needs"][id]))
		furnace = {"makes": recipe["makes"], "n": 1, "ready": false}
		return ""
	if recipe.has("flag"):
		flags[recipe["flag"]] = true
	elif recipe["makes"] != "water" and room(recipe["makes"]) < n:
		return "You can carry no more of those."
	for id: String in recipe["needs"]:
		take(id, int(recipe["needs"][id]))
	if not recipe.has("flag"):
		add(recipe["makes"], n)
	count_deed("cook" if kind == "cook" else "craft")
	if kind == "cook":
		practise("cook", 2)
	return ""


func empty_furnace() -> bool:
	if furnace.is_empty() or not furnace["ready"]:
		return false
	give(furnace["makes"], int(furnace["n"]))
	furnace = {}
	return true


## The load may be up to five bars, one more each time he adds to it on the same day. In the star forge each bar is
## made at once, and there is no load.
func stoke(recipe: Dictionary) -> String:
	if not is_built("forge") and not furnace.is_empty() and not furnace["ready"] and furnace["makes"] == recipe["makes"]:
		if int(furnace["n"]) >= 5:
			return "It holds five at the most."
		var short: String = shortage(recipe["needs"])
		if short != "":
			return short
		for id: String in recipe["needs"]:
			take(id, int(recipe["needs"][id]))
		furnace["n"] = int(furnace["n"]) + 1
		return ""
	return make("smelt", recipe)


# ---------------------------------------------------------------- trade and the chests

func buy(id: String, price: int) -> String:
	if count("coin") < price:
		return "You can't pay for that."
	if (id == "water" and count("water") + count("ditch_water") >= 4) or (id != "water" and room(id) < 1):
		return "You can carry no more of those."
	take("coin", price)
	add(id)
	return ""


func sell(id: String, n: int = 1) -> int:
	n = mini(n, count(id))
	if n <= 0:
		return 0
	take(id, n)
	var pay: int = n * int(Db.item(id)["price"])
	add("coin", pay)
	return pay


func store_put(store: String, id: String) -> void:
	var n: int = count(id)
	if n > 0:
		take(id, n)
		stores[store][id] = int(stores[store].get(id, 0)) + n


func store_take(store: String, id: String) -> void:
	var n: int = mini(int(stores[store].get(id, 0)), room(id))
	if n > 0:
		stores[store][id] = int(stores[store][id]) - n
		if stores[store][id] <= 0:
			stores[store].erase(id)
		add(id, n)


# ---------------------------------------------------------------- building on the lot

static func cell_key(c: Vector2i) -> String:
	return "%d,%d" % [c.x, c.y]


func why_not_place(c: Vector2i, id: String, blocked: bool) -> String:
	if blocked:
		return "Something is in the way."
	if built.has(cell_key(c)):
		return "Something stands there."
	if dug.has(cell_key(c)) and id != "path":
		return "The ground is dug up. Lay flagstones there."
	return ""


func place(c: Vector2i, id: String) -> bool:
	if built.has(cell_key(c)) or not take(id):
		return false
	built[cell_key(c)] = {"id": id, "age": 0}
	dug.erase(cell_key(c))
	count_deed("build")
	return true


func take_up(c: Vector2i) -> String:
	var k: String = cell_key(c)
	if not built.has(k):
		return ""
	var id: String = built[k]["id"]
	if id == "chest" and not stores["yard"].is_empty() and built.values().filter(func(b: Dictionary) -> bool: return b["id"] == "chest").size() == 1:
		return "full"
	if room(id) < 1:
		return "room"
	built.erase(k)
	add(id)
	return id


func dig(c: Vector2i) -> Array:
	dug[cell_key(c)] = day
	count_deed("dig")
	practise("scav")
	return roll("dig", "dig%s" % cell_key(c))


# ---------------------------------------------------------------- finding things

## What a search finds: the same for the same place on the same day.
func roll(table: String, place_id: String, times: int = 1) -> Array:
	var r: RandomNumberGenerator = RandomNumberGenerator.new()
	r.seed = hash("%d/%d/%s" % [seed_number, day, place_id])
	var loot: Array = Db.rules("loot")[table]
	var out: Array = []
	for i: int in times:
		var pick: Array = loot[r.randi_range(0, loot.size() - 1)]
		out.append([pick[0], r.randi_range(int(pick[1]), int(pick[2]))])
	return out


## Marks something as taken, broken or searched, for good (days 0) or for so many days.
func clear_place(id: String, days: int) -> void:
	gone[id] = day + days if days > 0 else 0


func is_gone(id: String) -> bool:
	return gone.has(id)


# ---------------------------------------------------------------- skills and friends

func level(skill: String) -> int:
	var n: int = 0
	for need: float in Db.rules("skills")["levels"]:
		n += 1 if float(skills.get(skill, 0)) >= need else 0
	return n


## With a school he learns twice as fast.
func practise(skill: String, points: int = 1) -> void:
	var before: int = level(skill)
	skills[skill] = int(skills[skill]) + points * (2 if is_built("school") else 1)
	if level(skill) > before:
		news.emit("%s is now level %d." % [Db.rules("skills")["names"][skill], level(skill)], "skill")
		sound.emit("skill")


func marks(who: String) -> int:
	return mini(int(Db.rules("friends")["most"]), int(friends.get(who, {}).get("points", 0)) / int(Db.rules("friends")["mark"]))


func befriend(who: String, points: int) -> void:
	var before: int = marks(who)
	if not friends.has(who):
		friends[who] = {"points": 0, "talked": 0, "gift": 0}
	friends[who]["points"] = mini(100, int(friends[who]["points"]) + points)
	if marks(who) > before:
		news.emit("%s likes you better." % Db.person(who)["name"], "friend")
		sound.emit("friend")


func greet(who: String) -> void:
	befriend(who, 0)
	if int(friends[who]["talked"]) != day:
		friends[who]["talked"] = day
		befriend(who, int(Db.rules("friends")["talk"]))


func can_gift(who: String) -> bool:
	return int(friends.get(who, {}).get("gift", 0)) != day


func gift(who: String, id: String) -> bool:
	if not can_gift(who) or not take(id):
		return false
	befriend(who, 0)
	friends[who]["gift"] = day
	var liked: bool = id in Db.person(who)["likes"]
	befriend(who, int(Db.rules("friends")["liked" if liked else "gift"]))
	return true


# ---------------------------------------------------------------- the story

func count_deed(id: String, n: int = 1) -> void:
	tally[id] = int(tally.get(id, 0)) + n


## Whether a condition holds. Several joined by "&" must all hold; "!" turns one round.
func holds(cond: String) -> bool:
	if cond == "":
		return true
	for part: String in cond.split("&"):
		var no: bool = part.begins_with("!")
		var w: PackedStringArray = part.trim_prefix("!").split(":")
		var yes: bool = false
		match w[0]:
			"flag": yes = flags.has(w[1])
			"has": yes = count(w[1]) >= int(w[2])
			"tally": yes = int(tally.get(w[1], 0)) >= int(w[2])
			"quest": yes = step_of(w[1]) == w[2]
			"done": yes = is_done(w[1])
			"friend": yes = marks(w[1]) >= int(w[2])
			"night": yes = is_night()
			"low": yes = energy < 40.0
			"hurt": yes = hp < hp_max
			"mate": yes = mate == w[1] if w.size() > 1 else mate != ""
			"job": yes = asked_of(w[1]) == w[2]
			"does": yes = job_of(w[1]) == w[2]
			"at": yes = spot_of(w[1]) == w[2]
			"box": yes = not box.is_empty()
			"pot": yes = pot < mouths()
			"hungry": yes = hungry
		if yes == no:
			return false
	return true


func apply(effects: Array) -> void:
	for e: String in effects:
		var w: PackedStringArray = e.split(":", true, 2)
		match w[0]:
			"give": give(w[1], int(w[2]))
			"take": take(w[1], int(w[2]))
			"flag": flags[w[1]] = true
			"quest": begin_quest(w[1])
			"friend": befriend(w[1], int(w[2]))
			"say": news.emit(w[1], "")
			"ui": screen.emit(w[1])
			"job": work[w[1]] = w[2]
			"plan": plan = w[1]
			"heal":
				if hp < hp_max:
					news.emit("You are mended.", "heart")
				heal(hp_max)
			"mate":
				if w[1] == "home":
					send_home()
				else:
					take_along(w[1])


func start_auto_quests() -> void:
	for id: String in Db.table("quests"):
		if Db.quest(id).get("auto", false):
			begin_quest(id)


func begin_quest(id: String) -> void:
	if not quests.has(id):
		quests[id] = 0
		news.emit("New quest: %s" % Db.quest(id)["name"], "quest")
		sound.emit("quest")


func is_done(id: String) -> bool:
	return quests.has(id) and int(quests[id]) >= Db.quest(id)["steps"].size()


func step_of(id: String) -> String:
	return "" if not quests.has(id) or is_done(id) else str(Db.quest(id)["steps"][int(quests[id])]["id"])


func step_text(id: String) -> String:
	return "Done." if is_done(id) else str(Db.quest(id)["steps"][int(quests[id])]["text"])


## Moves every quest on as far as what has happened lets it.
func check_quests() -> void:
	for id: String in quests.keys():
		while not is_done(id) and holds(Db.quest(id)["steps"][int(quests[id])]["done"]):
			quests[id] = int(quests[id]) + 1
			if is_done(id):
				news.emit("Quest done: %s" % Db.quest(id)["name"], "quest")
				sound.emit("solved")
				apply(Db.quest(id).get("end", []))
			elif id == tracked:
				sound.emit("quest")
	if is_done(tracked):
		# on with the story, or else with the first thing that is still to be done
		var left: Array = quests.keys().filter(func(q: String) -> bool: return not is_done(q))
		tracked = "main" if "main" in left or left.is_empty() else left[0]
	if flags.has("hens") and hens.is_empty():
		hens = [{"petted": false, "egg": false}, {"petted": false, "egg": false}]


## The first tip that fits now and has not been shown.
func next_tip() -> String:
	for t: Array in Db.table("help")["tips"]:
		if not seen_tips.has(t[0]) and holds(t[1]):
			seen_tips[t[0]] = true
			return t[2]
	return ""


# ---------------------------------------------------------------- saving

const FIELDS: Array[String] = ["day", "minute", "hp", "hp_max", "energy", "thirst", "pack", "bar", "hand", "can_water", "flags", "tally", "quests", "tracked", "skills",
	"friends", "beds", "built", "dug", "gone", "stores", "furnace", "hens", "seed_number", "zone", "seen_tips", "lying",
	"mate", "mate_hp", "out", "work", "box", "pot", "hungry", "plan"]


func to_dict() -> Dictionary:
	var d: Dictionary = {"version": VERSION}
	for f: String in FIELDS:
		var v: Variant = get(f)
		d[f] = v.duplicate(true) if v is Dictionary or v is Array else v
	return d


## What an older game wrote, as this one would have written it.
static func _carried_over(d: Dictionary) -> Dictionary:
	var was: int = int(d.get("version", 0))
	if was < 1 or was >= VERSION or not d.get("quests") is Dictionary or not d.get("flags") is Dictionary:
		return d
	d = d.duplicate(true)
	d["version"] = VERSION
	if was < 2:
		# the crew moved in: speaking to Old Bram now comes before the look outside (steps 4 and 5 changed places)
		if int(d["quests"].get("main", 0)) == 5 and not d["flags"].has("met_bram"):
			d["quests"]["main"] = 4
		if d["flags"].has("met_bram") and not d["quests"].has("crew"):
			d["quests"]["crew"] = 0
	if was < 3:
		# the plan table came, and with it the pipes that were made at the workbench
		if d["flags"].has("drip"):
			d["flags"].erase("drip")
			d["flags"]["built_water"] = true
		if d["flags"].has("clock_told"):
			d["quests"]["home"] = 0
			d["plan"] = "table"
	if was < 4:
		# the second part of the plan came: whoever had done the first goes on with it
		if int(d["quests"].get("home", 0)) >= Db.quest("home")["steps"].size():
			d["quests"]["fire"] = 0
	if was < 5:
		# and the last part
		if int(d["quests"].get("fire", 0)) >= Db.quest("fire")["steps"].size():
			d["quests"]["nine"] = 0
	return d


static func from_dict(d: Dictionary) -> State:
	d = _carried_over(d)
	if int(d.get("version", 0)) != VERSION or not d.get("beds") is Array or not d.get("pack") is Dictionary:
		return null
	var s: State = State.new()
	for f: String in FIELDS:
		if d.has(f):
			s.set(f, _whole(d[f]) if f not in ["minute", "energy", "thirst"] else float(d[f]))
	while s.bar.size() < SLOTS:
		s.bar.append("")
	return s


## JSON gives every number back as a float: what was whole is made whole again.
static func _whole(v: Variant) -> Variant:
	if v is float and v == floorf(v):
		return int(v)
	if v is Array:
		return v.map(func(x: Variant) -> Variant: return _whole(x))
	if v is Dictionary:
		var o: Dictionary = {}
		for k: Variant in v:
			o[k] = _whole(v[k])
		return o
	return v
