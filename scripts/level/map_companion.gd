extends RefCounted
## The companion file next to a map (levels/farm.json beside farm.txt): who
## stands where, where the exits lead, what plays when Ulun steps somewhere.
## Pure parsing and checking against the grid, no nodes. Every problem becomes
## a line in `messages` that names the file and the [line, column] of the
## cell, and the map still loads.
##
## Cells are written as [line, column], counted from 1 like the level
## messages. See levels/README.md for every field.

const Grid := preload("res://scripts/level/level_grid.gd")

## Tiles an exit may be drawn as while it is hidden or closed.
const DRAW_AS := [".", "#", "~", "T", "R", "=", "%", "-", "O"]
const DeerTerrain := preload("res://scripts/enemies/deer_terrain.gd")
const Presets := preload("res://scripts/autoload/config_store.gd")
const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")
const Music := preload("res://scripts/audio/music.gd")
const HouseInterior := preload("res://scripts/props/house_interior.gd")
const RESTING_KINDS := ["stone", "bench", "bed"]
const LOOKS := ["ancient", "house"]

var source := ""
var title := ""
## A time-of-day preset name, or "" for the scene's own light. With a list, the
## first preset of it. Setting it by hand replaces the list.
var time_of_day := "":
	set(value):
		time_of_day = value
		times_of_day.clear()
## The presets this map goes through, each {preset, when, unless}. Empty when
## the map has only one. See preset_for.
var times_of_day: Array[Dictionary] = []
## The pieces of music this map goes through, each {piece, when, unless}.
## Empty for silence. See music_for.
var music: Array[Dictionary] = []
## What the map is built of: "ancient" (ruin stone), "house", or "" to go by
## its light (a map lit by interior_dark is ancient).
var look := ""
## How grey the water is, 0 to 1, each {value, when, unless}. See grey_water_for.
var water_grey: Array[Dictionary] = []
## Grey crop rows that turn green: each {min, max, when, unless}.
var green_rows: Array[Dictionary] = []
## Where Ulun comes back after falling: each {min, max, back (a cell), when, unless}.
var checkpoints: Array[Dictionary] = []
## The deer that have a name: each {cell, id, look, herd, wakes_after (a scene
## it stands still until, or ""), healed_scene (played once it is healed, or "")}.
var enemies: Array[Dictionary] = []
## The herds: each {id, wait (cells), gather (cells), leave (cell), show (cell)}.
var herds: Array[Dictionary] = []
## {min, max, body: {min, max} or empty, link, one_eye_scene, hint_scene,
## opens_scene}, or empty: the wall tiles the shrine's door covers, those of the
## building behind it, the carvings (by their link) that are its eyes, and what
## is said when an eye shuts again, when the player is stuck and when it opens.
var shrine_door: Dictionary = {}
## {min, max, scene, scratched_scene, again_scenes}, or empty: the wall tiles with writing only
## the gold cone shows.
var writing: Dictionary = {}
## Things to look at: each {cell, kind, scene}.
var examine: Array[Dictionary] = []
## {statues (cells), raise and lift ({min, max}), ahead and back (cells),
## raised_scene, lifted_scene}, or empty: the statues that move while nobody looks.
var watching_hall: Dictionary = {}
## {cell (where it kneels), min, max (its room), home (where it goes once healed),
## watch (where Ulun stands then), wakes_scene, hint_scene, falls_scene}, or empty.
var guardian: Dictionary = {}
## {min, max, needs (flags)}, or empty: the sealed-wall tiles the great round
## seal covers. The carving on it works once the flags are set.
var seal: Dictionary = {}
## {cell, scene (the scale clears), memory_scene, to (a map), arrive}, or empty:
## the basin with the first scale, and where Ulun is after the memory.
var scale_basin: Dictionary = {}
## How much closer the camera is on this map; 2 shows half as much.
var closer := 1.0
## What stands in a room with the look "house": each {cell, kind}.
var furniture: Array[Dictionary] = []
## {scene, stand (where Ulun leans and turns the sword), sword (where it leans),
## bedside}, or empty: the cells of the chapter's last image. It needs a bed.
var night: Dictionary = {}
## Healed deer that drink at the water, only to be seen: each {cell, look, faces
## (a cell), when, unless}.
var drinking_deer: Array[Dictionary] = []
## {cell: Vector2i, button: Vector2i}, or empty: the pillar in front of a door
## eye, and the floor button (S) that lowers it.
var fallen_pillar: Dictionary = {}
## True for maps where Ulun can attack from the start (the deer clearing).
var grants_sword := false
## Scene played when the map first loads in a game.
var start_scene := ""
## Name of the arrival spot Ulun walks in from to the start 'P' before the
## start scene plays, the first time he is on this map. Empty: he just starts at P.
var intro_from := ""
## The cell Ulun looks toward as the map opens with its start scene, or null to
## face the nearest villager. A map with one opens like an eye from black.
var start_look: Variant = null
## Named arrival spots: name -> cell (column, row, counted from 0).
var arrivals := {}
## Each: {cells: Array[Vector2i], to, arrive, when, unless, hidden_as, closed_as}.
var exits: Array[Dictionary] = []
## Each: {cell: Vector2i, id, scenes: Array[{scene, when, unless}], when, unless,
## walk_in (the cell it comes walking from until its scene has been seen, or
## null), walk_off ({after (a scene), to (a cell)}, or empty: it then leaves)}.
## sits_when (flags: it sits at the edge of the tile, by the water)}.
## The villager is on the map only while its own `when` and `unless` pass.
var npcs: Array[Dictionary] = []
## Each: {min: Vector2i, max: Vector2i, scene, when, unless, look_at (the cell
## Ulun turns to while the scene plays, or null)}.
var triggers: Array[Dictionary] = []
## Each: {cell: Vector2i, opens: Array[Vector2i], link, scene, when, unless,
## seen_scene (plays once when the cone finds it, or ""), seen_unless}. A
## sun carving and the sealed walls (D) it opens, or the door it is an eye of.
var carvings: Array[Dictionary] = []
## {cell: Vector2i, scene, when, unless}, or empty: what pressing Interact at
## the altar plays.
var altar: Dictionary = {}
## {cell: Vector2i (the middle wall tile), width (tiles)}, or empty: a large
## serpent carved into a wall.
var wall_carving: Dictionary = {}
## Cells where rubble falls when a scene says so.
var rubble: Array[Vector2i] = []
## Each: {reveal: String, sections: Array[{min, max, enter_min, enter_max, at_once
## (it shows as soon as the stone goes)}]}. Stone
## that hides parts of the map until the `reveal` flag is set (a carving's flag).
var hidden_areas: Array[Dictionary] = []
## {center: Vector2i (its first corner), half: Vector2 (tiles), radius: float, falloff: float}, or empty:
## grey, dry ground that fades out over `falloff` tiles beyond `radius`. Around
## one cell (`half` is zero) it is the ring of old stones: the rocks within
## `radius` are the ring. Around a rectangle it is only grey ground.
var grey_ground: Dictionary = {}
## Wall blocks drawn as houses. Each: {min, max, variant (1 to 3)}.
var buildings: Array[Dictionary] = []
## Which plant grows where: { "min": cell, "max": cell, "kind": "beans" | "squash" }.
var crop_areas: Array[Dictionary] = []
## The unnamed villagers: {design, mode ("walk" or "stay"), route (cells),
## palette ([green, blue] colors), scale, scene}.
var crowd: Array[Dictionary] = []
## {min: Vector2i, max: Vector2i, when, unless, collapsed: Array[String]}, or
## empty: the hole with steps going down toward the top line of its rectangle
## (north). It is open while its `when` flags are set; once all `collapsed`
## flags are set it is shown caved in.
var stairs_hole: Dictionary = {}
## The heart chests: each {cell, id, seen_scene (plays once when the cone finds
## it, or ""), opened_scene (plays once after it was opened, or "")}.
var chests: Array[Dictionary] = []
## Where Ulun can rest: each {cell, kind ("stone", "bench" or "bed")}.
var resting_places: Array[Dictionary] = []
## Sounds that play over and over while Ulun is on this map.
var ambience: Array[String] = []
var messages: Array[String] = []
## How the grass of this map looks: dryness and greenness (0 to 1), and how
## many flowers it has (1 is the usual).
var ground := {"dryness": 0.0, "greenness": 0.0, "flowers": 1.0}
## Patches of bare earth: {center: Vector2i, radius: float}.
var worn: Array[Dictionary] = []

