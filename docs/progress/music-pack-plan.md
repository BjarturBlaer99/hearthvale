# The music from xDeviruchi's pack (plan)

The user's request, 2026-12-01: "https://xdeviruchi.itch.io/16-bit-fantasy-adventure-music-pack use
this as the music".

**This plan builds nothing yet.** It is for the user's review: what the pack is and what its
licence allows (section 1), the game's tunes today (section 2), which track plays where
(section 3), how it would be built (section 4), the decisions to make (section 5, each with a
recommendation), the steps, tests and files (sections 6 to 8), and what `CLAUDE.md` should say
after it (section 9). Nothing is downloaded yet.

## 1. The pack

Read on 2026-12-01 from the itch.io page, its Bandcamp player and the pack's
"Documentation & License" PDF (linked from the page, on Google Drive).

- **"16-Bit Fantasy & Adventure" by Marllon Silva (xDeviruchi),** released 2025-01-19: 22
  SNES-style tracks written as one JRPG soundtrack (towns, a forest, dungeons, battles, a shop,
  the title, the ending). Made in Furnace Tracker; the page is marked "No generative AI was used".
- **Price: "Name your own price".** The author, in the comments: the album is free and the $10
  shown is a suggestion. One file: `xDeviruchi - 16 bit Fantasy & Adventure (2025).zip`, **565
  MB**, from the page's "Download Now".
- **Inside** (from the PDF): stereo, 44.1 kHz, 16-bit, in folders: "Loopable + oneshot" (WAV and
  OGG, with the loop points written in each file as `LOOPSTART` / `LOOPLENGTH`), "Separated Files
  (Intro & Loopable)", and "mp3 (loop2x + 10s fadeout)" for videos.

### The licence (the PDF's section 2, in short)

- **Allowed:** commercial and non-commercial use in games, trailers, streams and videos; the
  music **embedded in a finished game** sold or given away on stores, "provided that the music is
  not sold, distributed, or accessed separately from the project itself".
- **Allowed edits:** minor, functional ones: looping, fading, trimming, syncing, volume, EQ,
  technical adjustments. Nothing that changes the composition.
- **Not allowed:** redistribution: the music, as it came or with minor edits, "may not be
  redistributed, shared, uploaded, or resold"; a soundtrack release (a game's OST on Steam or
  Bandcamp included); AI training or data use of any kind; claiming authorship; blockchain or
  crypto use. The licence is non-exclusive, individual and non-transferable.
- **Credit:** the page says credit is "not mandatory, but highly appreciated"; the PDF says it
  must be given "when credits are present or reasonably possible", as **"Music by Marllon Silva
  (xDeviruchi)"**, with a link to the composer's YouTube channel (https://www.youtube.com/xdeviruchi)
  in the documentation or end credits where possible.

**What this means here: Hearthvale's repository is public on GitHub**
(`BjarturBlaer99/hearthvale`, checked with `gh repo view`). Committing the pack's files and
pushing would put them where anyone can download them apart from the game: that is "uploaded"
and "accessed separately". So **the pack's files must stay out of git** (decision M1). A game
built and exported from this folder carries them inside it, which the licence allows.

### The tracks and their loops (the PDF's last page)

