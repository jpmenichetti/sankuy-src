# Levels

A level is a plain text file in this folder. One character is one tile, and
one tile is one step of walking (one world unit).

| Character | Meaning |
|---|---|
| `#` | Wall (blocks walking and sight) |
| `.` | Floor (grass) |
| `~` | Water (blocks walking, you can see across it) |
| `o` | Flat stone in the water (walkable). Put them side by side, not only corner to corner, or Ulun can't get across. |
| `T` | Tree (blocks walking and sight). Each tree stands a little off its tile's middle, with its own height and shade |
| `Y` | Tall, narrow tree |
| `y` | Young, small tree |
| `X` | Dry tree: grey, bare, a few branches and no crown |
| `Q` | Old dry tree with a thick trunk: a charging deer crashes into it |
| `R` | Rock (blocks walking and sight) |
| `P` | Where Ulun starts. Exactly one per level. |
| `E` | Where a poisoned deer starts. As many as you like. |
| `C` | Heart chest (blocks walking, you can see over it). Its name goes in `chests` in the companion file. |
| `=` | Crop row, green (walkable) |
| `%` | Crop row, grey and dry (walkable) |
| `-` | Fence (blocks walking, you can see through it) |
| `O` | Well (blocks walking, you can see over it) |
| `N` | A villager stands here. Who it is goes in the companion file. |
| `>` | Exit. Touching `>` tiles are one exit. Where it leads goes in the companion file. |
| `A` | Altar with the dull sword on it (blocks walking, not sight). Its scene goes in `altar` in the companion file. |
| `G` | Broken stone guardian (blocks walking, not sight). It is mirrored so its blade points at the altar. |
| `D` | Sealed wall (blocks walking and sight) until a sun carving opens it. |
| `S` | Floor button (drawn as floor; what it does goes in the companion file). |
| `*` | Sun carving on a wall (blocks walking and sight). Which `D` walls it opens goes in `carvings`. |
| `:` | Dirt trail (walkable) |
| `b` | Bush (blocks walking, you can see over it) |
| `g` | Tall grass (walkable) |
| `s` | Tree stump (blocks walking, you can see over it) |
| `w` | Stack of firewood (blocks walking, you can see over it) |

`K B` are for later milestones. For now they are drawn as floor.

## The companion file

A map with villagers, exits or a story scene has a second file with the same
name and `.json` at the end: `farm.txt` goes with `farm.json`. Cells are written
as `[line, column]`, counted from 1, the same way the on-screen messages name
them. Every `N` and every exit (`>`) needs an entry. A mistake shows as a
message in the top-left corner that names the file and the cell, and the map
still opens.

