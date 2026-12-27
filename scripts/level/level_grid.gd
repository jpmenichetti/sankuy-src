extends RefCounted
## A level read from a text grid in levels/. Pure parsing, no nodes.
## One character per tile; see levels/README.md for the legend.
## Column c, row r is the tile centered at world (c + 0.5, 0, r + 0.5).

const FLOOR := "."
const WALL := "#"
const WATER := "~"
## A flat stone in the water. Walkable.
const STEPPING_STONE := "o"
const TREE := "T"
const ROCK := "R"
const START := "P"
## A poisoned deer's starting spot. Drawn as floor; the game spawns the deer.
const ENEMY := "E"
## A heart chest (which: the map's companion file). Blocks walking, not sight.
## Drawn as floor with the chest on it.
const CHEST := "C"
## Crop rows: green, and grey and dry. Walkable.
const CROP := "="
const CROP_GREY := "%"
## A fence and a well block walking but not sight.
const FENCE := "-"
const WELL := "O"
## A villager's spot (who: the map's companion file). Drawn as floor; the game
## places the villager.
const NPC := "N"
## One tile of an exit. Touching exit tiles are one exit (where to: the
## companion file). Walkable.
const EXIT := ">"
## A dirt trail (walkable) and the small village details: a bush, a tree stump
## and a stack of firewood block walking (not sight); tall grass is walkable.
const TREE_TALL := "Y"
const TREE_YOUNG := "y"
const TREE_DRY := "X"
const TREE_THICK := "Q"
const TRAIL := ":"
const BUSH := "b"
const TALL_GRASS := "g"
const STUMP := "s"
const FIREWOOD := "w"
## The altar the sword rests on. Blocks walking, not sight.
const ALTAR := "A"
## A broken stone guardian. Blocks walking, not sight.
const GUARDIAN := "G"
## A sealed wall that a sun carving opens. Blocks walking and sight until open.
const SEALED := "D"
## A sun carving on a wall. Blocks walking and sight.
const CARVING := "*"
## Everything that can't be walked on.
const BLOCKS_WALKING := [WALL, WATER, TREE, TREE_TALL, TREE_YOUNG, TREE_DRY, TREE_THICK, ROCK, FENCE, WELL, BUSH, STUMP, FIREWOOD, ALTAR, GUARDIAN, SEALED, CARVING]
## A button in the floor (what it does: the companion file). Drawn as floor.
const SWITCH := "S"
## Legend characters that later milestones build. Until then they are floor.
const LATER := {
	"K": "key", "B": "push block",
}

var source := ""
var width := 0
var height := 0
## One string per row, padded to the width, with only the tile characters
## (. # ~ o T R = % - O N > A G D *).
var rows: Array[String] = []
var starts: Array[Vector2i] = []
## Deer starting spots, in reading order (row by row, left to right).
var enemies: Array[Vector2i] = []
## Cells with something from the companion file that blocks walking.
var occupied: Array[Vector2i] = []
## Heart chests (C), in reading order.
var chests: Array[Vector2i] = []
## Floor buttons (S), in reading order.
var switches: Array[Vector2i] = []
## Villager spots (N), in reading order.
var npcs: Array[Vector2i] = []
## Every exit tile (>), in reading order.
var exit_cells: Array[Vector2i] = []
## The altar (A), broken guardians (G), sealed walls (D) and sun carvings (*),
## in reading order.
var altars: Array[Vector2i] = []
var guardians: Array[Vector2i] = []
var sealed_cells: Array[Vector2i] = []
var carvings: Array[Vector2i] = []
var errors: Array[String] = []
## The ground's last painting, so a map that changes during play repaints
## only around what changed (see Ground.painted).
var ground_paint := {}
var warnings: Array[String] = []
var notes: Array[String] = []


## Parses level text. `source` names the file in messages.
static func parse(text: String, source_name: String = "level") -> RefCounted:
	var grid: RefCounted = (load("res://scripts/level/level_grid.gd") as GDScript).new()
	grid.source = source_name
	grid._parse(text)
	return grid


## Reads levels/<name>.txt, from `levels_dir` first when given, else from the
## packed copy. Returns the parsed grid; a missing file gives an error on it.
static func load_level(level_name: String, levels_dir: String = "") -> RefCounted:
	var file := level_name + ".txt"
	var path := ""
	if levels_dir != "" and FileAccess.file_exists(levels_dir.path_join(file)):
		path = levels_dir.path_join(file)
	elif FileAccess.file_exists("res://levels/" + file):
		path = "res://levels/" + file
	if path == "":
		var grid: RefCounted = (load("res://scripts/level/level_grid.gd") as GDScript).new()
		grid.source = file
		grid.errors.append("%s: the level file was not found in the levels folder" % file)
		return grid
	return parse(FileAccess.get_file_as_string(path), file)


