# Levels

A level is a plain text file in this folder. One character is one tile, and
one tile is one step of walking (one world unit).

| Character | Meaning |
|---|---|
| `#` | Wall (blocks walking and sight) |
| `.` | Floor (grass) |
| `~` | Water (blocks walking, you can see across it) |
| `T` | Tree (blocks walking and sight). Each tree stands a little off its tile's middle, with its own height and shade |
| `Y` | Tall, narrow tree |
| `y` | Young, small tree |
| `X` | Dry tree: grey, bare, a few branches and no crown |
| `R` | Rock (blocks walking and sight) |
| `P` | Where Ulun starts. Exactly one per level. |
| `E` | Where a poisoned deer starts. As many as you like. |
| `=` | Crop row, green (walkable) |
| `%` | Crop row, grey and dry (walkable) |
| `-` | Fence (blocks walking, you can see through it) |
| `O` | Well (blocks walking, you can see over it) |
| `N` | A villager stands here. Who it is goes in the companion file. |
| `>` | Exit. Touching `>` tiles are one exit. Where it leads goes in the companion file. |
| `A` | Altar with the dull sword on it (blocks walking, not sight). Its scene goes in `altar` in the companion file. |
| `G` | Broken stone guardian (blocks walking, not sight). It is mirrored so its blade points at the altar. |
| `D` | Sealed wall (blocks walking and sight) until a sun carving opens it. |
| `*` | Sun carving on a wall (blocks walking and sight). Which `D` walls it opens goes in `carvings`. |
| `:` | Dirt trail (walkable) |
| `b` | Bush (blocks walking, you can see over it) |
| `g` | Tall grass (walkable) |
| `s` | Tree stump (blocks walking, you can see over it) |
| `w` | Stack of firewood (blocks walking, you can see over it) |

`C K D B S * A G` are for later milestones. For now they are drawn as floor.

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
| `time_of_day` | Light preset: `morning` or `interior_dark` (files in `config/time_of_day/`) |
| `grants_sword` | `true` lets Ulun attack from the start (the deer clearing) |
| `start_scene` | Dialog scene played the first time the map opens in a game |
| `intro_from` | Name of an arrival: the first time, Ulun starts there and walks to `P` before the start scene |
| `arrivals` | Named spots where Ulun can land: `{"from_farm": [12, 3]}`. Never on a `>` |
| `exits` | `{"at": [16, 46], "to": "village", "arrive": "from_farm"}`. `at` is any tile of the exit. Optional `when` and `unless` (story flags), `hidden_as` and `closed_as` (the tile drawn while it isn't open) |
| `npcs` | `{"at": [10, 28], "id": "Ñay", "scenes": [{"scene": "after", "when": ["has_sword"]}, {"scene": "before"}]}`. The first scene whose flags fit is played |
| `carvings` | `{"at": [3, 12], "opens": [[5, 12], [6, 12]], "scene": "name"}`: a `*` and the `D` walls it opens when the gold cone rests on it. `scene` is optional. Every `*` needs an entry |
| `worn` | `[{"at": [7, 8], "radius": 1.6}]`: patches of bare, trodden earth (cell and size in tiles). Wells, exits and house doors get their own without being listed. |
| `ground` | `{"dryness": 0.3, "greenness": 0.0, "flowers": 0.5}`: how this map's grass looks. `dryness` and `greenness` go from 0 to 1; `flowers` is how many flowers next to the usual (1), up to 5. Every part is optional. |
| `buildings` | `[{"cells": [[4, 7], [7, 13]], "variant": 1}]`: a block of `#` tiles (two corners) drawn as a house instead of a plain wall. `variant` is 1, 2 or 3 (three roof shapes). Every cell of the block must be `#`; it still blocks walking and sight. |
| `hidden_areas` | `{"reveal": "carving:ruins:27,3", "sections": [{"cells": [[11, 5], [12, 31]], "enter": [[10, 29], [12, 31]]}]}`: stone hides these cells until the `reveal` flag is set (a carving's flag is `carving:<map>:<column>,<line>`, counted from 0). Then each section (a rectangle of the real map, two corners) appears when Ulun first steps into its `enter` rectangle (the whole section when left out) and stays. Sections must not overlap and must not hold props (`D`, `*`, `A`, `G`) |
| `altar` | `{"at": [4, 20], "scene": "ruins_find_sword", "unless": ["has_sword"]}`: what pressing Interact at the `A` plays |
| `triggers` | `{"cells": [[a, b], [c, d]], "scene": "name"}`: two corners of a rectangle. Plays once when Ulun steps in. Optional `when` and `unless` |

A villager's `id` is a name from `dialog/terms.json`. Its pictures are found
from it: `Ñay` uses `assets/characters/nay_front.png` and `nay_side.png`.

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