| Field | What it does |
|---|---|
| `title` | Name shown in the top-left corner |
| `time_of_day` | Light preset: the name of a file in `config/time_of_day/`, such as `morning`. Or a list, for a map whose light follows the story: `[{"preset": "morning"}, {"preset": "dusk", "when": ["seen:shrine_first_memory"]}]`. The last one whose flags fit is used, and the first one when none does |
| `look` | `ancient` (ruin stone) or `house`. Left out, a map lit by `interior_dark` is ancient |
| `water_grey` | How grey the water is, from 0 to 1. Or a list like the one for `time_of_day`: `[{"value": 1}, {"value": 0, "when": ["seen:shrine_scale"]}]` |
| `ambience` | `["stream_loop"]`: background sounds that repeat while Ulun is here (`stream_loop`, `wood_wind_loop`) |
| `music` | The piece that plays on this map: a name from `assets/audio/music/` without `.ogg`, or a list like `[{"piece": "grey_wood"}, {"piece": "sankan", "when": ["seen:shrine_first_memory"]}]`, where the last entry whose `when` and `unless` pass wins. The `guardian` entry takes a `music` of its own for the fight. No field means silence |
| `grey_ground` | `{"at": [19, 34], "radius": 4, "falloff": 3}`: dead grey ground around a cell, whose rocks inside `radius` are drawn as old standing stones. Or around a rectangle, with `"cells": [[a, b], [c, d]]` instead of `at`: only the ground turns grey |
| `green_rows` | `[{"cells": [[a, b], [c, d]], "when": ["seen:shrine_first_memory"]}]`: grey crop rows (`%`) in the rectangle that are green while the flags fit |
| `checkpoints` | `[{"cells": [[a, b], [c, d]], "return": [e, f]}]`: once Ulun has stepped into the rectangle (two corners), he comes back at `return` when he falls. The last one entered counts. With none he comes back at `P`. Optional `when` and `unless` |
| `chests` | `[{"at": [13, 28], "id": "wood_path"}]`: every `C` needs an entry with a name no other chest in the game has. An opened chest stays open for good |
| `resting_places` | `[{"at": [8, 40], "kind": "stone"}]`: where Ulun can close his eyes and get his hearts back. `kind` is `stone` (on a patch that is still green), `bench` or `bed` (which also covers the tile to its right). It needs a floor tile and blocks walking, not sight |
| `enemies` | `[{"at": [9, 20], "id": "leader", "look": "stag", "herd": "clearing"}]`: gives the deer on an `E` a name, so it stays healed for good (a deer in a herd only once the whole herd is healed), and optionally other pictures and a herd. `wakes_after` names a scene it stands still until, and `healed_scene` one that plays once it is healed. An `E` with no entry is an ordinary deer that comes back when Ulun falls |
| `herds` | `[{"id": "clearing", "wait": [[7, 32]], "gather": [[12, 42]], "leave": [24, 35], "show": [10, 48]}]`: deer that fight in steps, in the order `enemies` lists them. Healed ones go to a `wait` cell. When all are healed they meet at the `gather` cells, look back, run to `leave`, and the camera shows `show` |
| `npcs` … `walk_in`, `walk_off` | On a villager. `"walk_in": [11, 7]`: until its scene has been seen, it comes walking from that cell. `"walk_off": {"after": "village_kalnal_after", "to": [13, 38]}`: after that scene it walks there and is gone |
| `chests` … `seen_scene` | On a chest: a scene that plays once, the first time the cone finds it closed. `opened_scene` plays once after it was opened |
| `shrine_door` | `{"cells": [[8, 46], [8, 50]]}`: `#` tiles on one line, drawn as the shrine's door. With `"body": [[a, b], [c, d]]`, the `#` tiles behind it are drawn as the shrine's building; its top and right sides should lie on the map's edge. `link` names the carvings that are its eyes: it opens when the gold cone is on all of them at once. `one_eye_scene` plays when an eye first shuts again, `hint_scene` when the player is stuck, and `opens_scene` once it is open. The exit in its mouth needs `"when": ["door:<map>:<link>"]` and `"hidden_as": "#"` |
| `fallen_pillar` | `{"at": [9, 51], "button": [13, 49]}`: a pillar that blocks walking and sight, and the floor button (an `S` tile) that sends it into the ground for good. |
| `writing` | `{"cells": [[30, 5], [30, 14]], "scene": "name", "scratched_scene": "name"}`: `#` tiles on one line whose writing only the gold cone shows. `scene` plays when he first finds it, `scratched_scene` when the cone is held on the last third. With `"again_scenes": ["one", "two", "three"]` Ulun can read each line again from close by, after its first time |
| `examine` | `[{"at": [30, 19], "kind": "toys", "scene": "name"}]`: something Ulun can look at. `kind` is `toys`, `struggle` or `drawings`. Drawings need a wall behind them: from two tiles left of the spot to one right of it |
| `watching_hall` | `{"statues": [[21, 29]], "raise": [[a, b], [c, d]], "lift": [[a, b], [c, d]], "ahead": [e, f], "back": [g, h], "raised_scene": "name", "lifted_scene": "name"}`: statues that move only outside the cone, and stop halfway when it touches them. In the `raise` rectangle their heads go up; in `lift` Ulun looks at `ahead`, the blades go up, and he turns to `back` |
| `guardian` | `{"at": [11, 43], "cells": [[6, 43], [16, 56]], "home": [14, 45], "watch": [11, 48], "wakes_scene": "name", "hint_scene": "name", "falls_scene": "name"}`: the stone guardian. It kneels at `at` until Ulun comes near, fights inside `cells`, and rests at `home` once healed, while Ulun stands at `watch` |
| `seal` | `{"cells": [[10, 42], [12, 42]], "needs": ["flag"]}`: `D` tiles in one column, drawn as the great round seal with a sun carving in its middle. The carving works once the `needs` flags are set |
| `scale_basin` | `{"at": [11, 36], "scene": "name", "taken_scene": "name", "memory_scene": "name", "to": "wood", "arrive": "from_shrine"}`: the scale in its stone basin. `scene` holds the look that clears it. Then Ulun walks to it and takes the scale, `taken_scene` plays, `memory_scene` follows, and after that Ulun is on the map `to` |
| `drinking_deer` | `[{"at": [9, 24], "faces": [10, 23], "look": "stag", "when": ["flag"]}]`: healed deer that stand and drink, looking toward the cell `faces`. Only to be seen: nothing can fight them |
| `npcs` … `sits_when` | On a villager next to water: `["flag"]`. Once these flags are set, he sits on the edge with his bucket |
| `closer` | `1.8`: how much closer than usual the camera is on this map |
| `furniture` | `[{"at": [4, 7], "kind": "table"}]`, for a map with the look `house`. `kind` is `table`, `stool`, `hearth`, `jars` (these block walking), `shelf`, `window` (both need a wall above them on the map) or `rug` |
| `night` | `{"scene": "house_sword_to_wall", "stand": [5, 4], "sword": [6, 3], "bedside": [3, 3]}`: the cells of the chapter's last image: where Ulun stands to put the sword down, where it leans, and where he gets into bed. It needs a `bed` in `resting_places`. After `scene` the game starts again |
| `grants_sword` | `true` lets Ulun attack from the start (the deer clearing) |
| `start_scene` | Dialog scene played the first time the map opens in a game |
| `intro_from` | Name of an arrival: the first time, Ulun starts there and walks to `P` before the start scene |
| `start_look` | A cell `[line, column]` Ulun looks toward as the start scene plays. With it, the first time on the map begins black and the cone opens like an eye, and the look and move hints follow |
| `arrivals` | Named spots where Ulun can land: `{"from_farm": [12, 3]}`. Never on a `>` |
| `exits` | `{"at": [16, 46], "to": "village", "arrive": "from_farm"}`. `at` is any tile of the exit. Optional `when` and `unless` (story flags), `hidden_as` and `closed_as` (the tile drawn while it isn't open) |
| `npcs` | `{"at": [10, 28], "id": "Ñay", "scenes": [{"scene": "after", "when": ["has_sword"]}, {"scene": "before"}]}`. The first scene whose flags fit is played. `when` and `unless` next to `id` decide whether the villager is on the map at all |
| `carvings` | `{"at": [3, 12], "opens": [[5, 12], [6, 12]], "scene": "name"}`: a `*` and the `D` walls it opens when the gold cone rests on it. `scene` is optional. Every `*` needs an entry. With `"link": "eyes"` instead of `opens`, it is one eye of the `shrine_door` with that link Optional `"seen_scene"` plays once, the first time the cone finds the carving, while none of its `"seen_unless"` flags are set. |
| `wall_carving` | `{"at": [4, 11], "width": 3}`: a large serpent cut into the wall (`#`) whose south face the camera sees. `at` is the middle tile. The wall there is kept bare. |
| `worn` | `[{"at": [7, 8], "radius": 1.6}]`: patches of bare, trodden earth (cell and size in tiles). Wells, exits and house doors get their own without being listed. |
| `ground` | `{"dryness": 0.3, "greenness": 0.0, "flowers": 0.5}`: how this map's grass looks. `dryness` and `greenness` go from 0 to 1; `flowers` is how many flowers next to the usual (1), up to 5. Every part is optional. |
| `buildings` | `[{"cells": [[4, 7], [7, 13]], "variant": 1}]`: a block of `#` tiles (two corners) drawn as a house instead of a plain wall. `variant` is 1, 2 or 3 (three roof shapes), or 4 (Ñay's long low house). With `"lit_when": ["flag"]` its front windows are lit once those flags are set. Every cell of the block must be `#`; it still blocks walking and sight. |
| `hidden_areas` | `{"reveal": "carving:ruins:27,3", "sections": [{"cells": [[11, 5], [12, 31]], "enter": [[10, 29], [12, 31]]}]}`: stone hides these cells until the `reveal` flag is set (a carving's flag is `carving:<map>:<column>,<line>`, counted from 0). Then each section (a rectangle of the real map, two corners) appears when Ulun first steps into its `enter` rectangle (the whole section when left out) and stays. With `"at_once": true` a section shows as soon as the stone goes. Sections must not overlap and must not hold props (`D`, `*`, `A`, `G`); a chest is fine |
| `altar` | `{"at": [4, 20], "scene": "ruins_find_sword", "unless": ["has_sword"]}`: what pressing Interact at the `A` plays |
| `triggers` | `{"cells": [[a, b], [c, d]], "scene": "name"}`: two corners of a rectangle. Plays once when Ulun steps in; with `"repeat": true`, every time he walks in. Optional `when` and `unless`. Optional `"look_at": [4, 11]` turns Ulun toward that cell while the scene plays. |

The light, the water, the crop rows and who is present are read when the map
opens, so nothing changes in front of the player.

A villager's `id` is a name from `dialog/terms.json`. Its pictures are found
from it: `Ñay` uses `assets/characters/nay_front.png` and `nay_side.png`.

## Changing a map that saved games know

A saved game remembers the map by its file name, and remembers opened walls,
carvings and chests by map name and cell. Renaming a map, or moving a carving
or a chest, breaks games saved before the change: that needs a higher save
version and a conversion in `scripts/save/save_store.gd`.

## Which way is up?

The top-left character of the file is the world's corner. Columns run toward
+X and rows run toward +Z. With the game's camera, the **top of the text
points to the upper left of the screen**, and the left edge of the text
points to the lower left.

## Seeing an edit

The level is read when the game starts. Save the file and restart the game.
If something is wrong (a missing or doubled `P`, a strange character), a
message in the top-left corner names the line and column.

The map that opens is set by `start_level` in `config/level.tres` (add
`@arrival_name` to land on a named arrival). In the game, F6 jumps to the next
map in `dev_maps` (`config/debug.tres`) and F7 gives or takes the sword.
F8 jumps to the next part of the chapter, with the right story and sword; the
parts are in `config/chapter_parts.json`.
