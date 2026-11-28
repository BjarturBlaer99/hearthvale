# PixelLab style probes, 2026-11-28

Made for `docs/progress/pixellab-art-plan.md` (section 3). Nothing here is in the game; Godot ignores
`art/`. 24 generations of the Pixel Apprentice plan.

| Folder or file | Tool and settings | Cost |
|---|---|---|
| `people/frame_00..63.png` | `create_1_direction_object`, object `6e391b59-e8e6-4809-80a7-31959b2af6ed`, 16 px, the trial wanderer's south and east as style pictures; slots 0-7 the eight villagers (Bram, Tilda, Wenna, Pip, Rolf, Oda, Edda, Henrik), 8-19 slime, slime wide, bat, wisp, goblin front and back, hen, sheep, cow, butterfly, dummy, hen pecking, then more; the slots past 31 were filled by the tool | 10 |
| `items/frame_00..63.png` | the same tool, object `7d43dec6-096b-45e9-8e4a-e636dc67feba`, the wanderer's south as style; 64 named items and props in the order of the call (sword ... sprinkler) | 10 |
| `wanderer-v3-24/` | `create_character` v3, 24 px, character `ffe981dc-bf5c-4e48-8a8f-c5b60af45ba4` | 2 |
| `walk-16/0..5.png` | `animate_character`, template `walking`, south, on the trial's 16 px wanderer `ecd21e1f-f700-4213-abcb-37216b39fca6` | 1 |
| `tileset/grass_path.png`, `.json` | `create_topdown_tileset` standard, 16 px, dirt path (lower) to meadow grass (upper), tileset `b8ad1f7b-7245-4690-9b32-aa0f7c0dac03` | 1 |
| `sheet_*.png`, `mock_scene.png` | laid out by a script (no generation): the candidates at 4x, the scene at 3x on the tileset; `sheet_items_props_in_pack_palette.png` is the items brought onto the pack's 53 colours by nearest colour | 0 |