func is_valid() -> bool:
	return errors.is_empty()


func start_cell() -> Vector2i:
	return starts[0] if not starts.is_empty() else Vector2i.ZERO


## The exits: each is the list of touching exit tiles (up, down, left, right),
## in reading order, and the exits are listed by their first tile.
func exit_groups() -> Array[Array]:
	var groups: Array[Array] = []
	var seen := {}
	for start in exit_cells:
		if seen.has(start):
			continue
		var group: Array[Vector2i] = []
		var queue: Array[Vector2i] = [start]
		seen[start] = true
		while not queue.is_empty():
			var cell: Vector2i = queue.pop_back()
			group.append(cell)
			for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var next: Vector2i = cell + step
				if not seen.has(next) and tile_at(next.x, next.y) == EXIT:
					seen[next] = true
					queue.append(next)
		group.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
		groups.append(group)
	return groups


func tile_at(column: int, row: int) -> String:
	if row < 0 or row >= height or column < 0 or column >= width:
		return WALL
	return rows[row][column]


static func world_position(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, 0.0, cell.y + 0.5)


## Every cell drawn with one of `tiles`, in reading order.
func cells_with(tiles: Array) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in height:
		for x in width:
			if tile_at(x, y) in tiles:
				out.append(Vector2i(x, y))
	return out


## True for a cell someone could stand on. A sealed wall counts as closed.
func is_open_floor(cell: Vector2i) -> bool:
	return not tile_at(cell.x, cell.y) in BLOCKS_WALKING and not cell in chests and not cell in occupied


## A small open floor with the start in the middle, used behind an error
## message so the camera, cone and keys still work.
static func fallback() -> RefCounted:
	var lines: Array[String] = []
	for r in 15:
		var line := ".".repeat(15)
		if r == 7:
			line[7] = START
		lines.append(line)
	return parse("\n".join(lines), "fallback")


func _parse(text: String) -> void:
	var lines := Array(text.replace("\r", "").split("\n"))
	for i in lines.size():
		lines[i] = String(lines[i]).rstrip(" \t")
	while not lines.is_empty() and lines.back() == "":
		lines.pop_back()
	if lines.is_empty():
		errors.append("%s: the level is empty" % source)
		return
	height = lines.size()
	for line in lines:
		width = maxi(width, String(line).length())
	var later_seen := {}
	for r in height:
		var line: String = lines[r]
		var out := ""
		for c in line.length():
			var ch := line[c]
			match ch:
				FLOOR, WALL, WATER, STEPPING_STONE, TREE, TREE_TALL, TREE_YOUNG, TREE_DRY, TREE_THICK, ROCK, CROP, CROP_GREY, FENCE, WELL, TRAIL, BUSH, TALL_GRASS, STUMP, FIREWOOD:
					out += ch
				NPC:
					npcs.append(Vector2i(c, r))
					out += ch
				EXIT:
					exit_cells.append(Vector2i(c, r))
					out += ch
				ALTAR:
					altars.append(Vector2i(c, r))
					out += ch
				GUARDIAN:
					guardians.append(Vector2i(c, r))
					out += ch
				SEALED:
					sealed_cells.append(Vector2i(c, r))
					out += ch
				CARVING:
					carvings.append(Vector2i(c, r))
					out += ch
				START:
					starts.append(Vector2i(c, r))
					out += FLOOR
				CHEST:
					chests.append(Vector2i(c, r))
					out += FLOOR
				SWITCH:
					switches.append(Vector2i(c, r))
					out += FLOOR
				ENEMY:
					enemies.append(Vector2i(c, r))
					out += FLOOR
				_:
					out += FLOOR
					if LATER.has(ch):
						if not later_seen.has(ch):
							later_seen[ch] = true
							notes.append("%s: '%s' (%s) at line %d, column %d comes in a later milestone; drawn as floor" % [source, ch, LATER[ch], r + 1, c + 1])
					else:
						warnings.append("%s: unknown character '%s' at line %d, column %d, drawn as floor" % [source, ch, r + 1, c + 1])
		if line.length() < width:
			warnings.append("%s: line %d is %d characters, shorter than the widest line (%d); padded with floor" % [source, r + 1, line.length(), width])
			out += FLOOR.repeat(width - line.length())
		rows.append(out)
	if starts.is_empty():
		errors.append("%s: no player start 'P' found" % source)
	elif starts.size() > 1:
		var spots: Array[String] = []
		for cell in starts:
			spots.append("line %d, column %d" % [cell.y + 1, cell.x + 1])
		errors.append("%s: %d player starts 'P' found (%s); keep only one" % [source, starts.size(), " and ".join(spots)])
