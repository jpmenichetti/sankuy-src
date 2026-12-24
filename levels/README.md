# Levels

A level is a plain text file in this folder. One character is one tile, and
one tile is one step of walking (one world unit).

| Character | Meaning |
|---|---|
| `#` | Wall (blocks walking and sight) |
| `.` | Floor (grass) |
| `~` | Water (blocks walking, you can see across it) |
| `T` | Tree (blocks walking and sight) |
| `R` | Rock (blocks walking and sight) |
| `P` | Where Ulun starts. Exactly one per level. |
| `E` | Where a poisoned deer starts. As many as you like. |

`N C K D B S > *` are for later milestones. For now they are drawn as floor.

## Which way is up?

The top-left character of the file is the world's corner. Columns run toward
+X and rows run toward +Z. With the game's camera, the **top of the text
points to the upper left of the screen**, and the left edge of the text
points to the lower left.

## Seeing an edit

The level is read when the game starts. Save the file and restart the game.
If something is wrong (a missing or doubled `P`, a strange character), a
message in the top-left corner names the line and column.

The level that opens is set by `start_level` in `config/level.tres`.
