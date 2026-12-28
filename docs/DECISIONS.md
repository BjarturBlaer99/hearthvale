# Decisions

Record design/technical decisions not covered by the docs. Newest at the bottom.
Format: `YYYY-MM-DD — Decision — Why — Alternatives considered`

- 2026-11-06 — Godot 4 + typed GDScript — free, good 2D tooling (TileMapLayer, AStarGrid2D), text-based scenes Claude Code can edit — Unity (licensing, heavier), GameMaker (weaker for data-driven systems and testing).
- 2026-11-06 — Discrete per-district water levels (no fluid simulation) — keeps the consequence math testable and designable — real-time fluid sim (expensive, unpredictable).
- 2026-11-06 — gdUnit4 for tests — most complete Godot 4 test framework with headless CLI — GUT.
- 2026-11-06 — Vertical slice before open world — proves the core mechanic is fun before scaling content.
- 2026-11-06 — Switched from 3D to **2D top-down** — much cheaper art, simpler for one developer and for Claude Code; Zelda-style top-down suits sailing and open-world exploration — side-view (great water visuals but awkward open-world sailing), isometric (art and sorting cost).
- 2026-11-06 — Per-tile terrain height + per-district water height, one scene per district — the map reacts to water automatically and new water levels don't need new scenes — one hand-authored scene per water level (more control, much more work).
- 2026-11-06 — Godot **4.7.2** via winget (user scope), with a `godot.cmd` shim in the package folder — winget cannot create its `godot` alias without admin — admin install; full path only.
- 2026-11-06 — **GL Compatibility** renderer — the game is 2D-only and the budget is 60 fps on integrated graphics (the dev machine is Intel integrated) — Forward+ (heavier, no 2D benefit).
- 2026-11-06 — gdUnit4 **6.2.3** from its GitHub tag (repo is now `godot-gdunit-labs/gdUnit4`), committed in `addons/` — tests must run headless from a clean checkout — Asset Library install (needs the editor UI). Headless runs need `--ignoreHeadlessMode` because InputEvents aren't delivered; no test uses input yet.
- 2026-11-06 — `res://data/<kind>/`: the directory decides the kind (`water`, `items`, `factions`, `quests`, `dialogue`); quests and dialogue are one object per file — adding content never touches DataRegistry — top-level keys decide the kind (ambiguous when a file mixes kinds).
- 2026-11-06 — DataRegistry resolves **every cross-reference at load**, including ids inside conditions/effects and quest/dialogue graph targets — broken content fails at startup, not mid-quest — validate lazily when content is used.
- 2026-11-06 — `docs/data/*.schema.json` are documentation/editor aids; **DataRegistry is the authoritative validator** — Godot has no JSON Schema validator and adding one is a dependency — a GDScript JSON Schema implementation.
- 2026-11-06 — Dev-only scenes live in `world/dev/` (an addition to TECH_DESIGN §1) — M0 needs a runnable scene that is not a district — `tests/` (gdUnit4 scans it).
- 2026-11-06 — Save format v1 has no companion `approval` yet; it arrives with companions in M8 — adding a key is not breaking while no saves exist — an empty `approval` now.
- 2026-11-06 — GameState restores whole-number floats in `player`/`boat` as ints on load — JSON can hand back 12 as 12.0 and cells/heights are ints — store numbers as strings.
- 2026-11-06 — **Water conservation: districts accumulate `pending` water** and rise a level only when a full step of their own volume has arrived — TECH_DESIGN §3.1's `ceil(volume / target step)` created water (50 units in, 100 units of rise) and contradicted the worked example (2 × 50 into Greenterrace = exactly one level); TECH_DESIGN §3.1 updated — keep `ceil` (breaks conservation and the example), reject partial steps (can't drain St. Aud one level via the pump at all).
- 2026-11-06 — Cascades visit each district at most once per change and **never flow back into the district being changed** — prevents loops and pumping water uphill into itself — allow backflow (infinite loops, nonsense results).
- 2026-11-06 — **Raising** pulls one step from the node's direct target only (no pulling through its outflows), and is rejected if the target lacks the water — simplest inverse of lowering that conserves water — pull along the network (much harder to preview and explain).
- 2026-11-06 — Pumps, sluices and outlets behave identically in the solver for now; they differ only in data and presentation — nothing in the docs gives them different rules yet.
- 2026-11-06 — **GameState is the single truth for water state**; `GameState.water_network()` builds a fresh WaterNetwork from data plus state on demand, and `apply_water_change()` records a previewed change — a cached network could drift from what gets saved — keep a long-lived network in sync by hand.
- 2026-11-06 — `water_level_changed` fires only when a district's *level* changes; water building up toward a level (`pending`) emits nothing — pending water changes no tile, so nothing needs to redraw — a separate pending signal (add when UI needs it).
- 2026-11-06 — `WaterSolver.apply()` returns bool and refuses a rejected or stale change (state moved on, or node broken since the preview) — the preview the player confirmed must be exactly what happens — apply whatever was passed.
- 2026-11-06 — Save format v1 gains `water_pending` and `network_nodes` — needed to restore the network exactly; adding keys is not breaking while no saves exist — nest pending inside `water` (changes the documented shape).
- 2026-11-06 — Water volumes, capacities and stored amounts must be **whole numbers** (DataRegistry + schema) — exact integer conservation — floats (rounding drift).
- 2026-11-06 — Movement rules: a swimmer's level is the water surface; a ±1 move is a walk if *either* cell is a ramp; any rise onto a climbable cell is a climb; stepping from deep water into shallows is a walk; drops into deep water never damage — TECH_DESIGN §3.4 doesn't pin these down; these are the simplest consistent readings.
- 2026-11-06 — `world/dev/m0_smoke` renamed `dev_smoke` — it now grows with each milestone.
- 2026-11-07 — **Player movement is grid-checked by a pure `PlayerMotor`** (`core/player/`, one script per state: ground, swim, climb); `PlayerController` only feeds input and draws, and CharacterBody2D physics stays unused until M7 — TECH_DESIGN §3.4 asks for grid checks, and generated physics shapes would duplicate the same rules — `move_and_slide` against per-height collision.
- 2026-11-07 — Ground vs swim **follows the cell underfoot** (deep = swim), so a water change can never leave the player in an invalid state; climbing is the only modal state and a water change ends it — explicit transitions on every water change.
- 2026-11-07 — Climbing starts only on a firm (cardinal) push into a climbable higher cell, so brushing a wall diagonally slides along it. Push to climb up, away to climb down. Stamina drains even while hanging, and running dry drops you (damaging from 3 levels) — GDD/TECH_DESIGN don't specify the controls.
- 2026-11-07 — Movement tunables as `PlayerMotor` constants, not data yet: walk 72 px/s, sprint ×1.6, swim 44 px/s, climb 2 levels/s, stamina 100 (sprint −20/s, climb −18/s, regen +30/s, sprint locked out until 25) — tune by playtest; move to data if designers need them.
- 2026-11-07 — **Fall damage is reported, not applied** (signal + HUD message) — health arrives in M7.
- 2026-11-07 — Greybox tiles are generated (`tools/greybox/`): a PNG atlas and one TileSet with custom data layers `height`/`climbable`/`ramp`/`dive_point`, shared by the Height and Water layers — CLAUDE.md allows no external art yet.
- 2026-11-07 — **St. Aud's layout is authored as rectangles in `tools/greybox/build_st_aud.gd` and baked into the Height TileMapLayer**; after that the TileMapLayer is the source of truth (re-baking overwrites editor painting) — TECH_DESIGN §3.2 makes the layer the source, and 4,096 hand-placed cells isn't practical — generate the layer at runtime from text (loses editor painting).
- 2026-11-07 — Level-gated places are `PointOfInterest` nodes that set visited flags: rooftop door (flooded only), clinic balcony hatch (waist only, added so every level opens something), subway entrance (drained only) — ROADMAP M2 names the first and last.
- 2026-11-07 — Debug water cycling uses `GameState.set_water_level()` (bypasses conservation, now clears pending water), debug builds only, F2 / gamepad Back.
- 2026-11-07 — Input uses **physical keys** (WASD stays put on any layout, including Icelandic), written to project.godot by `tools/setup_input_map.gd`. Sprint = Shift / LB / L3, interact = E / A.
- 2026-11-07 — The water redraw is synchronous and the fade plays after it — state changes stay instant and testable — fade out, redraw, fade in (adds latency and async).
- 2026-11-07 — Layout additions to TECH_DESIGN §1: `core/player/` (pure player logic), `world/tiles/` (tile set and atlas), `tools/` (dev-only scripts, not game code).
- 2026-11-07 — St. Aud is the main scene; `world/dev/dev_smoke.tscn` stays runnable directly. Collision generation and pathfinding from TECH_DESIGN §3.3 step 3 and `WaterVisibility` are deferred to when something needs them (M7/M5).
- 2026-11-07 — **The player gets a Zelda-style pixel-art sprite before the slice is done**, at the user's request — an exception to "placeholder art until the roadmap says so"; still made in code (ASCII art → PNG by `tools/art/make_player_sprite.gd`), no external assets. It's an **original character** in the *A Link to the Past* style (16×24, 4-direction walk): a green hooded salvager's coat, tan trousers, boots, and the Network Key glowing on the belt, not a copy of Link (Nintendo's character) — a Link lookalike.
- 2026-11-07 — Sprite animation is a pure `PlayerAnimator` (`gameplay/player/`, unit-tested): 4-way facing where diagonals keep a matching facing, a walk cycle (idle, step, idle, step) that advances by distance travelled, a back view while climbing, and head-and-shoulders when swimming. Right-facing frames are the left ones flipped — fewer frames to draw.
- 2026-11-07 — **Every district has a Harbour (dry at every level) and a Mooring.** If a water change grounds the boat it moves to the nearest deep cell (rider and all); with no deep water left it **waits at sea off the harbour**, a rider steps ashore where it was, and you walk out from the Harbour to board it. Arriving from the sea works the same way — ROADMAP M3's "moved to the nearest deep tile" has no answer when a district has no deep tiles (drained St. Aud, dry Greenterrace), and a naive rule could strand the player for good — teleport the boat to the map edge; refuse the water change.
- 2026-11-07 — Boat steering is **steer-toward-input**: the boat turns toward the stick or keys at a fixed rate, thrusts along its heading (scaled by how well it's aligned), and sideways speed decays faster than forward speed, which gives the drift — works the same on keyboard and gamepad — tank controls (awkward with 8-way keys and sticks).
- 2026-11-07 — Boat tunables are `BoatMotor` constants for now: max 110 px/s, acceleration 150, turn 3.5 rad/s, forward drag 0.9/s, sideways drag 5/s, radius 6 px.
- 2026-11-07 — You can **board while swimming beside the boat** as well as from an adjacent dry or shallow cell; going ashore needs a neighbouring dry or shallow cell you could *walk* onto from the water (no climbing out), preferring the cell ahead — TECH_DESIGN §4 names only dry/shallow; refusing swimmers felt like a trap.
- 2026-11-07 — **Spire Nine is a single-level district** in `data/water/spillway.json` ("sea", water height 4, no network nodes) — the district code needs a water height, and Spire Nine's water never changes — special-case districts outside the network.
- 2026-11-07 — The **sea map is its own scene** (`world/sea/`) at a fixed water height (4), with a `SeaPort` per district: sail into its footprint to enter; leaving that district puts the boat back at the port's exit cell, heading away. Leaving a district by **any** map edge returns to its port.
- 2026-11-07 — **Travel state lives in GameState** (`boat`: where, cell, heading, moored_at; `player`: on_boat, arriving, came_from) and each map rebuilds itself from it on load. Scenes change with `change_scene_to_file`, through a `travel` callable that tests replace — a scene-manager autoload (a fifth autoload, not needed yet).
- 2026-11-07 — `tools/greybox/build_st_aud.gd` became `build_maps.gd`, which bakes all four maps (or the ones named).
- 2026-11-07 — **`ConditionEvaluator` implements the whole condition vocabulary now** (pure, `core/quests/`, evaluated against a `GameState.to_dict()` snapshot) — `repair_requires` is already data and DataRegistry already validates every type; half an evaluator would be a trap for M8/M9 — only `has_item`.
- 2026-11-07 — **Repairing a node uses up the items its `repair_requires` asks for** (the valve is fitted) and emits `EventBus.network_node_repaired` — the docs don't say; keeping the part felt wrong — add explicit `on_repair` effects to node data (do it if a node ever needs something else).
- 2026-11-07 — The Pump Valve lies on **Spire Nine's platform** (an `ItemPickup` with a taken-flag), so the M4 loop uses the boat — M4 needs the item to come from somewhere; Spire Nine is the settlement — next to the pump (no reason to travel).
- 2026-11-07 — The pump is on **St. Aud's lookout tower**, reachable at every water level — it must stay usable after draining (to drain again or raise back) — a pump house that drained water would cut off.
- 2026-11-07 — The **Network Key is always available**, not an inventory item — GDD: an inherited device; nothing yet takes it away.
- 2026-11-07 — **Mini-map positions are data**: optional `"map": [x, y]` on districts and basins (DataRegistry + schema). The preview draws a box per entry with a before/after water gauge, pipes as lines, and the node in use as a flow arrow; amber = changes, red = floods — positions hand-placed in the UI (not reusable for other regions).
- 2026-11-07 — The Network Key preview **pauses the game** (panel `process_mode = ALWAYS`) and defaults to **Lower**. Up = Raise, Down = Lower, E confirms, Esc cancels; a rejected change shows its reason and can't be confirmed.

## 2026-11-07 — Pivot to Hearthvale (supersedes the water-era entries above)
- 2026-11-07 — **The game becomes Hearthvale: a land-based, A Link to the Past-style action-adventure** that starts in a small medieval village, with dungeons, enemies, puzzles, multiple weapons and hearts — the user's decision. The water-level design (Low Tide, M0–M4) is archived on the **`water-version`** branch; every water, boat, sea, Network Key, swimming, climbing, stamina, St. Aud, Spire Nine and Greenterrace decision above is superseded.
- 2026-11-07 — **Kept from Low Tide:** project skeleton, DataRegistry, GameState/SaveSystem, height-based terrain (now land rules), PlayerMotor (ground state only), the hero sprite and PlayerAnimator, the physical-key input map, the greybox tools, ConditionEvaluator, ItemPickup and the HUD. Removed: water network and solver, boat and sea, Network Key, swim/climb/boat states, flooded districts and their data.
- 2026-11-07 — **Life is Zelda-style hearts**: start with 3, health counted in half hearts, a heart container adds a heart and refills; `EventBus.health_changed` drives the HUD's `HeartsBar` — the user's choice over a health number.
- 2026-11-07 — **No climbing, sprint or stamina**; classic movement: stairs bridge one level, ledges can be hopped down from any height (one way, never hurt), solid tiles block — the user's choice for a classic Zelda feel.
- 2026-11-07 — Tiles gain a **`solid`** flag (replacing `climbable`); the greybox atlas is redrawn with material rows (grass by height, stone stairs, dirt path, and solid trees, rocks, walls, red/blue roofs, water, fences, stone). Solids have a fixed shading height so they cast edges.
- 2026-11-07 — Areas live at `world/areas/<id>/<id>.tscn` run by an **`AreaController`** (generalised from DistrictController); interactables sit under `Interactables` and expose `covers(cell)`.
- 2026-11-07 — Milestones are renamed **H0–H9** so they don't clash with the water-era M1–M4 in the log.
- 2026-11-07 — The condition vocabulary shrinks to `flag`, `has_item`, `quest_stage`, `all`/`any`/`not`; effects to `set_flag`, `give_item`/`take_item`, `set_quest_stage`, `complete_quest`. Factions, companions, attributes and dialogue skill checks are gone (not in the new design); combat and dungeons add types when needed.
- 2026-11-07 — Save format v1 is redefined (hearts, flags, quests, inventory, area and cell); no saves exist, so no migration.
- 2026-11-07 — The working **name is Hearthvale** — the user's choice; it is also the starting village.

## H1 — Village life
- 2026-11-08 — **Doors are walk-in, not interact**: stepping onto a door tile (or a house's doormat) changes area, as in classic Zeldas. `AreaExit` nodes name a target area and entry point; each area's `Entries` holds named `Marker2D`s whose rotation is the arrival facing. A doormat leads to the entry just outside its own door, so you come out where you went in.
- 2026-11-08 — **`GameState.player` holds an `entry` instead of a cell while the hero is going through a door** (`go_to`); the arriving area places them and the next `update_player` replaces it with a cell. Save v1 stays: the change is additive, and a save taken mid-door still loads at the right place.
- 2026-11-08 — Scene changes still go through a replaceable `travel` callable on the area (as on the water branch), not a scene-manager autoload.
- 2026-11-08 — **Interact order:** pick up what's underfoot first, else talk to whatever is in the cell the hero faces (the facing the sprite shows, so diagonals follow the animator).
- 2026-11-08 — **Villagers and signs occupy their cell**: `TerrainQuery` gained dynamic occupied cells (BLOCKED, reason "occupied"), which enemies will use too.
- 2026-11-08 — **The hero stands still while the dialogue box is open** (`PlayerController.controls_enabled`), instead of pausing the tree: nothing else moves yet, and it keeps scene tests simple. Revisit when enemies arrive (H3).
- 2026-11-08 — **Dialogue files may have a `speakers` map** (speaker id → display name). A missing speaker shows its id capitalised; an empty speaker (signs) shows no name. A node with no options shows "[E]" and interact ends it. A villager's name (for the prompt) is the start node's speaker.
- 2026-11-08 — `EffectApplier` applies effects through GameState's own methods (so signals fire) and works on any object with those methods (a stand-in in tests). `complete_quest` isn't applied yet: it needs a running quest (QuestRunner).
- 2026-11-08 — **Interiors are their own small areas** (11×9 rooms: log walls, wooden floor, the way out a doormat in the bottom wall). A room smaller than the screen is centred, on a dark clear colour (`default_clear_color`). Two new atlas rows: walkable door/floor/rug/doormat at height 0, and solid inner wall/table/bed/shelf/barrel/hearth.
- 2026-11-08 — **Areas are y-sorted** (root and `Interactables`), and villagers/signs are drawn with their feet mid-cell like the hero, so the hero passes in front of or behind them correctly.
- 2026-11-08 — Content kept to what H1 needs: Elder Bram (blue-roofed house; "I'll keep watch." sets `promised_elder_keep`, after which he answers differently), Wenna the weaver (an extra answer once the flag is set) and a welcome sign. The other two village houses stay closed.

## H2 — Sword & hearts
- 2026-11-08 — **Hit detection is code, not physics.** `HitBox`/`HurtBox` are plain Node2D circles (the sword an arc), and `AreaController.resolve_combat()` checks contacts every physics frame with the pure `CombatRules`. TECH_DESIGN §4 said Area2D components, but movement is grid-checked rather than physics, and code checks are deterministic in headless tests (no waiting frames for overlaps). Teams are `hero` and `enemy`; a hit only crosses teams.
- 2026-11-08 — **Sword:** a 120° arc in front of the hero (the way the sprite faces), 20 px reach from the feet, hitting each target once per swing. The swing lasts the weapon's `cooldown`, and the hero stands still for it. Damage, knockback and cooldown are item `stats` in data (Wooden Sword: 2, 40 px, 0.3 s); the strongest held `weapon_melee` is used, so an Iron Sword later is data only.
- 2026-11-08 — **Attack action:** Space or J, gamepad X. It swings on the press, detected by the controller from the held state, so `Input.action_press` drives it in headless tests. It does nothing without a sword.
- 2026-11-08 — **Getting hit:** knockback at 160 px/s for the hit's push distance, through the terrain rules (off a ledge yes, through a wall never), with no control meanwhile. Then 1 s of invincibility with a blinking sprite. Input doesn't turn the hero during a swing or a knockback.
- 2026-11-08 — **Hazard: brambles.** A HitBox on the enemy team costing half a heart with 32 px knockback. They don't fill their cell, so an invincible hero can push into them; they bite again when invincibility ends.
- 2026-11-08 — **Death:** at zero hearts the hero lies still (tinted) for 1 s, then is placed at the **area entrance** with full hearts and a screen flash. The entrance is the cell they arrived at: the entry point they came through, or the spawn or saved cell for a new or loaded game. It's re-placed in the same scene, not reloaded (nothing else in an area resets yet). No game-over screen.
- 2026-11-08 — **Recovery hearts** (`HeartPickup`, +1 heart) are collected by touch, not E, and come back on every visit (not saved), as dropped hearts will in H3. The Wooden Sword stays an E pickup with a taken-flag, like other items.
- 2026-11-08 — The training dummy is on the enemy team, so brambles never hit it. It stands in its cell through a general `occupies()` check (Talkables use it too). It counts hits, and wobbles and flashes when struck.
- 2026-11-08 — The village's fenced field becomes the **training yard**: the Wooden Sword, the dummy, three brambles and a heart. Item pickups now draw by item type (a sword picture for `weapon_melee`; a brass token otherwise).

## H3 — Enemies
- 2026-11-08 — **A small greybox South Field is H3's enemy ground**, through the gap at the end of the village's south road (a four-cell `AreaExit`, which gained a `size`). The countryside proper is H8, but enemies need somewhere in the game to patrol. H8 grows this area rather than starting over.
- 2026-11-08 — **The hero's grid movement became `GridBody`**, shared with enemies (PlayerMotor extends it), so everything walks by one set of rules. **Enemies never hop down ledges** (`allow_drops = false`), so a goblin on a plateau stays up there, though anything may take stairs. **Bats fly** (`TerrainQuery.check_flight`): heights and ledges don't stop them; solid tiles and the map edge do. That's how ROADMAP's "respect cliffs, ledges and solid tiles" applies to a flier.
- 2026-11-08 — **One enemy per file** in `data/enemies/` (like quests), with a behaviour id per AI. A new behaviour is an `EnemyBrain` subclass, listed in `EnemyBrains` and `DataRegistry.ENEMY_BEHAVIOURS` (a test checks the two match). A class-reference dictionary can't be a GDScript constant, so `EnemyBrains` uses a `match`.
- 2026-11-08 — **Enemy health is in weapon damage points** (Wooden Sword 2): slime 2 (one hit), goblin archer 4 (two), bat 1. Contact damage is half hearts like everything else.
- 2026-11-08 — **Drops are a weighted table** of `heart`, `item` (coins, with a count) and `nothing`; one entry is rolled on death (`DropTable`, pure). Hearts reuse `HeartPickup`; coins are a new `ItemDrop`. Both are collected by touch and gone for the visit. The area now picks up anything with `touches()` and `collect()` (`collect_pickups`, formerly `collect_hearts`).
- 2026-11-08 — **Behaviours:**
  - Slimes move in hops (about 15 px, then a rest) and lunge when close.
  - Goblin archers back off inside 40 px, close in beyond 88 px, and sidestep to line up on a row or column. They shoot only from a distance, after a 0.5 s draw (the tell: bow pulled back, arrow nocked, a "!" overhead), then wait 1.6 s.
  - Bats rest, flit, zigzag at the hero with a new jittered heading every 0.2–0.45 s, and swoop when close.
  - Every enemy wanders within 48 px of home, notices the hero within its `sight`, and gives up beyond 1.6 × sight.
- 2026-11-08 — **A hit stuns an enemy for 0.3 s** and pushes it back by the weapon's knockback (terrain rules apply). It can't be hit again while stunned, and afterwards it chases the hero. Arrows fly straight in one of four directions, over heights, and stop at solid tiles, the map edge, or on hitting.
- 2026-11-08 — **Enemies come back on every visit** and nothing about them is saved; drops vanish when you leave. Random numbers come from the area's `RandomNumberGenerator` (randomised on load), so tests seed it, and an enemy's `roll_drop` can be swapped to choose a drop.

## Sprint
- 2026-11-08 — **The hero can sprint** (hold Shift / gamepad B): 120 px/s instead of 72, at the user's request. This reverses the pivot's "no sprint" for sprint only; there's still **no stamina**, so it never runs out, and still no climbing or swimming. GDD §5 and CLAUDE.md were updated first. Sprint speeds up walking only: a swing still roots the hero, and knockback keeps its own speed. The `sprint` action left `setup_input_map.gd`'s retired list.

## H4 — Items & weapons
- 2026-11-08 — **The Bow lies in the South Field ruin for now**, with a bundle of ten arrows. GDD §5 makes it the first dungeon's item, but the keep is H7 and H4 needs arrows in the game. When H7 builds the keep, it moves the pickup there; the bow itself is all data and code that stays.
- 2026-11-08 — **Stack limits are enforced in `GameState.add_item`** through `Inventory.capacity` (the item's `max_stack`, or 1 for single items; no limit for ids with no data). It returns how many were added. Gifts and pickups beyond the limit are simply not taken.
- 2026-11-08 — **One item on the item button: `GameState.equipped`**, saved with the game as an additive key, so the save version stays 1. The first equippable item picked up (bow or bombs) goes on the button by itself. Equipping announces `EventBus.equipped_changed`.
- 2026-11-08 — **The item button** (Q or K, gamepad Y; next to E and Space on the keyboard) is handled by the area, which has the terrain and can place arrows and bombs.
  - The bow roots the hero for its cooldown (the sword's attack state) and fires the H3 `Arrow`, now on either team, the way the hero faces.
  - Bombs go down at the hero's feet. They burn a 2 s fuse whose spark blinks faster as it runs down, then blast a 24 px radius once.
  - With nothing equipped, or no ammo, a message says so.
- 2026-11-08 — **The hero's own bombs don't hurt them** (the blast is on the hero team), for now. One HitBox damage number can't be half hearts for the hero and health points for enemies at once. If self-damage is wanted, the blast needs a second, hero-scaled hit.
- 2026-11-08 — **The item menu** (Tab or I, gamepad Back) lists the equippable items held in pickup order, with their ammo (`Bow (Arrows x10)`, `Bombs x3`). E equips and closes; Tab just closes; the hero stands still meanwhile. The HUD gained an "Item:" line, and its hint is two lines.
- 2026-11-08 — **The shop is a conversation in data** (`data/dialogue/shop_tilda.json`), built from existing effects (`take_item`, `give_item`) and conditions (`has_item`, `not`, `all`).
  - Each buy option shows only when you can afford it and have room for the whole lot. Otherwise a same-named option leads to Tilda's "come back when…".
  - A `can_carry` condition type would make the room check read better; add it if more shops appear.
  - Prices: ten arrows for 5 coins, three bombs for 8.
- 2026-11-08 — **Tilda's shop** is the red house beside the training yard (door at (8, 24)), the same 11×9 room as the other houses, with shelves and an open counter.

## H5 — Dungeon framework
- 2026-11-08 — **A dungeon is one area cut into equal rooms** (`room_size` on its AreaController; `RoomGrid`), rather than one scene per room. Doors are then just nodes in walls; enemies, arrows and bombs need no hand-off between scenes; and the whole dungeon's state is in one place.
  - The camera shows only the hero's room, centred when smaller than the screen.
  - A `RoomMask` shades everything else. Without it, a 15x11 room centred on a 30x17-cell screen showed the rooms above and below.
  - A room change dims the screen for 0.2 s; there's no scroll animation yet.
- 2026-11-08 — **Dungeon state is flags, named by `DungeonState`:** `dungeon/<id>/keys` (an int), `dungeon/<id>/big_key`, `dungeon/<id>/door/<door>`, `dungeon/<id>/chest/<chest>`. Keys belong to their dungeon, as TECH_DESIGN §6 says, so they're counts in flags rather than inventory items. Chests turn `small_key` and `big_key` contents into those flags. The items stay in data (with a new `big_key`) for their names.
- 2026-11-08 — **Doors open with E while facing them** (as chests and people do), not by walking into them. A locked door spends a small key; the boss door needs the big key and keeps it. A closed door fills its cells (TerrainQuery occupied cells), refreshed whenever any flag changes.
- 2026-11-08 — **Shutters open on a flag**, and a room is "cleared" when every enemy sharing an Enemy's `clear_flag` is beaten (the area sets the flag). Enemies come back on the next visit, but the flag, and so the open shutter, stays.
- 2026-11-08 — Doors between rooms go through a two-cell wall (each room owns its walls), so a door shows half in each room. Each cell of a locked or boss door draws its own lock, so both halves read as a door.
- 2026-11-08 — **E uses anything with `use()` and `prompt()`** in front of the hero, after pickups underfoot and people: doors and chests now, puzzle pieces later. `use()` returns the message for the HUD.
- 2026-11-08 — **The H5 test dungeon is the Ruin Cellar**, down a stairway in the South Field ruin. It has three 15x11 rooms stacked north to south: an entry hall (small key chest, locked door), a hall (two slimes, a shuttered alcove with the big key, the boss door), and an inner room (20 coins, where a boss room would go). H7's keep is the real dungeon; the cellar can stay as a side dungeon or go then. The ruin's roosting bat moved one cell aside, off the stairway.
- 2026-11-08 — New tiles: `dungeon_floor` and `stairway` (walkable; a stairway leads down into a dungeon or back up), and `dungeon_wall` and `pillar` (solid).

## Art pass
- 2026-11-08 — **The environment gets proper pixel art now**, at the user's request ("make the village more pretty and the environment and graphics better"). This is a second exception to "placeholder art until the roadmap says so", after the hero sprite. Everything is still painted in code by `tools/greybox/make_tile_texture.gd`, with no external assets; CLAUDE.md records the exception.
  - Tiles: grass with blades and speckles, pebbled paths, stone steps, leafy trees with trunks and shadows, mossy boulders, timber-framed walls on stone footings, clay and slate roofs, rippled water, capped fences, cut stone.
  - Seamless patterns come from a small coordinate hash.
- 2026-11-08 — **Details come from the map baker**, not hand-placed tiles: a roof block's top row gets a ridge and its bottom row eaves, and walls get a window (with a flower box) every third cell, which doors replace. The map data didn't change, apart from fences and the well now giving their ground height.
- 2026-11-08 — **Trees, rocks, fences and the well are props over solid ground.** The Height layer gets a new "solid ground" tile at the block's height (grass that can't be entered), and the picture goes on the Decor layer. Before, those tiles carried lowland grass, which showed as dark squares on raised ground. Their shading height is now their ground height: the art draws its own shadow. The well is one 2x2 picture cut into quarters.
- 2026-11-08 — **A Decor layer** (TileMapLayer "Decor", just above Height, added by the baker) holds props and decorations: flowers in three colours, grass tufts, pebbles, mushrooms, a vegetable patch, lily pads.
  - Each map can place decor blocks and scatter decorations over open ground with a seed. The scatter is deterministic: re-baking gives identical scenes.
  - The scatter never touches paths, solids, doors, exits, people, items, entry points or the spawn.
  - Movement only reads the Height layer, so the Decor layer can't change the way; a test checks the rules.
- 2026-11-08 — **Cliffs read as cliffs:** below a drop, HeightShading draws an earthy face (4 px per level, up to 12) with a dark lip, strata lines, a crack and a soft shadow at its foot. Below solid things (houses, walls) it draws just a soft shadow.

## H6 — Puzzles
- 2026-11-08 — **Puzzle pieces are Interactables children over pure `PuzzleRules`.** The area pushes blocks and presses plates every physics frame; switches and cracked walls take hits through HurtBoxes like enemies do.
- 2026-11-08 — **Pushing: hold straight against a block for 0.35 s** and it slides one cell; a tap doesn't move it. It moves only onto open floor at its own level (no stairs, ledges, solids or anything standing there).
  - **Never onto its room's border:** the wall ring, where doorways are. A block can't jam a doorway, and the Cistern's push room keeps its gap away from the doorway so pushing straight on can't park the block in front of the way out.
  - Blocks go back to their start on the next visit (not saved), the classic reset if a player gets stuck. What a puzzle opened stays open, because plates, switches and walls are flags.
- 2026-11-08 — **Plates set a flag while the hero or a block stands on them.** A latching plate stays pressed for good. A non-latching plate also counts the hero, which is why a block is needed when the plate and the door are far apart.
- 2026-11-08 — **A `Hit` now carries its kind** (sword, arrow, bomb, contact; HitBox `kind`).
  - Crystal switches react to sword, arrow and bomb hits, set or toggle their flag, and ignore further hits for 0.4 s (one swing, one change). They show red when off and blue when on.
  - Cracked walls are a `DungeonDoor` kind, `cracked`, opened only by a bomb, through a HurtBox the door makes for itself.
- 2026-11-08 — **Shutters can wait on several flags** (`open_flags`, any of them; `needs_all` for all), so the Cistern's treasure room has two solutions: a block held on its plate, or an arrow into a crystal on a raised platform. The platform has no stairs, and the crystal is three cells in, beyond the sword's 20 px reach; arrows fly over heights.
- 2026-11-08 — **The H6 puzzle rooms are the Cistern**, down a stairway in the Ruin Cellar's inner room. It has five 15x11 rooms on a 2x3 grid: push block, then latching plate, then crystal switch, then cracked wall, then the combined room (30 coins in a chest); the sixth room is solid rock. Gating it behind the cellar keeps a natural order (keys, then puzzles), and H7's keep is still the real dungeon.
- 2026-11-08 — Push blocks are carved sandstone with a diamond mark, so they never pass for the grey pillars around them. The first screenshot made that confusion plain.

## H7 — The first dungeon & boss
- 2026-11-08 — **The Old Keep is ten 15x11 rooms on a 3x4 grid** (the top middle and top right are solid rock), in the H5/H6 style. The order is forced:
  1. guard room (small key 1, from a cleared room)
  2. the hall door
  3. the two-plate room
  4. the armoury (the Bow, and a crystal on a ledge to try it on)
  5. the gallery (archers on a walkway, small key 2)
  6. the east door and the twin crystals
  7. the big key room
  8. the Warden

  The old store behind the entrance's cracked wall (50 coins) is optional.
- 2026-11-08 — **Until H8, the road to the keep is a gap in the woods at the top of the village's north rise.** H8 puts the countryside in between by retargeting the village's `KeepRoad` exit and the keep's two exits.
- 2026-11-08 — **The boss is the Iron Warden**, an enemy with a new behaviour, `warden` (data in `data/enemies/iron_warden.json`, timings in a `boss` object):
  - It guards, then gazes. Only an arrow during the gaze stuns it (its `weak_point`), and only stunned does it take damage. That makes the bow necessary and the sword still useful.
  - It has 12 health and stays stunned for 3 s, with a 0.4 s flinch between blows, so one stun is worth about five sword hits: two or three stuns in all (eased after the first playtest, below).
  - At half health it stomps faster, guards for less long, and fires three bolts.
  - Brains now get the hit's kind (`take_hit(..., kind)`); other enemies ignore it.
- 2026-11-08 — **Bosses don't trap or strand the hero.** The boss door doesn't shut behind them.
  - The Warden keeps to its room and starts over whenever the hero leaves it, the classic reset.
  - If the hero has no arrows when its eye opens, five fall into the room's far corner, so the fight can't strand anyone.
  - Beaten, it stays beaten: the Enemy's new `stays_beaten` with its saved `clear_flag`.
- 2026-11-08 — **A heart container is a `HeartContainer` node**, not an item. It appears when its flag is set, is taken by touch, and calls `GameState.add_heart_container()`. Its taken flag keeps it gone. The way out is a shutter on a stairway behind the boss, on the same flag.
- 2026-11-08 — **Shutters can `stays_open`:** once their flags are met, they latch open for good (a door flag set by `latch()`, which the area calls whenever flags change).
  - This lets puzzles use plates that don't latch. In the two-plate room the hero stands on one plate and a block holds the other, and once solved it stays solved.
  - Crystal shutters latch too, for consistency.
- 2026-11-08 — **Blocks go back to their start when the hero leaves their room** (H6's known issue): one jammed in a corner is back in place on the return. Safe now that solved shutters stay open.
- 2026-11-08 — **What an enemy drops falls off a ledge** to the first lower open cell below it (up to four cells), so archers shot off the gallery leave their drops where the hero can walk. Goblin archers can now drop three arrows (weight 2 of 6), which keeps the bow fed in the keep.
- 2026-11-08 — **The Bow moved from the South Field ruin into the keep's armoury**, with a chest of 15 arrows beside it, as H4 planned. The shop still sells arrows. The Cistern's arrow solution now needs the keep first; its block solution doesn't.
- 2026-11-08 — **The Warden was too hard in the first playtest, so it was eased on every front:**

  | | Before | After |
  |---|---|---|
  | Touch | a heart | half a heart |
  | Bolts | a heart, at 110 px/s | half a heart, at 90 px/s |
  | Speed | 22 | 18 |
  | Rage | half health, x1.5 | half health, x1.3 |
  | Eye open | 1.6 s | 2.2 s |
  | Stun | 2.2 s | 3 s |
  | Guard (before each gaze) | 3 s | 2.5 s (more chances) |
  | Health | 16 | 12 |
  | Flinch | 0.5 s | 0.4 s |

  `tools/playtest.gd -- warden` starts at its door with the sword, the bow and 20 arrows, for retrying it.
- 2026-11-08 — Raised ledges in dungeons reuse the dirt-path tile at height 1, as the Cistern did. A proper raised-flagstone tile can come with the art later.

## H8 — The countryside
- 2026-11-08 — **The road north is two areas**, each 40x30, both outdoor greybox like the South Field:
  - **The North Fields:** a stream with a bridge, a farm plot, a plateau with an archer.
  - **The Old Wood:** dense trees cut by a winding road and clearings, ending at the keep's stone front with its gate.

  They replace H7's stand-in road from the village straight into the keep: the village's `NorthRoad` now leads to the fields, and the keep's gate and its way out both lead to the wood.
- 2026-11-08 — **Two secrets, both optional and both seen before they're reached** (curiosity pays, no blind searching):
  - **Hidden meadow:** a one-tree-wide gap in the fields' thicket beside the road leads to a meadow with a chest of five bombs. That's enough for the second secret even without visiting the shop.
  - **Old shrine:** the wood's shrine shows its heart piece through the open-air ruin. One stretch of its wall is cracked: bomb it.
- 2026-11-08 — **Heart pieces are GameState state, not items:**
  - `heart_pieces` (0–3), saved as an additive key, so the save version stays 1.
  - `add_heart_piece()` turns every fourth piece into a heart container, and `EventBus.heart_piece_found` announces each one.
  - The slice has one piece; finding it says "1 of 4". There's no HUD counter yet, only the message.
- 2026-11-08 — **Doors and chests outside dungeons keep their flags under the area's id** (`flag_scope()`): `dungeon/old_wood/door/shrine_wall`. The flag prefix is a little off for a field, but it reuses DungeonState unchanged.
  - A cracked wall gains a `stone` colour so it matches the light ruin stone outdoors.
- 2026-11-08 — **Every dungeon door must stand on walkable ground** (`doors_test`). The shrine's first bake left solid stone under its cracked wall, so it opened onto nothing. The secret's test found it, and the new check keeps it from happening again.
- 2026-11-08 — The welcome sign now points north to the road to the keep and south to the South Field. A new sign in the fields points the way.

## H9 — Save, menus & playtest
- 2026-11-08 — **One save slot for the slice.** Save from the pause menu; Continue on the title loads it and puts you on the saved cell, even mid-dungeon. Classic Zelda restarts at a dungeon's entrance, but resuming where you stood is simpler and kinder to a playtest.
  - `SaveSystem.current_slot` lets tests save elsewhere.
  - Quitting to the title loses unsaved progress, and the pause menu says so. There's no autosave.
- 2026-11-08 — **Pause really pauses:** the pause menu sets `get_tree().paused`, and the menus run with `PROCESS_MODE_ALWAYS`. Earlier menus (dialogue, items) only stop the hero, and still do. Pausing can't happen while the hero is busy (talking, item menu, travelling, down).
- 2026-11-08 — **Play time is GameState state** (`play_time`, saved as an additive key; the version stays 1). It counts in the area's `_process`, so it stops behind the pause menu, and announces nothing because it changes every frame. It's what we'll read to check the 30–60 minute goal.
- 2026-11-08 — **Settings are a new `Settings` autoload over a pure `SettingsData`, kept in `user://settings.cfg`.** They belong to the machine, not the save, so GameState doesn't own them.
  - The settings: fullscreen, window size (2x, 3x or 4x), and showing the controls hint.
  - No volume until there's audio, and no key rebinding in the slice.
  - Applying is skipped headless.
- 2026-11-08 — **Menus share a pure `MenuCursor` and `MenuInput`.** Movement keys move the cursor, E / Enter / A picks, and Esc / Start / Tab backs out. Options that can't be chosen show in brackets and are skipped. The test for the settings menu found that a multi-step move went only one step; fixed.
- 2026-11-08 — **The slice ends with a closing conversation from data** (`ending_keep`), opened when the Warden's heart container is taken (`HeartContainer.dialogue_id`). It replaces the pickup message, points to the play time, and hints at secrets. The game goes on afterwards.
- 2026-11-08 — **Fixes for new players:**
  - Closed doors seal their cells (`TerrainQuery.set_sealed`), so arrows and bats stop at them (H7's known issue).
  - Elder Bram now points to the training yard's sword and the road north.
  - The welcome sign names the road to the keep.
  - The controls hint mentions Esc.
- 2026-11-08 — **H9's last criterion needs a person:** a new player finishing in 30–60 minutes without help. The build, the clock and the ending are ready for it. The ROADMAP marked H9 built but not done until that playtest. It went well (2026-11-08), so H9 is done.

## Phase 2
- 2026-11-08 — **Phase 2 approved: from slice to small game** (ROADMAP H10–H16), aiming at about two hours of play. The order is feel and sound, then grass, pots and heart pieces, quests, a new region with pits, the second dungeon around a new item, pixel art for everyone, and story with an ending.
  - Sound first, because the game is silent and sound improves everything after it.
  - Art last, because it's costly and easiest to get right once content stops changing.
  - Still no external assets: sound, music and art are made in code.

## H10 — Feel & sound
- 2026-11-08 — **Sound is made in code and baked to WAVs**, like the tile art: a pure `Synth` plus `tools/audio/make_audio.gd`, written to `audio/sfx` and `audio/music`.
  - Baking keeps start-up instant; synthesising seconds of music in GDScript at load would take seconds.
  - The four songs come to about 3 MB of WAV in the repository. Fine for now; compress or shorten later if it grows.
- 2026-11-08 — **The songs are short original loops** (13–23 s):
  - village: warm, F major
  - countryside: brisk, G major, with drums
  - dungeon: sparse, A minor
  - boss: driving, E minor

  The jingles (item, solved, secret) are plain arpeggios of their own, kept clear of any famous tune.
- 2026-11-08 — **Sounds are asked for with `EventBus.sound(id)`** at the node where the action happens, and an `Audio` autoload plays them. That keeps systems talking through signals, and lets tests listen for every sound without audio. Music is asked for the same way (`music_requested`). Each area names its tune, and a boss swaps in its own while awake.
- 2026-11-08 — **Headless, `Audio` plays nothing but still records** what it would play. A tune still playing at quit raced the dummy mixer and leaked at exit; nobody hears headless audio anyway.
- 2026-11-08 — **Hit-stop uses `Engine.time_scale`**, ended on real time by the area, and always reset when an area leaves the tree, so tests and scene changes can't be left in slow motion. Shake is the camera's offset. Particles are small drawn `Burst` nodes, keeping to placeholder art.
- 2026-11-08 — **Volumes are settings, not save data:** music and sound, 0–10, default 7. Zero mutes the bus. The settings menu lists them first.
- 2026-11-08 — **Phase 2 re-planned at the user's request:** more detail in the world we have instead of a bigger map, a new hero sprite with a blue suit, and better graphics, sooner. The new order:
  - H11 hero and graphics (was H15)
  - H12 a more detailed world (replaces the new region, and takes in grass, pots and heart pieces)
  - H13 quests
  - H14 the second dungeon, entered from the existing world, with pits
  - H15 story

  The new region moves to "later".

## H11 — Hero & graphics
- 2026-11-08 — **The hero wears blue** (user's request): a blue hood and tunic with a gold-trimmed hem, a brown belt with a gold buckle, cream trousers and brown boots.
  - More shading, two eyes, a hair fringe, and an arm that swings in side view.
  - The leftover "Network Key" glow from the water design is gone.
  - Same 3x3 sheet of 16x24 frames, so nothing else changed.
- 2026-11-08 — **One art tool for every other actor:** `tools/art/make_sprites.gd` holds ASCII art with a small palette per sprite (sharing `.` and `o`) and paints a strip per sprite into `gameplay/art/`. The art is written and width-checked in a generator first, but lives in the tool afterwards.
  - Each strip carries a white silhouette row, so hit flashes stay a simple frame swap (no shader).
  - Nodes draw frames with `SpriteSheet`. A test pins the frame names to the tool's order.
- 2026-11-08 — **Villagers are one sprite in marker colours**, recoloured per villager at run time (cached). New villagers stay a matter of picking colours in the scene.
- 2026-11-08 — **What "no placeholder shapes" means here:** every body, item and piece is a sprite. Shadows, glows, sparks, poofs, the sword's swing arc, flying arrows and bolts stay drawn in code as effects. Rectangle-built pieces already sit on the pixel grid (chests, doors, plates, blocks, signs) and look the part, so they stay.
- 2026-11-08 — **Tiles:**
  - A raised flagstone `ledge` kind replaces the dirt-path ledges in dungeons, with cut-stone cliff faces under it (`HeightShading.stone_faces`, set for dungeons).
  - Water is one animated tile of four frames in its own atlas row. The old still water tile stays in the atlas, unused.
  - Dungeon walls and floors were already detailed and stay as they are.
- 2026-11-08 — **The screenshot tool waits by the clock for the Warden's gaze.** A fast screen draws far more than 60 frames a second, so frame counts lie.

## H12 — A more detailed world
- 2026-11-09 — **Grass, pots and critters are placed by spawn markers.** The map baker paints a hidden `Spawns` tile layer, and the area turns markers into nodes on load. Placement stays in `build_maps.gd` with the rest of each layout, and no tool attaches scripts to scenes (a `-s` tool compiles before the autoloads exist, so it can't load scripts that use them).
- 2026-11-09 — **Breakables are a new kind of data** (`data/breakables/`), validated like enemies. The enemy drop-table check is now shared (`_check_drops`).
  - Grass and pots break on the sword and bombs, not arrows (an arrow just stops).
  - Grass drops a heart or a coin now and then. Pots drop more often: hearts, coins, arrows or bombs.
  - Pots in the keep give arrows and bombs before the Warden.
- 2026-11-09 — **No lifting or throwing pots**: the sword breaks them. It's the simplest version, and it keeps the hero's moves unchanged (GDD §5).
- 2026-11-09 — **Critters are pure decoration with honest movement.** Chickens use a GridBody by the terrain rules, so they never walk through a fence. Butterflies and fireflies fly over anything. None blocks the hero, fights or is saved. Fireflies glow all day: there's no night yet.
- 2026-11-09 — **The heart pieces:**
  1. the village: a nook carved into the woods by the field, behind a tuft of grass
  2. the North Fields: the plateau's far corner, ringed by grass
  3. the Cistern: a secret room behind a new cracked wall in the push room (the sixth room was solid rock)
  4. the Old Wood's shrine

  Each is visible before it's reachable. Farmer Oda, Pip, Guard Rolf and Shepherd Edda each hint at one, or at how pieces add up.
- 2026-11-09 — **New props and furniture are drawn as ASCII art in the tile tool** (`PROP_ART`, painted by `_ascii`), the way the sprites are. The market stall is a 3x2 prop like the 2x2 well. The washing line and the bucket are decorations you can walk past or under.
- 2026-11-09 — The HUD shows heart pieces as a gold heart after the hearts, filling a quarter at a time. It's hidden at zero.

## H13 — Quests
- 2026-11-09 — **Quest progress is all in GameState, in what was already saved.** The stage is in `quests`; two flags per quest (`quest/<id>/entered`, `quest/<id>/complete`) record whether a stage's `on_enter` effects were applied and whether the quest is finished.
  - `QuestRunner` keeps nothing of its own, so it needs no sync after a load, and a reward can't be paid twice.
  - No save-format change: the version stays 1.
- 2026-11-09 — **Quests advance on change, not on a timer.** A new `Quests` autoload runs the runner whenever EventBus reports a flag, an item or a stage change, and when an area loads. Changes the runner makes come straight back as signals; the update already running picks them up.
- 2026-11-09 — **One new condition type, `quest_status`** (`not_started`, `active`, `complete`), so a giver's conversation can offer a quest once without knowing flag names. No new effect types: quests start with the existing `set_quest_stage`, and `complete_quest` is now applied (by the runner, in a stage's `on_enter`).
- 2026-11-09 — **DataRegistry rejects a quest that can never finish** (no stage's `on_enter` has `complete_quest`). With quests written as data only, the check has to catch what a script's author would have noticed.
- 2026-11-09 — **Three small quests, three shapes**, to prove the format: a fetch (The Lost Shuttle), a delivery with a report back (Eggs for Tilda), and a bounty (Slimes in the South Field, on the slimes' shared `clear_flag`).
  - Rewards are things the game already has: 30 coins; 5 bombs; 40 coins and 10 arrows.
  - The roadmap's "bigger quiver or heart piece" rewards wait. A quiver needs carrying-capacity upgrades, and the shop's stock rules are written against today's limits. A fifth heart piece would leave a heart that can never be completed.
  - An item or deed done before asking still counts: the quest moves straight on when taken, and the giver's reply offers to settle it on the spot.
- 2026-11-09 — **Items can name their picture** (`icon` in item data). The shuttle has its own; without one an item's type decides, so new quest items need no code.
- 2026-11-09 — **Quest news is a notice at the top of the screen**, not the message line, which the dialogue box covers: quests mostly start and finish mid-conversation.
- 2026-11-09 — **The quest log lists started quests only**, active first and then finished, each group by title. Unstarted quests stay hidden. With three quests it needs no scrolling; a longer list will.

## Art pass 2 — hero, houses and the land
- 2026-11-09 — **An art pass between H13 and H14, at the user's request**: better graphics, a better-looking hero
  with better animation, more medieval houses. It adds no mechanics, areas or content, and everything is still
  painted in code.
- 2026-11-09 — **The hero keeps the blue hood and tunic and gains a red scarf.** The scarf is my choice, not the
  user's: a warm accent on a blue figure, and its tail shows movement in the side view. It's two palette entries
  in `make_player_sprite.gd`, easy to recolour or remove.
- 2026-11-09 — **Holding up an item is for show only.** The hero raises it for about a second but can move or
  swing at once, which ends the pose. Freezing the hero would need a new motor state and would get in the way
  when picking things up mid-fight.
- 2026-11-09 — **A fallen pose replaces the red tint at zero hearts.** The hurt tint stays.
- 2026-11-09 — **Houses keep their footprints, doors and solidity.** What was three roof rows over one wall row is
  now two roof rows, a half-timbered upper floor and the ground floor. Roofs tell the houses apart: thatch on the
  cottages, clay tiles on the shop (still "the red house"), slate on Elder Bram's (still "the blue-roofed house").
- 2026-11-09 — **Soft edges are drawn, not tiled.** `HeightShading` reads the Height layer at load and draws grass
  over path edges and a bank round water. The alternative, a transition tile for every combination of
  neighbours, would mean dozens of new tiles and a baker that picks among them; this way hand-painted maps get
  the edges too.
- 2026-11-09 — **The baker picks each tree.** Maps still say only "tree". A tree hemmed in by trees (or the map's
  edge) on all four sides becomes closed canopy; the rest are a round tree, a pine or an oak by a hash of the
  cell, so the same map always bakes the same wood.
- 2026-11-09 — **Smoke is an animated tile on the Decor layer**, like water on the Height layer: no node, no
  script.

## H14 — The second dungeon & boss
- 2026-11-09 — **The dungeon's item is the Lantern, not the boomerang** (the roadmap left the choice to this
  milestone). The bow already hits things at range, so a boomerang's puzzles would mostly repeat the keep's, and
  its stun would have touched every enemy brain. Darkness and torches are new and self-contained.
- 2026-11-09 — **The Lantern is carried, not put on the item button.** E lights a torch while it's in the pack.
  The first plan put it on the button, but that meant swapping between it and the bow in the item menu, most of
  all in the boss fight. Nothing about it needs a button: no fuel, no aiming.
- 2026-11-09 — **The second dungeon is the Chapel Crypt**, under the chapel already on Hearthvale's north rise, so
  the world above grows by nothing. Its door is barred (a shutter on the `keep_warden_beaten` flag) until the
  keep is done, which keeps the dungeons in order without a new key item. Guard Rolf explains, before and after.
- 2026-11-09 — **A pit is a drop, not a new kind of move.** `TerrainQuery` reports stepping into an open pit as a
  DROP: the hero already may drop and enemies already may not, so enemies keep out with no new rule, and fliers
  and arrows were never bound by drops. The area does the falling: half a heart, back on the last safe cell.
- 2026-11-09 — **A block that fills a pit can stay for good.** Given a `block_id`, the pit cell goes into a
  dungeon flag, so a bridge built once is there on every later visit and nobody is stranded on the far side.
  Both of the crypt's trenches cut their room in two right across, so any cell a block sinks into bridges it:
  there's no wrong place to push it.
- 2026-11-09 — **Keys can't be spent in the wrong order.** Before the Lantern there is one small key and one
  locked door in reach. The second key is behind a torch door, and so is the second locked door.
- 2026-11-09 — **Light stays in its room.** Only torches in the room on screen count, so a lit room never glows
  through the wall into a dark one. Lights don't add up either: the brightest counts, which keeps the rule simple
  enough to test and to draw in a shader.
- 2026-11-09 — **The dark is drawn by a small shader written in code**, the first in the project: a sheet of
  black with stepped holes. Drawing it in rectangles would have cost thousands of draw calls a frame. The rule
  it draws lives in `LightRules`, pure and tested; the shader only repeats it.
- 2026-11-09 — **The Crypt Shade is beaten with light, then the sword.** All four braziers burning bind it for
  three seconds; then it puts them out. Its touch does no harm while bound. 16 health against the Iron Sword's 3
  and a flinch of 0.6 s means two bindings at best, three or four more likely.
- 2026-11-09 — **Bosses share `ArenaBoss`** (the arena, starting over when the hero leaves, the fight's tune,
  bolts). `Boss` stays the Iron Warden's class so the keep's scene and tests are untouched.
- 2026-11-09 — **The Iron Sword is in the crypt, before its boss**, not a reward for beating it: a sword won from
  the last boss would never be swung. It's behind the three brief torches, the crypt's one optional room.
- 2026-11-09 — **The game's closing words moved to the crypt.** The keep's now point on to the chapel door. The
  real ending is H15's.
- 2026-11-09 — **No lantern fuel, fire arrows or burning things**: one new item, used two ways (seeing and
  lighting), is enough for one dungeon.

## H15 — Story, ending & playtest
- 2026-11-10 — **The story is one idea: the Warden was a lock.** Sir Aldric bound a Shade under the chapel and set
  the Iron Warden to bar the crypt when it stirred. Beating the Warden opens the way to what it guarded. It ties
  the two dungeons together with what the game already had (the lights over the keep, the bars on the chapel door,
  the Iron Sword in a knight's tomb), and adds no new place, character on screen or mechanic.
- 2026-11-10 — **It's told in about a dozen lines**: Elder Bram before and after the keep, Guard Rolf, five
  inscriptions and the two dungeons' closing words. Three of the inscriptions double as hints (the block and the
  pit, the three brief torches, how the Shade is beaten), so the story is where a stuck player will look.
- 2026-11-10 — **No new effect type for the ending.** The last conversation sets the flag `game_finished`; the
  area leaves for the ending screen when that conversation closes. Because it's a saved flag, the ending plays
  once, and a save remembers the game was finished.
- 2026-11-10 — **The ending screen lets you keep exploring**, back on the cell you stood on, or save and go to the
  title. It doesn't save by itself: the game never saves unasked anywhere else.
- 2026-11-10 — **The ending sums up time, hearts and quests**, the three things the game already counts. It doesn't
  count heart pieces found: pieces merge into hearts, so the number isn't kept.
- 2026-11-10 — **The playtest isn't mine to run.** It needs people who haven't seen the game. This milestone
  ships a guide for it and stops there; nothing is "fixed" ahead of anyone hitting it, beyond the three hints.
- 2026-11-10 — **The title's picture follows the save.** The keep's window is dark once the save in the menu's
  slot says the game was finished. It reads the save, not the running game: the title is what you see before
  anything is loaded.
- 2026-11-10 — **An inscription is a look of `Signpost`** (`stone`), not a new kind of thing: the same behaviour
  with a different drawing and prompt. It's drawn in code, as the signpost is.
- 2026-11-10 — **Playtest scenarios save into a slot of their own** (900), emptied at each start. Before, saving
  in a scenario (the pause menu, or "Save and go to the title" at the ending) replaced the player's own game.
  The title shown after a scenario reads that slot too, so nothing of the player's is loaded or written.
- 2026-11-11 — **The new-player playtest runs through the playtest tool** (`-- full`): the whole game from the
  title, on a slot of its own that is kept between runs, with a log of areas, first items, flags, quests and
  falls. It listens to `EventBus` and reads `GameState` from outside, so the game itself has no playtest code.
  Nothing announces a conversation, so who was talked to isn't logged.
- 2026-11-11 — **A hint goes where the player is stuck.** Playtest run 1 stopped at the Reliquary's locked door
  with no idea where its key was. The fix is a stone beside that door saying where the key is and how to reach
  it, in plain words ("the first hall", not "the Narthex", a name the game never shows). The crypt's layout and
  key order stay as they are: the way was there, only nothing pointed to it.
- 2026-11-11 — **Enter answers a conversation, Space doesn't.** Playtest run 3 ended at the game's last words:
  the player pressed Enter, which picks in every menu, and only E answered a conversation. Now Enter does too
  (`MenuInput.is_answer`). Space also picks in menus but is the attack key, so it is left out: swinging as words
  open would skip them.

## Art pass 3 — a warmer, softer look
- 2026-11-10 — **Hearthvale's look stays its own.** The user asked for graphics "very similar to Stardew Valley".
  The pass doesn't copy that game's tiles, characters, palette or interface. It takes the general craft of cosy
  village pixel art: saturated colour, warm lights and cool shadows, outlines in the colour of the thing.
- 2026-11-10 — **One colour pass in the tools, not a repaint.** `PixelGrade` runs on every picture as it's baked.
  That changes the whole game at once, keeps the ASCII art and the palettes as they are, and puts the look in one
  place to tune. A repaint of specific art (bigger trees, the menus) is a later step, each its own piece of work.
- 2026-11-10 — **Outlines are found by colour.** Every tool paints outlines in one near-black, so the pass treats
  any solid pixel of that colour as outline. Eyes were painted in the same colour and came out soft, so they now
  have a dark violet of their own.
- 2026-11-10 — **An outline is never darker than a floor**, and the inside of a dark mass stays dark. Without the
  floor, the outline of a dark thing (a bomb, a pit's rim) came out as black as before.
- 2026-11-10 — **The pass changes pixels only**: no map, tile layout, sprite size or frame changed, so no area was
  re-baked.
- 2026-11-11 — **Art pass 4 is light and lettering, not a repaint.** The review screenshots showed the tiles and
  sprites in good shape and three things letting them down: flat light, the engine's smooth font over pixel art,
  and still air. Those change the whole game at once and touch no map, tile or sprite.
- 2026-11-11 — **The gloom is for show.** Houses and dungeons are dimmed by a second, soft `Darkness`, and the
  hero always stands in light. The rules that play depends on (`lights()`, `brightness_at()`, the crypt's dark)
  are untouched, and a dungeon is never dimmed by more than half, so enemies stay easy to see.
- 2026-11-11 — **What kind of place an area is comes from its tiles**, not a new property on eleven scenes: a
  `dungeon_id` means a dungeon, inner walls mean a house, anything else is outdoors.
- 2026-11-11 — **The font is painted in code**, like the rest of the art: 95 glyphs as ASCII in
  `tools/art/make_font.gd`, baked into a `FontFile` resource. It is set through a project theme, so no label names
  it. Whole-number scaling only, so a pixel is always a square; label sizes of 10 became 8, and 36 became 32.
- 2026-11-11 — **The keep and the cistern get no wall torches in this pass.** They would need new decor tiles
  and a re-bake of their maps. Their rooms are lit around the hero only.
- 2026-11-11 — **The hero pass reads a 3D brief as a sprite's.** The request spoke of a model, a rig, skin weights
  and IK; the hero is a 16x24 sprite. Clothing became a repaint of the ASCII art, and animation became new frames.
  Jumping, dodging and climbing were left out: the hero has none of them and the pass adds no mechanics.
- 2026-11-11 — **The hero keeps his blue hood and red scarf** (the user's earlier requests), and gains the rest
  over them: vest, wrist guards, pouch, tall boots, sword on his back, pack. His trousers went from cream to
  pale slate, a working colour that stands apart from the gold hem and the brown boots.
- 2026-11-11 — **New frames are made from the drawn ones, in the tool.** Breathing, the wind-up and the flinch
  are a drawn frame with the upper body a pixel lower; the run frames are the walk frames leaning a pixel. They
  can't drift from the drawn art, and a change of clothes reaches them for free. Frames that need new drawing
  (a drawn-back sword arm, running from the front) are listed in the plan as not done.
- 2026-11-12 — **The pivot.** The user changed the game's direction: a story-driven RPG with survival and
  farming, a modern pixel-art look, cherry blossom trees. Water-era rules aside, this supersedes "no stamina",
  free sprint and "A Link to the Past style". The plan and its reasons are in `docs/progress/pivot-plan.md`; the
  user approved all nine recommendations as written:
  1. **640x360 on the same 16-pixel grid**, with taller sprites. The resolution alone adds view, not detail; the
     look comes from tall art, light, wind and water. No gameplay number moves.
  2. **Indoors and in dungeons the camera shows the room at twice the size**, since rooms are small.
  3. **The hero wears his hood down**, keeping the blue tunic and red scarf.
  4. **The hero's home** is the doorless thatched cottage in Hearthvale, with a new one-room interior.
  5. **About eight new cherry trees block cells** in Hearthvale, listed before baking; North Fields swaps
     existing trees.
  6. **A day is 14 real minutes.**
  7. **The clock stands still in dungeons.**
  8. **Saving** is by sleeping and from the pause menu.
  9. **Phase 1 is six steps**, each with a review stop.
- 2026-11-12 — **P1a: the kind of place sets the camera's size.** `Ambience` already reads outdoors, house or
  dungeon from the tiles, so the 2x indoor camera needed no property on any scene.
- 2026-11-12 — **P1a: screens are anchored, not moved.** Shifting every box by the difference between the two
  screen sizes would have fixed today and broken at the next size. Each box is now tied to the middle or an edge.
- 2026-11-12 — **P1a: the energy bar exists but is hidden.** The HUD's corner is laid out for hearts and energy
  now, as the step asks; the bar shows nothing true until P2's rules feed it, so it stays hidden until then.
- 2026-11-12 — **P1a: the HUD's contents are unchanged.** At twice the size the HUD's corner and the controls
  hint cover the top corners of a dungeon room (they are see-through). Slimming the HUD is left to 1f and P2,
  when it gains the energy bar, the clock and the day.
- 2026-11-12 — **P1b: pools mix, glows add.** A test in a window showed what the engine's two blends do under
  a dark ambient colour: "mix" at full strength gives a thing's own colour back exactly, and two that overlap
  stay at that; "add" piles up and glares. So light that shows things is a mix, and only the bloom is an add.
- 2026-11-12 — **P1b: the crypt's dark is drawn by the rule's lights and nothing else.** A crystal or a far
  torch with a light of its own would give itself away in the dark, which the old sheet of dark prevented by
  lying over everything. So a dark area gets one pool per rule light, and a glow only when it lies wholly
  inside a light's fully lit core.
- 2026-11-12 — **P1b: a light's first step starts at its edge.** The old sheet rounded brightness to the nearest
  of four steps, so the outer twentieth of each light was drawn dark although the rule calls it lit. The new
  picture rounds up, so drawn and rule agree on where light ends; lights look a shade wider than before.
- 2026-11-12 — **P1b: no normal maps and no hard shadows yet.** The plan was to try normal maps on dungeon walls
  and tree trunks, and that belongs with their repaint (1c, 1d), since the pictures change there. Real-time
  shadows from walls were not tried.
- 2026-11-12 — **P1c: the user approved all eight new cherry tree cells** from a marked map of Hearthvale:
  (16,4), (31,4), (34,25), (27,31), (21,10), (26,10), (26,22), (21,27). They are the only collision changes in
  P1 so far; the village's reachable cells went from 1222 to 1214.
- 2026-11-12 — **P1c: trees are stood up at load, not re-baked.** `Scenery` takes the tree tiles off the Decor
  layer and puts tall pictures in their cells. No map but Hearthvale and the North Fields was re-baked, and a
  tree's cell is solid from the Height layer exactly as before.
- 2026-11-12 — **P1c: a crown fades for what matters, not for everything.** The first version faded for
  anything standing behind a tree, and tall grass behind a tree left it see-through for good. Now only the hero,
  enemies and things that can be picked up count.
- 2026-11-12 — **P1c: reflections are mirror pictures, not a copy of the screen.** A water shader that reads the
  screen would have to be drawn after everything it mirrors, and would then also draw over the heads of people
  standing in front of the water. Mirror sprites masked to the water cells have no such problem; they mirror
  the hero and the trees, not villagers or enemies.
- 2026-11-12 — **P1c: the ground tiles were not repainted.** They change through the softer palette and the
  outline rule only. The closed canopy inside thick woods is still a flat tile. No normal maps: tried none.
- 2026-11-14 — **P4d: what friendship opens is in the villager's conversation, not their data file.** The
  plan had the villager's file say it. But quests have always been offered in conversations, step 4a's
  `openings` already let one begin elsewhere on a condition, and this way a favour is words and answers like
  any other. The villager's file stays who they are and what they like.
- 2026-11-14 — **P4d: the present comes before the favour.** At four marks the present's opening is tried
  first, since it is given once and done; a favour that is put off is asked at every talk, and would stand in
  the present's way for good.
- 2026-11-14 — **P4d: a favour put off leads to the villager's usual talk** ("Not just now."), so the story's
  own answers (Elder Bram's) are never out of reach behind it.
- 2026-11-14 — **P4d: berry jam gives 30 energy, not the plan's 20.** Three wild berries eaten raw give 24,
  and since 3c a dish is worth more than its makings (a test holds every recipe to it). The number is data.
- 2026-11-14 — **P4d: the condition takes the rules of friendship.** Points are saved; how many make a mark
  is a rule. An evaluator built from a bare snapshot meets no friendship condition, so a mistake shows as an
  answer missing, never as one that should not be there. — Alternative: the condition in points, which would
  put a rule's number into every conversation.
- 2026-11-14 — **P4d: a recipe known is a flag** (`recipe/<id>`), so teaching needed no change to a save.
  The effect `teach_recipe` is its own type, so the load check can refuse a recipe that isn't there or one
  that needs no teaching.
- 2026-11-14 — **P4d: the effect that adds friendship was not built.** The plan lists it among P4's new
  effects, but none of the plan's quests or presents gives friendship. `GameState.add_friendship()` is there
  when content wants it.
- 2026-11-14 — **P4d: more of Sir Aldric's tale is two lines:** he was a farmer of the valley, and the hero's
  cottage was his. The plan asked for "more of the tale" and no more; this ties the story's two halves, the
  keep and the plot. It is new lore, and the user may want other words.
- 2026-11-14 — **P4d: Pip's secret is where a bomb opens the Old Wood's shrine,** which holds a piece of heart.
  The wall was there to find since H13; this is a second way to learn of it.
- 2026-11-14 — **P4d: the ending's three lines follow the old three.** Six lines in one column fit above the
  menu. A friend is three marks or more: the number is in the friendship rules.
- 2026-11-14 — **P4d: the whole-story test stands in for the bosses with their flags.** The fights are tested
  where they are (the keep's and the crypt's suites); played again here they would make one test of two
  minutes that fails for reasons not its own.
- 2026-11-13 — **P4c: a villager is known by their conversation.** Their data names it, and the area looks a
  `Villager` up by the conversation it has. No scene was touched and no node got a new property. Two villagers
  may not share one, which the load check refuses.
- 2026-11-13 — **P4c: the answer that gives is added to a copy of the conversation** as it opens, at the node
  it begins at, before its last answer. The plan asked for no conversation file to change, and the data in the
  registry is never changed either. It is not offered where the conversation goes on to.
- 2026-11-13 — **P4c: the answer shows only when it would do something:** a gift can still be given that day
  and he carries one. An answer that led to "you have nothing to give" would be a line of noise in every
  conversation of the game.
- 2026-11-13 — **P4c: food and ingredients can be given.** The plan says "food and crops"; crops are food
  already, and Wenna likes cherry blossoms, which are an ingredient. The types are data.
- 2026-11-13 — **P4c: the gift list is a list of its own, in the shape of Tilda's.** Her list is two tabs, a
  purse and a deal that stays open; a gift is one choice and done. They share the frame, the cursor and the
  scrolling, not the script.
- 2026-11-13 — **P4c: a gift at a full friendship is still taken.** The villager thanks him and nothing more
  is gained. Refusing it would need words of its own for a case few will meet.
- 2026-11-13 — **P4c: what a villager says to a gift is in their data,** two lines each: one for a gift they
  like and one for any other. The words tell the player which it was; the Friends page does not list likes.
- 2026-11-13 — **P4c: the Friends page shows all seven from the start,** unmet ones with no marks. It tells a
  new player who there is to meet. — Alternative: only those he has spoken to.
- 2026-11-13 — **P4c: marks are blossoms drawn in code,** as the hearts are, pink in bloom and dark in bud.
  Hearts are life in this game, so friendship has a picture of its own.
- 2026-11-13 — **P4c: the condition "so many marks" and the effect "add friendship" wait for 4d.** The plan
  lists them among P4's new conditions and effects; only the side quests and recipes would use them, and their
  shape is better chosen with that content in hand.
- 2026-11-13 — **P4b: a dish is anything a recipe makes, and the cook's level counts when it is eaten.** A
  dish does not remember who made it, so Tilda's bread, which is the bread the hearth bakes, is richer for a
  good cook too. — Alternative: marking each dish as his own, which would need items that differ one from
  another; the inventory has only counts.
- 2026-11-13 — **P4b: cooking is counted by an effect, `practise`.** Cooking is the hearth's conversation
  giving and taking items, so the points come the same way. Any conversation or quest can use it.
- 2026-11-13 — **P4b: which costs a skill eases is data** (`eases`), like the points and the levels. `Skills`
  knows nothing of swords or hoes.
- 2026-11-13 — **P4b: the hoe is paid before the cell is tilled.** The stroke that raises farming costs the
  old price, and the next one the new. Otherwise the very stroke that earns the level would be cheaper for it.
- 2026-11-13 — **P4b: a rise is a notice at the top of the screen,** where a quest's news goes, with a chime
  of its own. The line at the bottom is taken by "Picked: Turnip." and the like, and by the hearth's words.
- 2026-11-13 — **P4b: points are given where the deed is done in the game's state** (`till_soil`, `harvest`),
  so nothing that tills or picks can forget them. A monster's are given by the area that hears it fall.
- 2026-11-13 — **P4b: every monster beaten counts,** by the sword, an arrow or a bomb, by day or at night, and
  monsters come back when an area is entered again. Combat can be raised by going back to the slimes. That is
  "improves with use"; whether it is too easy is for a playtest, and the numbers are data.
- 2026-11-13 — **P4b: the pause menu's line is levels only.** No points and no bar toward the next level: the
  plan keeps a skills screen out of P4.
- 2026-11-13 — **P4: the proposal was approved as written** (the user: "Approve as written"). All ten
  decisions in `docs/progress/P4-plan.md` §3 stand as recommended: three skills of five levels that only make
  work cheaper and meals better; the keep's gate chained until Bram's word; his word as soon as a first seed is
  planted; the crypt's bars up at dawn the day after the Warden; friendship in five marks of four points;
  gifts from a list; side quests and recipes at two marks and a present at four; old saves past the gates;
  four steps.
- 2026-11-13 — **P4a: the keep's gate is a door, not a rule about the exit.** The chapel's bars were already
  a `DungeonDoor` standing in front of an exit, so the gate is one too, of a new kind (`chained`) with its own
  words. Nothing about exits changed. — Alternative: a flag on `AreaExit`, as the shop's hours are; it would
  have needed its own drawing and its own words.
- 2026-11-13 — **P4a: the gate's chain is drawn in code, like every door.** Locks, bars and cracked walls are
  drawn by `DungeonDoor`; a baked picture for one gate would have been the odd one out.
- 2026-11-13 — **P4a: a flag's day is kept for every flag that comes true,** not only the Warden's. It is one
  rule with no list to keep up, and the condition `days_since` can then wait on anything. A save grows by a
  number a flag. Flags that hold counts or words have no day.
- 2026-11-13 — **P4a: the crypt opens through the quest.** The main quest's `rest` stage waits a dawn and its
  next stage sets `crypt_open`, which the bars and Guard Rolf read. The quest always exists (it starts by
  itself), so the story's timing is in one data file. — Alternative: bars that count days themselves.
- 2026-11-13 — **P4a: the main quest starts by itself** (`auto_start`), at the first update of a game, and
  announces itself like any quest. `Quests` does nothing with no game started, so it does not begin on the
  title screen.
- 2026-11-13 — **P4a: the main quest catches up.** Each stage moves on by a flag that later progress also
  sets, so a hero who is further along (an old save, a playtest scenario) runs through the earlier stages at
  once. A seed planted before all three things are taken from the cottage also moves it on.
- 2026-11-13 — **P4a: Bram's welcome is an opening, not a new conversation.** A dialogue may list `openings`:
  nodes to begin at when their conditions are met. His welcome is for a hero with no first crop and no Warden
  beaten, so nothing later in the story can fall back into it.
- 2026-11-13 — **P4a: the journal tells a new player how to farm.** "Choose the hoe with Tab and left click to
  till a patch" is in the second stage's words. There is no tutorial and no pop-up: the plan says the quest
  log is the help.
- 2026-11-13 — **P4a: an old save is given no promise.** The migration opens the gate and counts a first crop
  as planted, but does not set `promised_elder_keep`: Bram and Wenna would speak of a promise the player never
  made.
- 2026-11-13 — **P4a: version 4 holds places for skills and friendship now,** empty, so the format changes once
  for the phase as the plan says. `friends` is `points`, `talked` (the day) and `gift` (the day) a villager;
  `skills` is points a skill. If 4b or 4c need another shape, that is a version 5.
- 2026-11-13 — **P4a: the main quest counts among the quests on the ending screen** ("Quests finished 4 of
  4"). It is a quest like the others; the ending's lines are redone in 4d.
- 2026-11-13 — **P3c: the shop is a list on the HUD, opened by her conversation.** The pivot plan said her
  one-line-per-ware conversation "won't stretch to seeds and crops". Her conversation keeps what is hers to
  say (the eggs she is owed) and two answers open the list, on buying or on selling. A new effect, `shop`,
  does it, so any conversation can open any shop.
- 2026-11-13 — **P3c: seeds and crop prices are the crops' own, not the shop's.** The shop's file says only
  that it sells seeds and buys crops. A sixth crop is then on both lists with no change to the shop.
- 2026-11-13 — **P3c: she buys only what crops give.** Not what is foraged, not meals, not anything else. The
  GDD says "it buys crops". It keeps the farm the one way to earn at her counter.
- 2026-11-13 — **P3c: her old wares keep their prices and sizes:** ten arrows 5 coins, three bombs 8, bread 6.
  A deal is all or nothing: all ten arrows must fit.
- 2026-11-13 — **P3c: crops are sold one at a time,** and the list stays open. A line for "sell all" was not
  asked for; eighteen turnips are eighteen clicks.
- 2026-11-13 — **P3c: a full purse refuses a sale** (999 coins) and keeps the crop, as a full pack keeps a
  crop in the soil.
- 2026-11-13 — **P3c: the meals are data only.** Four dishes and five recipes; bread can now be baked from
  two wheat as well as bought. The numbers are the pivot plan's table.
- 2026-11-13 — **P3c: a conversation shows four answers and scrolls.** The hearth's six dishes ran out of its
  box, as the item menu's lines did in 3b. The scrolling is shared now (`MenuCursor.window_top()`), and the
  hearth stays a conversation: it needed no screen of its own.
- 2026-11-13 — **The scenery is still but for the water** (the user's request: "get rid of the animations on
  the environment except the water animation"). Gone: the wind in tufts, flowers, crops and washing
  (`SwayLayer`) and in tree crowns, petals in the air, specks in the air (`Motes`). Kept as still pictures:
  the mist (it no longer drifts), chimney smoke (the first of its four frames), fallen petals. Still moving:
  the water's tile, its surface and its reflections.
  - **Left as they were, as my reading of "environment":** the flicker of fires, lamps and torches (light),
    creatures (chickens, butterflies, fireflies), people breathing and blinking, pickups that bob, and the
    title screen's stars and petals. Each is one line to still if the user wants it.
- 2026-11-13 — **Left click uses what is in hand, right click interacts** (the user, after trying the first
  version: "attacking should be left click and using hoe and other items should be left click and similar to
  the controls in stardew valley and right click should be to interact with other characters and items").
  This replaces the entry below, which had interact on the left button.
  - **One button, two things to use.** Hearthvale has a sword button and an item button; farming games have
    one "use" button for whatever is held. The left click is a new action (`use_hand`) that picks between the
    two: the item if it is a weapon, or a tool with work in front of it; otherwise the sword.
  - **A tool gives way to the sword where it has no work.** With the hoe in hand off the plot, a left click
    swings the sword. The other reading (the hoe says "not here") would leave him unarmed in a field until he
    opened a menu. On the plot a tool with nothing to do still says why, and he doesn't hack at his crops.
  - **The sword is a line in the item menu** when something else could be in hand, so the bow can be put
    away with the mouse alone. Choosing it empties the item button.
  - **A left click answers a conversation, and a right click doesn't** (the user, after trying it: "when
    speaking to another character selecting the text should be left click not right click"). My first version
    had it the other way round, to keep a swing from skipping words that open in the middle of a fight (a
    boss's last). That is kept another way: the box takes no left click as an answer for its first 0.3
    seconds. Enter and a pad's A answer as before.
  - **Space and Q are kept.** The sword and the item are still one press away whatever is in hand, which the
    dungeons were built round. The gamepad is unchanged.
  - **Not done, and not asked:** a row of tools along the bottom of the screen with number keys or the wheel
    to pick from, which is how those games switch tools. Tools are still chosen in the item menu (Tab).
  - **The pointer still doesn't matter:** he works the cell he faces, not the one under the pointer.
- 2026-11-13 — *(Replaced the same day, above.)* **Interact is the left mouse button** (the user's request:
  "move is the same but interact is mouse"). The simplest reading: the interact action moved from E to the
  mouse, as a button. E no longer interacts.
- 2026-11-13 — **No screen takes the mouse for itself.** Input is read in `_unhandled_input`, which a Control
  under the pointer cuts off, so every screen sets all its Controls to ignore the mouse as it starts. The
  game has no clickable parts, so nothing is lost.
- 2026-11-13 — **P3b: a ripe crop waits.** It needs no more water and never withers, however long it stands.
  The docs say when a crop withers but not whether a finished one can; losing a ripe pumpkin to a missed day
  would punish the wrong thing.
- 2026-11-13 — **P3b: what a crop gives is a `food` item, not an item type of its own.** It is eaten and
  cooked with by what already exists. The pivot plan listed "crop" among the new types; the crop's file says
  everything else about it (days, seed, prices), so the item needed no type.
- 2026-11-13 — **P3b: what each crop gives raw** (the plan says "about a third of their cooked value"):
  turnip 7 (roast turnip is 22), carrot 7 and potato 8 (a third of the stew's 60 between three), wheat 5
  (bread is 30 from two), pumpkin 22 (most of a pie's 80). They are in the items' data.
- 2026-11-13 — **P3b: a first pouch of five turnip seeds lies at home** with the tools (the user's yes,
  2026-11-13), so the first crop needs no coins and no shop.
- 2026-11-13 — **P3b: picking is E, facing the crop,** as tools work the cell he faces. E on a growing crop
  does nothing; on a withered one it clears it. The hoe leaves a planted cell alone, so a crop can't be dug
  up by a slip.
- 2026-11-13 — **P3b: crops are drawn flat, a cell high, and never block.** A crop he could walk behind would
  need sorting against him and would hide what he does at the plot's edge; one that blocked would make the
  middle row of a full plot unreachable.
- 2026-11-13 — **P3b: planting costs no energy.** The plan's table gives costs for hoeing and watering and
  says harvesting is free; it doesn't mention planting.
- 2026-11-13 — **P3b: the phases every crop shares.** Just planted, a sprout and withered look the same for
  every crop; each has two pictures of its own (growing, ripe). A crop is a sprout for the first half of its
  days and growing for the second.
- 2026-11-13 — **P3b: the item menu scrolls.** With tools, five seeds and a harvest the list ran out of its
  box. It shows five lines and says where the cursor is in the list. Nothing else about the menu changed.
- 2026-11-13 — **P3a: the plot is one house east of where the plan put it.** Straight across the road from
  the hero's door (cells 6..11) the shop's roof stands over the third row and hides half of it, and a crop
  there would be half hidden too. At cells 12..17 all eighteen cells show, and the well is at its edge.
- 2026-11-13 — **P3a: the plot is drawn over the map, not baked into it.** A `FarmPlot` node draws the soil
  and takes the three flowers off its cells as the area loads. The Height layer is untouched, so where the
  hero can walk is the same by construction, and the plot can be moved by moving one node.
- 2026-11-13 — **P3a: the farm is kept in the plot's own cells,** not the map's: a save made today still
  fits if the plot is moved.
- 2026-11-13 — **P3a: the can's water is an item, carried like arrows.** The item menu, the HUD's item line
  and "out of..." already speak of ammo, so the can needed no display of its own and no new field in the save.
  The "Carrying" line leaves it out: it is in the can.
- 2026-11-13 — **P3a: the tools lie in the hero's home, by the door,** as pickups (GDD §4 says "Home"). An old
  save finds them there. The can starts empty, which sends him to the well once.
- 2026-11-13 — **P3a: tilled soil stays tilled for good.** Nothing grows over it and no day undoes it. Only
  the water is gone by morning.
- 2026-11-13 — **P3a: no new hero frames for the tools.** He uses his swing pose, and the tool's picture
  dips over the cell it works. Tools in his hands would be twelve more frames a tool.
- 2026-11-13 — **P3a: a tool with nothing to do costs nothing** and says why. The words about the soil come
  before the words about the can: "till it first" is more use than "the can is empty".
- 2026-11-13 — **P3a: the save stays version 3 through P3.** A cell's crop joins it in 3b as a field with a
  default.
- 2026-11-13 — **P2e: a monster is a night monster if the area loads at night.** Changing one in the middle
  of a fight (its health, its speed) would be felt as a cheat, so nightfall changes nobody already there; it
  takes leaving and coming back. The other way too: one met at 05:00 is still tough at 07:00.
- 2026-11-13 — **P2e: the night's numbers where the pivot plan gave none:** sight 1.3 times, coin drops twice
  as likely (the plan said "see further" and "more often"). Both are in `data/rules/night.json`.
- 2026-11-13 — **P2e: night monsters are drawn unshaded, in a pale violet.** A tint alone was lost in the
  dark: they were harder to see than by day, as well as tougher. Unshaded they stand out of the night, which
  also tells him which kind they are.
- 2026-11-13 — **P2e: a shut door is solid.** The first version let him step into the doorway and told him
  there. Now the cell is blocked, and he is told as he walks up to it facing it, or tries it. The shop can
  always be left: only the door from the village keeps hours, and Tilda serves whoever is inside.
- 2026-11-13 — **P2e: villagers who go home are simply gone.** Nobody walks home and nobody can be found
  there: the houses that have insides have their own people. A quest that needs one of them waits for morning.
- 2026-11-13 — **P2e: the window light is a pane drawn over the glass, not a real light.** Sixteen real lights
  would cost draw calls for a glow nobody stands in. The lamps light the ground; the windows only shine.
- 2026-11-13 — **P2e: indoors keeps its own tune at night,** as it keeps its own light.
- 2026-11-12 — **P2d: only the recipes whose makings exist are in the game yet.** Cherry blossom tea is the one
  recipe. Soup, stew, pie, roast turnip and bread from wheat need crops; they are files to add in P3, with no
  code. Adding them now would list dishes nobody can cook.
- 2026-11-12 — **P2d: the hearth's list is a conversation built from the recipes.** The dialogue box and the
  shared `take_item` and `give_item` effects already do everything a cooking list needs, the way Tilda's shop
  does. No new screen.
- 2026-11-12 — **P2d: things to gather are pickups that grow back, not solid bushes.** The hero stands on one
  and presses E, as for any item. Nothing about where he can walk changes, and no map is re-laid.
- 2026-11-12 — **P2d: a full hero isn't hungry.** Food that would do nothing isn't used up.
- 2026-11-12 — **P2d: bread costs 6 coins.** The pivot plan gives bread's energy (30) but no price. It is a
  starting value, in Tilda's conversation.
- 2026-11-12 — **P2d: how much there is to gather is a starting value too:** ten spots, giving six berries,
  four mushrooms and six blossoms a day (about a hundred energy in all, for someone who walks to every one).
- 2026-11-12 — **P2d: blossom lies in front of its tree, never beside the trunk.** A crown fades for anything
  that can be picked up behind it; a spot beside a trunk kept its tree faded for good. A test now checks.
- 2026-11-12 — **P2c: sprint costs energy only for frames in which he ran.** Holding the key against a wall or
  standing still costs nothing: the cost is for the running, not for the key.
- 2026-11-12 — **P2c: collapse is checked every frame, not only when energy changes.** A hero who reaches zero
  while down, in a pit or mid-conversation would otherwise never collapse, and be stuck slow for good.
- 2026-11-12 — **P2c: he lies where he fell for a moment before waking at home,** and can't be hurt while he
  does. Going straight to black felt like a crash.
- 2026-11-12 — **P2c: staying up until 02:00 costs what collapsing costs,** as the pivot plan says ("as at zero
  energy"): half a bar and a tenth of his coins. Sleeping in bed is how you avoid it.
- 2026-11-12 — **P2c: "30% slower" is the sword's cooldown, 1.3 times as long.** The swing itself is as long
  as it was and hits when it did; he is slower to be ready for the next.
- 2026-11-12 — **P2c: a full bar comes from the rules, not from a constant.** `GameState.ENERGY_MAX` of 2a is
  gone; `max_energy()` reads `data/rules/energy.json`.
- 2026-11-12 — **P2c: nothing gives energy back but sleep, until there is food (2d).** For one step the bar
  only goes down during a day.
- 2026-11-12 — **P2b: sleeping is an effect a conversation can have.** The bed asks in words from data, and its
  first answer carries `sleep`, as a shop's answer carries `give_item`. No new menu and no new kind of
  interactable beyond a bed that says "Go to bed".
- 2026-11-12 — **P2b: every morning at home is saved, however he got there.** Sleeping saves (decision 8), and
  so does waking after the day ran out, so the save never holds a day that has already ended.
- 2026-11-12 — **P2b: he can sleep at any hour.** The pivot plan sets no bedtime, and a player who wants the
  next morning shouldn't have to wait for it.
- 2026-11-12 — **P2b: the bed is against the west wall.** A two-cell hero standing south of a bed hides it. From
  beside it, both show.
- 2026-11-12 — **P2b: a new game still starts in the village square.** Waking in bed on the first morning would
  be a new opening; nobody asked for one.
- 2026-11-12 — **P2b: words to say on arrival are kept in `GameState` but not saved.** "You stayed up too
  late" has to cross a change of scene and be said once. It is not game state: a save loaded later has no
  reason to say it.
- 2026-11-12 — **P2 is built in five steps, each with a review stop:** the clock and the day, home and sleep,
  energy, food and cooking, hours and night. P1 was six for the same reason: the phase is too big to judge in
  one piece. (My reading of the user's rule to stop for review after each step; they can ask for bigger steps.)
- 2026-11-12 — **P2a: save version 2 holds the day, the minute and the energy at once.** Energy isn't spent
  until 2c, but it is in the save now so P2 changes the format once, as the pivot plan says.
- 2026-11-12 — **P2a: time is counted from the midnight the day began on.** 02:00 at a day's end is 1560, not
  120, so a day's times only go up and "is it later than" is one comparison.
- 2026-11-12 — **P2a: until he has a home, the hero ends the day where he stands.** At 02:00 a new day begins on
  the spot, with no penalty. Step 2b moves the waking to his bed; 2c adds what collapsing costs.
- 2026-11-12 — **P2a: the night is dim, not dark, and the hero carries no light outdoors.** The crypt is the
  place where the dark is a rule. Outdoors at night every enemy stays easy to see, and only lamps make pools.
- 2026-11-12 — **P2a: a lamp's pool at night is warm and weaker than indoors.** At full strength it showed the
  grass under it in noon colours, like a floodlight.
- 2026-11-12 — **P2a: the HUD's clock moves in steps of ten minutes.** A minute of the day is 0.7 seconds, too
  fast to read as a ticking number.
- 2026-11-12 — **P2a: screenshots are taken at noon** unless a shot names an hour, so the 88 older shots can
  still be compared with earlier steps. A new game starts at dawn, in peach light.
- 2026-11-12 — **P1f: the heading face has capitals only.** Forty-three glyphs drawn by hand; a small letter is
  given its capital's picture, so any words can be set in it and no heading can come out with a missing letter.
  Small letters of its own would be another fifty glyphs for six headings.
- 2026-11-12 — **P1f: the heading face is drawn, not made from the small one.** Doubling the small face gives
  the same letters with thicker strokes. A face with thick stems, thin bars and serifs reads as a heading.
- 2026-11-12 — **P1f: the title's picture is baked; only what moves is drawn.** One 640x360 PNG painted by a
  tool, with the stars, the keep's window and the petals drawn over it. The old backdrop drew hills as polygons
  every frame. Its trees are the game's own, from the scenery atlas, so the title can't drift from the game.
- 2026-11-12 — **P1f: the HUD's corner says only what there is to say.** No "Carrying: nothing", no "Item:
  none", and the box is as wide as its words. In a dungeon room at twice the size it now covers far less of the
  room's corner. P2 adds an energy bar and a clock there, which is why it was slimmed first.
- 2026-11-12 — **P1e: the hero is put together from parts.** A head, a body pose and a pair of legs per facing,
  joined by the tool. Thirty-nine frames drawn whole would drift apart; this way one head serves every frame and
  the second half of the walk is the first on the other foot.
- 2026-11-12 — **P1e: a walk cycle still covers 28 pixels.** Six frames at 28/6 pixels a step, in place of four
  at 7, so the legs turn over as fast as they did and only look smoother. The run likewise (36 pixels).
- 2026-11-12 — **P1e: the sword is drawn from his belt, and hits from his feet as before.** `Sword.HAND` moved up
  five pixels with the taller body. It is used only in drawing; the arc that hits is the HitBox's, unchanged.
- 2026-11-12 — **P1e: villagers were redrawn, not stretched.** Stretching the old 16x24 robe left a small head on
  a long body beside the hero. They have his proportions now (a ten-pixel head), in their marker colours.
- 2026-11-12 — **P1e: idle frames are made by the tool, not drawn.** A breath is the drawn frame sunk a pixel
  above the chest, a blink the same frame with the eyes closed, so they can't drift from the picture they come
  from. `Idling` (pure) keeps each villager's time. A blink never falls mid-breath, since it is drawn with the
  shoulders up.
- 2026-11-12 — **P1e: animals got the cheapest idle.** Chickens already walk and peck and butterflies flap; a
  chicken standing still now blinks (a made frame). No new animal drawings. Enemies and bosses were not redrawn:
  they took the palette and outline rule in 1c.
- 2026-11-12 — **P1d: buildings get height the way trees did, over the map and not in it.** Wall faces, tall
  pillars and roof ridges are drawn at load over a Height layer that doesn't change, so no cell's blocking can
  change and no map file is touched.
- 2026-11-12 — **P1d: a face never rises into the next room.** A dungeon's north wall has the next room's south
  wall behind it, and that room is on screen alone. The first version let the face rise eight pixels into it,
  and it showed as a strip of brick at the foot of the room above.
- 2026-11-12 — **P1d: the walls are one picture.** Drawn cell by cell the relief took the keep from 383 draw
  calls to 1020. Put together once into a picture the size of the map it is one draw, and switching it on and
  off in one run shows no cost in the keep and 0.4 ms in a house.
- 2026-11-12 — **P1d: light on walls is painted, not normal-mapped.** A wall is now a lit face and a dark top,
  which is the shading normal maps would have given, and it stays in whole pixels. No normal maps were built;
  the pivot plan's promise to try them is dropped.
- 2026-11-12 — **Frame times on this machine can't be compared across runs.** The same build read 1.75 ms and
  3.77 ms in the same house in two runs minutes apart. Draw calls are steady, and an effect can be timed by
  switching it on and off in turn within one run.
- 2026-11-11 — **Animation never changes play.** The wind-up and the settle are pictures chosen by how far
  through the swing the motor is. The blade is live from the first frame and the swing is as long as it was.
- 2026-11-15 — **Bug hunt: a full pack refuses, it never takes part.** A pickup, a forage spot and a chest stay
  as they are unless all of what they hold fits (`GameState.has_room_for()`), as a ripe crop, a dish and a
  shop's ware already did. Taking what fits and losing the rest would lose things for good; taking part and
  keeping the rest would need a count saved for every pickup.
- 2026-11-15 — **Bug hunt: a weapon with nothing left gives the left click back to the sword.** The user asked
  for attacking on the left click; with the last bomb gone it only said "Out of bombs." and the menu would not
  put the sword back. Emptying the item button when a stack runs out was the other way: it would have changed
  what Q says and hidden that the bow is still his.
- 2026-11-15 — **Bug hunt: a saved cell that is solid now is passed over for the area's start.** Maps are
  re-baked often, and a save names a cell. Only solid cells are refused: a cell that someone stands on by day
  can still be walked out of.
- 2026-11-15 — **Bug hunt: what was found and not fixed is listed, not changed.** Notices that replace each
  other, rewards cut to what fits and a gift to a full friendship are how the plans left them; changing them is
  the user's call, not a bug fix.
- 2026-11-15 — **Bug hunt: news is stacked, not queued.** Two pieces of news at once show together, a line
  each. A queue would show them one after the other and keep the second back for three and a half seconds,
  by when the moment it belongs to is over; and tests, in which no time passes, would never see it.
- 2026-11-15 — **The mouse: a pointer in menus, two buttons in play.** The user asked for the mouse to select
  in menus, which changes their rule of 2026-11-13 for menus only. In play the hero still works the cell he
  faces: pointing at the world would be a different game, and was not asked for.
- 2026-11-15 — **A click on no line still chooses the highlighted one.** The keys and a click anywhere worked
  together before the pointer, and a conversation is read on with a click anywhere. Only a click on a line
  that can't be chosen, or between Tilda's two tabs, does nothing: it was aimed.
- 2026-11-15 — **The bar is a view of the item button, not a second inventory.** The lit slot is
  `GameState.equipped` (empty for the sword), so the save format, the left click's rules and Q are as they
  were. Slots are in pickup order and can't be rearranged: the user asked for a bar to choose from, not one to
  arrange.
- 2026-11-15 — **The last bomb or seed empties the item button.** A bar can't light a slot that isn't there.
  This replaces the bug hunt's choice to leave "Bombs x0" on the button: Q now says nothing is on it. A bow
  with no arrows stays, since the bow is still carried.
- 2026-11-15 — **Only the first thing for the item button jumps into his hand.** With a bar the sword is
  often in hand by choice, and buying bombs must not swap it out. With nothing else for the button (a new
  game's hoe, bombs after the last ran out) it still does.
- 2026-11-15 — **No numbers are drawn on the slots.** The font's smallest size is eight pixels, a third of a
  slot. The keys box says "1-9", and the slots count from the left.

- 2026-11-16 — **A key held against the way he comes out of a door is not obeyed until it is let go**
  (`ArrivalHold`). The keep's way out is taken going north and sets him down a step south of the keep's
  gate, so the held key walked him straight back in. Chosen over moving the entry point (a map change, and
  any later door that turns him round would have the same fault) and over ignoring every held key on
  arrival (walking on through a door with the key down is how every other door feels, and stays).
- 2026-11-16 — **A save is written beside the old one, read back, and moved into place; the old one is
  copied to a backup first.** Copying keeps the save in its place the whole time: moving it aside instead
  would leave a moment with no save at all. Reading the new file back is what catches a disk that filled up.
- 2026-11-16 — **One backup, the save before the last.** The user asked for the previous save to be kept, not
  a history, and one file is enough to survive a save that goes wrong. Whatever was in the save's place
  becomes the backup, readable or not: the game does not judge it.
- 2026-11-16 — **If the backup can't be made, the save still goes ahead.** The new save has been read back
  whole by then, and a player who can't save at all loses more than one who saves without a backup. The old
  save is then only ever replaced by a move, never removed first.
- 2026-11-16 — **Leaving saves, and a save that fails keeps the game open once.** Thrown out unsaved, the
  player loses the session without being asked; held for ever, he can't leave a game on a full disk. So he is
  told, and the second time it leaves.
- 2026-11-16 — **"Saving..." stays up for half a second.** The save takes no time to speak of; words that are
  gone in a frame are not a notice. It counts real time, so it works behind the pause menu.
- 2026-11-16 — **`SaveSystem` takes the window's close request and asks only the scene the game is showing.**
  One place decides, and an area that a test or the screenshot tool has put in the tree beside its own scene
  can never be saved over the player's game by a window closed by hand. The title has nothing to save.
- 2026-11-16 — **The ending screen saves on a closing window too.** The Shade's fall is not saved until then:
  closing the window on "The End" would have cost the last fight. Its own "Save and go to the title" is as it
  was.
- 2026-11-16 — **A hero lying fallen is saved awake at the entrance.** A save with no hearts loads a hero who
  walks about dead. He was a second from waking there anyway.
- 2026-11-16 — **A save that can't be read is found out when Continue is chosen, and the backup is offered,
  never loaded unasked.** It is his game: he is told what happened and what the earlier save holds (where,
  and how long played) before anything is loaded. Continue is no longer greyed out for a broken save, which
  looked like no save at all.
- 2026-11-16 — **What doesn't fit is laid down by the `give_item` effect, not by quests alone.** A quest's
  reward is that effect, and so are a present and a thing handed over in a conversation (Oda's basket of
  eggs): the loss was the same, and one place fixes all of it. Cooking already checks for room.
- 2026-11-16 — **What lies at his feet is kept in the flags.** `owed/<item>` and `left/<area>/<x>,<y>/<item>`
  hold counts, as the forage spots and the pushed blocks already keep theirs. No new field, so no new save
  version, and an older build loads such a save.
- 2026-11-16 — **It is picked up whole, like everything else on the ground,** and what he has no room for is
  passed over by the right click when someone or something is before him. Without that, a reward laid at his
  feet stood between him and the villager who gave it.
- 2026-11-16 — **A gift to a full friendship has a third line of thanks, `thanks.full`, and every villager
  must have one.** "From dialogue data" was read as the villager's own file, where their words of thanks
  already are. The gift was always taken at five marks (a test said "a gift is still a gift"); what was
  missing was any sign that it changed nothing. Seven short lines are the only new words.
- 2026-11-17 — **Willowmere and the Bogwisp: the plan's ten decisions,** approved by the user as written
  (`docs/progress/willowmere-plan.md`): still mist and the game's own fireflies; dawn can't be seen, so the
  rule is built and the rising at dusk is what shows; the Lantern gates the fight and the favour; a fifth
  heart piece; lit lanterns count as light; no inside for the hut; two cells of Hearthvale opened; Marsh Stew
  known and Ember Tea taught; a present at four marks; one stop after step 1.
- 2026-11-17 — **The marsh has its own ground, and its props stand on it.** A map may name its
  `prop_ground`; without that every willow, stone and lantern post would stand on a square of meadow grass.
  The scatter of decorations covers the marsh's ground as it does grass.
- 2026-11-17 — **The planks across Hearthvale's east meadow are a decoration, not a tile of the Height
  layer.** The meadow is a level above the road, and a boardwalk tile is at ground level: laid as a picture
  over the meadow's own ground, the planks need no tile for every height.
- 2026-11-17 — **The way east is at rows 17 and 18,** not half-way down as the plan said: the meadow's own
  trees stand at rows 22 and 23, and their crowns would have hidden planks laid at 20 and 21.
- 2026-11-17 — **Only the marsh's fireflies wait for dusk.** The request was fireflies at dusk in
  Willowmere; the Old Wood's are out at every hour and stay so (`Ambience.DUSK_FIREFLIES`).
- 2026-11-17 — **The hut moved two cells west of the plan's sketch.** A test that walks to every patch of
  land found the north boardwalk landing on the hut.
- 2026-11-17 — **After nightfall the marsh plays the night's tune,** like every place out of doors. Its
  own tune is for the day and the dusk; no rule was bent for it.
- 2026-11-17 — **A Bogwisp has health 4, not a count of blows.** The wooden sword deals 2 and the iron
  sword 3, so both take two blows, as asked, without a rule of its own. Bombs and arrows count as they do
  anywhere, where light reaches.
- 2026-11-17 — **Its dart is aimed as the flare begins, not as it ends.** The half second is then a real
  warning: a step aside is enough. Aimed at the end it would follow him.
- 2026-11-17 — **"Only by night" is a word in an enemy's data** (`"appears": "night"`), not a rule about
  Bogwisps. Such an enemy is not made tougher by the night's rules: its numbers are its night's.
- 2026-11-17 — **The light that gives a Bogwisp a body is the Lantern's own,** at the radius its item
  names, through `LightRules`. The dim glow the hero has without one (so he is never lost in the crypt) is
  left out, or the Lantern would not matter.
- 2026-11-17 — **Its touch hurts whether it has a body or not.** Otherwise the dark would be the safe
  place to stand.
- 2026-11-17 — **Its ember never falls in the water.** It is beaten over a pool as often as not; the drop
  lands on the nearest open cell, or where the hero stands.
- 2026-11-17 — **The mist thickens, it doesn't move.** More of it at night is a change like the light's;
  the rule against scenery moving stands.
- 2026-11-17 — **The flag that lights an area's lantern posts is named by the area** (`lanterns_flag` on
  its scene), not written into the code. Willowmere's is `marsh_lanterns_lit`; an area that names none has
  none to light.
- 2026-11-17 — **A lit post shows its burning picture by day,** as the village's lamp posts do, and gives
  light only from dusk. One picture, swapped once, and nothing to keep in step with the clock.
- 2026-11-17 — **A marsh lantern holds a wisp within 44 px, a little less than the Lantern's 56.** Six of
  them cover where the boards meet land and leave the middle of each walk dark: the favour makes the marsh
  safer, not safe.
- 2026-11-17 — **Henrik's favour is the fifth row in the favours' own test,** not a test of its own. The
  plan asked that he be befriended like the others; the same test running him is the proof.
- 2026-11-17 — **The "play" asked for was done by a script pressing real keys in a real window,** since
  there is nobody at the keyboard. It is written up as that, with what it skipped.
- 2026-11-17 — **Mining and crafting: sixteen decisions were approved with the plan**
  (`docs/progress/mining-crafting-plan.md`): the clock runs underground; Bogwisps are always out there;
  a fall in the mine ends in its hall; ladders up lead to the hall; rocks, branches and stumps come back
  daily, not on every visit; the sword cuts wood; bombs don't break rocks; a chest's slots are stacks;
  furnishings have fixed places; the Pickaxe and the sprinkler go on the bar; a second rug and a standing
  lamp; Mining gives a chance of extra ore; a wider Lantern; a `buys` list and a folder for crafting
  recipes; six cells of the North Fields change.
- 2026-11-17 — **He arrives on a floor clear of the HUD's corner.** The plan's sketches put the way in at
  the top-left cell, which the HUD covers at a dungeon's size. It moved a few cells east on seven floors,
  and two rocks that were under the corner moved with it. The counts are as planned.
- 2026-11-17 — **A broken rock leaves what it held lying in its cell,** as a breakable leaves its drop,
  and it is picked up by walking onto it. Straight into the pack would have needed a rule for a full pack
  that the game didn't have; a drop already had a place to lie.
- 2026-11-17 — **A drop he has no room for stays lying, and he is told once.** Before, what a monster
  dropped over a full stack was taken and lost. A full stack of stone would otherwise have stopped him
  breaking plain rocks, and so stopped him finding the ladder.
- 2026-11-17 — **The rock over the ladder gives no stone:** the ladder is what it gives.
- 2026-11-17 — **The lift is a conversation with a new effect, `travel`,** not a menu of its own: the
  dialogue box already lists answers, points with the mouse and closes on Tab.
- 2026-11-17 — **The pause menu is a line taller,** and shows two skills to a line. Four skills on one
  line are 43 letters, and its box holds 33.
- 2026-11-17 — **Cave walls show their face by the baker picking a second tile,** not by `WallRelief`:
  rough rock has no courses to line up, and one tile does it.
- 2026-11-17 — **A map can be a sketch.** Nine floors as lists of blocks would have been nine chances to
  miscount; the sketch in the plan is the sketch the baker reads.
- 2026-11-17 — **The version 4 save in the tests' fixtures was written by the game as it stood before
  the mine** (a checkout of the commit before, run once), not made up by hand.
- 2026-11-17 — **Phase 1 is one commit, not the three the plan listed.** The steps shared the same
  files (the area's script above all), and could not be told apart after the fact.
- 2026-11-17 — **Crafting recipes have a folder and a shape of their own** (`data/crafting/`; cooking
  keeps `data/recipes/`). Each names its `station` (the workbench or the furnace), its `order` on the
  list, what it `needs`, what it `makes` (an item, or a furnishing of the home) and, if it waits on
  anything, an `unlock`: an item `found`, or a `skill` at a `level`.
- 2026-11-17 — **What he has found is a list in the save, not a flag for each item.** The plan said
  flags (`found/<item>`); a set of ids says the same with one field, and keeps a hundred entries out of
  the flags. What he carries counts as found when a save loads, so an older save loses nothing.
- 2026-11-17 — **A furnishing is a flag and a node with a fixed place.** `home/<id>` says it has been
  made; a `Furnishing` in the cottage's scene says where it stands: the workbench (there from the start)
  at cell (9, 3), the furnace (6, 2), the chest (2, 2), the lamp (4, 2), the rug (2..3, 4). Nothing that
  stood in the cottage moved, and its map was not re-baked.
- 2026-11-17 — **The furnace's list is a conversation, built as the hearth's is,** with two new effects,
  `light_furnace` and `empty_furnace`. One load of up to five bars, three ore and a coal each, lit today
  and ready the next morning. The bars are given, not added: what a full pack can't take is laid at his
  feet.
- 2026-11-17 — **The workbench greys out what can't be made by showing two labels in the same place,**
  a bright one and a dim one; a line is on one and blank on the other. The pixel font has one colour to
  a label, and this needed no new kind of text. What the recipe under the cursor needs is shown beside
  what he has, a need to a line.
- 2026-11-17 — **The chest may hold several stacks of one thing,** which is its use: more ore, bars and
  crops than one stack. It holds 24 stacks, keeps what stacks, and leaves coins, keys and quest things
  with the hero. A line chosen moves that stack, as much of it as fits; there is no choosing how many.
- 2026-11-17 — **Wood lies at chosen cells, and comes back in the morning.** A fallen branch (one blow,
  1 wood) and an old stump (three blows, 2 wood) are breakables; a breakable's data may now say `hits`
  and `"returns": "daily"`, and a flag (`cut/<area>/<x>,<y>`) keeps the day. Ten branches and five
  stumps lie off the paths in the North Fields, the Old Wood and the South Field; those three maps were
  re-baked for their markers and nothing else in them changed.
- 2026-11-17 — **A better tool is an item of its own** (`copper_hoe`, `iron_hoe`, and so on), not a
  level kept beside the plain one: its stats say `reach` or `fewer_blows`, and the workbench takes the
  old tool to make it. The cell he faces decides whether a stroke is made; the cells beyond it in the
  line get it if they can; energy and the pour are paid once.
- 2026-11-17 — **A rock's blows are counted by the pickaxe that strikes it,** at each blow. Counting
  them once as the floor loads would have gone by whichever pickaxe was in hand at the ladder.
- 2026-11-17 — **The sprinkler is an item of type `sprinkler`, on the item bar** (approved with the
  plan). It is set on tilled, empty soil, lies flat, and is taken up with interact. Each morning, after
  the plot wakes, it waters the tilled cells among the four beside it: set down today, it runs from
  tomorrow.
- 2026-11-17 — **The Miner's Lantern is a second item of type `lantern`,** with radius 80, and making
  it uses up the Lantern. The hero's light is the widest lantern he carries, so nothing else changed.
- 2026-11-17 — **Crafting did not change the save's version.** `home` (the furnace's load, the chest's
  stacks), `found`, and a sprinkler in a cell of the plot are each read with a default, so a version 5
  save from before crafting loads as it is. A version 4 save starts with none of them.
- 2026-11-17 — **What tools hold is named once** (`Inventory.held_in_tools`): three watering cans hold
  the same water, and it is in the can, not in the pack, so the chest's list leaves it out.
- 2026-11-17 — **Two sounds were made for crafting, `craft` and `furnace`.** The plan's list of six had
  a "ladder" sound; the ladder uses the `secret` chime that was there already.
- 2026-11-17 — **Step 2b's commit was amended once,** before anything was pushed, to bring one test up
  to date with it. Nothing else in the history was rewritten.
- 2026-11-17 — **What a shop buys besides crops is a list of its own in the shop's data** (`buys`: an
  item and what is paid for one), not a price on the item. The price is the shop's to set, as a crop's
  is the crop's; a second shop could pay otherwise. Her list shows the harvest first, then `buys` in its
  own order. A thing is offered once: if a crop's harvest were also named in `buys`, the crop's price
  stands.
- 2026-11-17 — **Tilda's answer reads "I have things to sell."** It read "I have crops to sell.", which
  would have hidden the ore from a player who had only ore. Her greeting says she buys what he digs out
  of the quarry. Three older tests carried the old words.
- 2026-11-17 — **A favour at three marks stands after the lesson in a villager's `openings`.** Wenna and
  Shepherd Edda teach at two marks and ask at three. A hero who comes to three marks untaught (gifts on
  one day) is taught first and asked at the next talk; the present at four marks still comes before
  both.
- 2026-11-17 — **The eight days are played by a tool in the repository** (`tools/play_days.gd`), not a
  scratch script as Willowmere's was: phase 3's tuning will want it run again. It presses keys and mouse
  buttons through `Input.parse_input_event`, finds its way with the game's own rule for a step
  (`TerrainQuery.check_move`), reads what a player can see (rocks and what shows in them, monsters, a
  list's lines) and never what he can't (where the ladder is hidden). Where it changes the game's state
  it logs SETUP. Its save is slot 956.
- 2026-11-17 — **A trial run of that tool may go faster than life by taking more steps a second, each as
  long as ever** (`Engine.physics_ticks_per_second` with `Engine.time_scale`), so what happens in a step
  is what happens at life's speed. The game sets the time scale back to 1 after every hit's freeze, so
  the tool says its speed again each step. The report's run is at life's own speed.
- 2026-11-17 — **No price and no count was changed in phase 3.** The report proposes numbers; they are
  changed only on the user's word, in data, with the tests that carry them.
- 2026-11-17 — **Phase 3's numbers were settled by the user: all three of the report's proposals.**
  Tilda pays a third less for what the quarry gives (2, 3, 7 for the ores, 10 for a crystal, 8, 12, 25
  for the bars). A rock of ore or coal is 1 point of Mining and a plain rock none: `rock` was taken out
  of the skill's `gains`, since a deed there must be worth a whole point or more. Floors 4, 5 and 6 have
  2 coal rocks each. The Iron Pickaxe's gate and the furnace's five bars were raised in the report as
  the user's to call, were not asked for, and are unchanged.
- 2026-11-17 — **The Homestead: thirty decisions were approved with the plan, as written**
  (`docs/progress/homestead-plan.md`; the user: "Approve as written"). The plan's own list, with this
  entry, stands in for the `docs/HOMESTEAD-NOTES.md` the request names, which does not exist. By number:
  - **D1.** The way there is the lane's west end: two cells of Hearthvale's west tree line open (rows 16
    and 17) and the lane runs on to the edge. One re-bake of the village.
  - **D2.** The map is 40 by 30 cells.
  - **D3.** "About 4x the old plot" is the field: 12 by 6, 72 cells in one bed, with the old plot as its
    north-west corner. No tilling outside it.
  - **D4.** The field's 18 cells nearest the house are clear; the other 54 and about 90 places round the
    land carry debris, 145 in all. What is cleared is gone for good.
  - **D5.** The sword clears weeds, bushes, logs and stumps; the Pickaxe clears rocks; eight boulders
    want the Copper Pickaxe and three great boulders the Iron. Nothing on the field needs a better tool.
    (Changed 2026-11-26: logs and stumps want the axe. See "Icons, an axe and the item bar".)
  - **D6.** A small pond in the south-west corner fills the can; there is no well until one is built.
  - **D7.** No monsters, villagers or forage on the homestead.
  - **D8.** The area `home` keeps its room and becomes the farmhouse's inside, cell for cell; only its
    doormat changes.
  - **D9.** The old cottage stands empty and locked: "The cottage stands empty, and its door is locked."
  - **D10.** A new game still begins in Hearthvale's square.
  - **D11.** The farm was Sir Aldric's. Seven lines of the quests and of Elder Bram change, and the
    title's line; nothing else in the story.
  - **D12 (bends the mouse rule).** Build mode is a screen, like a menu: B opens it, on the homestead
    only; the hero stands still and the clock stops; the mouse points at a cell; a left click sets down
    and a right click takes up; the wheel and 1 to 9 choose; Tab, Esc or B leave. In play the mouse is
    still no pointer.
  - **D13.** Only what is on screen can be built on.
  - **D14.** Two things to a cell at most: one lying and one standing.
  - **D15.** Never on trees, water or the house; the road and the path to the door; the way out; a
    doorstep; the field; debris or tall grass; the cell the hero or an animal is in.
  - **D16.** Taking up gives the item back if there is room; a grown tree gives back its sapling. Moving
    is taking up and setting down in one go.
  - **D17.** Fifteen placeables: nine made at the workbench, six bought from Tilda, who also sells fibre.
  - **D18.** A gate lets the hero through and keeps animals in; it is never opened or shut.
  - **D19.** The sprinkler stays on the item bar and on the field.
  - **D20.** One of each building.
  - **D21.** A plan is bought on a "Build" tab at the workbench, becomes a kit in the pack, is set down
    in build mode as a building site, and stands the next morning.
  - **D22.** The costs and footprints in the plan's table; an upgrade keeps the building's place and
    size.
  - **D23 (bends one furnace and one chest).** The Shed is a room with fixed places for two more chests
    and a second furnace, each made at the workbench. Each furnace still takes one load a night.
  - **D24.** Moving a building is free and at once. Demolishing gives back half of each material and no
    coins, and only an empty building can go.
  - **D25.** An animal is fed each morning by fenced pasture first, else by one hay from the silo, else
    it goes hungry.
  - **D26.** One right click pets an animal and takes what it has ready. No shears, no pail.
  - **D27.** Fed and petted, an animal gives at full pace; fed only, at half; unfed, nothing that
    morning. Nothing dies or runs off.
  - **D28.** Animals are indoors from 20:00 to 06:00 and simply are where they belong; they never use a
    door.
  - **D29.** Hay is tall grass from a meadow on the farm, back each morning. Farmer Oda sells animals
    from her conversation; an animal bought is in its building.
  - **D30.** Save version 6, once, for all five phases. The plot's size (6 by 3 to 12 by 6) and
    Farming's points (a point for a product taken) are the two existing numbers changed, with the
    user's word.
- 2026-11-17 — **What the Homestead's approval left as written:** the clock stops in build mode; no hay
  is for sale; the welcome sign in the square is not changed. `docs/HOMESTEAD.md`, an untracked copy of
  the request, was not spoken of and is left as it is. Whether to stop for a look after step 3a is not
  decided: the stops are after each phase, and the coordinator asks before phase 3.
- 2026-11-17 — **The Homestead is built by a coordinator and one subagent a phase** (the user's
  instruction). Each phase runs in a fresh context, commits and writes the log; the coordinator runs the
  full tests again, confirms the commit, and records what the user approves here, in the plan and, where
  a phase changes how something works, in CLAUDE.md. CLAUDE.md is the coordinator's to edit, not a
  phase's.
- 2026-11-18 — **The Homestead, step 1a: what the plan left open.**
  - **A sketch may have a legend of its own** (`tools/greybox/build_maps.gd`): the farm's map is the
    plan's drawing, read character by character, and its legend says which characters lay a tile. The Old
    Quarry's sketches are read as before. Why: the plan's drawing is the map, and its letters for debris
    are not the quarry's.
  - **The old cottage keeps its door, its entry point (`home_door`) and its scene's node name
    (`HomeDoor`).** Nothing leads to the entry now. Why: D9 says "no scene removed", and the tests of the
    doorway still hold.
  - **The main quest's words are measured, not counted.** A test held each stage's journal to 150
    letters; the approved words for `settle` and `bram` are longer. The test now lays each stage out in
    the quest log's own label and checks that it ends above the line of help, and that no stage is over
    200 letters.
  - **The farm is named "Your farm" and the room "Your farmhouse"** (the HUD's corner and the title's
    line for a save).
  - **For looks only, on the farm's Decor layer:** a chimney with its smoke, flowers gone wild along the
    farmhouse's front, three lily pads on the pond, and a scatter of tufts, flowers, pebbles and
    mushrooms as the other outdoor maps have.
  - **Until step 1c the farm plays the village's tune.**
- 2026-11-18 — **The Homestead, step 1b: what the plan left open.**
  - **The seven kinds are two sorts of data.** What the sword clears are breakables with `"returns":
    "never"` (the plan's R7); the three rocks are kinds in a new set of rules, `data/rules/homestead.json`
    (the plan lists the file), which also names the map that is his land. Why: a breakable already has
    its blows and its drop as data, and a rock's blows were already a rule.
  - **The land's stump is `farm_stump`,** a breakable of its own with the countryside's picture and
    numbers. Why: `stump` returns daily, and one id can't do both.
  - **A boulder's "blows" are counted for the plain pickaxe** (4, and 5 for a great boulder), and a
    better pickaxe takes off what it takes off in the quarry. That gives the plan's numbers exactly: 3
    with the Copper and 2 with the Iron; 3 with the Iron. The plain pickaxe never gets to try.
  - **A rock on the land breaks in one blow of a better pickaxe,** as a plain rock of the quarry does.
  - **Stone from the land is no practice at mining,** as plain stone in the quarry is none (no number of
    the skill was changed).
  - **Only the land keeps what is cleared.** `clear_debris()` and `is_debris_cleared()` take the area
    and answer "no" anywhere else, so a breakable that "never" returns means that only on the homestead.
  - **"Clear this first." is said by every tool of the plot,** not the hoe alone: the can, a seed and a
    sprinkler at such a cell would otherwise say "Till the soil with the hoe first.", which he can't.
  - **With a hoe in hand a left click at weeds on the field says "Clear this first."** and does not
    swing the sword: the field is the hoe's work, as it was. Space still swings, and the wheel changes
    what is in hand. (Off the field the click is the sword's, as before.)
  - **A better hoe's stroke passes over a cell with something on it,** as it passes over a cell tilled
    already.
  - **Fibre stacks to 50,** as stone does. The plan gives no number; no building's plan asks for more
    than 25.
  - **Six new spawn markers are a row of their own at the end of the atlas** (row 27): the markers' row
    had no room, and an older tile never changes place.
  - **A bomb's blast is one blow,** so it clears weeds and only starts on a log: what a bomb already
    does to a stump in the countryside.
  - **Twenty things of the plan's drawing were moved a cell or two** (three were moved further, to
    keep the pond's banks and a great boulder's foot open): they stood behind a tree's crown, against
    the woods' edge or behind an old tree, by the rule the wood in the countryside is held to
    (`Scenery.hiding()`). Why: what blocks his way should be in plain sight, and the plan allows a cell
    to shift when baked. Nothing on the field moved; the counts and the field's 54 are as approved.
- 2026-11-18 — **The Homestead, step 1c: what the plan left open.**
  - **An area may name its own night tune** (`AreaController.night_music`); only the homestead does.
    Why: the request asks for "a quieter track for night" of the farm's own, and every other outdoor
    place keeps the game's.
  - **The farmhouse plays the farm's day tune,** at every hour. Why: the village's houses play the
    village's; a tune that changed at his own door each time would grate.
  - **Capture shot 96 stays in the village** (the plan moves it to the farm with the plot's shots). Why:
    it is the picture the plan itself asks for as the "after" of the lane's west end, and it shows the
    locked cottage; the farmhouse's door has shots of its own (160, 165).
  - **`tools/play_days.gd` works the clear corner only** and does not clear land: the smallest change
    that keeps it playing. Teaching it the farm is phase 5's.
  - **The moved shots keep their names as well as their numbers** (2026-11-19, as the step was
    finished): 97 is still "home" and 151 "the cottage furnished", though the room is the farmhouse's.
    Why: the before-pictures in `reports/homestead/before/` pair with them by name.
  - **"Quieter" is tested as the sum of a tune's track volumes** in the audio tool's `SONGS`: the
    farm's night tune is under its day tune and under the game's own night tune, and slower than the
    day's. Nobody has listened to either tune: that is the user's to judge.
- 2026-11-19 — **The Homestead's phase 1 was approved by the user** ("Approve Phase 1"), shown the
  summary and seventeen pictures; nobody has played it by hand. Nothing was changed at the review. The
  choices the phase made where the plan was silent are above, under its three steps, and stand.
- 2026-11-19 — **CLAUDE.md's rules were brought up to date for phase 1 after that approval** (the plan's
  R2 to R8, R18 and R19), in the words of what was built: the home in the farmhouse, the plot on the
  homestead, the areas that may be added, the area's own night tune, land cleared for good, and a block
  for the homestead itself. The passages for phases 2 to 5 (R9 to R17) wait for their phases.
- 2026-11-19 — **Phase 1 was stopped by the user twice and picked up each time by a fresh subagent**
  from what was committed and what lay in the working tree; nothing was discarded. The last subagent
  re-read every test suite the first had moved and planted thirteen bugs, all caught.
- 2026-11-19 — **The Homestead, step 2a: what the plan left open.**
  - **A placeable is an item of type `placeable`** whose stats say what it is on the ground (`layer`, and
    for a standing thing `blocks` and `joins`). There is no `data/placeables/`: the plan's list of new
    data has none, a seed and a sprinkler are items in the same way, and the shop, the workbench and the
    chest already deal in items. Why: a new placeable is then a line of data and a picture.
  - **Its icon is its picture on the ground.** One sheet, `gameplay/art/placed.png`, holds both;
    `ItemIcons` draws from it for an icon it doesn't have itself.
  - **What is set down is two layers of `Homestead`,** saved as `lying` and `standing` in the save's
    `homestead` section, **and written only when something is set down:** a homestead with nothing on
    it is saved exactly as phase 1 saved it. Why: D30's "fields read with defaults", and every phase 1
    test of the save holds unchanged.
  - **A thing saved that the game no longer has, or on the wrong layer, is left out** as the save loads.
  - **The table's order is the order the refusals are tried in.** So the farmhouse's doorstep, which is
    the end of the path to its door, says "That is the road.", and the door's own cell (a way out) says
    the same. No cell of today's land says "That is a doorstep."; phase 3's buildings will have some.
  - **The road is read from the map:** a path tile of the Height layer, or a cell an exit covers. A
    doorstep is the cell below a door tile that an exit covers.
  - **A standing thing is not set down where something lies to be picked up** (what a rock left, what a
    full pack couldn't take): "Something is there already." Why: it would be shut in. A path may be laid
    under it.
  - **A lying thing may be laid under the hero's feet:** the table's "someone is standing there" is for
    standing things.
  - **"On screen" is the cells whose middle the camera shows.** The ghost stops at the view's edge, by
    the keys and by the mouse.
  - **The keys do what the two mouse buttons do,** where the ghost is: the sword's key (Space, J, a
    pad's X) sets down, and the item's key (Q, K, a pad's Y) takes up. A pad's A is the right click's
    twin, as in play, so it takes up. A movement key held repeats. Why: the plan gives the mouse its two
    buttons and the keys the ghost; without these a pad could move the ghost and do nothing with it.
  - **The ghost starts on the cell the hero faces** and goes to the mouse as soon as it moves.
  - **A right click takes up what stands in a cell before what lies in it.**
  - **The words the plan didn't give:** "Fence x12" over the bar where the thing fits; "You carry nothing
    to set down."; "Taken up: Fence."; "There is nothing here to take up."; and, for a full pack, the
    game's own "You have no room for the Fence."
  - **When the last of a thing is set down the first thing on the bar is chosen,** and with nothing left
    the ghost is a plain pointer that can still take things up. What was chosen is remembered while he
    stays on the farm.
  - **The build bar is the item bar drawn again** (`BuildBarView` extends `ItemBar`): the same slots in
    the same place, each with its count.
  - **The controls hint,** where the player has it showing, says build mode's keys while the mode is open.
  - **A fence shows a post, and a rail toward every neighbour that is a fence or a gate.** A gate is two
    capped posts with the way between them open (D18: no opening and shutting); in a fence that runs
    north and south it is the two ends of the gap. A lying thing has a thin dark rim on each side where
    nothing lies beside it.
  - **The ghost is drawn on a layer of its own that follows the camera,** so the night's tint doesn't
    dim it. It is tinted, not solid: what it would hide still shows.
  - **Setting a thing down raises a little dust and has a sound** (`set_down`; `take_up` for taking one
    up), both made in code.
  - **A stack of paths or fences is 99, of gates 20.** They go in the storage chest like anything that
    stacks, and are never eaten, given or on the item bar.
  - **`SpriteSheet.draw()` is left as it is,** though in this engine it draws a mirrored frame one
    frame's width to the right (measured). It is older than the Homestead and draws four creatures; a
    fence's west rail is mirrored by `PlacedArt` itself. Needs the user's word.
- 2026-11-19 — **The Homestead, step 2b: what the plan left open.**
  - **The hand moves a thing as it is** (`GameState.move_placed()`): nothing goes through the pack, a
    sapling keeps its mornings, and a grown tree is a tree in its new place. It is a right click that
    takes a tree up and gives back its sapling (D16). **A reading of D16 for the coordinator to confirm
    with the user:** "moving is taking up and setting down in one go", read to the letter, would make a
    moved tree a sapling again and would refuse a move with a full pack. Why this way: tidying a yard
    should cost nothing, and a full pack "loses nothing" either way.
  - **A lifted thing stays where it was until it is set down.** The ghost shows it and its old cell is
    outlined. A click on its old cell puts it back; a right click, another choice on the bar, or leaving
    the mode lets it go. Why: nothing is ever in limbo, so nothing can be lost or saved half moved.
  - **The hand lifts what stands in a cell before what lies in it,** as a right click takes up.
  - **With the hand on the bar, the last of a thing set down leaves the hand chosen** (step 2a chose the
    next thing). Why: the next click then sets nothing else down by mistake. The mode opens on what was
    chosen last time while it is still carried, else on the first thing he carries, else on the hand.
  - **A build bar longer than nine slots moves along with the choice,** as the item bar does, so the key
    1 is the leftmost slot showing: the hand, until he carries more than eight kinds of thing.
  - **A path or a floor says `"fills": true`,** and is drawn with a thin rim where none lies beside it.
    A flower bed has its own edge and gets none.
  - **A lamp post has the village lamps' own numbers** (a reach of 22, a strength of 0.3, their colour,
    no flicker) and their hours: it is lit when the day's lamps are, 18:30 to 06:30. It is one cell tall,
    as the village's are, with a dark picture and a burning one.
  - **A sapling's three pictures are spread evenly over its mornings:** the oak's over two, one and one,
    the cherry's over two each. Any morning counts (a night slept, stayed up through, or collapsed in),
    and no water is needed.
  - **A grown sapling is one of `Scenery`'s trees** (`Scenery.stand()`, the code that stands the map's):
    the "oak" picture, or one of the two cherry pictures by its cell, as the map's cherries vary. It
    blocks its own cell, as the sapling did. No petals lie round a planted cherry: the map's are laid
    once as the area loads, and nothing drifts.
  - **A sapling's mornings are saved beside it** (`"age"`, left out at 0), and a tree stands again as the
    land loads.
  - **The nine recipes of the "Place" tab are known from the first day:** the plan's table gives them a
    cost and no condition. Each is named for the item it makes, with how many ("Fence x2").
  - **A recipe's `tab` is `make` or `place`** (`make` if it names none); `build` is phase 3's to add.
    `GameState.known_crafts()` still gives every workbench recipe he knows: the list splits them by tab.
  - **The workbench opens on "Make" every time.** A and D (or the arrows) turn the tab, round and round.
  - **Tilda's list:** her four old wares, then fibre, the hedge, the red, yellow and blue flower beds and
    the two saplings, then the seeds: sixteen lines. She buys none of them back: the plan's "no selling
    of fibre" is kept, and no selling of what is set down was asked for.
  - **Stacks:** floors 99, hedges 50, flower beds 30; lamp posts, benches and saplings 10.
  - **The sprite tool can make a frame from another by swapping colours** (`"swap"`), beside breathing
    and blinking: the dark lamp, two flower beds and the cherry sapling are made so.
  - **Older tests that counted Tilda's wares or the workbench's list were brought up to date,** each
    keeping its checks: the shop's carry sixteen wares, and the workbench's ask for the "Make" tab.
- 2026-11-19 — **The Homestead's phase 2 was approved by the user** ("Approve Phase 2"), shown the
  summary and nine pictures; nobody has played it by hand. It was approved as built, so the choices the
  phase made where the plan was silent (above, under steps 2a and 2b) stand, among them **the hand's
  reading of D16:** a moved sapling keeps its mornings and a moved tree stays a tree, and only taking a
  tree up gives back its sapling. The user did not speak to that reading apart; the coordinator had
  recommended it.
- 2026-11-19 — **CLAUDE.md's rules were brought up to date for phase 2 after that approval** (the plan's
  R10 to R14 and a block for phase 2), in the words of what was built, with the names checked against
  the code. R10's `build` tab, R9 and R15 to R17 wait for their phases.
- 2026-11-19 — **No look after step 3a.** The plan suggested one; put to the user with phase 2's summary,
  it was not answered, so phase 3 stops at its end by the user's own rule, committing after each step.
- 2026-11-19 — **Left for the user, not changed:** a mirrored sprite frame is drawn one frame's width to
  the right in this engine (phase 2's subagent measured it; the chickens, a side-on goblin, the Warden and
  the Shade facing the other way). It is older than the Homestead and outside it.
- 2026-11-19 — **The Homestead, step 3a (plans, kits, sites, the Well, the Silo, hay): what the plan
  left open.** D20, D21 and D29's hay are built as written; these are the phase's own choices.
  - **A kit is an item of type `kit`** whose stats name its building (`{"building": "well"}`); one kit to
    a building. It doesn't stack (one of each), is kept out of every chest (`Store.KEPT_OUT`), is no
    `Inventory.EQUIPPABLE_TYPES`, and is on the build bar after the hand, among the placeables in the
    pack's order. All five kits wear one picture (`kit`: planks bound, a plan rolled on top).
  - **A building is a file in `data/buildings/`** (size, door, room, what it does, its look as blocks of
    the atlas's tiles, laid by the baker's own rules). `Buildings` (`core/homestead/`, pure) reads it.
  - **One of each** is asked of the plan: refused ("You have one already.") with its kit in the pack, its
    site set down, or the building standing.
  - **A plan refused for want of something says what is short, by name** ("You are short of 40 Stone,
    10 Wood and 80 Coins."), on the "Build" tab only: the other tabs keep "You haven't all it needs."
    (13 tests read those words). On the workbench coins read "Coins" ("Coins 50 of 80"); one coin short
    is "1 Coin". A plan bought says "Bought: Well Kit. Set it down in build mode."
  - **The ghost holds a building by its door,** and one without a door by the middle of its bottom row:
    the cell under the mouse is that cell.
  - **The doorstep is asked the plan's table as every cell of the building is** ("if any cell under it or
    its doorstep fails the above"), read to the letter: a doorstep on the road, the field, another
    doorstep or tall grass is refused. A path lying under a building is allowed (D14: one lying, one
    standing): it stays under it, covered.
  - **A building's cells, and a site's, say "Nothing can stand there."** to anything set down on them, as
    the farmhouse's do.
  - **Any morning finishes a site** (a night slept, stayed up through, or collapsed in), as any morning
    grows a sapling. The hero is told at the top of the screen ("The Well stands on your farm.") with
    the sound `built`, where he is or, if the morning came on his way somewhere, where he arrives.
  - **The Well is low:** it casts no house's shadow, and it wears the village well's own picture. The can
    fills facing any of its four cells once it stands; a site is no well.
  - **The Silo takes all the hay he carries** with one right click, up to its 60; what doesn't fit stays
    in the pack, and the words say how much it holds. Nothing takes hay out of it in this phase (phase 4
    feeds from it).
  - **Hay** is a material, stacks to 50, and may go in a chest like any material; nobody buys it (the
    plan's "no selling of hay").
  - **The meadow's tall grass** is a breakable of its own, `meadow_grass`, on a seventh land marker: the
    village's tall-grass picture, cut by the sword or a bomb, one hay lying in its cell, back the next
    morning (`"returns": "daily"`, the flag `cut/homestead/x,y`). It is no debris to the farm's tools
    (it is not on the field), but nothing can be set down on a tuft that stands ("Clear this first.").
  - **The tall grass and a save from phase 2 (the brief's open point):** phase 2 left the fourteen tufts
    plain grass, so a save may have a path, a fence or a sapling on one. **A tuft doesn't grow where
    something lies or stands, or a building covers its cell:** such a tuft is taken away as the land
    loads, its cell left to what stands there; taken up again, the tuft is back on the next visit.
    Nothing is lost, and nothing set down moves.
  - **A building is drawn as the farmhouse is:** its tiles flat on the ground under everyone (the
    village's own house tiles, and five new ones and a silo at the end of the atlas, rows 28 and 29), the
    shadow `HeightShading` gives a house east and south, and a ridge strip over its roof among the
    area's scenery, as `Scenery` stands the farmhouse's. A site is dug ground pegged out with twine
    over its cells and a stack of timber in the middle of its bottom row.
  - **The save stays version 6** (D30): the section `homestead` gains `"buildings"` (`{ id: { "at":
    "x,y", "day": n, "big_day": n } }`, `big_day` only for an upgrade) and `"hay"`, each written only
    when there is something in it and read with a default. A building the game doesn't know is left out.
- 2026-11-19 — **The Homestead, step 3b (the rooms, the shed's furnishings, the upgrades): what the plan
  left open.** D20, D22 and D23 are built as written; these are the phase's own choices.
  - **The Coop and the Shed are 4 by 3 with their door in the middle of the bottom row (column 2); the
    Barn is 6 by 4 with its door at column 3.** Their looks: the Coop thatched like the farmhouse, the
    Shed slate-roofed with a chimney (it has a furnace), the Barn a red-tiled roof over two rows of red
    planks with a loft door above its door. **The Big Coop** wears clay tiles in place of thatch and
    **the Big Barn** slate in place of tiles: the same size and place, so the bigger form shows.
  - **Each room is an 11 by 9 area** (`coop`, `barn`, `shed`) baked like every house's inside, named
    "Your coop", "Your barn", "Your shed", playing the farm's tune. Its doormat leads to the homestead's
    entry `<id>_door`, which the area puts on the building's doorstep (facing south) each time it loads
    and whenever the building changes, so the door leads the right way wherever the building stands.
    The rooms stand empty of animals: perches and nest boxes, troughs and barrels, shelves.
  - **A building's door is an `AreaExit` on its door's cell,** made by the area: the building fills all
    its cells but that one, which the hero walks into from the doorstep. A site has no door.
  - **The shed's furnishings are three recipes on the "Build" tab (after the seven plans), known once
    the shed stands,** so the farmhouse's "Make" list is as it was: Shed
    Furnace (20 stone, 5 copper ore), Shed Chest and Second Shed Chest (10 wood and a copper bar each),
    the farmhouse's own costs. Their flags are `shed/furnace`, `shed/chest_a`, `shed/chest_b`; their
    places in the shed are (5, 2), (2, 2) and (8, 2). The crafting rules name the shed's room and its
    three furnishings (`"rooms"`).
  - **The furnaces and chests are kept by key:** `GameState.furnace()` and `store()` are the
    farmhouse's, as before; `furnace(&"shed")`, `store(&"shed_a")` and `store(&"shed_b")` the shed's,
    each with one load or 24 stacks of its own. The furnace's conversation carries its key in its
    effects (`"furnace": "shed"`), and the farmhouse's carries none, as before. They are saved in the
    section `homestead` (`"furnaces"`, `"chests"`), written only when one holds something; the
    farmhouse's stay in `home`.
  - **An upgrade is a recipe of the "Build" tab that makes `{"upgrade": id}`,** known once that building
    stands (`"unlock": {"built": id}`), bought with its materials and coins, and finished the next
    morning ("The Big Coop is finished."). One upgrade a building. Its room is the room it had.
- 2026-11-19 — **The Homestead, step 3c (moving and pulling down): what the plan left open.** D24 is
  built as written; these are the phase's own choices.
  - **The hand lifts a building from any of its cells,** and the ghost then holds it where it stands (by
    its door, or the middle of its bottom row); a click where it fits moves it at once, for nothing, as
    it is. Its own cells and its own doorstep are no hindrance to itself, so it can be moved a cell.
    What is in it goes with it because nothing of it is kept by place: the silo's hay, the shed's
    chests and furnace (by key), its upgrade, its door and the entry before it.
  - **A site can be moved like a building** (it stays a site, with the day it was set down), **and a
    right click on a site takes it up and gives its kit back whole,** if there is room for it: nothing
    was built, so nothing is lost. A right click on a standing building is what pulls one down.
  - **"Asks first" is a second right click:** the first says "Pull down the Coop? Right click again.
    Back: 15 Wood, 10 Stone and 7 Fibre." and washes the building red; moving the ghost off it, choosing
    on the bar or leaving lets the question go. No dialogue box is opened over build mode.
  - **"Only an empty building can go" is asked before the question,** with the reason: "The Silo still
    holds hay.", "There are things in the Shed's chests.", "The Shed's furnace holds a load." (each
    followed by "Only an empty building can be pulled down."). Animals are phase 4's to add.
  - **Nothing takes hay out of the silo in this phase,** so a silo with hay in it can't be pulled down
    until phase 4's animals eat it. Left so on purpose (the plan has no way out for hay); the user may
    want one. *(For the coordinator to put to the user.)*
  - **Half of each material is counted over the plan and, for a big building, its upgrade together,**
    then halved and rounded down (the Big Coop: 50 wood gives 25). Coins never come back. It is given:
    what the pack can't take lies at his feet as a `LeftItem`, as a reward's does.
  - **A pulled-down shed's furnishings stay with the room** (their flags are kept): a shed built again
    has its chests and furnace, empty. Nothing is lost, and no refund is given for them.
  - **A building pulled down can be bought again:** one of each is one that stands, or is a site or kit.

## 2026-11-19 — Two roofs and the shed's furniture (the user's review of the Homestead's phase 3)
- **The Coop wears wooden shingles, silver-brown with the weather, and the Big Barn green boards
  with standing seams:** two new roof styles (`roof_shingle`, `roof_green`) beside the clay, slate
  and thatch, each with its tiles at the end of the atlas and its own ridge strip. Chosen to be told
  apart by colour and by pattern from the farmhouse's thatch, the Shed's slate and the red tiles of
  the small Barn and the Big Coop. For show only.
- **The Shed's two bookshelves became a rack of tools and sacks on a crate,** two new furniture
  tiles as solid and as tall as the shelves (height 2), so nothing changed but the pictures.

## 2026-11-19 — The user's review of the Homestead's phase 3
- **A silo with hay in it can't be pulled down** (the user: "Keep as built"). Nothing takes hay out of
  the silo until phase 4's animals eat it; pulling it down does not give the hay back.
- **The Coop's room keeps its shelves** (as perches and nesting boxes) for now: the user named only
  the shed's bookshelves.

## 2026-11-19 — The Homestead, phase 4: animals
- 2026-11-19 — **The Homestead, step 4a (the rules): what the plan left open.** D25 to D28 and D30 are
  built as written; the table's prices, products, paces and grass are in data. These are the step's
  own choices.
  - **A kind of animal is a file in `data/animals/`** (`docs/data/animal.schema.json`): `lives_in`,
    `gives`, `every`, `grazes`, `sound`. `Herd` (`core/homestead/`, pure) reads it and does a morning
    and a petting. Its price is not in it: a price is the shop's, as every price is, so Oda's stall is
    `data/shops/oda.json` with wares `{ "animal": "chicken", "price": 60 }` (R15).
  - **A morning goes in steps of half a morning:** fed and petted the day before, two halves nearer;
    fed only, one; unfed, none. A product is ready when the halves reach twice its `every`, so a hen
    fed and never petted lays every second morning, a cow every fourth, a sheep every sixth. A product
    waiting stops the next: nothing is gained while one waits, and nothing is stored up.
  - **"Unhappy" is the morning's `hungry`:** an animal that went unfed this morning is hungry for the
    day and is shown so; the next morning that feeds it ends it. Nothing else follows from it (D27).
  - **The herd is fed in the order it was bought.** Each animal, in turn, eats its `grazes` cells from
    its building's pasture if that much grass is left, else one hay from the silo, else nothing. Two
    buildings whose doors open on one fenced ground share its grass.
  - **A pasture is the ground reached from the building's doorstep, cell to cell, through what can be
    crossed** (`Pasture`, pure). Anything standing stops it (a fence, a gate, a hedge, a lamp post, a
    bench, a sapling), as do buildings and sites, debris not cleared, and what was solid on the map (the
    woods, the trees, the pond, the farmhouse). The meadow's tall grass is grass: it is cut and comes
    back, and grazing it doesn't stop it growing. Reaching the road, the path to the farmhouse, a way
    out or the map's edge, it is not fenced. A cell of the field, or one with a path, floor or flower
    bed lying on it, is crossed and not grazed.
  - **The land as it was is read from its scene once a run** (`LandSurvey`, a `LandMap`), so a morning
    knows each pasture while the hero is asleep in the farmhouse, far from the homestead's area: what
    he has cleared, set down and built is laid over it from `GameState.homestead()`.
  - **An animal is bought only for a building that stands** (a site is no coop yet), with room: four,
    or eight once the upgrade is finished; sheep and cows count together in the barn. The words: "A
    chicken needs a Coop on your farm.", "Your Coop has no room for another.", and the shop's "You
    haven't the coins for that." Bought, it is in its building at once ("Bought: a chicken. It is in
    your Coop.").
  - **No animal is ever taken away:** nothing dies, runs off or is sold, so an animal's place in the herd
    is its name in the code.
  - **A building with animals can't be pulled down** ("The Coop still has animals in it. Only an empty
    building can be pulled down."). Moved, its animals go with it: an animal lives in its kind's
    building, wherever that stands.
  - **Oda's stall is the village's market stall again,** the same six tiles, at (16..18, 30..31) beside
    her: no new pictures. Her list has no "Sell" of its own: the second tab says "You carry nothing she
    buys."
  - **The products are items from this step** (the egg and the milk food, 6 and 18 energy; wool a
    material; each stacks to 30), since the kinds name them; their prices, the dishes and the cloth are
    step 4c's.
  - **The save is still version 6:** `homestead` gains `"animals"`, written only when there is one, each
    `{ "kind", "petted", "progress", "ready", "hungry" }`. A kind the game no longer has is left out.
    The fixture `tests/fixtures/saves/v6_buildings_before_animals.json` was written by the game at the
    end of phase 3 (`21199f6`).
- 2026-11-19 — **The Homestead, step 4b (in the world): what the plan left open.** D26 and D28 are built as
  written.
  - **An animal is a node of its own (`Animal`), made by `PlacedAnimals`,** a node that the homestead
    and the rooms of the coop and the barn have. On the land it shows, by day, the animals of each
    building that has a pasture; in a room, the animals living there that are not out (all of them by
    night). The hours are the villagers' (`Hours.villagers_out`, 06:00 to 20:00), checked on every
    `time_changed`, so at 20:00 they are simply in and at 06:00 out (R5).
  - **An animal walks among its own cells** (`AnimalMotion`, pure): its pasture's by day, its room's
    floor by night (open floor, not the doormat or the cell before it). The cells decide where it may
    be, not the terrain: it never fills a cell, so it blocks nobody, and a gate (which lets the hero by)
    is no cell of a pasture, so no animal walks through one.
  - **Build mode holds the animals still,** as it holds the hero and the clock, so the cell an animal
    is in stays the cell it is in while the ghost is over it ("Someone is standing there."). A path
    can still be laid under one.
  - **A right click reaches the animal in the cell he faces, or one within 12 pixels of its middle**
    (they straddle cells as they walk), the nearest first, after a person and before a door, a chest or
    a crop. The prompt says "Pet the Chicken", or "Take the Egg" when one waits. The words after it:
    "You pet the chicken.", "You pet the chicken. Taken: Egg.", or with no room "Your pack has no room
    for the Egg: it waits."
  - **What an animal has ready shows over its head** in a little bubble with the product's icon; an
    animal that went hungry this morning shows a bubble with three dots. Nothing else changes in its
    looks.
  - **The hen of the farm is the village's chicken** (critters.png); the sheep and the cow are a new
    sheet, `animals.png` (24 by 20), from `tools/art/make_sprites.gd`: standing, walking, grazing, and
    blinking. Each is mirrored in place when it faces right (as `PlacedArt` does).
  - **Sounds:** `cluck`, `bleat` and `low`, made in code; each kind's data names its own.
  - **`tools/playtest.gd -- animals`:** the Coop and the Barn west of the farmhouse, each with a fenced
    pasture and a gate, the Silo east with hay, four hens, two sheep and two cows. A scenario may name
    `pens`, `animals`, `ready` and `hay`.
- 2026-11-19 — **The Homestead, step 4c (into the rest): what the plan left open.** The products' prices,
  the three dishes and cloth are the plan's table as written, and Farming's point for a product taken is
  D30's.
  - **The three dishes are cooking recipes known from the start** (`data/recipes/`, no `taught`): the
    hearth lists ten dishes now. Their names in the list follow the old rule of an item's own name
    ("Omelette (2 Egg, 1 Mushrooms)", as "Carrot Cake (2 Carrot, 1 Wheat)" was).
  - **Cloth and the Wool Blanket are on the workbench's "Make" tab,** after the lamp: cloth known once
    wool is found, the blanket once cloth is found, as every recipe there waits on what it needs.
  - **The Wool Blanket is a furnishing of the farmhouse** (`home/blanket`), a `Furnishing` node that lies
    over the bed's own cell (1, 3), not solid (the bed fills the cell), with no prompt: the bed is still
    the bed. One, like every furnishing. Nothing in the room moved.
  - **Cloth stacks to 30, as wool does;** the dishes to 10, as every dish.
  - **"Farming gains a point for each product taken"** is the deed `tend` (1 point), counted when an
    egg, a fleece or a pail goes into the pack; petting with nothing to take, or with no room, is none.
  - **Tilda's four new lines are her `buys`,** after the bars; the egg and the milk are the first food on
    that list (what she buys was all material until now).
- 2026-11-19 — **The Homestead, step 5a (two favours): what the plan left open.** The favours, their wants
  and their rewards are the plan's as written; Tilda teaches the carrot cake at two marks (she did since
  P4d), so no recipe was added.
  - **"A Coop standing" is the flag `built/<id>`,** as R17 names it, kept by GameState from
    `is_built()` (set the morning a site stands, erased when the building is pulled down, put right as a
    save is read). A flag, not a new condition type: the quest and the conversation stay data. A coop
    pulled down before Oda is told undoes the first objective; once told, the quest is done for good.
  - **Oda's coop comes after his seed wheat,** as Tilda's favour comes after her lesson: his openings are
    the present (four marks), the wheat (two), the coop (three), the first that is met. Put off, the wheat
    is asked again at the next talk, and the coop waits behind it.
  - **A coop that stands before he is asked counts:** the first objective is done as he takes the
    favour, and he can tell Oda at once.
  - **Their words:** Tilda's ask names hens of his own and Oda's stall; Oda's reminder names the Build
    tab and that a site stands the next morning.
- 2026-11-19 — **The Homestead, step 5b (ten days played): how the script plays the farm.** The plan
  names what it is taught; how it plays was left open.
  - **Days 1 to 3 are the old script's** (the plot's corner, the shuttle, the quarry, the furnace);
    **days 4, 6, 8 and 10 are farm days** (the animals, the harvest, the field cleared, the next
    building's makings gathered, Tilda's, Oda's, the building made and set down, the plot sown);
    **days 5, 7 and 9 are quarry days** (day 9 with the Lantern and the Iron Pickaxe handed over if
    missing, as day 7 had them before).
  - **The buildings it wants, in order: the Well, the Coop, the Silo.** Their sites are fixed: the Well
    at (20, 17) beside the field (a standing Well fills the can), the Coop at (17, 2) against the north
    woods, the Silo at (34, 11). **The pen** before the Coop's door is six fences and a gate at fixed
    cells; the overgrowth on either side closes the rest, so the script never clears it.
  - **Seed first:** the turnips are what pay; ore and bars beyond what he keeps are sold toward a
    building once the coins are all it still lacks. It keeps a copper bar back for the Well (no
    sprinkler or tool takes it).
  - **It sets things down as a player does:** B, the wheel on the build bar, the movement keys a cell at
    a time for the ghost, and the sword's key to set down; the workbench's tabs are turned with D.
  - **`farm`** is a trial of the farm alone (five days, the makings handed over: SETUP), for the
    animals the ten days don't reach.

## 2026-11-19 — The Homestead's tuning (phase 5, step 5c)
On the balance report (`docs/progress/homestead-balance-report.md`) the user chose: the Coop costs 150
coins (was 250), so a player who saves a little can keep hens in the first ten days; wood stacks to 50
(was 30), as stone and fibre do, so one stack covers the Coop or the Barn and a pen; the Well keeps its
copper bar, so the first building stays tied to the quarry.

## 2026-11-19 — Tool polish: the plan approved
The user approved `docs/progress/tool-polish-plan.md` as written ("Approve as written"): all thirteen
decisions as recommended. D1 the hero's four work poses (raise, strike, pour, reach); D2 the tool drawn
in his hands, the floating icon retired; D3 the blow's effects and sound at the blow; D4 the cell's new
look at the blow too; D5 the stroke bursts, **a bend of "A still world" the user has allowed:** each
tied to a stroke or a touch, half a second or less, falling to the ground or fading where it is; D6
rocks, logs and stumps flash and shake on a blow, with chips in the rock's colours and splinters from
wood; D7 a crop or a product held up, a reach for the Silo; D8 a heart over a petted animal (the one
effect that rises); D9 mirrored frames drawn in their own place; D10 a site's twine round its outside;
D11 the Coop's, the Barn's and the Shed's windows lit at night; D12 film shots in `tools/capture.gd`;
D13 the bow, the furnace, build mode, the plain pickaxe at a boulder and new sounds left out. Built in
the plan's four steps, each stopping for the user's review.
- 2026-11-19 — **Tool polish, step 1: what building it decided.** The work poses are made from the
  hero's own parts (so his hands are where a swing's are, and the held tools take hold there);
  facing up, the blow, the can and the sprinkler are hidden by him; the sprinkler leaves his hands
  at the blow; a seed is sown by an empty hand (the seeds are step 2's). See
  `docs/progress/tool-polish-plan.md`, "Step 1 — built".
- 2026-11-19 — **Tool polish, step 2 (the blow): what building it decided.** The motor emits
  `struck` at a stroke's blow (or as it ends early), and the area shows the stroke's sound, bursts and
  new look then; a rock is struck at the press and shown at the blow, with what it leaves hidden
  until then; logs and stumps throw splinters (data) and shudder and flash like rocks; the flash is
  the white picture at a little over half strength. See `docs/progress/tool-polish-plan.md`,
  "Step 2 — built".

## 2026-11-19 — Art as PNG: the plan approved
The user approved `docs/progress/png-art-plan.md` as written ("Approve as written"): A1 the PNGs stay
where the game loads them, `art/` holds the sheet list, palettes, how-to and `.aseprite` files; A2 the
six painting tools move to `tools/retired/` under `.gdignore`; A3 `PixelGrade` keeps `INK` and `warm()`,
`apply()` retires; A4 the white flash rows stay in the PNGs; A5 a 256-colour master palette, one per
sheet and the villager markers; A6 `art/sheets.json` drives the art tests; A7 the proof is byte-equal
PNGs and every shot and film compared against two "before" runs; A8 the tool polish's steps 3 and 4
are built first, then the switch.
- 2026-11-19 — **Tool polish, step 3 (work by hand): what building it decided.** A reach of 0.15 s,
  then a hold-up of 0.6 s for a crop or a product; nothing held up and no heart when the pack has no
  room; the heart is a child of the animal, drawn in code; chaff only when hay goes in. See
  `docs/progress/tool-polish-plan.md`, "Step 3 — built".

## 2026-11-19 — Art is PNG (the user's request)
Every art asset was baked one last time by its tool (each PNG byte for byte the one in the repo) and
the PNGs became the source, edited in Aseprite or replaced with art the user brings (AI-made art
allowed, each recorded in `docs/ASSETS.md`). The six painting tools are retired to `tools/retired/`
(ignored by Godot; kept as a record), with the part of `PixelGrade` that graded a picture as it was
baked; `PixelGrade` keeps `INK`, `warm()` and `same()` for what is drawn in code. The PNGs stay where
the game loads them; `art/` holds the sheet list (`sheets.json`, which `tests/art/` checks every PNG
and every script's frame names against), the palettes, the how-to and `.aseprite` files. Sound and
fonts are still made in code. Supersedes "art is made in code" and every "edit the tool, never the
PNG". What building it decided:
- **The tests that checked how a tool painted retire with it:** the hero's frames being put together
  from the same parts, a villager's breath being its frame a pixel lower, the copper tools being the
  plain ones with another head, the title's dithering, `PixelGrade.apply()`'s outlines, "no old ink in
  the baked art". What the game needs of a picture (size, frames, order, flash row, feet, markers,
  padding, import settings) is tested from `art/sheets.json`.
- **Pivots are listed, not tested,** except the feet of the hero and the villagers (on the last row)
  and the trees' trunks (at their foot): where a picture is drawn is in each script.
- **New PNGs import as the old ones do** by `importer_defaults` in `project.godot` (lossless, no
  mipmaps, no 3D detection); the existing `.import` files already match and were not edited.
- **The master palette is the 256 most-used colours** of all the art (near-twins within two steps
  merged), named by family and by the sheet that uses each most; every sheet has its own exact palette.
- 2026-11-19 — **Tool polish, step 4: what building it decided.** The mirrored frame is fixed in
  `SpriteSheet` itself (one place), measured in a window before and after; `PlacedArt` and `Animal`, which
  mirror themselves, are left as they are. A site's string is drawn in code once round its outside (any
  size of site), and the tiles lost theirs by an edit of the atlas PNG (the art is PNG now). Which
  buildings light their windows is data (`lit_at_night`), and the barn's loft counts as a window.
- 2026-11-20 — **New art, step 1: how a large sheet is fitted.** Pieces drawn larger than the game's
  sizes are shrunk by averaging, their colours snapped to the piece's own, and their edge pixels given
  the darkest colour beneath (the outline survives); pieces already at the game's scale (grass,
  flowers) are taken whole. The decoration tuft stays smaller than the grass that can be cut, so the
  two are told apart. The trees keep the old soft shadow, since the new sheet has none.
- 2026-11-20 — **New art, step 2: front-on tiles from a sheet drawn at an angle.** Nothing is cut from
  the houses sheet; its palette and its materials' shapes are drawn into the tiles by a script: roof
  surfaces as new repeating patterns, everything else recoloured by rank (darkest old colour to darkest
  new), so every tile keeps its place, its shape and its window glass.
- 2026-11-20 — **New art, step 3: the hero redrawn from his own frames.** The new look is put on the
  old frames (colours by part and rank, the hair's spikes and fringe, the scarf), not drawn anew, so no
  pose, foot or hand moves and the held tools still fit. Bare arms are left for drawing by hand.
- 2026-11-20 — **New art, step 4: the UI.** The boxes take the sheet's wooden frame and gold corners
  but keep a dark inside (dark wood), so no text changes colour; the frame is a nine-piece PNG drawn a
  pixel outside each box, over the old Border, so no scene changed. Hearts, bars and slots keep their
  sizes and take the sheet's colours. The clock's dial stands beside the corner box (not in it, so the
  box keeps its tested sizes); its hand puts noon in the sun, midnight in the night, dawn at the
  bottom and dusk at the top.
- 2026-11-20 — **The trees of a wood come in groves.** At the user's word ("not so random"), the
  baker picks broadleaf, pine or oak for a grove of 6 by 6 cells, not for each cell; the shares are
  as they were (half broadleaf, a third pine, a sixth oak). Only which tree changes: where trees stand
  and the closed canopy are the same.
- 2026-11-23 — **Harder dungeons, step 1: tougher monsters and bosses** (the user approved
  `docs/progress/dungeon-difficulty-plan.md` as written). Dungeon monsters are made tougher by a rules
  file read like the night's (`DungeonRules`), not by editing `data/enemies/`, so the fields stay as they
  were. Each place has its own numbers: the cellar, cistern and keep half as much health again, the crypt
  twice and a whole heart a touch, the quarry's floors 4 to 9 as the keep (a whole heart from floor 7,
  which today touches no one: only Bogwisps are there, and they are left as they are). Damage is
  rounded up, so a factor of 1 leaves a half-heart touch alone. The bosses' numbers are in their own
  files. The Shade's braziers burn 10 s with the torch's own `burn_time`; one that goes out ends the
  binding early (the brain's rule as it was), so lighting them quickly earns the whole binding.
- 2026-11-23 — **Harder dungeons, step 2: the new puzzle pieces, as small as they could be.** A
  crystal that turns back is the old crystal with a `hold_time` (as a torch has a `burn_time`), and it
  starts each visit red, as a torch that burns out starts unlit; it ends with the snuff's sound, the
  timers' "time is up". With `toggles` as well, a hit always makes it blue (a timed one is never turned
  off by hand). Plates in an order are the old plates with an `order`, a set being those sharing a
  flag; the order is told in words, so no plate needs a mark drawn. A plate stays down while counted,
  so the player sees how far he has got; a wrong step raises them all, and stepping onto plate 1 is
  always a start. An unsolved set starts over when he leaves the room, like the blocks. A shutter
  that opens when off never latches: its flag is off before anything is done.
- 2026-11-23 — **Harder dungeons, step 3: the keep.** The plate room's layout was chosen by a solver
  (a breadth-first search over block places, in the step's scratch folder) from random layouts of
  three plates, two blocks and two pillars: the one taking the most pushes (20) of those where some
  first pushes already lose the puzzle. Its plates don't latch and its blocks have no `block_id`, so
  leaving the room is the way to start over, as before. The twin crystals' third sits on a new ledge
  in the room's north-west corner (a two-row ledge, so the sword can't reach it from below), and the
  low one moved to the middle of the floor, so the three are far apart. The rounds' plates are the
  big key room's four open corners, told by compass on a plaque (`sign_keep_rounds`); its bars want
  the guards beaten as well, and now stay open once lifted. The quiver keeps its 15 arrows: the
  gallery's three archers take nine, and the archers' drops and the Warden's arrows for an empty
  quiver make up the rest (a test checks the walkthrough with ten more in hand).
- 2026-11-23 — **Harder dungeons, step 4: the crypt.** The Broken Floor's second "pit row" is one
  pit, before the Reliquary's door: a whole row would let the second block (which must keep its
  `block_id`, or the way back from the Reliquary would open again whenever he left the room) sink in
  the wrong place for good and strand him. With one pit, wherever the block is pushed in it is the
  right place, and a block that jams is put back by leaving the room. An older save that opened the
  Reliquary's door before the pit was there finds it filled (`PushBlock.sunk_if_past`), so no game
  is stuck beyond it. The Tomb's red-and-blue gaps make the hero turn the crystal twice: blue for the
  Lantern, red again for the torch and the way north. Torches that now burn out (the Narthex's, the
  hall's, the Dark Path's) open bars that stay open, as before. The Ossuary's order is told by its
  torches and pillar, the room's own landmarks, so no plate needs a mark.
- 2026-11-23 — **Harder dungeons, step 5: the cellar, the cistern and the quarry.** Decision 12 said
  the cistern's plate room's plate would stop latching and be held by a block. A shutter held open
  by a block alone would shut behind the hero whenever he left the room (the block goes back), and
  the cistern's only way out is back through it; so the room has two plates that don't latch, one for
  the hero and one for a new block, and its shutter stays open once lifted, as the keep's plate room
  did before. Its first plate has a new flag (`cistern_b_plate_a`), so the old one
  (`cistern_b_plate`) marks only games that opened the old shutter, which stays open for them
  (`DungeonDoor.open_if_past`). The treasure shutter wants plate and crystal together and stays open
  once lifted. The quarry's new monsters stand on open ground away from the ladder, off every rock
  marker; the dungeon rules make floors 4 to 6's slimes tougher, and the Bogwisps keep their numbers.
- 2026-11-23 — **Harder dungeons: the review's fixes** (the user: "Fix all").
  - The Broken Floor's second block starts against the north wall, west of the pit, at (3, 23):
    from (11, 24) it could be pushed south into the trench, where it would sink for good and the
    door's pit could never be filled. Against the wall nobody stands above it, and the inscription
    closes the row east of the pit, so the one pit it can reach is the right one.
  - The three key alcoves whose bars want more now (the keep's big key, the Ossuary's key, the
    cistern's treasure) stay open for a game that took what was behind them (`open_if_past` on the
    chest's flag), so a game saved inside one is never shut in.
  - The keep's quiver holds 25 arrows (it held 15): the gallery's tougher archers take nine, and the
    timed crystals two or three a try.
  - The dungeons' rules name only real places: `DungeonRules.problems()` takes a check, and the
    registry gives it the areas' scenes, so a misspelt place is an error at boot.
  - A boss's `state_changed` is connected once (`Enemy.setup()` already connects it to the boss's
    own method), which ends the "already connected" error on every dungeon load.
  - The crypt hall's new archer stands at (26, 27), off the `shade` scenario's start; a `keep`
    scenario starts at the keep's entrance.
- 2026-11-23 — **The review of the whole codebase: what was put right** (the user: "Fix all of
  them").
  - **What lies on the ground is kept** when he leaves the area or the game saves: every ItemDrop
    still lying (a rock's ore, what debris or a monster left) becomes a LeftItem in its cell, the
    flags `left/<area>/<x>,<y>/<item>` that rewards a full pack couldn't take already use. So it is
    picked up with a right click from then on, as a LeftItem is; walking over it is for the visit
    it fell in. Hearts dropped are not kept (they heal on the spot).
  - **"New game" over a saved game asks first** (Back is where the cursor starts), since the new
    game saves over the old one; with nothing saved it starts at once, as before.
  - **Conditions read `GameState.condition_state()`** (the day, flags and their days, quests, the
    pack and friends), not a copy of the whole save; a stand-in state without it still gives its
    to_dict().
  - **Loading reads every section defensively**: one of the wrong shape is taken as empty; the pack
    keeps only stacks of things the game has, of 1 or more, no bigger than a stack holds, two of
    one thing put together; the silo's hay is capped at what a building holds (60).
  - **The quarry's seed is the game's own formula** (FNV-1a's step over the save's number, the
    day and the floor), not the engine's hash(): a save made before this rolls today's floors
    anew once.
  - **The clock never goes back** past where it stands; **push blocks going back let go of their
    cells first**, so two on each other's starts both go home; **an animal left outside a pasture
    that something set down has cut** is put back on its ground.
- 2026-11-25 — **The sword reaches further** (the user, after playing: "increase the range of the
  sword"; no amount given).
  - **28 px from his feet, was 20** (`CombatRules.SWORD_REACH`, one constant: the reach is
    geometry the motor and the HitBox share, not a weapon's stat, so it stays in code beside the
    arc's width). With a target's radius of 6 that is 34 px: the cell two straight ahead is now
    taken in (a weed, a pot, a monster), the cell two ahead and one aside is not. Chosen as half a
    cell more: a cell more (36) would take in three cells two ahead and cut six weeds a swing.
    The arc's width (120°), the swing's timing, damage, knockback, cooldown and energy cost are
    unchanged.
  - **A blow stops at a wall, a closed door and higher ground** (`TerrainQuery.stops_blow`,
    `CombatRules.clear_between`). Until now nothing checked: at 20 px it hardly mattered, at 28 a
    swing would reach a monster or a weed behind a one-cell wall. Higher ground counts as a wall
    because three timed crystals on raised platforms (the keep's Armoury crystal and its west twin,
    the cistern's combined switch) were placed one cell in from the edge so only the bow reaches
    them from the floor; at 28 px the sword would have reached them from two cells off. Lower
    ground doesn't stop a blow (a blow down from a ledge), nor do stairs, pits or what stands in a
    cell (the weeds before the weeds). A line that only grazes a wall's corner is let by (3 px), so
    nothing the old reach hit is lost: a survey of every area's crystals, pots, grass, branches,
    stumps and the farm's debris found no cell that hit before and doesn't now.
  - **What you see follows it:** the drawn blade is 0.65 of the reach (13 px before, 18 now), and a
    faint sweep at the reach round his feet shows the ground the swing covers.
  - **Balance, reported and left as it is:** a swing into a crowd of weeds cuts four where it cut
    three (the next cell, its two aslant, and the one two straight ahead); crystals on the floor
    (among them the timed ones of the keep's twin and armoury puzzles) can be struck from two
    cells off, a step sooner; every monster and boss can be struck 8 px further off, so a
    hopper or a bat's dash is met earlier and the Warden and the Shade (radius 12) from 40 px.
    `tools/play_days.gd` swings when a monster is within the reach and a pixel.
  - **The user kept 28** (2026-11-25, shown the summary and the films: "Keep 28"). Not played by
    hand yet.
- 2026-11-25 — **Warmer colours and busier ground** (`docs/progress/warm-ground-plan.md`). The user
  asked for the graphics "1 to 1 to Stardew Valley"; copying another game was declined, and of the
  qualities offered in its place the user chose warmer colours and busier ground, in Hearthvale's
  own colours and tiles. **The user approved the plan as written** ("Approve as recommended"),
  with the recommended answer to each of its eight questions: as warm as the samples; a faint gold
  daylight (1.0 0.98 0.93) in place of white; the water a little towards teal; the dungeons and the
  quarry warmer and still dim; ground details outdoors, in the quarry and in the dungeons, none in
  houses; about one grass cell in four, tuned in the playtest; the details drawn by script (a
  PixelLab sheet of the user's may replace them); and four steps, colours, tiles, details,
  playtest, with a stop after each. The crypt's dark (`AreaLighting.DARK`) and the title's sky
  (`TitlePicture.SKY_TOP`, which changes only with `backdrop.png`) are kept as they are.
- 2026-11-25 — **Where ground details may go** (warm-ground plan, step 3). The plan's §3.3 kept a
  cell bare if any of its four neighbours held something; the step's "done when" asks only for no
  detail on a held cell or beside other ground. Measured on the maps, the stricter rule left a
  quarter of the village's open grass (267 cells of 983) and none round any tuft or flower, much
  sparser than the samples the user approved. **Chosen, as the samples were made:** a cell is bare
  if it holds something, if the cell below it holds something (what stands there may rise over
  it), or if any of its four neighbours looks different; **a solid twin under a prop looks like
  its ground** (`GroundDetails.look_of`: the solid grass, marsh and quarry earth are the same
  picture, step 2's test holds it), so a prop's neighbours aren't counted as an edge. The prop's
  own cell is held by its decor tile. With this, 427 of the village's grass cells are open and
  about one in four of them has a detail (113), with `"chance": 0.2` and drifts (0.3 of the
  squares, 0.4 in them). The plot is held whole: crops and soil are drawn over a bare bed.
  Something lying to be picked up, and the build ghost's cells, hide the detail under them for as
  long as they are there, without changing the placement.
- 2026-11-25 — **A cosy farm look from an asset pack: the pack, and phase A** (the farm-look plan,
  `docs/progress/farm-look-plan.md`). **The user chose Ninja Adventure** (Pixel-Boy and AAA, CC0)
  of the three packs shortlisted, because this repository is public and the other two forbid
  redistribution; F2 (a private repository) and F10 (a word to the artist) fall away. Copying
  another game's art stays ruled out. **Taken as recommended, the user not having spoken to them,
  and open at the phase A review:** F6 (the ground-detail rule kept, its sheet painted again from
  the pack) and F7 (the pack's own edges drawn where the code drew its fringe, banks and cliff
  faces). **Chosen while building phase A, each the simplest that keeps to "art only":**
  - The grass's two greens are the pack's two grasses: its green in the meadow, its yellow-green
    on the second rise, a blend on the first. The pack's grass is flat, so the grass tiles are
    flat and the texture is the ground details'; the test that asked every ground tile for grain
    now asks the grass and the marsh to be one flat colour.
  - The tree pictures grew to 48x48 (from 32x40) so the pack's large trees fit unshrunk, as the
    plan's section 5 foresaw. A tree still fills only its own cell.
  - The fringe, the bank and the cliff faces are pictures of a new sheet
    (`world/tiles/ground_edges.png`, `EdgeAtlas`). Grass that touches a path cell only at its
    corner, and land that touches water only at a corner, get the pack's corner piece: the code
    drew nothing there before. For show only.
  - The water's bank is the pack's earth and foam without the strip of grass the pack draws
    outside it: the land beside water is not always grass here.
  - The marsh keeps a green ground (the pack's flat grass in its darker green), not the pack's
    brown swamp mud, whose purple water this game's one water tile can't be.
  - The pack is kept untouched in `art/packs/ninja-adventure/`. Unpacked it is 109.9 MB, over
    the 100 MB the user set, 100.1 MB of it audio this game never uses, so it was left out of
    phase A's commit and the user was asked. **The user: "Yes, without audio"** (2026-11-25). It
    is committed without its `Audio` folder (2,046 files, 9.9 MB), which `.gitignore` leaves out;
    `art/packs/** -text` in `.gitattributes` keeps git from converting line endings in a pack,
    so what is committed is byte for byte what was downloaded.
- 2026-11-26 — **The farm look, phase B: buildings, interiors and props from Ninja Adventure**
  (`docs/progress/farm-look-plan.md`, section 12). **F9 taken as recommended, the user not having
  spoken to it, and open at the phase B review:** what is drawn in code (chests, dungeon doors,
  signposts, pickups, plates, push blocks) stays as drawn and is listed as a gap; no colour in
  code was changed, as no seam needed it. **Chosen while building it, each the simplest that
  keeps to "art only":**
  - Houses stay built from repeating tiles. Each of the pack's roofs is cut into a left gable, a
    middle and a right gable, its 32 rows made 40 by laying plain rows twice: the first eight are
    the ridge strip, the rest the top row, the eave and the middle. No map or building's data
    names a whole picture.
  - The slate roof and the big barn's green boards are the pack's clay and board roofs in its own
    teals and greens: the pack has neither.
  - The wall reliefs come from the pack's interior walls: plum stone for the dungeons, timber for
    the houses' rooms, moss green for the ruin. Their faces are the pack's rows laid again to the
    relief's 24 and 16; their tops one flat tone, as the pack draws them.
  - The lattice window lies where `WindowGlow`'s rectangles light it: neither moved.
  - The ore rocks are one pack rock with its spots recoloured for each ore.
  - The sprinkler and the build bar's hand have nothing in the pack and stay as they were.
- 2026-11-26 — **The farm look, phase C: crops, soil, item icons and the boxes' frame from Ninja
  Adventure** (`docs/progress/farm-look-plan.md`, section 13). **F8 decided by the user**, shown
  the same seven screens in each look side by side: **"Dark wood, light text"**. The boxes keep
  today's dark inside and light writing, in the pack's wood frame; the font tool's theme and the
  menus' text colours are unchanged. **Chosen while building it, each the simplest that keeps to
  "art only":**
  - The pack has no crops. A crop's pictures are the pack's plants and roots: its seed, its
    seedling (browned when withered), a plant of its nature sheet growing and the crop's root or
    fruit ripe; wheat is the same tuft green and gold, the pumpkin a green ball and an orange
    one. None of them is a plant the field's overgrowth already uses.
  - The soil is the pack's dirt: bare plain or with a twig (its pebble looked like a stone to
    pick up), tilled and watered the same dirt one and three steps darker in the pack's own browns.
    The plot's rim in code (`FarmPlot.RIM`) is the darker of them.
  - Items are picked by meaning, centred in the cell, never shrunk. Where the pack's piece is
    named for something else but reads as this game's thing it is used (its "honey" a custard,
    its "fortune cookie" an omelette, its "crate of dynamite" a cake, its "crate" a pie dish, its
    "sushi" a bread roll). The copper and iron tools are its tools with their heads in its bars'
    colours; the ores are its rock in each ore's colour, so an ore lying where a rock was is not
    the rock again.
  - The frame is the pack's wood panel cut into corners of 5 and edges 5 deep and 6 long
    (`UiParts`; the sheet's size unchanged); a box drawn smaller than two corners has none. The
    hearts, the energy bar, the item bar's slots and the boxes' rule stay drawn in code (F9) in
    the pack's colours.
  - Kept as they were, the pack having nothing like them: the shuttle, the cattail root, the wisp
    ember and the sprinkler's icons, and the clock's dial.
- 2026-11-26 — **The farm look, phase D: villagers, animals and monsters from Ninja Adventure**
  (`docs/progress/farm-look-plan.md`, section 14). **Decided by the user**, shown the pictures of
  each choice: **F3 "Short, the pack's"** (the villagers are the pack's one-cell people, and the
  hero will be in phase E), **F5 "Eight faces"** (each villager a pack figure of their own, not
  one figure recoloured), **F4 "Replace both"** (the PixelLab slime and bat give way to the
  pack's). **Chosen while building it, each the simplest that keeps to "art only":**
  - A villager names their figure (`Villager.figure`, set in their scene; `Villager.FIGURES`);
    the robe and hair colours, the marker palette, the markers' test and
    `SpriteSheet.recoloured()` are gone with the recolouring. The figure stands at the foot of
    the 16x32 frame: the frame, the pivot, the feet and the cell they fill are as before.
    Breathing is the head a row lower, blinking the eyes shut, both cut from the figure.
  - Who is whom: Master (Bram), Woman (Tilda), Princess (Wenna), Villager4 (Pip), Monk (Rolf),
    Villager3 (Oda), EggGirl (Edda), OldMan3 (Henrik), picked by eye for age, hair and trade.
  - Monsters keep their frames, sizes and pivots, each within a pixel or two of today's: the
    pack's green slime and blue bat, its spirit for the Bogwisp (the flare its rim burnt white),
    its green goblin-like character for the archer with the pack's bow laid before it while it
    draws. The pack's shadows drawn on the ground are taken off: the game draws its own.
    `Enemy.WISP_COLOR` is the spirit's pale blue (`b8dce5`), was teal.
  - The hen and the cow are the pack's, turned to face left. The pack draws two frames of each:
    the hen walks and pecks with its second; the cow grazes with its head lifted out and laid
    three rows lower, and both blink with their eyes shut.
  - **Kept as they were, the pack having nothing that fits:** the sheep (none in the pack), the
    butterflies (the pack's are monsters as big as a slime), and the Iron Warden and the Crypt
    Shade (the pack's bosses are 40 to 70 pixels wide, their frames 32: the nearest, its Giant
    Spirit, is a smiling flame some 8 pixels wider and taller than where the Shade can be hit).
- 2026-11-26 — **The farm look, phase E: the hero and the tools in his hands from Ninja Adventure**
  (`docs/progress/farm-look-plan.md`, section 15). **Decided by the user**, shown four looks side
  by side: **F11 "Blue, brown hood"** (the pack's one fully animated character, recoloured in the
  pack's own colours: its olive hood a light brown, its greens two blues; not as drawn in green,
  not brown all over, and not one of its plain people, who have a walk, one swing frame, an item
  pose and a fallen pose and nothing else). F3 ("Short, the pack's") holds for him. **Chosen while
  building it, each the simplest that keeps to "art only":**
  - **The frame is the pack's own, 32x32,** with his feet at (16, 24) (`PlayerAnimator.FRAME_SIZE`
    and the new `PlayerAnimator.FEET`; `art/sheets.json`'s pivot). The pack draws its swings,
    its lunges, its pick-up and its fall up to 19 wide and up to three rows below the feet; a
    16-wide frame with the soles on its last row would cut them. Only the slicing changed: he
    stands, collides and is hit where he always was. The reflection in water is laid from his
    soles (`Reflections`), the item he holds up rests on his hold pose (`HOLD_OFFSET` -31, was
    -47), and the sword is drawn from the short hero's belt (`Sword.HAND` (0, -6), was -11); its
    reach is `CombatRules.SWORD_REACH` from his feet, as before.
  - **Each pose from the pack's own frame:** idle and breathe its idle's first and last frames;
    the walk its four laid on the game's six (a step twice, passing with the weight down, the
    other step twice, passing); the swing its attack's first three frames (the pack's character
    holds nothing: the blade is drawn in code, as before); hold its "show an item" frame and
    fallen its dead frame, both seen from the front in every row as before; hurt its hit frame.
    The work poses are its attack too (raise its first frame, strike its third), as the pack's
    own tool layers are swung; pour is its push (arms held out), reach its pick-up facing front
    and its push facing up and to the side.
  - **Made from its frames, where it has none:** blink (the idle with each eye shut to its
    lowest row) and run (the walk with the head a pixel forward: down on the front and back rows,
    to the left on the side row).
  - **The tools:** the pickaxe is the pack's pickaxe layer (a 64x64 cell round its 32x32 frame,
    cut to `HeldTools`' 40x56 with his feet at (20, 40), so `HeldTools` did not change). The pack
    has no hoe layer: the hoe is the pickaxe layer with one arm of its head cut away, a blade on
    one side (left whole when struck facing front, seen end on). It has no can layer: the can is
    its watering-can icon, held at his side facing front, before him facing sideways, hidden
    behind him facing up, and lower to fill; it is never tipped (turning it by less than a
    quarter would spoil its pixels). Copper and iron are phase C's recolouring of the tools'
    heads and handles. **The sprinkler is today's,** lowered eight pixels to the short hero's
    hands: the pack has none.
  - **The master palette is the pack's own** (`art/palettes/hearthvale.gpl`: the 53 colours of
    its `Palette.png`), as the plan's section 6.3 says it should be after phase E.

## 2026-11-26 — Icons, an axe and the item bar: the plan approved
The user approved `docs/progress/icons-axe-bar-plan.md` ("Approve as recommended"), shown a summary
of it and its fourteen questions, with the recommended answer to every one: Q1 icons in the shops,
the Tab menu and the chest; Q2 a second Tab list, "Pack", of everything he carries, to look at only;
Q3 16 px lines, five to a list, the boxes grown to hold them; Q4 the sheep's icon cut from today's
sheep, a gap; Q5 the axe cuts branches, stumps and logs; Q6 **the sword no longer cuts wood** (a bomb
still does); Q7 the axe's blows and energy as the sword's today; Q8 no skill for chopping; Q9 a
Copper Axe and an Iron Axe at the workbench; Q10 the axe lies in the farmhouse, for new games and old
saves, and is not sold; Q11 trees are not felled; Q12 the bar is arranged from a new pause-menu line,
"Item bar"; Q13 fixed columns (a used-up thing's slot stays empty and it returns there; an upgrade
takes its tool's column); Q14 the save gains a field read with a default and stays version 6. Built
in six steps (I1, I2, A1, A2, B1, B2), each stopping for the user's review.
- **The Homestead's D5 changes** (Q6): "The sword and the pickaxe clear it" becomes **"the sword,
  the axe and the pickaxe clear it"**: logs and stumps, on the land and in the countryside, want the
  axe. It is built in step A2; until then the sword still cuts wood. `homestead-plan.md`'s D5 says so.
- **Q14 bends CLAUDE.md's save rule** (a new version for any change to the save) by decision, as
  crafting's and the Homestead's phases 2 to 4 did: the field `bar` is read with a default.

## 2026-11-27 — Icons, an axe and the item bar, step A2: what building the axe decided
Built on the user's word "okay continue" for step A1. The plan's answers (Q5 to Q11) stand as written;
building it decided these, none of which the plan named:
- **Where the axe lies:** the farmhouse's cell (4, 7), the open floor west of the doorway, in the row
  of the first seeds, the hoe and the can (6..8, 7). Nothing in the room moved. The flag `took_axe`
  keeps it taken, as the hoe's does, so an old save, which has no such flag, finds it.
- **A blow of the axe is struck at once and shown at the blow,** as the pickaxe's is: the wood is
  cut (its cell freed, cleared for good on the land, its drop lying but hidden) the moment the stroke
  begins, and its chips, its sound, its fall and its drop show when the axe comes down
  (`Breakable.strike(..., show_now = false)`, `show_blow()`). The sword's and a bomb's blows show at
  once, as before.
- **The sword's knock is the sound `plate`** (a short, low thump: no new sound), with no shudder, no
  flash and no splinters, so a knock never looks like a blow that counted. "It wants an axe." is said
  the first time a visit, by the area; every knock is heard.
- **The axe facing nothing it cuts** says "There is no wood here to cut." (`ToolUse.CHOP_NOTHING`) and
  costs nothing, as the pickaxe does at no rock; a left click there with the axe in hand swings the
  sword instead, as with every tool.
- **The two recipes' places on the "Make" tab** are its end (`order` 16 and 17, after the wool
  blanket), so no line before them moved; they need the axe (or the copper axe) and 2 bars, and are
  known once a copper (or iron) bar is found, as the hoe's are.
- **`fewer_blows` is read from any tool** (`ToolUse.fewer_blows()`), not only a pickaxe; the hoes and
  cans say none. `ToolUse.hits_of_blow()` is `1 + fewer_blows`: a stump of three falls to two copper
  blows (two hits, then one) and one iron blow.
- **What can break a breakable** is its own list in `DataRegistry` (`BREAKS_ON`: the sword, an arrow,
  a bomb and the axe); a boss's weak point (`WEAK_POINTS`) can't be the axe.

## 2026-11-27 — Icons, an axe and the item bar, step B1: what building the columns decided
Built on the user's word "Approve, go on" for step A2. The plan's answers (Q13, Q14) stand as
written; building it decided these, none of which the plan named:
- **The first sword takes the front column,** put in before the others, so a new game's bar is the
  sword first, as it always was, whichever came into the pack first. It happens once a game at most
  (a sword is never taken away; a better one is in the same column, `"@sword"`).
- **"Of its own kind" is a tool's `"tool"` stat** (hoe, water, pick, chop): the Copper Hoe takes the
  column of a hoe he no longer carries, the Iron Watering Can that of a can. Seeds of another crop are
  not of the turnip seeds' kind: they take a column of their own. A tool he still carries keeps its
  column, and a second of its kind (a plain pickaxe bought after the copper one) goes on.
- **Empty columns at the end are not drawn:** the last bomb, with nothing after it on the bar, leaves
  no empty slot to see (the bar is as short as before), but its column is still kept.
- **The wheel steps from thing to thing,** over any empty slots between; a number key on an empty
  slot does nothing and is not heard.
- **More than nine:** the columns count, empty ones too, so a bar with an empty slot in the middle
  and nine things is ten slots long and moves along as before, with the one in hand in view. The
  number keys choose among the nine slots showing.
- **A saved bar is made sound when read:** a column naming food, a placeable, a kit, a sword by its
  id, a thing the game hasn't, or a second of one is read as a free column; a `"bar"` that isn't a
  list is read as missing (today's order). Columns of free slots at the end are left off.
- **A save from before has no `"bar"`** and gets the sword and the pack's order (`HandBar.default_bar()`),
  so every older save (the eight fixtures, v1 to v6) loads with the bar it had. The version stays 6.

## 2026-11-27 — Icons, an axe and the item bar, step B2: what building the screen decided
Built on the user's word "Approve, go on" for step B1. The plan's answer (Q12) stands as written;
building it decided these, none of which the plan named:
- **"Item bar" is the pause menu's fifth line,** after Friends and before Settings: Resume, Save,
  Quests, Friends, Item bar, Settings, Quit to title (seven lines). The game's own pages come first,
  then the settings, then leaving.
- **The screen is a page of the pause menu** (`PauseMenu.bar_menu`), as the quest log and the
  Friends page are, not a box of its own on the HUD: it opens in the pause panel's place, the game
  stays paused behind it (so the clock stands still), Esc with nothing lifted goes back to the pause
  menu, and resuming closes it.
- **Each set-down is made at once** (`GameState.move_on_bar()`), not when the screen closes: there
  is nothing to cancel but a lift, and Esc puts a lifted thing back without moving anything. The bar
  in play shows the new order as the game resumes.
- **The wheel steps a slot and the movement keys up and down a row,** as the plan says; in the
  other menus the wheel and up and down are the same, but a grid has two ways to go. Left and right
  step a slot too; both go round, from the end of a row to the start of the next.
- **What a lifted thing looks like:** it rises over the slot under the cursor (where it would go),
  and the slot it came from keeps its picture faint in an orange rim until it is set down.
- **A column that remembers something used up shows as an empty slot,** and is one: a thing set
  down there swaps with it, so the remembered thing is now remembered in the slot the other came
  from. An empty slot can't be lifted (a click on it with nothing lifted says "nope").
- **The rows:** two always, and as many more as the columns fill (`BarCursor.rows_for()`); a thing
  can be set down in any slot of them, so the bar can be spread past nine.
- **Sounds:** a lift is `take_up`, a set-down `set_down` (build mode's), a put-back the menu's move.
- 2026-11-28 — **All the art from PixelLab: the plan approved** (`docs/progress/pixellab-art-plan.md`).
  The user: "Lets ditch the pack and use pixellab to generate all the art", then, shown the plan, the
  style probes and the budget, "Approve as recommended". Fourteen decisions, P1 to P14, at the head of
  the plan: people stay 16 px (P1); the hero is the trial's 16 px wanderer (P2) and the style picture of
  every call, joined by the approved people and items (P3); a new master palette of about 48 colours
  from the approved art replaces the pack's 53 (P4); no frame size or pivot changes (P5); the ground
  from PixelLab's pro tilesets, one shown first (P6); the pack's folder removed at the end, kept in
  git history (P7); CLAUDE.md's pack rules changed by the coordinator phase by phase (P8); a PixelLab
  section in `docs/ASSETS.md` and "Art made with PixelLab" in the credits (P9); what is drawn in code
  stays (P10); villagers face the viewer only (P11); a new title, `TitlePicture`'s places moved to it
  (P12); a phase over half again its estimate stops and asks (P13); near misses put right by hand,
  and said so (P14). Seven phases, A to G, each built by its own session and stopped for review.
- 2026-11-29 — **A vibrant look, and the woods round the maps taken away**
  (`docs/progress/vibrant-plan.md`). The user: "make the colors much brighter the atmoshpere should
  be vibrant and also remove all the trees that surround the map"; shown mock-ups, they chose
  **V-1 "B vibrant"** (the master palette brightened as one: OKLab chroma x1.5, lightness gamma 1.3,
  olive 8 degrees greener; every picture remapped through it, not the HUD), **V-2 "Keep it"** (the
  Old Wood keeps its trees), **V-3 "Nothing"** (nothing stands at the map's edge; the edge and the
  camera's limit keep the hero in) and **V-4 "Daylight only"** (noon white light). The rule "the
  colours already there never change" holds again for the brightened palette.
  - **The edge of the map closes a pasture as a fence does** (a change to the Homestead's D25, which
    called ground running off the map open). With the woods there, no pasture could reach the edge,
    so the rule never came into play; with them gone, a pasture fenced against the woods (in a
    player's save) would have opened. The edge keeps the animals in as it keeps the hero in
    (`Pasture._kind()`, `GameState.pasture_kind()`; `tests/core/homestead/pasture_test.gd`).
  - **Hearthvale's heart piece** in its nook at (0, 30) is hidden by three tufts of tall grass, at
    (1, 30), (0, 29) and (0, 31), where the woods and one tuft hid it.
  - **The east meadow runs to the map's edge** (column 47 at its height), so no one-cell trench lies
    where the woods stood. **Willowmere's edge is open water** (the marsh's base). **The North
    Fields' thicket** that hides the meadow is a grove and stays.
- 2026-11-29 — **Villagers who walk about** (`docs/progress/wandering-villagers-plan.md`). The
  user: "make all npcs that are not in houses walk around"; asked, they chose **WV-1 "Four-way
  walking"** (each outdoor villager becomes a PixelLab character from their picture, walking down,
  up and to the side, and turning to the hero: a change to the PixelLab plan's P11 for those five),
  **WV-2 "All five"** (Pip, Guard Rolf, Farmer Oda, Shepherd Edda, Old Henrik; Oda and Henrik 2
  cells each way, so she stays by her stall and he before his hut) and **WV-3 "About 3 cells"**.
  Three steps, W1 to W3. Building W1 decided, beyond the plan:
  - **A patch keeps a cell's width from every way out** (the cells beside an `AreaExit`, which
    covers both doorsteps and the roads' ends) and off every entry the hero arrives on, so nobody
    ever stands where he comes in or goes out.
  - **The patch is worked out once, after everything in the area has taken its cell**, so a sign,
    a forage spot, the stall or another villager is never in it; what lies on the ground later (a
    drop, a pickup) is asked about at each step.
  - **They hold still for the hero within a cell of them, and while the clock stands** (a
    conversation, any list, build mode), finishing a step first; spoken to, they stay turned three
    seconds, then pause as after a walk.
  - **A walking villager makes a tree's crown fade** as the hero, a monster and a pickup do.
  - **Nothing is saved:** each stands where the scene puts them as an area loads and each
    morning, as before.

## The sword's four attacks (2026-11-29; `docs/progress/attacks-shield-bow-plan.md`, step A)
- **Approved with the plan (A1):** the slash stays; a heavy blow, a spin and a lunge come of the
  same button, with the numbers of the plan's section 2, in `data/rules/attacks.json`.
- **Chosen in building, the simplest readings:**
  - **Only a slash leads on:** a heavy blow follows a slash, never another heavy blow, a lunge or
    a spin; a charge begins only from a slash held through. A press during a slash before its
    follow-through is ignored, as a press mid-swing always was.
  - **"Held" is Space or the left click down,** whichever began the slash; a press made in code
    (a test's or a script's `swing()`) is not held, so it never charges.
  - **A lunge wants him running:** sprint held, the energy for it, and a direction held.
  - **A charge ends with nothing** if he is stopped from acting (a conversation, a door) or hit.
  - **No new sound:** every attack plays the sword's; the charge's glint is drawn, not heard.
  - **Until step B the new attacks show frames he has** (the raise and strike, the swing's three,
    the wind-up; the spin the slash turning through the four facings).
- **Step B (the poses), chosen in building:** the spin is four frames from one clip seen from the
  front, mirrored to turn the blade's way and the same in every row (the plan's table had four a
  row too, started at each row's facing; one set read from the front row turns every facing the
  same way, right included). No blade is taken off the new clips (none was drawn; his paws are
  white). The spin's back views lose the pinks PixelLab left on the back of his head.
- **Step C (the shield), chosen in building:** the shield is a new item type, `shield`,
  carried as the Lantern is; one Wooden Shield, by the sword at (5, 29). An item's data may say
  `taken_words` for its pickup (the shield names F). With the shield up he turns four ways, not
  eight, and the item button does nothing (as the sword's). A blocked blow leaves 0.3 s in which
  nothing lands, without the blink of being hurt. The shield is drawn in his own colours.
- **Step D (the bow), chosen in building:** the draw is a stat of the bow (`draw`, 0.15 s); the
  arrow leaves the way he faced as he drew (he is rooted, so it is the way he faces); tired, the
  shot is as long as it always was (only the sword's attacks slow when he is tired).
  Building W2 and W3 decided, beyond the plan:
  - **The walks' sheet keeps the villagers' pivot, feet on the frame's last row** (`[16, 31]`), not
    the hero's (16, 24) the plan named: a villager never lunges or falls below his feet, and the
    32x32 frame stands where the 16x32 one did, eight columns to the left.
  - **It is a strip with a white flash row**, as every sheet of `gameplay/art/` is, though a
    villager is never hit.
  - **Facing the viewer and standing, a villager is drawn from `villager.png` as before** (resting,
    breathing, blinking); walking, or standing facing up or to the side, from `villager_walk.png`,
    which has no breath or blink. After a walk they stand facing the way they walked until the
    next; spoken to, they face the hero.
  - **A walk's frame follows the distance walked** (six frames to two cells, `Villager.STRIDE`),
    so the feet keep pace with the ground at any speed.
  - **Rolf's standing side pose is a frame of his side walk** (his rotation hardly showed his
    spear), and four of the fifteen walks were made twice (Oda's away, Edda's down and to the
    side, Rolf's to the side): the second tries, worded to keep the body's size and the crook or
    spear in hand, are used.
- 2026-11-30 — **Polish of the graphics and performance** (`docs/progress/polish-plan.md`). The
  user: "now polish the graphics and performance of the game"; shown the plan (measured with
  `tools/perf.gd`, five steps, eleven decisions), they said **"Approve as recommended"**: **D1**
  the order A (loads and hitches), B (draw calls), D (the look with the art we have), E (new art
  from PixelLab), C (smooth motion) last; **D2** one step at a time, each stopped for review, A
  and B shown together; **D3** 2D physics interpolation, judged by the user on the 120 Hz and
  75 Hz screens; **D4** the corner box loses its "Carrying:" and "Item:" lines; **D5** the item
  bar grows faint while the hero stands under it; **D6** the HUD's colours brought onto the
  brightened palette; **D7** PixelLab's own D2 bank, four colours, rounder corners; **D8** one
  fence for the whole game, the placed fence's look, its north-south pieces built by script;
  **D9** the coop's and barn's rooms furnished for animals and every room's back wall drawn;
  **D10** the smaller things (the slime's colour, the bat at night, the seed bags, the keep's wall
  tops, the roads' ends, the repeated beams) left for a later round; **D11** up to 60 generations
  for step E. Steps A and B change no pixel; their "before" is in `docs/progress/polish-plan/`.
- 2026-12-01 — **Polish steps A and B as built** (`docs/progress/polish-plan.md`, "A and B as built").
  Decided while building, within the plan's words:
  - **B1: the ground's shading is drawn in a new order, not put together as one picture.** The plan
    offered both ("or at least draw all of one kind first"). One picture can't give the same pixels:
    its edge lines are one screen pixel thin (a picture at the game's scale would make them three)
    and its shades are blended one over another (a picture blends them once). The new order moves a
    command only past commands of another kind that touch none of its pixels, so nothing changes.
  - **B2: the shadows are drawn by one node, as triangles, not as a small picture.** A picture would
    break the batch with the sprites' sheets just the same, and would not round its edges as the
    polygons do at every scale. Things in a map's first row keep drawing their own shadow (the node
    sorts after everything at y 0, so it can't come before them).
  - **A2: the area "Continue" names is still read as the title opens** (to name it on the line, as
    before), and kept, so "Continue" doesn't read it a second time; only a new game's village is
    read on a thread. Reading it on a thread too would show "Continue" without its place for a
    second. With a save, the title still takes about a second to appear.
  - **A4: the prompt is still worked out every frame** (what he faces may walk in front of him; it
    costs about 0.03 ms); the clock follows the minute, and the corner's lines and the item bar a
    hash of the pack, the hand, the bar and whether he talks or is in a menu.
- 2026-12-01 — **Polish step D as built** (`docs/progress/polish-plan.md`, "D as built"): what
  building it decided, beyond the decisions approved with the plan (D4 to D7).
  - **The bank lies as deep as PixelLab's D2 draws it on each side,** not the same all round:
    four pixels of earth on a north bank, three on the west and east, one dark row on a south bank.
    The water's own foam (`WaterSurface`) starts where each side's bank ends (`BANK`, `BANK_SIDE`,
    `BANK_SOUTH`), so a thin south bank no longer stands behind five pixels of solid foam. `BANK`
    is still how deep the north bank lies.
  - **The lamp's light is softened outdoors at night only, and only for a lamp's own colour**
    (`Ambience.LAMP`: street lamps, marsh lanterns, lamp posts, the hero's lantern): the light
    can't tell grass from a path, so "where the ground is grass" is read as "out of doors". Fires,
    candles, crystals and wisps keep their light; indoors and in the dark nothing changed.
  - **A building's shadow is worked out from its picture's pixels** (each clear pixel shaded by
    how far it lies from the nearest drawn one north-west of it), once a run for each look; for a
    building that fills its cells this is the old shadow, pixel for pixel (a test holds it). The
    well casts none (its data says so) and the village's well and stall are shaded by
    `HeightShading` by cell, and looked right: neither changed.
  - **A rise's lip and shade are drawn only out of doors** (`HeightShading.stone_faces` false): in
    a dungeon a pit's rim would catch them. The thin dark edge stays as the outline; the lip lies a
    pixel inside it.
  - **The item bar fades by where the hero is drawn on the screen,** his figure from his feet to
    his ears, not by his cell: it fades wherever he stands under it (a dungeon's doorway, a map's
    bottom edge), at a tree crown's pace (`ItemBar.FADED` 0.5).
  - **The "Carrying:" and "Item:" texts are gone with their lines** (`carrying_text()`,
    `equipped_text()`): nothing else showed them. Tests that read them read the item's own
    description (`ItemMenu.describe()`) or the Pack's list (`PackList.entries()`).
  - **The HUD's colours were none of them in the palette** (the frame's 55, the golds and the
    dial's hand), so each went through V1's change itself, as V1 did the colours outside the
    palette; the hearts' and bars' colours were the palette's before V1 and went to their twins in
    V1's own table, so they are the master palette's again. The change was written again from the
    vibrant plan's words and checked against V1's table (104 of 168 exact, the rest within 6 a
    channel).
- 2026-12-01 — **Polish step E as built** (`docs/progress/polish-plan.md`, "E as built"): what
  building it decided, beyond the user's picks (fence "B two rails", rooms "As shown", chimneys
  "B drawn", canopy "A oak crowns").
  - **The placed fence keeps its old frames;** four new ones at the end of `placed.png` are chosen
    over them by name (`<frame>_vn`, `_vs`, `_corner`, `_ns` before `_n`, `_s`, the plain post and
    `_v`), so a thing without them is put together as before. The joins (`Placement.joins`) are
    unchanged: two fences side by side still join across, so a double run still shows rungs.
  - **The maps' fences are the placed fence's pieces, baked:** sixteen atlas tiles, one for each
    way a cell joins (`GreyboxTiles.FENCE_KINDS`), chosen by `build_maps.gd` from the fences beside
    it. A map's gap in a fence is just a gap (the maps have no gate), as before.
  - **A chimney is chosen by the roof block it stands on** (`GreyboxTiles.chimney_on`): brick on
    clay, stone on everything else, the farm's own roofs too. The old red chimney stays in the
    atlas for a chimney on no roof.
  - **The canopy's rule is (x + 2y) mod 4,** the lattice its picture was laid on, so the four tiles
    join at every edge; it repeats every four cells across and two down, half a round on.
  - **The coop's and barn's furniture keeps each cell's solidity and shading height** (a nest box
    and the roost as tall as the shelves, the rest as the barrels, tables and stool); straw is
    walked on as the rug was, and the barn gains straw where its floor was bare (no cell changes
    to solid).
  - **The back wall is the same in every room with timber walls** (the houses, the shop, the
    farmhouse, the coop, the barn, the shed): a post every third column and where the wall begins
    or ends (beside the hearth too), a window every sixth (columns 2 and 8). Only the tall faces;
    the short and one-cell-thick faces are as they were.
- 2026-12-01 — **The energy bar is 150** (was 100), on the user's word: they played the game and asked
  to "increase the energy of the character", and chose "Maximum 150" over 200 and over cheaper work.
  Only `maximum` in `data/rules/energy.json` changed (and `EnergyRules.DEFAULTS` with it). Every cost
  is as it was, and the thresholds stay absolute numbers: tired under 25, no running under 10. A
  collapse wakes him with half a bar, which is now 75. A save keeps energy as a number, not a share,
  so the save's version is unchanged: an old save holding 100 or less loads as it was, and the next
  sleep fills the bar to 150. The HUD's bar keeps its 64 pixels and shows the share. **Its red is
  where he tires, the rules' 25, told it by the area** (`EnergyBar.set_energy(current, maximum,
  low)`): at 100 a quarter of the bar and 25 were the same, at 150 a quarter is 37.5, and the bar
  would have gone red while he wasn't yet tired. A bar told no line keeps the quarter; amber under
  half is still a share.
- 2026-12-01 — **A charging monster for the Old Quarry, the Cragboar** (`docs/progress/quarry-charger-plan.md`),
  approved as recommended (the user: "Approve as recommended"). Q1 the stone boar (PixelLab probe
  candidates 7 and 15 the look to aim for); Q2 its name, Cragboar; Q3 it rushes along a row or a column
  only, lining up first; Q4 blows clink off its stone hide except while it skids or is dazed; Q5 anything
  that stops a rush short (a wall, a rock, a ledge, a pit's edge, the map's edge) dazes it 1.6 s, reaching
  the hero ends in a 0.6 s skid, a full run in a 0.8 s skid, and a rock it hits is not broken; Q6 a rush
  taken on the raised shield from the front dazes it as a wall does; Q7 its touch is one heart while it
  stands, winds up or rushes, nothing while it skids or is dazed; Q8 the plan's numbers (health 6, speed
  26, sight 96, wind-up 0.7 s, rush 150 px/s for up to six cells); Q9 one on each of floors 4, 5 and 6 in
  the place of that floor's slime; Q10 drops iron ore x1, stone x3, a heart or nothing; Q11 the tell is the
  pawing picture, a one-pixel shake, the goblin's "!" and a scrape. It counts as any monster for Combat,
  has no night rules, and comes back on every visit.
- 2026-12-01 — **The music is xDeviruchi's "16-Bit Fantasy & Adventure"** (`docs/progress/music-pack-plan.md`),
  approved as recommended (the user: "Approve as recommended"). This replaces the rule "no external
  audio" for music only: sound effects and fonts are still made in code. M1 the pack's files stay on the
  user's computer, in `audio/music/xdeviruchi/`, left out of git: the licence forbids uploading them and
  the repository is public; the baked tunes play wherever a pack file is missing. M2 the user downloads
  the zip. M3 the nine tunes: village Definitely Our Town, countryside Where The Winds Roam, night and
  homestead_night Silent Forest, marsh The Calm Before The Storm, mine Frozen Abyss, homestead Tales of
  Firelight Town, dungeon Lost Shrine, boss Decisive Battle 1 (chosen by name, not by ear). M4 three new
  tunes: `title` (Title Theme), `ending` (The Final of The Fantasy) and `final_boss` (Final Battle - For
  Love, the Crypt Shade's), falling back to `village`, `village` and `boss`. M5 the pack's OGGs from
  "Loopable + oneshot", looped at the pack's own points so an intro plays once. M6 each track levelled
  by measurement to the baked tunes' loudness, one gain each in the data. M7 the credit "Music by Marllon
  Silva (xDeviruchi)" at the foot of the title screen and on the ending screen, and in `docs/ASSETS.md`
  with the composer's YouTube link. M8 `make_audio.gd` keeps baking the nine tunes as the fallback and
  never writes in the pack's folder. Which track plays where is data (`data/rules/music.json`).
- 2026-12-01 — **The sword: its look, its reach, a smoother swing** (`docs/progress/sword-plan.md`),
  approved as recommended (the user: "Approve as recommended"). D1 the blade is a PixelLab picture held
  at his paw, not lines drawn in code: the farm look's F9 is overturned for the blade only (the smear and
  the charge's glint stay in code, on the art's pixel grid); D2 the probe's candidates 3 (wood) and 10
  (iron); D3 each turned by script to 32 angles and cleaned by hand, `gameplay/art/sword.png`, never
  turned by the engine; D4 the hit is the drawn blade: a sector centred on the grip (the paw), as long
  as the sword from grip to point, the target's own circle counting as before, the wall check still
  from his feet; D5 that length is 20 px for every attack, so one cell ahead is hit in every facing and
  two cells up, but no longer two cells to the side or down; D6 `attacks.json`'s `reach` becomes the
  sword's length and each attack gains a `grip` per facing, one source for the drawing and the hit;
  D7 the hit stays live for the whole stroke at its full arc; D8 the blade is drawn back in the
  wind-up, sweeps eased to the arc's end by 0.73 of the stroke and rests there; D9 a smear of whole
  art pixels behind the tip replaces the trail and the ring at the reach; D10 more body pictures only
  on the user's word after step 3; D11 the wooden and iron swords are the same length.
- 2026-12-01 — **The Ember Hollow, step 1 of the lava cavern plan** (`docs/progress/lava-cavern-plan.md`,
  L1 to L15 approved as recommended). Decided in the build, the simplest way, for the user's review:
  floor 10's rocks are 2 gold and 1 coal until Ember Ore (step 2), as the plan says "gold and coal for
  now"; its monsters take floor 9's `dungeon.json` numbers. The plan's rock at (2, 2) is at (2, 3): the
  HUD's corner covers the rows above 3 of a dungeon's screen, and the quarry's rule is that nothing he
  must see lies under it. The basalt floor is made by script from PixelLab's own basalt colours (a
  plain colour and a grain, as the grass is): each of PixelLab's floor tiles is a lighter square in a
  darker frame, which laid cell by cell shows a grid. The lava's frames are its first rolled along
  (4, 4) pixels a frame, wrapping, as the water's were made. The rim's south side is the north's
  mirrored (PixelLab drew it one row deep) and its corners an arc of the north rim made by script.
  The lava's glow lights no pool round it (one engine light a block, so the floor stays under the
  cap); it is steady. A map may name its own `"wall"` and `"face"` for the baker's faces. No new save
  version: `quarry_10` is one more key in `mine.broken`, the lift's stop a flag.
- 2026-12-01 — **The sword plan's step 2: the reach is the drawn blade** (`docs/progress/sword-plan.md`,
  "Step 2 as built"). Decided in the build, for the user's review: `grip` holds a point for each of an
  attack's three pictures (wind-up, strike, follow-through), not one, so the sword sits at the paw in
  every picture; the hit's slice is centred on the **strike** picture's paw for the whole stroke, so
  when a target is hit is as it was (D7) and in the strike's picture the drawn point is the slice's edge.
  Where a frame shows no paw holding the sword (most of the up row, the side's follow-through), the
  nearest believable point is chosen, at his shoulders' line or the strike's paw (the plan lists each).
  Facing down the sword is in his left paw (the screen's right), the one both the down and up rows show
  holding it. `CombatRules.in_arc` now counts a target whose own circle reaches over one of the
  slice's straight edges, not only one whose centre is inside: D4's "the target's own circle counting"
  made literal. From the paw, the heavy blow's and the lunge's narrow arcs held forward would otherwise
  pass over a monster right before him; from his feet the difference had never shown. The raised sword
  of the heavy blow is drawn whole, not foreshortened: a shorter picture would be a new picture.
- 2026-12-02 — **Ember Ore and its tier, step 2 of the lava cavern plan** (`docs/progress/lava-cavern-plan.md`,
  "Step 2 as built"; the user: "Lava cavern step 2"). Decided in the build, the simplest way, for the
  user's review: the Ember tools are the plain tools' shapes with their grey iron in the ember metal's
  colours (seven of the palette's lava reds and oranges, matched to PixelLab's own ember tools), as
  the copper and iron tiers are made, so a tool keeps one shape through its tiers; the ore, the bar and
  the rock are PixelLab's pictures. The Ember Bar has no `unlock` at the furnace, as the gold bar has
  none (the furnace lists it from the start). Tilda's list puts Ember Ore after the crystal and the
  Ember Bar after the gold bar. A rock's `wants` in `mine.json` compares `fewer_blows` (any pickaxe at
  least as strong as the wanted one will do), as the homestead's does; `problems()` refuses a `wants`
  that is no pickaxe or that would leave the rock no blow. No new save version: Ember Ore is one more
  kind in the day's roll.
- 2026-12-03 — **The energy bar is 300** (was 150), on the user's word "double the energy", read
  as the bar's maximum doubled. As with the move to 150, only `maximum` in `data/rules/energy.json`
  changed (and `EnergyRules.DEFAULTS` with it): every cost is as it was, tired under 25 and no
  running under 10 stay absolute numbers, and a collapse wakes him with half a bar, now 150. The
  save keeps energy as a number (still version 6): a saved 150 loads as 150, and the next sleep
  fills the bar to 300. The HUD's bar keeps its 64 pixels and shows the share, red at the rules' 25.
- 2026-12-03 — **Twice as much in each stack, and dropping from the Pack list** (the user: "make the player
  be able to drop items and also double the amount of items the player can hold";
  `docs/progress/drop-and-double-plan.md`, the coordinator's recommended answers). Every `max_stack` in
  `data/items/items.json` doubled but `coin` (999), `small_key` (9) and `water` (10: the can's size goes
  with its tier); things that don't stack stay one, a chest's stacks follow. Choosing a line of the Tab
  menu's Pack asks "Drop Turnip x23?" (the Pack's own "name x count": the item names are singular), the
  cursor on No; yes drops the whole stack in his cell as a `LeftItem` through the `left/` flags, so no new
  save version. **Never dropped:** `quest`, `key`, `currency`, and also `kit` (not in the request: a plan
  is refused only while its kit is carried, set down or built, so a kit on the ground would let a second
  of a building be made). **The can's water:** it stays while any tool that holds it is carried and is
  poured out with the last one (gone, refilled at any pond); it is never a pile of its own on the ground.
  What was in hand leaves its slot empty (B1's rule); every sword dropped leaves the left click with
  nothing to swing, as when every sword is taken away.
- 2026-12-03 — **The ladder down is in sight from the start** (the user: "In the mine make the stairs
  appear with no effort you dont have to mine the correct place to find it its visible at all times";
  `docs/progress/ladder-in-sight-plan.md`). Read the simplest way: the day's shuffle is the same, the
  ore goes where it went, and the ladder still takes the place of one plain rock, but **no rock stands
  there**: the area frees that rock as the floor loads and puts the `LadderHole` down at once, on every
  floor with a ladder down (1 to 9; floor 10 has none). So a floor has one plain rock fewer than its
  markers. **Where he can walk to it:** of the plain places, the ladder takes the first in the day's
  order that he can walk up to from where he arrives with no rock broken and whose rock walls nothing
  in (`MineRolls.open_cells()`); floors 3 and 7 have rock places shut in by other rocks, and floor 9's
  heart piece is walled in by three rocks that the ladder must not open. If no plain place were open,
  the first plain place would do (no floor has that). **"A ladder leads down." and the `secret`
  chime are gone:** they told of a find, and there is nothing to find. No new save version: a save
  holding today's broken rock where the ladder now is loads as before (that cell has no rock to take
  away). The lift, the ladder up, falls, the hall, ore counts and rock kinds are unchanged.
- 2026-12-03 — **He walks while he swings**, on the user's word ("the hero cant attack while
  moving"): until now every stroke rooted him, so an attack pressed on the move stopped him dead.
  Through the sword's slash, heavy blow and spin the keys now walk him at walking pace (72 px/s,
  tired slower; never sprinting, even with the sprint key held), facing the swing all the way
  (`PlayerAttackState.walks_with_keys()`). The lunge keeps its own dash; a tool's stroke, the bow's
  draw and loose, charging a spin stands him still as before. The attacks'
  times, arcs, reach and costs are unchanged.
- 2026-12-03 — **He walks with the shield up**, on the user's word ("also be able to use the shield
  while walking"): with F held, the keys turn him four ways, as before, and now walk him at walking
  pace (never sprinting), so the shield faces the way he walks. A blocked blow still shoves him and
  guards him a moment; what the shield stops, its cost and its arc are unchanged.
- 2026-12-04 — **The game is called Tabbyhollow** (the user's choice: the hero is a tabby cat), and
  **the village in it keeps its name, Hearthvale** (`docs/progress/tabbyhollow-rename-plan.md`). The
  title screen's name (text in the `Heading` face; the backdrop paints none), `config/name` (the
  window's title) and the docs' headings changed; the village, its words, ids, file names
  (`hearthvale.gpl`, `hearth_*.tres`) and history did not. **The saves stay where they are:** Godot
  puts `user://` at `%APPDATA%/Godot/app_userdata/<config/name>/`, so the new name alone would have
  left the player's save behind. `application/config/use_custom_user_dir = true` with
  `custom_user_dir_name = "Godot/app_userdata/Hearthvale"` points `user://` at the very folder it was
  (on Windows the custom folder is `%APPDATA%/<name>`, and Godot keeps the slashes: checked in a
  scratch project before the change, and held by `tests/ui/game_name_test.gd`). Nothing is moved or
  copied and the player does nothing; a copy at start-up was the other way, and would have had to
  settle two folders. On macOS the folder is the same as before too; on Linux it would be
  `~/.local/share/Godot/...` where Godot's default was `~/.local/share/godot/...` (no Linux player
  has a save).
- 2026-12-04 — **A clearer screen, How to play, and a quest on the screen**
  (`docs/progress/ui-help-quests-plan.md`), approved by the user as recommended ("Approve as
  recommended"): four steps, each stopped for review: 1 easier to read (bands behind words over the
  world, a true two-line key box, the name of what is in hand by the bar, the workbench's shortfall
  in red), 2 quest tracking, 3 How to play, 4 tips the first time. The seven answers: the tracker
  shows the chosen quest, else the main quest, else the first active one; a quest is chosen by a
  second click in the quest log; "Quest tracker: On/Off" in Settings; the key box is two lines and
  the full list is on the How to play page; How to play is a line of the pause menu only, after
  Quests; an old save gets no tips; the steps go in the order 1 to 4. No new save version: the
  keys `"tracked"` and `"tips_seen"` are read with a default.
- 2026-12-04 — **Quest tracking as built (the UI plan's step 2), where the plan left a choice:**
  the "second click" counts only a click on the quest the last click read, so pointing at a line
  (which highlights it) and then clicking only reads it; Enter (or E) on a quest shows it at once.
  A quest already on the screen stays there when clicked again (no switching off by click: the
  setting hides the box). The tracker's four lines are its title and three objectives; with more,
  those done give way first, then the last ones (`QuestTracking.objectives_shown()`). The pennant
  marks the quest the screen shows, chosen or not, so a new game's main quest has it. The quest
  log's count ("^ 6/9 v") moved from the help line's end to the right under the list, above the
  rule, to make room for the longer help line.
- 2026-12-06 — **The quarry's floors 7 to 9 are no longer dark**, on the user's word after playing
  ("it feels right but take out the darkness in the mines with the blue things"): the three scenes
  drop `dark = true`, so they are shown and lit as floors 1 to 6, in the dungeon's dimness
  (`AreaLighting.AMBIENT`), every cell seen. Read as the quarry only: the crypt keeps its dark (the
  user named the mines) and the Ember Hollow its own warm dimness. The darkness was for show; the
  Bogwisp's rule is play and stays: a wisp has a body only in the light of the Lantern he carries
  (`holding_lights()`, `WispBrain.lit`), so the Lantern is still what makes floors 7 to 9 winnable.
  No number, ore, monster, map or name changed (floor 7 is still "The Dark Drift").
- 2026-12-06 — **No trees on the maps** (the user's word, "remove all trees", narrowed to "every
  tree, the Old Wood too" and "keep the saplings"; `docs/progress/no-trees-plan.md`): every `tree`,
  `cherry` and `willow` block and the homestead sketch's `t` are out of `build_maps.gd`, and the six
  maps that had them are re-baked. Where a tree stood is what lay under it: grass at its height, or
  in the marsh its ground. Two secrets were put to the user, who took both as recommended: the North
  Fields' meadow and its chest of bombs **lie open** (the thicket that hid them is gone), and
  Willowmere's two rows of willows give back **the reed bed and the water** they stood on, not land,
  so the nook's heart piece is still reached only by the one cell of ground round them, now in sight.
  Saplings grown on the homestead are the only trees, stood by `Scenery.stand()` as before; `Scenery`,
  `SceneryAtlas`, `Petals` and the tree tiles stay for them (and the baker still knows the kinds). The
  village's three spots of fallen blossom stay where they lay (blossom tea and gifts want them). The
  Old Wood's mist and fireflies stay. No number changed.
- 2026-12-06 — **How to play as built (the UI plan's step 3), where the plan left a choice:** the
  page has the quest log's shape but a bigger box (300 by 232, the quest log's is 280 by 192), so a
  topic has nine lines of words under the rule, not six; the mock-up's Controls page needed more
  than six. The list ends with "Back", as the quest log's and the settings' do, so the page can be
  left with the mouse alone (the count reads "1/8"). A click on a topic only reads it. Besides the
  plan's `{move}` ("WASD") there is one more group brace, `{slots}` ("1-9", from `slot_1` and
  `slot_9`). A key is named by the first key or mouse button its action has (a pad's are never
  named), Escape as "Esc", the wheel as "Wheel". DataRegistry checks each topic's braces against
  the input map as it loads, as it checks every other reference.
- 2026-12-06 — **Tips as built (the UI plan's step 4), where the plan left a choice:** a sixth
  check, `carrying` (an item id or type anywhere in the pack), beside the plan's five, because
  the plan's ninth tip ("on the farm, carrying something to set down") can't be said with the
  five: a placeable is never in hand and no condition asks for a type. `holding` and `carrying`
  take an id, a type, or a list of either (the hoe's and the can's tip name all four tiers). The
  words are at most two lines, broken by "\n" in the data, not wrapped, and every line fits the
  box's 204 px (a test measures each), so the box stays clear of a full item bar. The 4 seconds
  between two tips are counted within an area: arriving in another starts fresh, and a tip cut
  short by leaving is not shown again. A tip counts as seen the moment it shows. While he is busy
  a tip showing goes out of sight and its time stands still, and comes back after. Like the item
  bar and the quest tracker, the box grows faint while the hero stands under it. No sound. With
  the setting off no tip shows and none is marked seen, so turning it on again finds them. A save
  whose `"tips_seen"` is missing or not a list has seen every tip there is then. The capture tool
  takes every shot with every tip seen, but a tip's own (262 to 271), so older shots look as they
  did.

## Glow and grading over the screen (2026-12-13; `docs/progress/shaders-plan.md`)
- **The plan's answers (its section 10, the recommended ones; the approval is the coordinator's to
  record):** a hand-written screen shader, not
  the engine's glow (Compatibility draws 2D in low dynamic range and its glow can't be told what
  glows); the HUD, menus, the title and the ending untouched; the vignette soft (about 12 per cent
  at the very corners, nothing in the middle half); one Settings line, "Screen effects: On/Off", on
  by default; none of it in the crypt but the glow (step 3); the grade warms shadows and middle
  tones only, so noon's white stays white, and is neutral indoors and underground (step 2); a
  Bogwisp's light never bloomed (step 3); at most 1 ms a frame in the heaviest place.
- **Step 1, chosen in building:** the HUD and build mode's ghost move from canvas layer 1 to 2, so
  the look's own layer (1) lies between them and the world; they keep their order among themselves
  (both at 2, as both were at 1). Where the look does nothing (a `dark` area) its layer is hidden,
  so the screen there is not read or touched at all. The setting is kept with the window's, under
  `display`; a settings file without it reads On. The settings box grew a line (11 px).
- **Step 2, chosen in building:** the grade's shifts are seven times of the day, the light's own
  (`time.json`), eased between; each part at most 0.1 either way (`ScreenLook.MOST_SHIFT`); a
  middle grey moves from 808080 to 898378 at noon. Outdoors means `has_daylight()`: Willowmere and
  the farm are graded, the Ember Hollow is not.
- **Step 3, chosen in building:**
  - **Every light blooms alike** (`glow.strength`, 0.7), not by its own strength: the lamps at
    night have their glow halved (the polish plan's G6), and with it their bloom could not be seen.
    How much spills is the flame's own bright pixels, so a lamp's small pane spills little and a
    hearth more.
  - **The light falls on what is not bright already** (a pixel takes less the brighter it is, none
    at white): the first try brightened the lava and the braziers themselves rather than spilling
    over their edges.
  - **The hero's Lantern never blooms**, like a Bogwisp's light: no flame of it is drawn on him, so
    a bloom round him would only light the pale ground near him.
  - **The crypt:** its layer shows while a torch's bloom is in sight (none of its vignette or
    grade), hidden otherwise, as in step 1.
  - **Its cost in the crypt is over the plan's 1 ms** (hiding the look in the same run saved 1.6 ms
    at the median of seven runs, from -0.2 to 3.7 as the laptop warmed); most of it is the layer
    itself, which step 1 kept hidden there: with the glow's sums taken out, the bare layer saved
    0.6, 2.1 and 2.8 ms in three runs. Eight samples in place of sixteen made no difference that
    could be measured. **The user kept it** (2026-12-13, "Keep it, approve").

## The wasteland pivot (2026-12-16; `docs/progress/wasteland-pivot-plan.md`)
The user changed the game's direction: a post-apocalyptic survival game with sandbox digging and
building. Everything cosy in the entries above describes the game as it was built and as it stands
until each phase changes it; the cosy game is kept on the branch `cosy-version`.

**Chosen before the plan (each the recommended option):**
- **C1** The view stays top-down.
- **C2** What is built is reworked into the wasteland: the systems stay; the world, the story, the
  people and the art change step by step.
- **C3** A hand-made world with wide zones to dig, gather and build in. Not a generated world.
- **C4** The hero stays the grey tabby cat.

**The plan's twenty decisions, approved as recommended ("Approve as recommended"):**
1. **Setting:** B, "the engines stopped": the valley's people built great engines that dug, ploughed
   and kept watch; one year they stopped; some still walk.
2. **Tone:** weary but hopeful.
3. **Firearms:** none in the pivot (blades, bows, crossbows, things thrown, bombs).
4. **Colours:** decided from N1's stills, the vibrant palette and a dustier one both shown.
5. **The game's name:** Tabbyhollow stays.
6. **The village's name:** Hearthvale stays, now the last holdout.
7. **Survival:** thirst, food that is needed (the empty-stomach rule), scarce supplies, searching
   ruins, harsher nights. No wear on gear, no heat and cold; a sickness of the setting later, if at all.
   **7b.** A fall in a fight costs what it does now, until N11's report.
8. **Money and shops:** one kind of money, renamed as the setting's own, with lean shops and daily
   limits. No barter.
9. **Farming and animals:** both stay, re-themed in time.
10. **Friendship:** stays as it is, with new words.
11. **The story:** a new one in the same shape, proposed in full before N10; the ending screen kept,
    play going on after it.
12. **Saves:** the new game starts new and keeps its saves in a place of its own (N4, save version 7);
    the cosy save is never touched and plays from the cosy branch.
13. **The cosy game:** the branch `cosy-version`.
14. **The still world:** stands.
15. **The mouse rules:** stand, with build mode's pointing widened to zones in N7.
16. **Digging:** flat. A shovel takes the top off a cell; no pits, mounds or layers.
17. **How wide:** zones on the three countryside maps first; one large new map (N8) only on the
    user's word after N7.
18. **What comes back:** dug earth and what he clears never; scrap heaps and timber after some days;
    searched ruins some never, some after days. Each kind's days are put to the user in its phase.
19. **The order:** N1 to N11 as written.
20. **The loose ends** (the sword plan's steps 3 and 4; the approvals not recorded for the lava
    cavern's step 1, the polish plan's step C, the music and the energy bar): parked.

**Where `cosy-version` points:** commit 2f2f0c1, the last commit of the cosy game (the record of the
user's play of the farm), one before the plan's own commit. The plan said "from `main` with that commit
in it"; the commit itself is the same game and needs no merge first.

## The wasteland pivot, N2: the ground and the sky (2026-12-16; `docs/progress/N2-plan.md`)
Built on the user's word "finish all milestones", with no review between phases. **Every entry here
is a working choice taken by the phase, not the user's approval, and theirs to change.**

**Two earlier words of the user's are set aside by it, as working choices:**
- **"Daylight only"** (the vibrant plan's V-4, 2026-11-29: plain white light by day). N1's look B
  has a pale warm haze at noon, so by day the light is `[1.0, 0.965, 0.90]`. **To turn the haze
  off:** in `data/rules/time.json`'s `"light"` list, the `"color"` of the two lines at `"07:30"` and
  `"17:00"` goes back to `[1.0, 1.0, 1.0]` (and `tests/core/time/day_clock_test.gd` back to white).
  Nothing else needs to change.
- **"The colours already there never change"** (the master palette's rule; the vibrant plan set it
  aside once, at the user's word). All 187 colours of `art/palettes/hearthvale.gpl` and every
  picture held to it were remapped as one to a dustier palette. **To turn it back:** the palette and
  the pictures as they were are at commit 77533a9 (`git checkout 77533a9 -- art/palettes 'gameplay/art/*.png' gameplay/player/player_sheet.png 'world/tiles/*.png' ui/title/backdrop.png`), or, to keep the
  dry ground and the road but bring the richness back, run the phase's script again with a higher
  chroma (`CHROMA` at the head of `n2_build.py`, kept with the session's notes: 0.60 is the dust,
  1.0 the palette as it was; a build at other numbers was not tried).

**The rest, each the plan's or the phase's own recommendation:**
- **The look is N1's look B, "dust",** as its stills show it: chroma x0.60, the darks lifted a
  little, a warm cast in the middle tones. x0.70 was not captured beside it: the stills the choice
  was made from are x0.60.
- **The ground is N1's plain ochre earth** (W1 tile 14), and the code and the data still call it
  "grass": the name is in forty places and renaming it is no part of the look.
- **The road is a new tile** (W5 tile 0, packed grey-brown earth with flat stones), not the rutted
  road of N1's stills, whose streaks stood upright on a road running east to west.
- **What grows stays green:** the crops, the vegetable patch, the trees saplings grow into, and the
  hedge, flower beds and saplings he sets down are remapped gently (chroma x0.86), so the tended
  field is the one rich thing on a dry screen. That is the pivot's tone (weary but hopeful).
- **The hero is remapped gently too,** so the grey cat and his blue cape stay easy to find.
- **The HUD is not changed:** `ui_parts.png`, the hearts, the energy bar, the item bar's slots and
  `PanelFrame` keep their colours (the eleven they draw in code stand under `# hud:` in the palette),
  as they did through the vibrant plan until its own step. A dustier frame is a later phase's, if
  the user wants one.
- **The ten grass details are renamed with their pictures** (`hairline`, `forked_crack`, `dry_tuft`,
  `sprout`, `straw`, `dead_tuft`, `dust_specks`, `crack_net`, `pebbles`, `bolt`). The weights
  changed with them (cracks 2 and 1, tufts and straw 3, the sprout 1), and, since a cell's detail
  is picked by name order, **which cell shows which detail changed on every map.** For show only.
- **The water is the old water made murky by script,** not a new tile: its four moving frames are
  kept. The marsh is the old marsh half withered. PixelLab's marsh and water tiles (W5 10 to 13)
  are spares.
- **The light:** the haze by day; dawn a little dustier (`[1.0, 0.82, 0.68]`); dusk eased
  (`[1.0, 0.80, 0.64]`, it was `[1.0, 0.76, 0.58]`: N1's stills eased it, as the ground is warm
  already); the violet hour and the night a little less blue, so the dry ground
  doesn't turn purple. **The grade** by day is halved (`data/rules/screen.json`, 07:30 and 17:00:
  `[0.018, 0.006, -0.015]`, it was `[0.035, 0.012, -0.030]`): with the haze and the warm ground the
  full shift read as orange, not dust. Its dawn, dusk and night shifts are as they were.
- **The burst of cut grass is straw-coloured** (`Burst`'s `leaves`), as what is cut is dry.
- **The title picture went through the remap** with everything else and its window kept dark; a new
  title picture is N3's.
- **Left for their phases** (remapped with the palette and otherwise untouched): houses, insides,
  walls, props, lamp posts, signs (N3); the people and the monsters (N5).

## The wasteland pivot, N3: ruins (2026-12-22; `docs/progress/N3-plan.md`)
Built on the user's word "finish all milestones" (2026-12-16) and "finish the game" (2026-12-22),
with no review between phases. **Every entry here is a working choice taken by the phase, not the
user's approval, and theirs to change.** Pictures and a few shown words only: no collision,
reachability, timing, hit, rule, number or save changed, and no map was baked again.

- **The village is patched, not fallen.** Hearthvale is the last holdout and people live in its
  houses, so the roofs are mended with plate and board, the windows half boarded with the glass
  still lit at night, the doors banded. Fallen houses belong to the ruins out in the valley (N6, N8).
- **Nothing new blocks a cell.** The great hulks of N1's stills (a digging drum, a sunk plough, a
  lamp line) are wider than the single solid cells the maps have, so they are in the title picture
  only, and wait for N6 and N8, where maps are baked anyway.
- **The five standing stones are dead watch engines:** a dark hooded lamp drum on a braced tripod
  of iron, with no arms, head or face, nearly twice the hero's height. It is the setting's first
  engine. It stands on the stone's own cell, which was solid already; nothing else changed for it.
  At the hero's height it read as a lamp stand, so it is taller than the plan said.
- **The Decor layer's red mushrooms are small bits of rusted iron,** walked over as the mushrooms
  were; nothing to pick up. The forage mushrooms are not touched.
- **The lamp posts still burn.** One rule lights every lamp from dusk to dawn, and which lamp is
  dead is a matter of each map: N5's harder nights are the place to decide it.
- **Scrap heaps are not drawn on the land.** The homestead's rubble still gives stone and its old
  timber wood; a heap that gave stone would lie. Heaps that give scrap come in N6.
- **No area's shown name changed.** The plan proposed "Your claim" for the homestead; it stays
  "Your farm", because the tips, the help, the main quest, "Your farmhouse" and the villagers all
  say "farm", and those words are N10's and N11's to change together. Hearthvale keeps its name
  (decision 6); the North Fields, the South Field and the Old Wood are old names a dead land keeps.
- **Only two signs and one line were re-worded:** the village's welcome sign ("The last hearth in
  the valley."), the North Fields' sign ("Unsown since the engines stopped.") and the line under
  the title's name (**"The engines stopped. One hearth still burns."**). The dungeons' and the
  chapel's inscriptions, the conversations, quests, items, help and tips wait for N10 and N11.
- **The title has one small tree in blossom** among the patched houses, the hopeful thing on a
  weary picture, and the petals that drift over the title leave from it. Its colours are its own
  (lifted and dusted as the rest, not snapped to the palette), as the old title's were.
- **What the coop and the barn hold, the chimneys, the cross, the fences, the marsh's props, the
  ruin's stone, and what he sets down or makes (`placed.png`, `crafted.png`) keep their pictures:**
  after N2's dust they already sat in the scene, and what he makes new may be the tidiest thing in
  the world.
- **Each roof kind is patched in the same two places** on every house, since a roof is nine tiles;
  patches laid house by house would mean painting the maps' Decor layers.
- **New pieces snap only to palette colours that are not green,** so wood and stone never land on
  olive; one colour was too far from any and stands under `# ruins:` (the palette is 261).
- **Every new thing was checked against the games the user named** (the plan's section 3): no
  corrugated shacks, road signs, cars, warning signs, drums of waste, craters, gas masks, glowing
  things, guns or shelters; the engine is a lamp on a tripod, not a robot or a suit of armour; the
  title names no war.

## The wasteland pivot, N4: thirst and scarcity (2026-12-22; `docs/progress/N4-plan.md`)
Built on the user's words "finish all milestones" and "finish the game". **Every line here is a
working choice, not the user's approval, and theirs to change.** The numbers are in the plan's "As
built", in one table.
- **The save is version 7 and lives in `user://saves/wasteland/`**, inside the same `user://`
  folder (the two lines of `project.godot` that pin it are untouched). The cosy game's save,
  `user://saves/slot_1.json` with its backup, is never written, moved or removed: `SaveSystem`
  refuses any such act on a file lying directly in the cosy folder (`SaveFiles.is_kept_apart()`),
  and a test holds it in a folder of its own. Every slot (1, 900, 901, 956, 957) is in the new
  folder. The title offers only what is there. The cosy save is not copied or converted: decision
  11 of the pivot ("the new game starts new").
- **A save carries `"game": "wasteland"`,** and a version 6 save put in the new folder by hand
  still loads (the migration marks it). A v6 save has eaten, has searched nothing and starts with
  a full thirst bar.
- **`land` is a section of its own, by map:** the homestead's cleared, lying and standing cells
  moved to `land.homestead` (a pure `Land`, `core/land/`); buildings, hay, animals, furnaces and
  chests stay under `homestead`. N6 and N7 add maps and a `dug` field, each read with a default,
  so they need no new version.
- **Thirst is a bar of 100 that only ever makes work dearer.** It never takes a heart, never ends
  a day, never slows his walk and never kills: the pivot's decision 7 ("thirst") read as gently as
  it can be, since nobody has played it. Thirsty work costs a quarter more energy, parched half
  more. Sprinting's cost rises with it as every cost does.
- **Thirst runs with the clock and with work.** Where the clock stands (the keep, the crypt, the
  cellar, the cistern, a menu, a conversation) only work dries him.
- **The flask lies in the farmhouse at (3, 7)**, beside the axe, the hoe, the can and the seeds:
  everything a newcomer needs is in one row. It is carried, never on the item bar.
- **R drinks** (the action `drink`; a pad's right trigger): a key of its own, because the item bar
  is for what is held in the hand and the Tab menu is two key presses away from a drink.
- **Clean water and foul water.** A well is clean: a right click drinks his fill and fills the
  flask. A pond, a stream and the marsh are foul: the flask takes Ditch Water, which is never
  drunk (R skips it, the Tab menu says "boil it first"), and the hearth boils it one for one. So
  foul water never needs a sickness rule.
- **The names are plain and ours:** "Sweet Water" and "Ditch Water" (old country words for water
  fit to drink and water that is not), "Flask". None is a brand or a made-up word of another game.
- **Boiling is a recipe that is no dish** (`"plain": true`): it is on the hearth's list from the
  start, gives no practice at cooking, and a better cook gets no more from it.
- **A drink is not food.** Only something eaten counts for the night's rest.
- **A night with nothing eaten gives back three quarters of the bar.** A collapse and staying up
  until 02:00 cost what they did (half a bar) and are not made worse by hunger.
- **Searching is a node of its own** (`Searchable`), with a kind for each sort of thing
  (`data/searchables/`). The roll is `Scavenge.roll()` from the save's own number (the mine's),
  the day and the place, as `MineRolls` rolls: the same save finds the same things on the same
  day, and a reload changes nothing.
- **Four kinds:** the old trunk, the scrap heap, the engine husk and the fallen hut (part of
  Willowmere's map, with no picture of its own). Trunks, husks and the hut are searched once in a
  game; a heap again after three mornings. Eighteen stand on seven maps, each on open ground that
  walls nothing in; none on the homestead (his land is his to clear) and none in the quarry (its
  rocks are its search).
- **A trunk, not a crate:** the game's crates are plain props that hold nothing; a thing to search
  must not look like one. A glint marks one not yet searched, drawn in code, steady.
- **The pictures are one cell each.** A first try used N3's larger spares (32 px): beside the hero
  they stood as big as the well, so the 16 px candidates of this phase's own call were used. The
  trunk stands open once searched and the heap lies low.
- **Three new materials: Scrap, Engine Wire, Lamp Glass.** Nothing uses them until N6, N7 and N9,
  and no shop buys them.
- **Shops are lean by limits, never by prices** (the pivot's decision 9): a ware may say how many
  deals a day; the count is kept by shop and item and forgotten each morning. Tilda's limits are
  in her file; Oda's animals have none (a building's room already limits them); the pickaxe has
  none (he can carry only one).
- **The coin is the "chit".** A chit is a small stamped brass token the engine yards paid a day's
  work with: a made token of payment, with a stamp, that people went on trading when the engines
  stopped. It is not a found object used as money (no bottle tops, shells, bolts or the like), and
  the word is plain English for a voucher. The id stays `coin`.
- **No villager says why the shelves are thin, and no quest, tip or line was rewritten** beyond
  "coin" to "chit": the words are N10's and N11's.
- **Help and tips:** an eighth topic, "Water, food and searching"; three tips (the flask on taking
  it, thirsty, and something to search within three cells). A save without the tips list has seen
  them all, as before.
- **The Tab menu's box is 60 px wider** so a dish's line can say what it quenches as well.
- **`tools/play_days.gd` takes the flask, drinks, stops at the well and eats before bed;** it does
  not boil.
- **Art:** one PixelLab call (10 generations): the flask, both waters, scrap, wire, glass, the
  chit and the things to search. Six colours joined the palette under `# scavenge:` (267).
- **Every new name and thing was checked against the games the user named** (the plan's section
  on it): no canteen brand, no purified or irradiated water, no caps, no junk-as-money, no
  loot boxes with a lock-picking screen, no terminals; searching is one right click and a line of
  words.

## The wasteland pivot, N5: people and monsters (2026-12-22; `docs/progress/N5-plan.md`)
Built on the user's words "finish all milestones" and "finish the game". **Every line here is a
working choice, not the user's approval, and theirs to change.** The numbers and the cells are in
the plan's "As built".
- **The seven monsters keep their ids, frames, numbers, drops and behaviour, and are shown anew:**
  the Slime is the **Tamper** (a road-pounding engine: an iron pot on one sprung foot), the Bat the
  **Lampmoth**, the Goblin Archer the **Breaker** (one of the people who break up dead engines
  for parts: hooded, face wrapped, a short bow), the Bogwisp the **Straylight** (a light loose
  from the old lamp lines), the Cragboar the **Ram Engine** (a low quarry engine with a ram plate;
  it rolls on wheels, as PixelLab drew it), the Iron Warden the **Iron Vigil** (the one watch
  engine that still keeps its watch: the dead watch engines' lamp drum on struts, no arms, head or
  face), the Crypt Shade the **Crypt Pall** (the engines' black smoke, gathered under the chapel).
  The item Wisp Ember is the **Stray Ember**.
- **Three old names failed the check against the games the user named** and are why this was not
  left for N10: "slime" and "goblin archer" are those games' creatures by name and look, and "the
  Warden" a famous monster of one. The new ones were each checked (the plan's section 6): no
  ghouls, raiders, radioactive things, zombies, skeletons, creepers, mutants, robots with faces
  or walking armour.
- **Words that named a monster changed the name only;** the sentence stays, flags and ids stay.
  One journal line also lost the word "there" to fit the quest log's 150 letters. The tale itself
  (Aldric, the chapel, the keep) is N10's to rewrite.
- **The eight people are the same eight, re-dressed** in patched, layered, darker clothes; each
  keeps what told them apart. No word of theirs changed.
- **Harder nights are more monsters, not stronger ones:** two kinds that are out only by night,
  the Lampmoth and the Breaker of the night (`night_moth`, `night_breaker`), with the numbers the
  night's rule already gives the day kinds; two moths and one Breaker on each of the South Field,
  the North Fields and the Old Wood, by the dead lamp posts and the dead engines. Never in the
  village or on the homestead. `data/rules/night.json` is unchanged: the numbers are N11's.
- **None of the nine counts for the bounty,** and none stays beaten: they are back each night.
- **Whatever is met out of doors at night shows in the dark** (the night's tint), the night's own
  too; a Straylight never, since it is seen as the rules of light say.
- **Lamps burn where data says** (`data/rules/lamps.json`, `"lit": ["village"]`): only Hearthvale
  had lamp posts, so six were laid on the three countryside maps, two a map by the old road, and
  they are dead. A map is relit by adding its id to the list (N10). The homestead's lamp posts are
  the player's own and burn wherever he sets them; hearths, candles, torches and the marsh
  lanterns are as they were. For show only.
- **The dead lamp post is the lit post's own picture with its glass dark,** made by script, so it
  is plainly the same post.
- **No drop and no item icon changed:** drops are N11's numbers, scrap has no use until N6, and the
  cosiest icons are cosy by name too (N10, N11).
- **`Boss.EYE_AT` moved to the Vigil's lamp glass** ((0, -17) from its feet): where its gaze glows,
  draw only.
- **Art:** 90 generations, one call of 10 wasted (the people drawn at 16 px, not their 24). Nine
  colours joined the palette under `# creatures:` (276).

## The wasteland pivot, N6: zones, part one (2026-12-22; `docs/progress/N6-plan.md`)
Every one a working choice taken on the user's words "finish all milestones" and "finish the
game", **not the user's approval, and theirs to change.**
- **Three maps have a zone:** the South Field, the North Fields and the Old Wood (decision 17).
  Not the village, the marsh, the quarry, a dungeon, or his own land, which keeps its own rules.
- **A zone is a mask in the map's sketch,** never shown or named on the screen: no border, no
  claim, no map screen. A hand can redraw it; a test says whether it still holds.
- **The promise is the strong one:** walled up, a zone cuts off no cell outside it. (The task
  asked that each way in reach every other and every needed thing; cutting off nothing at all
  gives that and needs no list of what is needed.) N7 may build on any zone cell without a
  further check of the way through.
- **A zone keeps clear** the roads and a verge beside them, the ways in and two cells round them,
  everything that stands and the cells round it, every bank, cliff foot, stair and the map's edge.
  So no zone cell ever touches a wall or water, and he can always walk round what stands.
- **The zones are about a quarter to a third of each map** (295, 243 and 430 cells of 1,120,
  1,200 and 1,200), in patches. The North Fields' is the smallest: its middle is road, pasture
  and the shepherd's walk.
- **Scrub, thorn and rubble are the homestead's kinds** (`weeds`, `bush`, the rock `rock`), which
  N3 had already drawn as the wasteland's: no new rule and no new picture. **Rubble gives 2 stone**
  on a zone (a rock of his own land still gives 1).
- **Old timber is the one new kind,** back after 4 mornings: a breakable's `"returns"` may now be
  a number of days. The homestead's log (gone for good) and the countryside's branch and stump
  (back each morning) are as they were.
- **Scrap heaps are N4's searchable,** two more a map, not a thing to break: the game had a scrap
  heap already, searched by hand and filled again after three mornings.
- **Sparse:** 6 dead scrub, 3 thorn, 4 rubble, 3 old timber and 2 more heaps a map.
- **One plain shovel, no tiers,** made at the workbench from 4 Scrap and 2 Wood once Scrap is
  found: scrap's first use. Not found lying, not sold.
- **Digging is flat** (decision 16): the top off the one cell he faces. The cell stays level
  ground he walks on, is dug for good, and can't be dug twice. No pit, mound, height or layer;
  the mouse points at nothing.
- **Digging costs 3 energy** (the hoe's 2, the pickaxe's 2), eased by no skill, and is practice
  at nothing: no new skill.
- **What comes up is rolled once a cell** from the save's own number and the place: 46 in 100
  nothing but earth, 20 clay (1 or 2), 12 a stone, 8 scrap, 5 fibre, 4 chits (1 to 3), 2 wire, 1
  glass, 1 copper ore, 1 coal. It lies in the cell to be walked onto, so a full pack loses nothing.
- **Clay is the one new material,** with no use until N7. Earth itself is no item.
- **The save is still version 7:** `land.<area>` for a zone map, written only once something is
  done there; `dug` read with a default.
- **His own land is not dug:** the field is the hoe's, and the homestead has no zone.
- **Art:** one call of 10 generations (the shovel, clay, two tiles of dug earth, the shovel
  upright). No colour joined the palette (still 276).

## The wasteland pivot, N7: zones, part two (2026-12-22; `docs/progress/N7-plan.md`)
Every one a working choice taken on the user's words "finish all milestones" and "finish the
game", **not the user's approval, and theirs to change.**
- **B opens build mode on the three zone maps** as on his own land, and nowhere else. A thing is
  set down only on a cell of the zone; open ground the zone leaves out says the shovel's words,
  "This ground is kept clear."
- **The refusal anywhere else is reworded only as far as it became untrue:** "You can only build
  on your own land or out in the wilds." ("The wilds" is N6's word in the shovel's tip.)
- **All fifteen of the homestead's placeables may be set down in a zone:** no reason was found
  against any. A lamp post he made burns there; a sapling grows there.
- **Buildings, kits, sites, the herd and pastures stay on his own land:** "A building wants your
  own land."
- **Five new things, as data and pictures:** the Clay Wall, the Plate Wall, the Plank Door, the
  Field Chest and the Watch Fire. Each is one flat piece in one cell, as a fence is. **No roofs,
  nothing stacked, no height.**
- **Two kinds of wall.** The Plate Wall differs from the Clay Wall only in its look and its
  makings: its pictures came from the same call, so it was kept. Neither is "sturdier" in play:
  nothing wears and nothing breaks what he builds.
- **Walls join walls and doors, never fences** (`"joins": "wall"`); fences and gates join each
  other as before.
- **A door never blocks him, or anyone:** it is a gate that looks like a door. No lock, no key.
- **The Field Chest keeps 12 stacks, by map and cell,** opened with a right click in the game's
  own chest lists; it never holds coins, keys, quest things, kits, the flask or water. **It is
  taken up or moved only when empty.**
- **The Watch Fire burns at every hour** (a lamp post from dusk to dawn), its light breathing as
  the game's torches do and no more; one picture, nothing rising. **It boils Ditch Water** (the
  hearth's plain recipe, and only that: no dish is cooked out of doors).
- **The costs** (the plan's table): Watch Fire 4 Stone, 3 Wood, 2 Fibre; Clay Wall 2 Clay and 1
  Stone for two; Plank Door 3 Wood and 1 Scrap; Plate Wall 2 Scrap and 1 Wood for two; Field Chest
  6 Wood and 2 Scrap. The fire is known from the first day; the clay wall and the door once Clay
  is found; the plate wall and the chest once Scrap is found.
- **Clay's use is the Clay Wall; Scrap's are the Plate Wall, the door and the chest.** Engine
  Wire and Lamp Glass get no use here (N9's).
- **Stacks:** walls 198, the door 40, the chest and the fire 20.
- **What stands blocks at once; dug earth is built on; nothing is set down on scrub, rubble,
  timber, a thing lying to be picked up, a creature or the hero.** A sword's blow and what flies
  pass over a wall as over a fence: it is a thing in the way, not a wall of the map.
- **The shovel does not dig under what he has set down** ("Clear this first."): it is taken up
  first. (Found by a test; the other way round, building on dug earth, is allowed.)
- **What comes back never comes back onto what he built:** it waits until the cell is free.
- **Nothing locks him in:** build mode opens wherever he stands and takes a wall up; the hand
  moves one when the pack is full; 02:00 takes him home; no way in is a zone cell; and an area
  that loads with something built in his cell puts him on the nearest free one.
- **Monsters may be walled in or out,** and no monster's behaviour changes: none breaks or raids
  (the pivot's "not in"). What a monster drops behind a wall lies there until he takes it.
- **Drawing:** plain things by row and every shadow by one node; a node only for what gives
  light, grows or is used. For show nothing was meant to change: a thing's shadow is drawn
  before the things of every row, where it was drawn just before its own thing, and a shadow
  lies inside its own cell.
- **A map holds 500 things, lying and standing together** (`zones.json`'s `"most_things"`): the
  number the measure was made at: enough to wall or to pave the whole of the largest zone (430
  cells) once, not both. At the limit build mode says "This ground holds all it can. Take something up
  first." and the hand still moves things. **His own land has no limit,** as before.
- **The save is still version 7:** a zone map's `land` gains `lying`, `standing` and `chests`,
  each written only when there is something.
- **A field chest's lists are headed "Field Chest"** (the farmhouse's and the shed's stay
  "Storage Chest").
- **The help's building page was reworded to fit its box** with the wilds in it; one tip,
  `the_camp`.
- **Art:** one call of 10 generations (64 candidates; five used). Two colours joined the palette
  (`# camp:`; 278).

## The wasteland pivot, N8: one wide map (2026-12-22; `docs/progress/N8-plan.md`)
Built on the user's words "finish all milestones" and "finish the game". **Every line is a working
choice, not the user's approval, and theirs to change.**
- **The map is `ploughlands`, "The Ploughlands":** where the great ploughing engines stopped,
  east of the village. ("The Fallows" was dropped as too near the name of one of the games the
  user named.) One map, no insides, no dungeon.
- **It joins Hearthvale at the village's south-east corner** by a new stretch of road along rows
  32 and 33, over open ground where nothing stood. Every other edge of every old map either cut
  zone cells, met something standing or ran in sight of a Breaker. **The village was baked
  again** for those 44 cells of road; nothing in it moved.
- **One way in.** No quest, favour or part of the story needs the map.
- **80 by 45 cells, and kept at that size** though it loads in a fifth of a second (an old map
  in a tenth): it is the phase's "about four screens".
- **Half the map is zone (1,847 cells, 51 %), not "almost all".** N6's rules were kept whole (a
  zone cell has plain level ground on all eight sides and nothing near it), and the road, the
  yards, the water and the rise take the rest. **A rule of this map's own:** no strip of zone
  one cell wide.
- **What stands there:** the old road and five tracks; the west gate; eight dead lamp posts; a
  roofless waystation; a far steading with two fallen huts; the Cut (a ditch) and the Sump (a
  pond); the Lookout (the one rise); the Watch Line (five dead watch engines down the east
  edge, a sixth on the Lookout); the Great Plough at the road's end; a breaking yard; a dry
  water tower. The places' names are in documents only: nothing on the screen says them.
- **Great hulks are a new kind of thing to search (`hulk`, data only):** 4 picks, never back,
  the husk's table made richer in scrap and wire. Five on the map. No new item.
- **A hulk's picture is a node that only shows** (`Hulk`); the map makes its cells solid.
- **Seven hulks are N3's spare pictures, used as they came; one PixelLab call (10 generations)
  made the Great Plough.** Nothing with tyres, a motor car's shape or a warning sign was used.
- **No furrow tile:** the ground is the dry earth of every map.
- **To search: 22** (5 trunks, 4 husks, 6 heaps, 2 huts, 5 hulks).
- **Monsters: 11 by day** (6 Tampers, 3 Lampmoths, 2 Breakers) **and 6 more by night** (4 night
  moths, 2 night breakers), all kinds the game had, all off the zone, none by the way in. No
  Ram Engine there.
- **On the zone 39 things to clear for good** (18 dead scrub, 9 thorn, 12 rubble); **off it** 9
  old timber and 2 pots, which come back. Their places were scattered once by a seeded one-off
  script and are fixed text in the baker since.
- **Not there:** people, forage, critters, chests, pickups, heart pieces, doors, a well.
- **Half the old maps' scatter** of ground details: a barer place.
- **The tunes are `countryside` and the game's `night`** (a tune of its own is N11's).
- **The map holds 1,000 things** (`zones.json`'s `"most_by_area"`); the old maps keep 500.
  Measured at 500, 1,000 and 1,500: a frame is 3.7 ms at 1,000 by night and 5.0 at 1,500, and
  the plan's line was 4. **The plan's other line, a thing set down under 5 ms, is not held at
  any fill on this map** (about 6.5 ms, twice an old map's, because its rows are twice as
  wide); the limit was set by the frame's line alone and the drawing was left as N7 made it.
- **The signs' words:** "THE PLOUGHLANDS. The great ploughs stopped in their furrows. East: the
  road's end. West: Hearthvale." and "East: the Ploughlands. Nobody farms them now. Mind the
  road after dark."
- **The save is still version 7:** `land.ploughlands`, as every zone map's.
- **The tip `the_camp` shows on the Ploughlands too;** no other help or tip changed.
- **Tools:** the playtest scenarios `ploughlands`, `plough_full` and `plough_fires`; five perf
  spots and the measure of the camera crossing a map; capture shots 359 to 380.

## The wasteland pivot, N9: scavenged weapons (2026-12-23; `docs/progress/N9-plan.md`)
Built on the user's words "finish all milestones" and "finish the game". **Every line is a working
choice, not the user's approval, and theirs to change.**
- **Three weapons:** the Plough Blade (a short, broad, heavy blade ground from a dead plough's
  share), the Harrow Pike (a harrow's tine bound to a pole with Engine Wire) and the Spring Bow
  (an engine's leaf spring strung with Engine Wire), with **Shard Arrows** (arrows headed with
  Lamp Glass) for the bow. Farm and engine ironwork turned to weapons: no firearm, nothing with
  powder, nothing that glows or shoots light.
- **Each is a step up one way and a step down another,** so the old ones stay worth carrying.
  The Plough Blade: damage 4 (the Iron Sword 3), knockback 52, a slash of 0.38 s (0.30), 18 px
  long (20), twice the energy. The Harrow Pike: damage 3, knockback 40, 0.36 s, 28 px long,
  half as much energy again. The Spring Bow: damage 3 (the Bow 2), knockback 30, the arrow at
  220 (180), the arrow leaving 0.25 s in (0.15), the whole shot 0.60 s (0.45).
- **No old number changed:** no sword's, the Bow's, an attack's, a monster's or an energy
  cost's.
- **A weapon's length is its reach in all four attacks,** and its `effort` multiplies each
  attack's energy. A weapon that names neither is a sword as swords were (20 px, x1).
- **Each scavenged blade has a slot of its own on the item bar** (`"slot": "own"`); the sword's
  slot stays "his best sword". Not "a better sword in the sword's slot": the two blades differ
  in kind, and one slot would have the game choose by damage alone.
- **With a blade in hand the left click, Space and the item's key all swing it,** with all four
  attacks and the charge. With anything else in hand Space swings the sword. With no sword at
  all, Space swings his strongest blade.
- **The Spring Bow shoots only Shard Arrows, the Bow only Arrows.** Shard Arrows are made six
  at a time and stack to 60; nothing sells or drops them.
- **Made at the workbench's "Make" tab, each known once a thing is found:** the Plough Blade (6
  Scrap, 2 Iron Bars, 1 Wood; Scrap), the Harrow Pike (4 Scrap, 3 Engine Wire, 4 Wood, 1 Iron
  Bar; Engine Wire), the Spring Bow (5 Scrap, 4 Engine Wire, 2 Wood; Engine Wire), Shard Arrows
  x6 (1 Lamp Glass, 1 Wood; Lamp Glass). The lines 22 to 25 of "Make", after the Shovel.
- **One of each lies in the Ploughlands,** with twelve Shard Arrows by the bow: the Plough Blade
  at (62, 20) by the Great Plough, the Harrow Pike at (42, 37) in the breaking yard, the Spring
  Bow at (40, 10) and the arrows at (42, 10) on the Lookout. Each off the zone and a cell clear
  of it, off the road, on open ground, with nothing drawn over it.
- **Tilda sells and buys none of them; no person, quest or line names them** (N10).
- **He carries one of each weapon,** as of every thing that does not stack.
- **Both blades' pictures are on a sheet of their own** (`scrap_blades.png`, 64x64 frames, the
  grip in the middle); `sword.png` is untouched.
- **The Spring Bow is drawn over his own bow** through a shot (`held_bows.png`, made by script
  from his own frames); no hero frame changed.
- **A Shard Arrow in flight is the game's arrow with a wider pale head,** drawn in code.
- **The Plough Blade's and the Pike's icons are their own pictures made small;** PixelLab's
  icons of them were too dark. The Pike's pole was narrowed by script.
- **Three PixelLab calls, 35 generations** (the plan said one of about ten): blades to be
  turned to 32 angles had to be asked for at their own sizes.
- **No colour joined the palette** (278).
- **The save is still version 7:** items in the pack, four flags, names on the saved bar.
- **Facing down the Pike reaches one cell, as a sword does:** the paw's place in the down
  frames is the attacks' own and was left as it is. N11's to look at, with the Pike's spin
  (36 px round him).
- **Tools:** the playtest scenario `weapons` (the training yard, all three and both
  ammunitions); capture shots 381 to 393 and eighteen films.

## The wasteland pivot, N10: settlements and the new story (2026-12-23; `docs/progress/N10-plan.md`)
Built on the user's words "finish all milestones" and "finish the game". **Every line is a working
choice, not the user's approval, and theirs to change.**
- **The story of "the engines stopped".** The valley's wrights built engines that ploughed, dug,
  kept watch and lit the roads; one autumn they stopped in a day. Something came out of them, a
  black soot that puts out any lamp it touches: the Pall. Aldric the wright (the cosy game's Sir
  Aldric, now a maker) bound it under Hearthvale's chapel with four flames and set the Iron Vigil
  in the old keep to wake if it stirred. Where the Pall's soot lies no lamp holds a flame, which
  is why the roads' lamps are dead. No war, weapon, sickness or thing from our own world.
- **The engines do not start again,** in the story or after it. What the hero wins back is small
  and can be seen: lamps on the roads near home, and one more hearth in the valley.
- **The same shape, gate for gate.** The main quest keeps its id, its seven old steps and its four
  flags (`planted_first_crop`, `keep_gate_open`, `keep_warden_beaten`, `crypt_open`); the two
  dungeons keep their names, rooms, puzzles, monsters and numbers and get new reasons. The shown
  title is "One Hearth More".
- **The guide is five new steps between the first seed and Bram** (sweet water, Scrap, a Shovel
  and Clay, a Watch Fire, the gleaners' camp), **and never stands in the story's way:** Bram's
  gate is still the first seed, and a Vigil fallen in a guide step leads straight to the crypt.
  The cost: the journal can lag behind a player who hurries.
- **A step is done when he has ever held the thing** (the new condition `found`), not while he
  carries it. Chosen over `has_item` because a step must not come undone when the water is drunk
  or the Scrap is spent on the very Shovel the next step asks for.
- **Settlements, not sides.** One new settlement, the gleaners (Gleaner Maud and Nell, in the
  Ploughlands' waystation), and one man at the quarry (Liftkeeper Hod): three people, each a
  villager file, a conversation and a node. **A settlement's trust is its people's friendship
  added up,** read by the `friendship` condition in one opening of Maud's conversation (two marks
  with both). No reputation screen, number, bar or side; nothing is sold there; nobody hands
  over a weapon (they tell where N9's lie).
- **Ids never change.** `a_place_of_your_own`, `eggs_for_tilda`, `market_day`, `slime_bounty`,
  `homestead`, every flag and person: only shown words changed. A save part-way through the old
  story carries on (a fixture written by the game before the phase, and tests).
- **The twelve favours keep what they ask and give.** One thing moved: Oda's basket of eggs goes
  to Gleaner Maud, not Tilda, which sends the player east early and ties the two settlements. No
  favour was moved onto Scrap, wire, glass or clay: a hungry holdout asks for food, seed, coal
  and iron.
- **"Your farm" is "Your steading";** the farmhouse, coop, barn and shed keep their names.
- **After the ending the lamps on the South Field, the North Fields and the Old Wood burn**
  (`lamps.json`'s `"relit"`). For show: the night's monsters there are as they were. The
  Ploughlands stay dark, which leaves something for another year.
- **Left to N11:** the help pages, the tips, tunes, the scripted ten days and every number.

## The wasteland pivot, N11: sound, help and balance (2026-12-23 and 2026-12-24; `docs/progress/N11-plan.md`)
Built on the user's word "now finish every phase dont stop unless i tell you to or the game is
fnished". **Every line here is a working choice, not the user's approval, and theirs to change.**
- **Seven tunes of the wasteland's own, and the pack for the rest.** The pivot's plan asked for new
  tunes baked in code for the main places; the pack was the user's own request. Both are kept: the
  title, Hearthvale, the steading by day and by night, the countryside, the Ploughlands and the night
  play the new ones, the marsh, the quarry, the dungeons, the boss fights and the ending the pack's.
  `"plays": "baked"` on a line of `data/rules/music.json` is the whole of it: taken off, the pack's
  tune is back. Nobody has heard the seven.
- **A new player is pointed west in words only:** the tracker's first line, the first tip and a tip
  for one who walks the other way with nothing taken. No sign, arrow or marker.
- **Tips' ids stay** though their words change, since a save remembers them by id.
- **The ten days were played by four copies of the script at four times life's speed,** not one at
  life's speed: a single run says little about falls and finds, which chance decides. Two days and a
  part of a third were also played at life's speed.
- **Three numbers were changed, each on what the report shows** (`docs/progress/wasteland-balance-report.md`):
  thirst 4 an hour (was 2.5); Tilda buys Scrap for 1 chit; and **decision 7b: a fall in a fight
  costs a tenth of his chits, 30 at the most,** as a collapse does. He still wakes whole at the
  entrance, the same day, with his energy as it was. A hero with under ten chits loses nothing, and
  is told nothing of it.
- **Wire and Lamp Glass are still not bought,** and the Harrow Pike's spin, the Plough Blade's
  effort, the dig table and the unfed night are as they were.
- **The archers' cells on the quarry's floor 6 stand level with their shelves:** they were holes a
  hero could hop into and never leave. A fault put right, not a balance change, though those two may
  now shoot out over the edge more.

## The old city and the Hollows (2026-12-28; `docs/progress/old-city-plan.md`)
The user's request, word for word: "i want the game to be very similiar to fallout so the dungeons are
vaults and the buildings are from an old city suprise me". **The request is theirs; every choice of how
is a working choice, not their approval, and theirs to change.**
- **Sealed underground shelters are in,** which sets aside a line of the pivot's own list ("numbered
  shelters ... in any form"). They are called Hollows, have names and no numbers, and share no name,
  door, colour, mascot or screen with the game the user named. The rest of that list stands.
- **Hearthvale is the last lit street of an old brick city** (trams, about 1920), not a farming village.
- **The four dungeons keep their ids, rooms, puzzles, monsters, numbers and saves;** their pictures, shown
  names and words change.
- **One new area is proposed (the Tabby Hollow) and waits for the user's word.**

## The small version, a prototype (2026-12-28; `docs/progress/prototype-plan.md`)
The user's request, word for word: "scrap everything you have done and lets make a prototype a small
version of the game that is well polished and has all the mechanics make the game look excactly like the
images just have these three zones and the bunker is the cats home and has a garden but the city is
outside the bunker stop using pixellab and handcraft everything or find good assets that are free".
**The request is theirs; what follows are working choices, not their approval, and theirs to change.**
- **"Everything you have done" was read as the old city's work of the same day,** and that is undone
  (5d2e6f0). The big game was not deleted; the old city plan above is set aside.
- **A project of its own in `prototype/`,** not a mode of the big game: other sizes, other pictures, and
  a save folder of its own, so no save of the big game can be touched. Godot ignores a folder that holds
  its own `project.godot`, so the big game never loads it.
- **Every picture is drawn by a script,** dot by dot, from the three pictures looked at and measured, and
  never copied from them. No PixelLab. No free assets were needed, so nothing was downloaded.
- **The sounds, the tunes and the typefaces are the big game's own** (its code made them).
- **"All the mechanics" was read as one of each kind,** not every item, animal, building and dungeon.
- **The boss's hurts last from night to night,** and what lies on the ground is kept, so that nothing the
  story needs can be lost.

## The small version is the main game (2026-12-28)
The user, asked whether it should be from now on: "Yes, make it main". **That is their decision; how it was
carried out is working choices, theirs to change:**
- **The big game is kept, not deleted or moved,** and nothing more is planned for it. Its rules, `CLAUDE.md`
  as it was, are `docs/BIG_GAME.md`.
- **The main game stays in `prototype/`.** Moving it to the top of the repository would mean moving the big
  game out of the way, for a tidier path and nothing the player sees.
- **Its project keeps its first name** (`config/name`), because the saves' folder is called after it.
- **It stays at three zones** until the user asks for more, as they first asked.

## The cat world (2026-12-28; `docs/progress/cat-world-plan.md`)
The user asked for a new story (their words are in the plan), then "create concept art fyrst", and chose "Old
street, future ruins", "In new places too" and "One comes with you". After the pictures: "Yes, build it".
**Those are theirs; what follows are working choices, not their approval, and theirs to change.**
- **Two old rules are lifted by their story:** a nuclear war is now the cause, and far-future weapons that shoot
  are in. The rest of the list of what is not taken from other games stands.
- **Built in four steps, each shown before the next,** not all at once: the save must keep loading, and they can
  turn it at each step.
- **The new enemies keep the old ones' ways of fighting,** timing, reach and numbers. Only what they look like and
  are called is new, so the fights are as they were when the user played.
- **Ids, flags and quest steps keep their old names,** so a save from before the story goes on and
  `State.VERSION` stays 1. The price is that `sweeper` means the stray, `clock` the Tall One, and so on.
- **A beaten stray runs away.** It is a cat, and the goal is to bring cats together, so it is not killed.
- **The garden's sun is a machine that has gone out,** and its core is in the Tall One: the old ending, told anew.
- **The bunker's rooms are left as they were,** because step 3 rebuilds them.

## 2026-12-28 — The crew at home, and the one who comes along (step 2 of the cat world)

The user: "start on the crew in the bunker", after choosing "One comes with you". **What follows are working
choices, not their approval, and theirs to change.**
- **Whoever comes along does no work that day,** so asking them is a choice and not only a gain.
- **Nobody of the crew dies.** They sit down and get up again, because the goal is to bring cats together.
- **Only strays go for the crew.** The other three enemies keep their fights with him as the user played them.
- **They go for the shardback and the Tall One only when a blow can hurt those,** so a companion never clinks away
  and never wakes the shardback into a charge he did not ask for.
- **They are never in his way:** he walks through them, and a door or a heap comes before them under his hand. At
  home they are solid where they stand, never where something must be used; a check walks every hour.
- **They walk home by set points through the rooms,** not by finding their way: three rooms and a stair need no more.
- **The great door waits until he has spoken to Old Bram,** who used to give the shield out in the street.
- **Saves go to version 2.** "Speak to Old Bram" and "look outside" changed places in the main quest; an older save on
  either goes to the one it still has to do, and later ones stay where they are.

## 2026-12-28 — The plan table, the kitchen and the food pot (step 3 of the cat world, the first piece of three)

The user asked "what is the goal of the game and what is the game loop?", said "Yes, draw it up" to the proposal and
"With the food pot" to building it. **What follows are working choices, not their approval, and theirs to change.**
- **Three pieces, each played before the next.** They have seen the loop only on paper; it can turn at each piece.
- **An empty pot stops the work and hurts nobody.** The need should send him out, not punish him for a bad day.
- **Raw berries and mushrooms don't fill the pot.** Counted, they alone fed everybody and the garden was for nothing.
- **Hazel's hot dish counts as one portion,** so it can't be put back in the pot to feed everybody for nothing.
- **The works still to come are on the plan from the start,** so the goal can be seen; they say they are not ready.
- **The water is a work, not a thing made at the bench,** and a save that had the old pipes keeps the water.
- **Bram tells of the plan after the Tall One,** so the first day stays as it was when the user played it.
- **Saves go to version 3.** An older one gets a pot with 12 portions, and the errand if Old Bram has told of the Tall One.

## 2026-12-28 — The star forge, the closed room and the sun (step 3 of the cat world, the second piece of three)

The user, asked whether to play the first piece before more was built: "Build the next group". **What follows are working
choices, not their approval, and theirs to change.**
- **A part of the plan opens when the one before it stands,** as the plan they were shown says; the sun is open from the start.
- **The sun takes 2 copper bars and 4 glow wire,** as shown. He is told before he needs them, and never loses the core over it.
- **The star forge still takes ore and a power cell for each bar.** What it saves is the night.
- **Soot was a stray:** the first sign that those outside can come in. He carries, for all to see, and what he drags in is what
  the third part will want.
- **Fern mends when spoken to,** as often as he likes, and gives nothing else. A medicine to carry would be a new thing to
  look after, which nobody asked for.
- **Both come the morning after their work,** as Hazel did, and wait at the door until they are spoken to.
- **Whoever sits down is up in half the time once there is a sick bed,** as shown ("up sooner").
- **Saves go to version 4,** so that a game with the first part done is given the new errand.

## 2026-12-28 — The light, the school and the feast (step 3 of the cat world, the last piece of three)

The user, asked whether to build it: "Build the last group". **What follows are working choices, not their approval, and
theirs to change.**
- **The light works at the tram, by night only.** By day the street is as the user knows it. A stray runs from it as a
  beaten one does; nothing is hurt by it.
- **The Tall One walks past it,** as past the ward beacons, or a lamp would take the sting out of the last fight.
- **Dot and Button come together, a morning after the light,** and do no work. A shelter puts everybody to use; a home has
  room for two who only play and learn.
- **Pip's lessons cost him nothing:** what he was asked to do is done all the same, so a school is never a loss.
- **The feast is laid from the plan table and comes last of all.** It waits for the light, the school and all nine, so nobody
  can be missing from the ending.
- **It is always held as the sun's day ends,** however late he lays the table, so it looks as the picture did.
- **Nothing is lost by the feast.** Nobody eats from the pot that night, whoever was hungry is fed, and play goes on.
- **The last page tells what he did,** not a grade: how many cats, which day, wild things driven off, dishes cooked.
- **Saves go to version 5,** so that a game with the second part done is given the new errand.