const KNOWN_FIELDS := ["title", "time_of_day", "grants_sword", "start_scene", "intro_from", "start_look", "arrivals", "exits", "npcs", "triggers", "carvings", "altar", "rubble", "hidden_areas", "grey_ground", "stairs_hole", "buildings", "crowd", "crop_areas", "worn", "ground", "look", "water_grey", "green_rows", "checkpoints", "enemies", "chests", "resting_places", "ambience", "herds", "shrine_door", "fallen_pillar", "writing", "examine", "watching_hall", "guardian", "seal", "scale_basin", "closer", "furniture", "night", "drinking_deer", "wall_carving", "music"]
const EXAMINE_KINDS := ["toys", "struggle", "drawings"]


## Reads and checks `json_text` against the grid. An empty text means the map
## has no companion file. `source_name` is the file name used in messages.
static func parse(json_text: String, grid: RefCounted, source_name: String) -> RefCounted:
	var companion: RefCounted = (load("res://scripts/level/map_companion.gd") as GDScript).new()
	companion.source = source_name
	companion._parse(json_text, grid)
	return companion


## Reads levels/<level_name>.json, from `levels_dir` first when given, else
## from the packed copy. A missing file is fine for a map that needs none.
static func load_for(level_name: String, grid: RefCounted, levels_dir: String = "") -> RefCounted:
	var file := level_name + ".json"
	var path := ""
	if levels_dir != "" and FileAccess.file_exists(levels_dir.path_join(file)):
		path = levels_dir.path_join(file)
	elif FileAccess.file_exists("res://levels/" + file):
		path = "res://levels/" + file
	return parse(FileAccess.get_file_as_string(path) if path != "" else "", grid, file)


## "line 3, column 12" for a cell.
static func describe(cell: Vector2i) -> String:
	return "line %d, column %d" % [cell.y + 1, cell.x + 1]


## The exit whose tiles include `cell`, or an empty dictionary.
func exit_at(cell: Vector2i) -> Dictionary:
	for entry in exits:
		if cell in entry["cells"]:
			return entry
	return {}


func npc_at(cell: Vector2i) -> Dictionary:
	for entry in npcs:
		if entry["cell"] == cell:
			return entry
	return {}


## The named deer that starts at `cell`, or an empty dictionary.
func enemy_at(cell: Vector2i) -> Dictionary:
	for entry in enemies:
		if entry["cell"] == cell:
			return entry
	return {}


func chest_at(cell: Vector2i) -> Dictionary:
	for entry in chests:
		if entry["cell"] == cell:
			return entry
	return {}


## The light for this story: the last preset of the list whose flags pass, or
## the first one when none does.
func preset_for(story: RefCounted) -> String:
	var entry := _last_passing(times_of_day, story)
	return entry.get("preset", time_of_day)


## The piece of music for this story, by the same rule, or "" for none.
func music_for(story: RefCounted) -> String:
	return _last_passing(music, story).get("piece", "")


## How grey the water is for this story (0 to 1), by the same rule.
func grey_water_for(story: RefCounted) -> float:
	return _last_passing(water_grey, story).get("value", 0.0)


## The grey crop tiles that this story has turned green.
func green_row_cells(grid: RefCounted, story: RefCounted) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for area in green_rows:
		if not story.passes(area["when"], area["unless"]):
			continue
		for y in range(area["min"].y, area["max"].y + 1):
			for x in range(area["min"].x, area["max"].x + 1):
				if grid.tile_at(x, y) == Grid.CROP_GREY:
					out.append(Vector2i(x, y))
	return out


## The checkpoint `cell` is in for this story, or an empty dictionary.
func checkpoint_under(cell: Vector2i, story: RefCounted) -> Dictionary:
	for entry in checkpoints:
		if Rect2i(entry["min"], entry["max"] - entry["min"] + Vector2i.ONE).has_point(cell) and story.passes(entry["when"], entry["unless"]):
			return entry
	return {}


## True for a map built of ruin stone.
func is_ancient() -> bool:
	return look == "ancient" or (look == "" and time_of_day == "interior_dark")


## True for the inside of a house.
func is_house() -> bool:
	return look == "house"


static func _last_passing(entries: Array[Dictionary], story: RefCounted) -> Dictionary:
	var found: Dictionary = entries[0] if not entries.is_empty() else {}
	for entry in entries:
		if story.passes(entry["when"], entry["unless"]):
			found = entry
	return found


func _parse(json_text: String, grid: RefCounted) -> void:
	var data := {}
	if json_text.strip_edges() != "":
		var json := JSON.new()
		if json.parse(json_text) != OK:
			messages.append("%s: not valid JSON, line %d: %s" % [source, json.get_error_line(), json.get_error_message()])
			_check_missing(grid)
			return
		if not json.data is Dictionary:
			messages.append("%s: the file must hold one { ... } object" % source)
			_check_missing(grid)
			return
		data = json.data
	for key in data:
		if not key in KNOWN_FIELDS:
			messages.append("%s: unknown field \"%s\" (ignored)" % [source, key])
	title = _text(data, "title")
	_read_times_of_day(data.get("time_of_day", ""))
	look = _text(data, "look")
	if look != "" and not look in LOOKS:
		messages.append("%s: \"look\" must be one of %s" % [source, ", ".join(LOOKS)])
		look = ""
	_read_music(data.get("music", ""))
	_read_water_grey(data.get("water_grey", 0.0))
	_read_green_rows(data.get("green_rows", []), grid)
	_read_checkpoints(data.get("checkpoints", []), grid)
	_read_chests(data.get("chests", []), grid)
	_read_resting_places(data.get("resting_places", []), grid)
	_read_enemies(data.get("enemies", []), grid)
	_read_herds(data.get("herds", []), grid)
	_read_shrine_door(data.get("shrine_door", {}), grid)
	_read_fallen_pillar(data.get("fallen_pillar", {}), grid)
	_read_writing(data.get("writing", {}), grid)
	_read_examine(data.get("examine", []), grid)
	_read_watching_hall(data.get("watching_hall", {}), grid)
	_read_guardian(data.get("guardian", {}), grid)
	_read_seal(data.get("seal", {}), grid)
	_read_scale_basin(data.get("scale_basin", {}), grid)
	var near: Variant = data.get("closer", 1.0)
	if _is_number(near) and near >= 0.5 and near <= 4.0:
		closer = float(near)
	else:
		messages.append("%s: \"closer\" must be a number from 0.5 to 4" % source)
	_read_furniture(data.get("furniture", []), grid)
	_read_night(data.get("night", {}), grid)
	_read_drinking_deer(data.get("drinking_deer", []), grid)
	_read_ambience(data.get("ambience", []))
	start_scene = _text(data, "start_scene")
	intro_from = _text(data, "intro_from")
	grants_sword = data.get("grants_sword", false) == true
	_read_worn(data.get("worn", []), grid)
	_read_ground(data.get("ground", {}))
	_read_arrivals(data.get("arrivals", {}), grid)
	_read_exits(data.get("exits", []), grid)
	_read_npcs(data.get("npcs", []), grid)
	if intro_from != "" and not arrivals.has(intro_from):
		messages.append("%s: \"intro_from\" names \"%s\", which is not one of the arrivals (ignored)" % [source, intro_from])
		intro_from = ""
	start_look = _cell(data["start_look"], grid, "\"start_look\"") if data.has("start_look") else null
	_read_triggers(data.get("triggers", []), grid)
	_read_carvings(data.get("carvings", []), grid)
	_read_wall_carving(data.get("wall_carving", {}), grid)
	_read_altar(data.get("altar", {}), grid)
	_read_rubble(data.get("rubble", []), grid)
	_read_hidden_areas(data.get("hidden_areas", []), grid)
	_read_grey_ground(data.get("grey_ground", {}), grid)
	_read_stairs_hole(data.get("stairs_hole", {}), grid)
	_read_buildings(data.get("buildings", []), grid)
	_read_crop_areas(data.get("crop_areas", []), grid)
	_read_crowd(data.get("crowd", []), grid)
	_check_missing(grid)