| # | Track | Length | Loops? Loop starts at / lasts (s) |
|---|---|---|---|
| 1 | Falling Apart (Prologue) | 2:38 | no |
| 2 | Title Theme | 2:13 | no |
| 3 | Definitely Our Town | 3:03 | 23.106 / 74.483 |
| 4 | Silent Forest | 3:03 | 0 / 85.807 |
| 5 | Battle 1 | 2:26 | 10.760 / 62.608 |
| 6 | Victory! | 1:21 | 8.501 / 32.0 |
| 7 | Port Town | 2:52 | 2.135 / 76.800 |
| 8 | Shop | 1:57 | 0 / 53.615 |
| 9 | Battle 2 | 2:17 | 0.63 / 63.278 |
| 10 | Lost Shrine | 3:16 | 0 / 92.957 |
| 11 | The Mighty Kingdom | 2:15 | 11.503 / 54.715 |
| 12 | Frozen Abyss | 2:37 | 0 / 73.410 |
| 13 | Decisive Battle 1 - Don't Be Afraid | 3:45 | 0.167 / 107.502 |
| 14 | Tales of Firelight Town | 2:34 | 2.675 / 71.287 |
| 15 | Peaceful Night | 0:11 | no (a short piece) |
| 16 | The Calm Before The Storm | 2:58 | 2.438 / 83.267 |
| 17 | Decisive Battle 2 - The Calamity | 3:05 | 13.846 / 82.308 |
| 18 | Never Give Up | 0:08 | no (a short piece) |
| 19 | Where The Winds Roam | 2:22 | 0.639 / 66.032 |
| 20 | The Journey | 2:07 | no |
| 21 | Final Battle - For Love | 3:46 | 36.416 / 92.600 |
| 22 | The Final of The Fantasy | 4:05 | 5.337 / 114.667 |

