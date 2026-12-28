class_name BreakableReturns
extends RefCounted
## When a breakable is back after it is cut (the wasteland pivot, N6; docs/TECH_DESIGN.md §32),
## pure. Its data's "returns" says:
##   left out: back on every visit (tall grass, a pot);
##   "daily":  back the next morning (a branch, a stump);
##   a whole number of days, 2 or more: back that many mornings on (old timber: cut on day d,
##             it is back on day d + n);
##   "never":  cleared, it is gone for good (the land keeps its cell: scrub, thorn, a log).
## One that waits for a morning keeps the day it was cut in a flag ("cut/<area>/<x>,<y>").

const DAILY: String = "daily"
const NEVER: String = "never"
## What days() gives for one that is back on every visit, and for one that never is.
const EVERY_VISIT: int = 0
const FOR_GOOD: int = -1
## The fewest days a number may say: one day is "daily".
const LEAST_DAYS: int = 2


## How many mornings after it is cut `data`'s breakable is back: EVERY_VISIT (0), 1 for a
## daily one, its number, or FOR_GOOD (-1).
static func days(data: Dictionary) -> int:
	var returns: Variant = data.get("returns")
	if typeof(returns) == TYPE_STRING:
		return 1 if str(returns) == DAILY else (FOR_GOOD if str(returns) == NEVER else EVERY_VISIT)
	if typeof(returns) == TYPE_INT or typeof(returns) == TYPE_FLOAT:
		return maxi(int(returns), EVERY_VISIT)
	return EVERY_VISIT


## Whether it waits for a morning: the day it was cut is kept in a flag.
static func keeps_day(data: Dictionary) -> bool:
	return days(data) >= 1


## Whether one cut on `cut_day` (0: never cut) is still gone on `today`.
static func is_gone(data: Dictionary, cut_day: int, today: int) -> bool:
	var wait: int = days(data)
	return wait >= 1 and cut_day > 0 and today - cut_day < wait


## Whether `value` is something a "returns" may say.
static func is_valid(value: Variant) -> bool:
	if typeof(value) == TYPE_STRING:
		return str(value) == DAILY or str(value) == NEVER
	if typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT:
		return float(value) == floorf(float(value)) and int(value) >= LEAST_DAYS
	return false