func _text(data: Dictionary, key: String) -> String:
	var value: Variant = data.get(key, "")
	if not value is String:
		messages.append("%s: \"%s\" must be text" % [source, key])
		return ""
	return value


## A [line, column] pair as a cell, or null (with a message) when it isn't one
## or it sits outside the map. `what` names the entry in the message.
func _cell(value: Variant, grid: RefCounted, what: String) -> Variant:
	if not (value is Array and value.size() == 2 and _is_number(value[0]) and _is_number(value[1])):
		messages.append("%s: %s needs a cell written as [line, column]" % [source, what])
		return null
	var cell := Vector2i(int(value[1]) - 1, int(value[0]) - 1)
	if cell.x < 0 or cell.y < 0 or cell.x >= grid.width or cell.y >= grid.height:
		messages.append("%s: %s, [%d, %d], is outside the map" % [source, what, int(value[0]), int(value[1])])
		return null
	return cell


func _is_number(value: Variant) -> bool:
	return value is float or value is int


func _flags(entry: Dictionary, key: String, what: String) -> Array[String]:
	var out: Array[String] = []
	var value: Variant = entry.get(key, [])
	if not value is Array:
		messages.append("%s: %s: \"%s\" must be a list of story flags" % [source, what, key])
		return out
	for flag in value:
		if flag is String and flag != "":
			out.append(flag)
		else:
			messages.append("%s: %s: \"%s\" must hold only story flag names" % [source, what, key])
	return out


## One preset name, or a list of { "preset": name, "when": [...], "unless": [...] }.
func _read_times_of_day(value: Variant) -> void:
	if value is String:
		time_of_day = value
		return
	var found: Array[Dictionary] = []
	for entry in _entries(value, "time_of_day"):
		var preset := _text(entry, "preset")
		if not preset in Presets.PRESETS:
			messages.append("%s: \"time_of_day\" names \"%s\", which is not one of %s (ignored)" % [source, preset, ", ".join(Presets.PRESETS)])
			continue
		found.append({"preset": preset, "when": _flags(entry, "when", "time_of_day"), "unless": _flags(entry, "unless", "time_of_day")})
	if not found.is_empty():
		time_of_day = found[0]["preset"]
		times_of_day = found


## One piece name, or a list of { "piece": name, "when": [...], "unless": [...] }.
func _read_music(value: Variant) -> void:
	if value is String and value == "":
		return
	for entry in _entries([{"piece": value}] if value is String else value, "music"):
		var piece := _text(entry, "piece")
		if not Music.exists(piece):
			messages.append("%s: \"music\" names \"%s\", which is not in assets/audio/music (ignored)" % [source, piece])
			continue
		music.append({"piece": piece, "when": _flags(entry, "when", "music"), "unless": _flags(entry, "unless", "music")})


## One number from 0 to 1, or a list of { "value": number, "when": [...], "unless": [...] }.
func _read_water_grey(value: Variant) -> void:
	for entry in _entries([{"value": value}] if _is_number(value) else value, "water_grey"):
		var grey: Variant = entry.get("value")
		if not (_is_number(grey) and grey >= 0.0 and grey <= 1.0):
			messages.append("%s: \"water_grey\" needs a \"value\" from 0 to 1" % source)
			continue
		water_grey.append({"value": float(grey), "when": _flags(entry, "when", "water_grey"), "unless": _flags(entry, "unless", "water_grey")})


func _read_green_rows(value: Variant, grid: RefCounted) -> void:
	for entry in _entries(value, "green_rows"):
		var area := _area(entry, grid, "a green row")
		if not area.is_empty():
			green_rows.append(area)


func _read_checkpoints(value: Variant, grid: RefCounted) -> void:
	for entry in _entries(value, "checkpoints"):
		var area := _area(entry, grid, "a checkpoint")
		var back: Variant = _cell(entry.get("return"), grid, "a checkpoint's \"return\"")
		if area.is_empty() or back == null:
			continue
		if grid.tile_at(back.x, back.y) == Grid.EXIT or not grid.is_open_floor(back):
			messages.append("%s: a checkpoint returns to %s, where Ulun can't stand" % [source, describe(back)])
			continue
		area["back"] = back
		checkpoints.append(area)


func _read_chests(value: Variant, grid: RefCounted) -> void:
	for entry in _entries(value, "chests"):
		var cell: Variant = _cell(entry.get("at"), grid, "a chest's \"at\"")
		if cell == null:
			continue
		if not cell in grid.chests:
			messages.append("%s: the chest at %s is not on a 'C' tile" % [source, describe(cell)])
			continue
		var id := _text(entry, "id")
		if id == "" or chests.any(func(other: Dictionary) -> bool: return other["id"] == id or other["cell"] == cell):
			messages.append("%s: the chest at %s needs an \"id\" of its own" % [source, describe(cell)])
			continue
		chests.append({"cell": cell, "id": id, "seen_scene": _text(entry, "seen_scene"), "opened_scene": _text(entry, "opened_scene")})


func _read_resting_places(value: Variant, grid: RefCounted) -> void:
	for entry in _entries(value, "resting_places"):
		var cell: Variant = _cell(entry.get("at"), grid, "a resting place's \"at\"")
		if cell == null:
			continue
		var kind := _text(entry, "kind")
		if not kind in RESTING_KINDS:
			messages.append("%s: the resting place at %s needs a \"kind\": %s" % [source, describe(cell), ", ".join(RESTING_KINDS)])
			continue
		if not (grid.is_open_floor(cell) or cell in grid.occupied):
			messages.append("%s: the resting place at %s is on a tile Ulun can't walk on" % [source, describe(cell)])
			continue
		resting_places.append({"cell": cell, "kind": kind})
		grid.occupied.append(cell)