(Lengths are the Bandcamp player's, which plays each a little past its loop, twice through.)
The PDF also gives each loop in samples at 44.1 kHz; those are the numbers the game would use.

## 2. The game's tunes today

Nine tunes (`Audio.MUSIC`), each baked by `tools/audio/make_audio.gd` (`SONGS`) to
`audio/music/<id>.wav`, 22050 Hz mono, and looped whole by `Audio.play_music()`:

| Tune | Where it plays |
|---|---|
| `village` | Hearthvale, the shop, the Elder's and the weaver's houses; **also the title and the ending screens** |
| `countryside` | the North Fields, the South Field, the Old Wood |
| `night` | out of doors from 20:00, everywhere but the farm (`AreaController.NIGHT_TUNE`) |
| `marsh` | Willowmere |
| `mine` | the Old Quarry's hall and every floor (the lava cavern too, `quarry_10`) |
| `homestead` | the farm by day, the farmhouse, the coop, the barn, the shed |
| `homestead_night` | the farm from 20:00 (`night_music`) |
| `dungeon` | the cistern, the ruin cellar, the keep, the crypt |
| `boss` | every boss while it is awake (`ArenaBoss.fight_music`; the Warden, the Shade and the rest) |

## 3. Which track plays where (decisions M3 and M4)

**I chose by the tracks' names and the pack's own description, not by ear:** I can't listen to
them. The user can, on the itch.io page's player, before approving; changing one later is one
line of data.

| Tune | Recommended track | Why | Others that could do |
|---|---|---|---|
| `village` | 3 Definitely Our Town | the pack's town theme | 14 Tales of Firelight Town, 7 Port Town |
| `countryside` | 19 Where The Winds Roam | out on the open land | 4 Silent Forest |
| `night` | 4 Silent Forest | the quietest long track; loops from its start | (the pack has no night tune: 15 Peaceful Night is 11 s) |
| `marsh` | 16 The Calm Before The Storm | a still place where the wisps rise | 10 Lost Shrine, 4 Silent Forest |
| `mine` | 12 Frozen Abyss | deep under the ground | 10 Lost Shrine |
| `homestead` | 14 Tales of Firelight Town | warm and homely, and not the village's | 7 Port Town |
| `homestead_night` | 4 Silent Forest (as `night`) | the pack has one quiet track | keep the farm's own baked night tune |
| `dungeon` | 10 Lost Shrine | the pack's dungeon | 12 Frozen Abyss |
| `boss` | 13 Decisive Battle 1 - Don't Be Afraid | a boss is a decisive fight | 5 Battle 1, 17 Decisive Battle 2 |

**Three places the pack has a track of its own for, which today borrow another tune (M4):**

| New tune | Where | Track |
|---|---|---|
| `title` | the title screen (today `village`) | 2 Title Theme (no loop: it plays through and starts again) |
| `ending` | the ending screen (today `village`) | 22 The Final of The Fantasy |
| `final_boss` | the Shade in the crypt, the last fight (today `boss`) | 21 Final Battle - For Love (its own `fight_music`) |

**Not used:** 1 Falling Apart (Prologue), 5 Battle 1, 6 Victory!, 7 Port Town, 8 Shop, 9 Battle 2,
11 The Mighty Kingdom, 15 Peaceful Night, 17 Decisive Battle 2, 18 Never Give Up, 20 The Journey.
Some would suit moments the game has no music for (Shop in Tilda's shop, Peaceful Night on
going to bed, Never Give Up on a collapse, Victory! when a boss falls), but each is a new thing
the game does, so none is in this plan. Say so if any is wanted.

## 4. How it would be built

- **The pack's files stay out of git (M1).** The OGGs the game plays go to
  `audio/music/xdeviruchi/` under their own names, and `.gitignore` leaves that folder out (with
  the `.import` files Godot writes beside them). Only the tracks in use are copied there, from the
  pack's "Loopable + oneshot" OGG folder; the zip and the rest stay outside the project.
- **Which track each tune plays is data:** a file `data/rules/music.json` names, for each tune,
  its file, its loop start and loop length in samples (the PDF's numbers), and its gain in
  decibels. A small pure class reads it (`MusicTracks`, `core/audio/`), with unit tests.
- **`Audio.play_music()`** plays the tune's pack file when it is there, as an
  `AudioStreamOggVorbis` looped at its loop start (`loop_offset`), so an intro plays once and the
  rest repeats. Where the pack's file runs past the loop's end, the end is held by the stream's
  own length in beats (`bpm` and `beat_count`, which Godot uses to cut an OGG's loop short); step
  1 checks this in Godot 4.7.2 first, and if the files already end at the loop's end it isn't
  needed. The gain is the player's `volume_db`; the Music setting works as now.
- **When a pack file is missing, the baked tune plays** (`audio/music/<id>.wav`, as today). So a
  fresh clone of the repository, another machine, another session's worktree and the tests all
  still have music, and nothing breaks. The new tunes fall back to the tune they borrow today
  (`title` and `ending` to `village`, `final_boss` to `boss`).
- **`make_audio.gd` keeps baking the nine tunes** as that fallback (M8). It writes only
  `audio/music/<id>.wav` and never into `audio/music/xdeviruchi/`; a test holds that. The
  sound effects are baked as they are.
- **The credit (M7):** "Music by Marllon Silva (xDeviruchi)" in a small line at the foot of the
  title screen and on the ending screen; the line, the YouTube link and the licence's terms in
  `docs/ASSETS.md`.
- **No save change, no new setting,** no change to when a tune starts or stops (a tune still
  changes at once, as today, with no fade).

## 5. Decisions for the user

Each has a recommendation; "Approve as recommended" takes them all.

- **M1. Where the pack's files live.** The repository is public, and the licence forbids
  uploading the music.
  - **Recommended: on this computer only,** in `audio/music/xdeviruchi/`, left out of git; the
    baked tunes play wherever the files aren't. The zip can always be downloaded again.
  - Or: make the GitHub repository private and commit them. Even private, the licence's "shared,
    uploaded" makes this doubtful, and it changes who can see the whole project.
- **M2. Who downloads it.**
  - **Recommended: you do,** from the page's "Download Now" (pay what you like, or nothing), and
    tell me where the zip is. I take only the OGGs in use from it.
  - Or: I download it in the built-in browser at no price, once you say yes here (565 MB, the
    file named above, from itch.io), into a new folder outside the project.
- **M3. The tracks for the nine tunes:** **recommended as in section 3's first table**, or name
  your own after listening.
- **M4. The title, the ending and the last boss get the pack's own tracks** (three new tunes,
  each one line of data and one line where it is asked for): **recommended yes.** Or keep them as
  they are (the village's tune and the boss's).
- **M5. Format and loops: recommended the pack's OGGs from "Loopable + oneshot",** looped at the
  PDF's points so an intro plays once. (WAV would be about ten times larger, some 10 MB a
  minute; the separated intro and loop files need two players for one tune.)
- **M6. Loudness: recommended each track levelled by measurement** to the baked tunes' loudness
  as you hear them today (one gain each, in the data), so the Music setting means what it did and
  the sound effects stay above the music. Or play them at the pack's own level.
- **M7. The credit: recommended at the foot of the title screen and on the ending screen,**
  "Music by Marllon Silva (xDeviruchi)", and in `docs/ASSETS.md` with the YouTube link. Or only
  on the ending screen.
- **M8. The baked tunes: recommended kept** as the fallback wherever the pack's files are
  missing (the tool still bakes them). Or retire them, and a clone without the pack is silent.

## 6. The steps

One step, stopped for review at its end:

1. Take the OGGs in use from the zip (only those; nothing from the zip runs) and look at each:
   length, rate, channels, the loop tags in the file against the PDF's table.
2. Check in Godot 4.7.2 that an OGG loops at `loop_offset` and, if needed, ends its loop at the
   beat length; measure each track's loudness against the baked tunes.
3. `.gitignore`, `data/rules/music.json`, `MusicTracks`, `Audio.play_music()` with the fallback,
   the new tunes if approved (title, ending, the Shade's `fight_music`), the credit lines.
4. `docs/ASSETS.md` (each file, its source, the licence), `docs/DECISIONS.md` (the user's
   decisions, the rule "no external audio" changed for music), `docs/TECH_DESIGN.md` §13, a LOG
   line, all tests passing (`--continue`, exit 0), one commit of the code and docs (never the
   music), not pushed, and a short summary for the user. The user listens in play: tests can't.

## 7. The tests

- `MusicTracks` (unit): every tune in `Audio.MUSIC` has an entry; each names a file in the
  pack's folder; loop start and length are whole samples, the start before the end; a gain is
  within reason; the fallback of each new tune is a baked tune.
- **Every tune in `Audio.MUSIC` loads:** the pack's file where it is present (an OGG with the
  loop set as the data says, at least as long as its loop's end) and the baked WAV everywhere,
  so the test passes on a clone without the pack, and checks the pack's files where they are.
- `Audio.play_music()` chooses the pack's stream when its file is there and the baked one when
  not (the folder is a setting the test can point elsewhere).
- `make_audio.gd`'s songs are the baked fallback tunes and it never names a path in the pack's
  folder.
- The title and ending screens ask for `title` and `ending`, and the Shade for `final_boss`, if
  M4 is approved; the area-to-tune test (`sound_test.gd`) stays as it is.
- The credit line is on the title and ending screens.

## 8. The files

- New: `data/rules/music.json`, `core/audio/music_tracks.gd`, `tests/core/audio/music_tracks_test.gd`.
- Changed: `.gitignore`, `autoload/audio.gd` (shared with other sessions' uncommitted work: only
  my own hunks are committed), `tests/world/sound_test.gd`, `ui/title_screen.gd` / `.tscn`,
  `ui/ending_screen.gd` / `.tscn`, the Shade's scene, `docs/ASSETS.md`, `docs/DECISIONS.md`,
  `docs/TECH_DESIGN.md`, `docs/progress/LOG.md`.
- On this computer only, never in git: `audio/music/xdeviruchi/*.ogg` (eight to eleven tracks).

## 9. What `CLAUDE.md` should say after it (for the coordinator)

- "Sound and fonts are made in code" becomes: **sound effects and fonts are made in code; the
  music is xDeviruchi's "16-Bit Fantasy & Adventure"** (`data/rules/music.json` says which track
  plays where, with its loop and gain), its OGGs in `audio/music/xdeviruchi/`, **never committed**
  (the licence forbids uploading them and the repository is public), and the baked tunes in
  `audio/music/*.wav` play wherever a pack file is missing. `make_audio.gd` still bakes them and
  never writes in the pack's folder.
- A test that wants a tune loads it through `Audio` (or `MusicTracks`), not as
  `audio/music/<id>.wav`.
- The credit line "Music by Marllon Silva (xDeviruchi)" stays on the title and the ending.
