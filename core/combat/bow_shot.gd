class_name BowShot
extends RefCounted
## A shot of the bow, drawn and loosed (attacks-shield-bow plan, step D; the user's "At the
## loose", 2026-11-29). Pure. A press raises the bow and draws it for the bow's `draw` (data:
## items.json, 0.15 s); the arrow leaves at the loose, and he lowers the bow for the rest of its
## `cooldown` (0.45 s in all, as before). The motor's attack state carries the shot (its
## `attack` is KIND, its `blow` loose_at()), so the arrow waits for the blow; a stroke cut short
## before it (a hit) spoils the shot and spends nothing.

## The motor's attack name for a shot.
const KIND: StringName = &"bow"
## What the data leaves out.
const DEFAULT_DRAW: float = 0.15
const DEFAULT_COOLDOWN: float = 0.45
## The three pictures of a shot, by how far through it he is.
const DRAW: StringName = &"draw"
const FULL: StringName = &"full"
const LOOSE: StringName = &"loose"
## The draw shows the bow being raised and drawn until this share of the draw, then held full.
const RAISED_SHARE: float = 0.5


## How long the bow is drawn before the arrow leaves (s).
static func draw_of(stats: Dictionary) -> float:
	return maxf(float(stats.get("draw", DEFAULT_DRAW)), 0.0)


## How long the whole shot lasts (s): the bow's cooldown, as it always was.
static func time_of(stats: Dictionary) -> float:
	return maxf(float(stats.get("cooldown", DEFAULT_COOLDOWN)), 0.01)


## How far through the shot the arrow leaves (0 to 1).
static func loose_at(stats: Dictionary) -> float:
	return clampf(draw_of(stats) / time_of(stats), 0.0, 1.0)


## Which picture shows `progress` (0 to 1) through a shot that looses at `loose`.
static func pose(progress: float, loose: float) -> StringName:
	if progress >= loose:
		return LOOSE
	return DRAW if progress < loose * RAISED_SHARE else FULL