func _read_enemies(value: Variant, grid: RefCounted) -> void:
	for entry in _entries(value, "enemies"):
		var cell: Variant = _cell(entry.get("at"), grid, "an enemy's \"at\"")
		if cell == null:
			continue
		if not cell in grid.enemies:
			messages.append("%s: the enemy at %s is not on an 'E' tile" % [source, describe(cell)])
			continue
		var id := _text(entry, "id")
		if id == "" or enemies.any(func(other: Dictionary) -> bool: return other["id"] == id or other["cell"] == cell):
			messages.append("%s: the enemy at %s needs an \"id\" and a cell of its own" % [source, describe(cell)])
			continue
		enemies.append({"cell": cell, "id": id, "look": _text(entry, "look"), "herd": _text(entry, "herd"),
			"wakes_after": _text(entry, "wakes_after"), "healed_scene": _text(entry, "healed_scene")})


func _read_herds(value: Variant, grid: RefCounted) -> void:
	for entry in _entries(value, "herds"):
		var id := _text(entry, "id")
		var herd := {"id": id}
		for list in ["wait", "gather"]:
			var cells: Array[Vector2i] = []
			for spot in entry.get(list) if entry.get(list) is Array else []:
				var cell: Variant = _cell(spot, grid, "the herd \"%s\"'s \"%s\"" % [id, list])
				if cell != null:
					cells.append(cell)
			herd[list] = cells
		for spot in ["leave", "show"]:
			herd[spot] = _cell(entry.get(spot), grid, "the herd \"%s\"'s \"%s\"" % [id, spot])
		if id == "" or herd["wait"].is_empty() or herd["gather"].is_empty() or herd["leave"] == null or herd["show"] == null:
			messages.append("%s: every herd needs an \"id\", \"wait\" and \"gather\" (lists of cells), \"leave\" and \"show\" (one cell each)" % source)
			continue
		herds.append(herd)
	for enemy in enemies:
		if enemy["herd"] != "" and herd_called(enemy["herd"]).is_empty():
			messages.append("%s: the enemy at %s is in the herd \"%s\", which is not in \"herds\"" % [source, describe(enemy["cell"]), enemy["herd"]])


func _read_shrine_door(value: Variant, grid: RefCounted) -> void:
	if not value is Dictionary:
		messages.append("%s: \"shrine_door\" must be an { ... } object" % source)
	elif not value.is_empty():
		shrine_door = _area(value, grid, "the shrine's door")
		if not shrine_door.is_empty():
			shrine_door["body"] = _area({"cells": value["body"]}, grid, "the shrine's body") if value.has("body") else {}
			for field in ["link", "one_eye_scene", "hint_scene", "opens_scene"]:
				shrine_door[field] = _text(value, field)


func _read_fallen_pillar(value: Variant, grid: RefCounted) -> void:
	if not value is Dictionary:
		messages.append("%s: \"fallen_pillar\" must be an { ... } object" % source)
		return
	if value.is_empty():
		return
	var cell: Variant = _cell(value.get("at"), grid, "the fallen pillar's \"at\"")
	var button: Variant = _cell(value.get("button"), grid, "the fallen pillar's \"button\"")
	if cell == null or button == null:
		return
	if not grid.is_open_floor(cell):
		messages.append("%s: the fallen pillar can't stand at %s" % [source, describe(cell)])
		return
	if not button in grid.switches:
		messages.append("%s: the fallen pillar's button at %s is not on an 'S' tile" % [source, describe(button)])
		return
	fallen_pillar = {"cell": cell, "button": button}


func _read_writing(value: Variant, grid: RefCounted) -> void:
	if not value is Dictionary:
		messages.append("%s: \"writing\" must be an { ... } object" % source)
	elif not value.is_empty():
		writing = _area(value, grid, "the writing")
		if not writing.is_empty():
			for field in ["scene", "scratched_scene"]:
				writing[field] = _text(value, field)
			var again: Variant = value.get("again_scenes", [])
			writing["again_scenes"] = again if again is Array and again.all(func(scene: Variant) -> bool: return scene is String) else []
			if not writing["again_scenes"].size() in [0, 3]:
				messages.append("%s: \"again_scenes\" of the writing needs three scene names, one for each line" % source)
				writing["again_scenes"] = []


func _read_examine(value: Variant, grid: RefCounted) -> void:
	for entry in _entries(value, "examine"):
		var cell: Variant = _cell(entry.get("at"), grid, "a thing to look at")
		if cell == null:
			continue
		var kind := _text(entry, "kind")
		var scene := _text(entry, "scene")
		if not kind in EXAMINE_KINDS or scene == "" or not grid.is_open_floor(cell):
			messages.append("%s: the thing to look at, at %s, needs a \"scene\", a floor tile, and a \"kind\": %s" % [source, describe(cell), ", ".join(EXAMINE_KINDS)])
			continue
		examine.append({"cell": cell, "kind": kind, "scene": scene})


func _read_watching_hall(value: Variant, grid: RefCounted) -> void:
	if not value is Dictionary:
		messages.append("%s: \"watching_hall\" must be an { ... } object" % source)
		return
	if value.is_empty():
		return
	var statues: Array[Vector2i] = []
	for spot in value.get("statues") if value.get("statues") is Array else []:
		var cell: Variant = _cell(spot, grid, "a statue")
		if cell == null:
			continue
		if not grid.is_open_floor(cell) and not cell in grid.occupied:
			messages.append("%s: the statue at %s is not on a floor tile" % [source, describe(cell)])
			continue
		statues.append(cell)
	var hall := {"statues": statues, "raised_scene": _text(value, "raised_scene"), "lifted_scene": _text(value, "lifted_scene")}
	for field in ["raise", "lift"]:
		hall[field] = _area({"cells": value.get(field)}, grid, "the watching hall's \"%s\"" % field)
	for field in ["ahead", "back"]:
		hall[field] = _cell(value.get(field), grid, "the watching hall's \"%s\"" % field)
	if statues.is_empty() or hall["raise"].is_empty() or hall["lift"].is_empty() or hall["ahead"] == null or hall["back"] == null:
		messages.append("%s: \"watching_hall\" needs \"statues\", \"raise\", \"lift\", \"ahead\" and \"back\"" % source)
		return
	watching_hall = hall
	grid.occupied.append_array(statues)


func _read_guardian(value: Variant, grid: RefCounted) -> void:
	if not value is Dictionary:
		messages.append("%s: \"guardian\" must be an { ... } object" % source)
		return
	if value.is_empty():
		return
	var found := _area(value, grid, "the guardian's room")
	if found.is_empty():
		return
	for field in ["at", "home", "watch"]:
		var cell: Variant = _cell(value.get(field), grid, "the guardian's \"%s\"" % field)
		if cell == null:
			return
		if not grid.is_open_floor(cell):
			messages.append("%s: the guardian's \"%s\", %s, is not a floor tile" % [source, field, describe(cell)])
			return
		found["cell" if field == "at" else field] = cell
	for field in ["wakes_scene", "hint_scene", "falls_scene"]:
		found[field] = _text(value, field)
		if found[field] == "":
			messages.append("%s: the guardian needs a \"%s\"" % [source, field])
			return
	# The piece played while it fights, when it has one of its own.
	found["music"] = _text(value, "music")
	if found["music"] != "" and not Music.exists(found["music"]):
		messages.append("%s: the guardian's \"music\" names \"%s\", which is not in assets/audio/music (ignored)" % [source, found["music"]])
		found["music"] = ""
	guardian = found


