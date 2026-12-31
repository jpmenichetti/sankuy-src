extends RefCounted
## The data side of changing maps: reads a map's grid and companion together,
## falls back to a small open floor when the grid is broken, works out where
## Ulun arrives, and which exits are open or hidden for the story so far.
## Pure, no nodes; the game builds the nodes.

const Grid := preload("res://scripts/level/level_grid.gd")
const Companion := preload("res://scripts/level/map_companion.gd")


## Reads levels/<map_name>.txt and .json. Returns {"grid", "companion",
## "messages"}: every problem as a line for the screen. A broken grid gives
## the fallback floor and no companion.
static func load_map(map_name: String, levels_dir: String = "") -> Dictionary:
	var messages: Array[String] = []
	var grid: RefCounted = Grid.load_level(map_name, levels_dir)
	messages.append_array(grid.errors)
	messages.append_array(grid.warnings)
	var companion: RefCounted
	if grid.is_valid():
		companion = Companion.load_for(map_name, grid, levels_dir)
		messages.append_array(companion.messages)
	else:
		grid = Grid.fallback()
		companion = Companion.parse("", grid, "fallback.json")
	return {"grid": grid, "companion": companion, "messages": messages}


## True when levels/<map_name>.txt can be found.
static func exists(map_name: String, levels_dir: String = "") -> bool:
	var file := map_name + ".txt"
	return (levels_dir != "" and FileAccess.file_exists(levels_dir.path_join(file))) or FileAccess.file_exists("res://levels/" + file)


## Splits "village@from_ruins" into ["village", "from_ruins"].
static func split_spec(spec: String) -> Array[String]:
	var parts := spec.split("@", true, 1)
	return [parts[0], parts[1] if parts.size() > 1 else ""]


## Where Ulun lands: the named arrival, else the map's start 'P'. A name the
## map doesn't have adds a message and lands on the start.
static func arrival_cell(grid: RefCounted, companion: RefCounted, arrival: String, map_name: String, messages: Array[String]) -> Vector2i:
	if arrival == "":
		return grid.start_cell()
	if companion.arrivals.has(arrival):
		return companion.arrivals[arrival]
	messages.append("%s.json: there is no arrival called \"%s\"; landing on the start 'P' instead" % [map_name, arrival])
	return grid.start_cell()


## True when the exit works for this story: every `when` flag set and no
## `unless` flag set.
static func exit_active(entry: Dictionary, story: RefCounted) -> bool:
	return story.passes(entry["when"], entry["unless"])


## The tiles to draw instead of an exit's own: `hidden_as` while its `when`
## flags aren't all set, `closed_as` once an `unless` flag is set. A cell ->
## character dictionary for the level builder.
static func exit_overrides(companion: RefCounted, story: RefCounted) -> Dictionary:
	var out := {}
	for entry in companion.exits:
		var tile := ""
		if not story.passes(entry["when"], []):
			tile = entry["hidden_as"]
		elif not story.passes([], entry["unless"]):
			tile = entry["closed_as"]
		if tile != "":
			for cell in entry["cells"]:
				out[cell] = tile
	var hole: Dictionary = companion.stairs_hole
	if not hole.is_empty() and story.passes(hole["when"], hole["unless"]):
		var state := "C" if not hole["collapsed"].is_empty() and story.passes(hole["collapsed"], []) else "H"
		for y in range(hole["min"].y, hole["max"].y + 1):
			for x in range(hole["min"].x, hole["max"].x + 1):
				out[Vector2i(x, y)] = state
	return out


## The overrides this map may change to while it is being played: for each
## story flag its exits or stairs hole wait on and that isn't set yet, what they
## would be with it. The game builds those levels ahead of time.
static func coming_overrides(companion: RefCounted, story: RefCounted) -> Array[Dictionary]:
	var flags := {}
	for entry in companion.exits:
		for flag in entry["when"] + entry["unless"]:
			flags[flag] = true
	var hole: Dictionary = companion.stairs_hole
	for list: String in ["when", "unless", "collapsed"]:
		for flag in hole.get(list, []):
			flags[flag] = true
	var now := exit_overrides(companion, story)
	var out: Array[Dictionary] = []
	for flag: String in flags:
		if story.has(flag):
			continue
		var then: RefCounted = story.get_script().new()
		then.start_from(story.all_flags() + [flag])
		var overrides := exit_overrides(companion, then)
		if overrides != now and not overrides in out:
			out.append(overrides)
	return out


## The active exit under a cell, or an empty dictionary.
static func exit_under(companion: RefCounted, cell: Vector2i, story: RefCounted) -> Dictionary:
	var entry: Dictionary = companion.exit_at(cell)
	if not entry.is_empty() and exit_active(entry, story):
		return entry
	return {}


## The first trigger under a cell whose scene hasn't been seen (or repeats) and
## whose conditions pass, or an empty dictionary.
static func trigger_under(companion: RefCounted, cell: Vector2i, story: RefCounted) -> Dictionary:
	for trigger in companion.triggers:
		if cell.x < trigger["min"].x or cell.x > trigger["max"].x or cell.y < trigger["min"].y or cell.y > trigger["max"].y:
			continue
		if (story.seen(trigger["scene"]) and not trigger.get("repeat", false)) or not story.passes(trigger["when"], trigger["unless"]):
			continue
		return trigger
	return {}