func _read_seal(value: Variant, grid: RefCounted) -> void:
	if not value is Dictionary:
		messages.append("%s: \"seal\" must be an { ... } object" % source)
		return
	if value.is_empty():
		return
	var found := _area(value, grid, "the great seal")
	if found.is_empty():
		return
	for y in range(found["min"].y, found["max"].y + 1):
		if found["min"].x != found["max"].x or grid.tile_at(found["min"].x, y) != Grid.SEALED:
			messages.append("%s: the great seal needs one column of 'D' tiles, from %s to %s" % [source, describe(found["min"]), describe(found["max"])])
			return
	found["needs"] = _flags(value, "needs", "the great seal")
	seal = found


func _read_scale_basin(value: Variant, grid: RefCounted) -> void:
	if not value is Dictionary:
		messages.append("%s: \"scale_basin\" must be an { ... } object" % source)
		return
	if value.is_empty():
		return
	var cell: Variant = _cell(value.get("at"), grid, "the scale's basin")
	if cell == null:
		return
	var found := {"cell": cell}
	for field in ["scene", "taken_scene", "memory_scene", "to", "arrive"]:
		found[field] = _text(value, field)
	if not grid.is_open_floor(cell) or found["scene"] == "" or found["taken_scene"] == "" or found["memory_scene"] == "" or found["to"] == "":
		messages.append("%s: the scale's basin at %s needs a floor tile, a \"scene\", a \"taken_scene\", a \"memory_scene\" and a \"to\"" % [source, describe(cell)])
		return
	scale_basin = found
	grid.occupied.append(cell)


func _read_furniture(value: Variant, grid: RefCounted) -> void:
	for entry in _entries(value, "furniture"):
		var cell: Variant = _cell(entry.get("at"), grid, "a piece of furniture")
		if cell == null:
			continue
		var kind := _text(entry, "kind")
		if not HouseInterior.KINDS.has(kind) or not grid.is_open_floor(cell):
			messages.append("%s: the furniture at %s needs a floor tile and a \"kind\": %s" % [source, describe(cell), ", ".join(HouseInterior.KINDS.keys())])
			continue
		furniture.append({"cell": cell, "kind": kind})
		if HouseInterior.KINDS[kind]:
			grid.occupied.append(cell)


func _read_night(value: Variant, grid: RefCounted) -> void:
	if not value is Dictionary:
		messages.append("%s: \"night\" must be an { ... } object" % source)
		return
	if value.is_empty():
		return
	var found := {"scene": _text(value, "scene")}
	for field in ["stand", "sword", "bedside"]:
		var cell: Variant = _cell(value.get(field), grid, "the night's \"%s\"" % field)
		if cell == null:
			return
		if not grid.is_open_floor(cell):
			messages.append("%s: the night's \"%s\", %s, is not a floor tile" % [source, field, describe(cell)])
			return
		found[field] = cell
	if found["scene"] == "" or not resting_places.any(func(place: Dictionary) -> bool: return place["kind"] == "bed"):
		messages.append("%s: \"night\" needs a \"scene\", and a bed in \"resting_places\"" % source)
		return
	night = found


func _read_drinking_deer(value: Variant, grid: RefCounted) -> void:
	for entry in _entries(value, "drinking_deer"):
		var cell: Variant = _cell(entry.get("at"), grid, "a drinking deer")
		var faces: Variant = _cell(entry.get("faces"), grid, "a drinking deer's \"faces\"")
		if cell == null or faces == null:
			continue
		if not grid.is_open_floor(cell) or cell == faces:
			messages.append("%s: the drinking deer at %s needs a floor tile, and \"faces\" another cell" % [source, describe(cell)])
			continue
		var what := "the drinking deer at %s" % describe(cell)
		drinking_deer.append({"cell": cell, "faces": faces, "look": _text(entry, "look"), "when": _flags(entry, "when", what), "unless": _flags(entry, "unless", what)})


func herd_called(id: String) -> Dictionary:
	for herd in herds:
		if herd["id"] == id:
			return herd
	return {}


## The { ... } objects of a list, with a message for anything else.
func _entries(value: Variant, field: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not value is Array:
		messages.append("%s: \"%s\" must be a list" % [source, field])
		return out
	for entry in value:
		if entry is Dictionary:
			out.append(entry)
		else:
			messages.append("%s: every entry of \"%s\" must be an { ... } object" % [source, field])
	return out


## The rectangle between an entry's two "cells" corners, with its flags:
## {min, max, when, unless}. Empty (with a message) when it isn't one.
func _area(entry: Dictionary, grid: RefCounted, what: String) -> Dictionary:
	var corners: Variant = entry.get("cells")
	if not (corners is Array and corners.size() == 2):
		messages.append("%s: %s needs \"cells\": [[line, column], [line, column]] (two corners)" % [source, what])
		return {}
	var a: Variant = _cell(corners[0], grid, what + " corner")
	var b: Variant = _cell(corners[1], grid, what + " corner")
	if a == null or b == null:
		return {}
	var label := "%s at %s" % [what, describe(a)]
	return {"min": Vector2i(mini(a.x, b.x), mini(a.y, b.y)), "max": Vector2i(maxi(a.x, b.x), maxi(a.y, b.y)),
		"when": _flags(entry, "when", label), "unless": _flags(entry, "unless", label)}


func _read_worn(value: Variant, grid: RefCounted) -> void:
	if not value is Array:
		messages.append("%s: \"worn\" must be a list" % source)
		return
	for entry in value:
		if not (entry is Dictionary and _is_number(entry.get("radius"))):
			messages.append("%s: every worn patch must be { \"at\": [line, column], \"radius\": tiles }" % source)
			continue
		var cell: Variant = _cell(entry.get("at"), grid, "a worn patch")
		if cell != null:
			worn.append({"center": cell, "radius": float(entry["radius"])})


func _read_arrivals(value: Variant, grid: RefCounted) -> void:
	if not value is Dictionary:
		messages.append("%s: \"arrivals\" must be { \"name\": [line, column], ... }" % source)
		return
	for arrival_name in value:
		var cell: Variant = _cell(value[arrival_name], grid, "arrival \"%s\"" % arrival_name)
		if cell == null:
			continue
		if grid.tile_at(cell.x, cell.y) == Grid.EXIT:
			messages.append("%s: arrival \"%s\" at %s is on an exit tile; Ulun would land on it and bounce straight back" % [source, arrival_name, describe(cell)])
			continue
		arrivals[arrival_name] = cell


func _read_exits(value: Variant, grid: RefCounted) -> void:
	if not value is Array:
		messages.append("%s: \"exits\" must be a list" % source)
		return
	var groups: Array = grid.exit_groups()
	var claimed := {}
	for entry in value:
		if not entry is Dictionary:
			messages.append("%s: every exit must be an { ... } object" % source)
			continue
		var cell: Variant = _cell(entry.get("at"), grid, "an exit's \"at\"")
		if cell == null:
			continue
		if grid.tile_at(cell.x, cell.y) != Grid.EXIT:
			messages.append("%s: the exit at %s is not on a '>' tile" % [source, describe(cell)])
			continue
		var group: Array = []
		for candidate in groups:
			if cell in candidate:
				group = candidate
		var key: Vector2i = group[0]
		if claimed.has(key):
			messages.append("%s: the exit at %s is described twice" % [source, describe(cell)])
			continue
		claimed[key] = true
		var label := "the exit at %s" % describe(cell)
		var to := _text(entry, "to")
		if to == "":
			messages.append("%s: %s needs a \"to\" (the map it leads to)" % [source, label])
			continue
		var hidden_as := _tile_name(entry, "hidden_as", label, ".")
		var closed_as := _tile_name(entry, "closed_as", label, ".")
		var cells: Array[Vector2i] = []
		cells.assign(group)
		exits.append({
			"cells": cells, "to": to, "arrive": _text(entry, "arrive"),
			"when": _flags(entry, "when", label), "unless": _flags(entry, "unless", label),
			"hidden_as": hidden_as, "closed_as": closed_as,
		})


func _tile_name(entry: Dictionary, key: String, what: String, fallback: String) -> String:
	var value: Variant = entry.get(key, fallback)
	if not (value is String and value in DRAW_AS):
		messages.append("%s: %s: \"%s\" must be one of the tile characters %s" % [source, what, key, "".join(DRAW_AS)])
		return fallback
	return value


func _read_npcs(value: Variant, grid: RefCounted) -> void:
	if not value is Array:
		messages.append("%s: \"npcs\" must be a list" % source)
		return
	var claimed := {}
	for entry in value:
		if not entry is Dictionary:
			messages.append("%s: every villager must be an { ... } object" % source)
			continue
		var cell: Variant = _cell(entry.get("at"), grid, "a villager's \"at\"")
		if cell == null:
			continue
		if grid.tile_at(cell.x, cell.y) != Grid.NPC:
			messages.append("%s: the villager at %s is not on an 'N' tile" % [source, describe(cell)])
			continue
		if claimed.has(cell):
			messages.append("%s: the villager at %s is described twice" % [source, describe(cell)])
			continue
		claimed[cell] = true
		var label := "the villager at %s" % describe(cell)
		var id := _text(entry, "id")
		if id == "":
			messages.append("%s: %s needs an \"id\"" % [source, label])
			continue
		var scenes: Array[Dictionary] = []
		var listed: Variant = entry.get("scenes", [])
		if not (listed is Array and not listed.is_empty()):
			messages.append("%s: %s needs a \"scenes\" list" % [source, label])
			continue
		for item in listed:
			if not (item is Dictionary and item.get("scene") is String):
				messages.append("%s: %s: every scene entry needs a \"scene\" name" % [source, label])
				continue
			scenes.append({"scene": item["scene"], "when": _flags(item, "when", label), "unless": _flags(item, "unless", label)})
		npcs.append({"cell": cell, "id": id, "scenes": scenes, "when": _flags(entry, "when", label), "unless": _flags(entry, "unless", label),
			"sits_when": _flags(entry, "sits_when", label),
			"walk_in": _cell(entry["walk_in"], grid, label + "'s \"walk_in\"") if entry.has("walk_in") else null,
			"walk_off": _walk_off(entry.get("walk_off", {}), grid, label)})


func _walk_off(value: Variant, grid: RefCounted, label: String) -> Dictionary:
	if value is Dictionary and value.is_empty():
		return {}
	if not (value is Dictionary and value.get("after") is String):
		messages.append("%s: %s's \"walk_off\" needs \"after\" (a scene) and \"to\" (a cell)" % [source, label])
		return {}
	var to: Variant = _cell(value.get("to"), grid, label + "'s \"walk_off\"")
	return {"after": value["after"], "to": to} if to != null else {}


func _read_triggers(value: Variant, grid: RefCounted) -> void:
	if not value is Array:
		messages.append("%s: \"triggers\" must be a list" % source)
		return
	for entry in value:
		if not entry is Dictionary:
			messages.append("%s: every trigger must be an { ... } object" % source)
			continue
		var corners: Variant = entry.get("cells")
		if not (corners is Array and corners.size() == 2):
			messages.append("%s: a trigger needs \"cells\": [[line, column], [line, column]] (two corners)" % source)
			continue
		var a: Variant = _cell(corners[0], grid, "a trigger corner")
		var b: Variant = _cell(corners[1], grid, "a trigger corner")
		var scene := _text(entry, "scene")
		if a == null or b == null:
			continue
		if scene == "":
			messages.append("%s: the trigger at %s needs a \"scene\"" % [source, describe(a)])
			continue
		var label := "the trigger at %s" % describe(a)
		triggers.append({
			"min": Vector2i(mini(a.x, b.x), mini(a.y, b.y)), "max": Vector2i(maxi(a.x, b.x), maxi(a.y, b.y)),
			"scene": scene, "when": _flags(entry, "when", label), "unless": _flags(entry, "unless", label),
			"look_at": _cell(entry["look_at"], grid, "%s: \"look_at\"" % label) if entry.has("look_at") else null,
			# Plays again each time Ulun walks in, instead of once.
			"repeat": entry.get("repeat", false) == true,
		})


func _read_wall_carving(value: Variant, grid: RefCounted) -> void:
	if not value is Dictionary:
		messages.append("%s: \"wall_carving\" must be an { ... } object" % source)
		return
	if value.is_empty():
		return
	var cell: Variant = _cell(value.get("at"), grid, "the wall carving's \"at\"")
	if cell == null:
		return
	if grid.tile_at(cell.x, cell.y) != Grid.WALL:
		messages.append("%s: the wall carving at %s is not on a '#' tile" % [source, describe(cell)])
		return
	var width: Variant = value.get("width", 1.0)
	if not (_is_number(width) and width >= 1.0 and width <= 6.0):
		messages.append("%s: the wall carving's \"width\" must be 1 to 6 tiles" % source)
		return
	wall_carving = {"cell": cell, "width": float(width)}


func _read_carvings(value: Variant, grid: RefCounted) -> void:
	if not value is Array:
		messages.append("%s: \"carvings\" must be a list" % source)
		return
	for entry in value:
		if not entry is Dictionary:
			messages.append("%s: every carving must be an { ... } object" % source)
			continue
		var cell: Variant = _cell(entry.get("at"), grid, "a carving's \"at\"")
		if cell == null:
			continue
		if grid.tile_at(cell.x, cell.y) != Grid.CARVING:
			messages.append("%s: the carving at %s is not on a '*' tile" % [source, describe(cell)])
			continue
		var label := "the carving at %s" % describe(cell)
		var opens: Array[Vector2i] = []
		var listed: Variant = entry.get("opens", [])
		var link := _text(entry, "link")
		if not (listed is Array and (link != "" or not listed.is_empty())):
			messages.append("%s: %s needs an \"opens\" list of sealed-wall cells, or a \"link\"" % [source, label])
			continue
		for item in listed:
			var target: Variant = _cell(item, grid, "%s: an \"opens\" cell" % label)
			if target == null:
				continue
			if grid.tile_at(target.x, target.y) != Grid.SEALED:
				messages.append("%s: %s opens %s, which is not a 'D' (sealed wall) tile" % [source, label, describe(target)])
				continue
			opens.append(target)
		carvings.append({
			"cell": cell, "opens": opens, "link": link, "scene": _text(entry, "scene"),
			"when": _flags(entry, "when", label), "unless": _flags(entry, "unless", label),
			"seen_scene": _text(entry, "seen_scene"), "seen_unless": _flags(entry, "seen_unless", label),
		})


func _read_altar(value: Variant, grid: RefCounted) -> void:
	if not value is Dictionary:
		messages.append("%s: \"altar\" must be an { ... } object" % source)
		return
	if value.is_empty():
		return
	var cell: Variant = _cell(value.get("at"), grid, "the altar's \"at\"")
	if cell == null:
		return
	if grid.tile_at(cell.x, cell.y) != Grid.ALTAR:
		messages.append("%s: the altar at %s is not on an 'A' tile" % [source, describe(cell)])
		return
	var label := "the altar at %s" % describe(cell)
	var scene := _text(value, "scene")
	if scene == "":
		messages.append("%s: %s needs a \"scene\"" % [source, label])
		return
	altar = {"cell": cell, "scene": scene, "when": _flags(value, "when", label), "unless": _flags(value, "unless", label)}


func _read_rubble(value: Variant, grid: RefCounted) -> void:
	if not value is Array:
		messages.append("%s: \"rubble\" must be a list of cells" % source)
		return
	for item in value:
		var cell: Variant = _cell(item, grid, "a \"rubble\" cell")
		if cell != null:
			rubble.append(cell)


func _read_hidden_areas(value: Variant, grid: RefCounted) -> void:
	if not value is Array:
		messages.append("%s: \"hidden_areas\" must be a list" % source)
		return
	var used := {}
	for entry in value:
		if not entry is Dictionary:
			messages.append("%s: every hidden area must be an { ... } object" % source)
			continue
		var reveal := _text(entry, "reveal")
		var listed: Variant = entry.get("sections", [])
		if reveal == "" or not (listed is Array and not listed.is_empty()):
			messages.append("%s: a hidden area needs a \"reveal\" flag and a \"sections\" list" % source)
			continue
		var sections: Array[Dictionary] = []
		for item in listed:
			var section := _read_section(item, grid, used)
			if not section.is_empty():
				sections.append(section)
		if not sections.is_empty():
			hidden_areas.append({"reveal": reveal, "sections": sections})


## One section of a hidden area: the cells it covers and the rectangle Ulun
## enters to make it appear (the whole section when "enter" is left out).
func _read_section(item: Variant, grid: RefCounted, used: Dictionary) -> Dictionary:
	if not (item is Dictionary and item.get("cells") is Array and item["cells"].size() == 2):
		messages.append("%s: a hidden section needs \"cells\": [[line, column], [line, column]] (two corners)" % source)
		return {}
	var a: Variant = _cell(item["cells"][0], grid, "a hidden section corner")
	var b: Variant = _cell(item["cells"][1], grid, "a hidden section corner")
	if a == null or b == null:
		return {}
	var low := Vector2i(mini(a.x, b.x), mini(a.y, b.y))
	var high := Vector2i(maxi(a.x, b.x), maxi(a.y, b.y))
	var label := "the hidden section at %s" % describe(low)
	var enter_low := low
	var enter_high := high
	if item.has("enter"):
		var enter: Variant = item["enter"]
		if not (enter is Array and enter.size() == 2):
			messages.append("%s: %s: \"enter\" needs two corners" % [source, label])
			return {}
		var c: Variant = _cell(enter[0], grid, label + ": an \"enter\" corner")
		var d: Variant = _cell(enter[1], grid, label + ": an \"enter\" corner")
		if c == null or d == null:
			return {}
		enter_low = Vector2i(mini(c.x, d.x), mini(c.y, d.y))
		enter_high = Vector2i(maxi(c.x, d.x), maxi(c.y, d.y))
		if enter_low.x < low.x or enter_low.y < low.y or enter_high.x > high.x or enter_high.y > high.y:
			messages.append("%s: %s: \"enter\" must lie inside the section" % [source, label])
			return {}
	for y in range(low.y, high.y + 1):
		for x in range(low.x, high.x + 1):
			if used.has(Vector2i(x, y)):
				messages.append("%s: %s overlaps another hidden section at %s (ignored)" % [source, label, describe(Vector2i(x, y))])
				return {}
	for y in range(low.y, high.y + 1):
		for x in range(low.x, high.x + 1):
			used[Vector2i(x, y)] = true
	var green: Variant = item.get("green", 0.0)
	if not _is_number(green):
		messages.append("%s: %s: \"green\" must be a number from 0 to 1" % [source, label])
		green = 0.0
	return {"min": low, "max": high, "enter_min": enter_low, "enter_max": enter_high, "green": clampf(float(green), 0.0, 1.0), "at_once": item.get("at_once", false) == true}


func _read_ground(value: Variant) -> void:
	if not value is Dictionary:
		messages.append("%s: \"ground\" must be an { ... } object" % source)
		return
	var limits := {"dryness": 1.0, "greenness": 1.0, "flowers": 5.0}
	for key in value:
		if not limits.has(key):
			messages.append("%s: \"ground\" has no field \"%s\" (ignored)" % [source, key])
		elif not (_is_number(value[key]) and value[key] >= 0.0 and value[key] <= limits[key]):
			messages.append("%s: \"ground\": \"%s\" must be a number from 0 to %d (ignored)" % [source, key, limits[key]])
		else:
			ground[key] = float(value[key])


func _read_ambience(value: Variant) -> void:
	if not value is Array:
		messages.append("%s: \"ambience\" must be a list of sound names" % source)
		return
	for sound in value:
		if sound is String and sound in Sounds.LOOPS:
			ambience.append(sound)
		else:
			messages.append("%s: \"ambience\" doesn't know the sound \"%s\"; use one of %s" % [source, sound, ", ".join(Sounds.LOOPS)])


func _read_grey_ground(value: Variant, grid: RefCounted) -> void:
	if not value is Dictionary:
		messages.append("%s: \"grey_ground\" must be an { ... } object" % source)
		return
	if value.is_empty():
		return
	var low := Vector2i.ZERO
	var high := Vector2i.ZERO
	if value.has("cells"):
		var area := _area(value, grid, "the grey ground")
		if area.is_empty():
			return
		low = area["min"]
		high = area["max"]
	else:
		var at: Variant = _cell(value.get("at"), grid, "the grey ground's \"at\"")
		if at == null:
			return
		low = at
		high = at
	var radius: Variant = value.get("radius", 5.0)
	var falloff: Variant = value.get("falloff", 4.0)
	if not (_is_number(radius) and _is_number(falloff) and radius > 0 and falloff >= 0):
		messages.append("%s: the grey ground at %s needs a \"radius\" above 0 and a \"falloff\" of 0 or more" % [source, describe(low)])
		return
	grey_ground = {"center": low, "half": Vector2(high - low) / 2.0, "radius": float(radius), "falloff": float(falloff)}


func _read_crop_areas(value: Variant, grid: RefCounted) -> void:
	if not value is Array:
		messages.append("%s: \"crop_areas\" must be a list" % source)
		return
	for entry in value:
		if not entry is Dictionary:
			messages.append("%s: every crop area must be an { ... } object" % source)
			continue
		var corners: Variant = entry.get("cells")
		if not (corners is Array and corners.size() == 2):
			messages.append("%s: a crop area needs \"cells\": [[line, column], [line, column]] (two corners)" % source)
			continue
		var kind: Variant = entry.get("kind")
		if not (kind is String and kind in ["beans", "squash"]):
			messages.append("%s: a crop area needs \"kind\": \"beans\" or \"squash\"" % source)
			continue
		var a: Variant = _cell(corners[0], grid, "a crop area corner")
		var b: Variant = _cell(corners[1], grid, "a crop area corner")
		if a == null or b == null:
			continue
		crop_areas.append({"min": Vector2i(mini(a.x, b.x), mini(a.y, b.y)), "max": Vector2i(maxi(a.x, b.x), maxi(a.y, b.y)), "kind": kind})


func _read_buildings(value: Variant, grid: RefCounted) -> void:
	if not value is Array:
		messages.append("%s: \"buildings\" must be a list" % source)
		return
	for entry in value:
		if not entry is Dictionary:
			messages.append("%s: every building must be an { ... } object" % source)
			continue
		var corners: Variant = entry.get("cells")
		if not (corners is Array and corners.size() == 2):
			messages.append("%s: a building needs \"cells\": [[line, column], [line, column]] (two corners)" % source)
			continue
		var a: Variant = _cell(corners[0], grid, "a building corner")
		var b: Variant = _cell(corners[1], grid, "a building corner")
		if a == null or b == null:
			continue
		var low := Vector2i(mini(a.x, b.x), mini(a.y, b.y))
		var high := Vector2i(maxi(a.x, b.x), maxi(a.y, b.y))
		var label := "the building at %s" % describe(low)
		var variant: Variant = entry.get("variant", 1)
		if not (variant is int or variant is float) or int(variant) < 1 or int(variant) > 4:
			messages.append("%s: %s has an unknown \"variant\" (use 1, 2, 3 or 4)" % [source, label])
			continue
		var solid := true
		for y in range(low.y, high.y + 1):
			for x in range(low.x, high.x + 1):
				if grid.tile_at(x, y) != "#":
					messages.append("%s: %s covers %s, which is not a wall block (#)" % [source, label, describe(Vector2i(x, y))])
					solid = false
		if solid:
			buildings.append({"min": low, "max": high, "variant": int(variant), "lit_when": _flags(entry, "lit_when", label)})


func _read_crowd(value: Variant, grid: RefCounted) -> void:
	if not value is Array:
		messages.append("%s: \"crowd\" must be a list" % source)
		return
	var counts := {}
	for entry in value:
		if not entry is Dictionary:
			messages.append("%s: every crowd entry must be an { ... } object" % source)
			continue
		var design := _text(entry, "design")
		var mode := _text(entry, "mode")
		if not design in ["adult", "child"]:
			messages.append("%s: a crowd entry has the design \"%s\"; use \"adult\" or \"child\"" % [source, design])
			continue
		if not mode in ["walk", "stay"]:
			messages.append("%s: a crowd %s has the mode \"%s\"; use \"walk\" or \"stay\"" % [source, design, mode])
			continue
		var listed: Variant = entry.get("route", [entry.get("at")] if entry.has("at") else [])
		if not (listed is Array and not listed.is_empty()) or (mode == "walk" and listed.size() < 2):
			messages.append("%s: a walking crowd %s needs a \"route\" of two or more cells, a staying one an \"at\"" % [source, design])
			continue
		var route: Array[Vector2i] = []
		var ok := true
		for item in listed:
			var cell: Variant = _cell(item, grid, "a crowd %s cell" % design)
			if cell == null:
				ok = false
				continue
			if grid.tile_at(cell.x, cell.y) in DeerTerrain.BLOCKING:
				messages.append("%s: a crowd %s is placed on %s, which cannot be walked on" % [source, design, describe(cell)])
				ok = false
				continue
			route.append(cell)
		if not ok:
			continue
		var palette: Array[Color] = []
		var colors: Variant = entry.get("palette", [])
		if colors is Array and colors.size() == 2 and colors[0] is String and colors[1] is String and Color.html_is_valid(colors[0]) and Color.html_is_valid(colors[1]):
			palette = [Color.html(colors[0]), Color.html(colors[1])]
		else:
			messages.append("%s: a crowd %s needs a \"palette\" of two colors like [\"#C0504D\", \"#3D6FB6\"]" % [source, design])
			continue
		var scale: Variant = entry.get("scale", 1.0)
		if not _is_number(scale) or scale <= 0:
			messages.append("%s: a crowd %s needs a \"scale\" above 0" % [source, design])
			continue
		counts[design] = counts.get(design, 0) + 1
		crowd.append({"design": design, "mode": mode, "route": route, "palette": palette, "scale": float(scale),
			"scene": "villager_%s_%d" % [design, counts[design]]})


func _read_stairs_hole(value: Variant, grid: RefCounted) -> void:
	if not value is Dictionary:
		messages.append("%s: \"stairs_hole\" must be an { ... } object" % source)
		return
	if value.is_empty():
		return
	var corners: Variant = value.get("cells")
	if not (corners is Array and corners.size() == 2):
		messages.append("%s: \"stairs_hole\" needs \"cells\": [[line, column], [line, column]] (two corners)" % source)
		return
	var a: Variant = _cell(corners[0], grid, "a stairs_hole corner")
	var b: Variant = _cell(corners[1], grid, "a stairs_hole corner")
	if a == null or b == null:
		return
	var label := "the stairs hole at %s" % describe(a)
	stairs_hole = {
		"min": Vector2i(mini(a.x, b.x), mini(a.y, b.y)), "max": Vector2i(maxi(a.x, b.x), maxi(a.y, b.y)),
		"when": _flags(value, "when", label), "unless": _flags(value, "unless", label),
		"collapsed": _flags(value, "collapsed", label),
	}


## True when the tile `cell` is one of the ring of old stones.
func in_ring(cell: Vector2i) -> bool:
	if grey_ground.is_empty() or grey_ground["half"] != Vector2.ZERO:
		return false
	return Vector2(cell).distance_to(Vector2(grey_ground["center"])) <= grey_ground["radius"]


func carving_at(cell: Vector2i) -> Dictionary:
	for entry in carvings:
		if entry["cell"] == cell:
			return entry
	return {}


## Every '>', 'N', 'C', '*' and 'A' in the grid needs its entry.
func _check_missing(grid: RefCounted) -> void:
	for group in grid.exit_groups():
		var covered := false
		for entry in exits:
			if group[0] in entry["cells"]:
				covered = true
		if not covered and not _mentioned(group):
			messages.append("%s: the exit '>' at %s has no entry in \"exits\"" % [source, describe(group[0])])
	for cell in grid.npcs:
		if npc_at(cell).is_empty() and not _mentioned([cell]):
			messages.append("%s: the villager 'N' at %s has no entry in \"npcs\"" % [source, describe(cell)])
	for cell in grid.chests:
		if chest_at(cell).is_empty() and not _mentioned([cell]):
			messages.append("%s: the chest 'C' at %s has no entry in \"chests\"" % [source, describe(cell)])
	for cell in grid.carvings:
		if carving_at(cell).is_empty() and not _mentioned([cell]):
			messages.append("%s: the sun carving '*' at %s has no entry in \"carvings\"" % [source, describe(cell)])
	for cell in grid.altars:
		if (altar.is_empty() or altar["cell"] != cell) and not _mentioned([cell]):
			messages.append("%s: the altar 'A' at %s has no \"altar\" entry" % [source, describe(cell)])


## True when an earlier message already complained about one of these cells,
## so one mistake doesn't show twice.
func _mentioned(cells: Array) -> bool:
	for cell in cells:
		for line in messages:
			if line.contains(describe(cell)):
				return true
	return false
