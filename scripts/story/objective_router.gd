extends RefCounted
## What the player should do next and where to look for it. Pure logic, no
## nodes. The steps come from dialog/objectives.json: each has `when`/`unless`
## story flags, a text with {Name} tags and a list of marker targets. The
## current step is the last one, in file order, whose flags pass, so a later
## milestone only appends steps.
##
## A target names a map and one of: {"npc": id}, {"exit": "map it leads to"},
## {"cell": [line, column]}, {"altar": true} or {"follow": id}, with optional
## `when`/`unless`. A target on another map is shown as the exit that leads
## toward it. A followed villager is marked where they are while on the map Ulun
## is on, and like an "npc" target once gone from it.

## Each: {id, when, unless, text, targets: Array[{map, kind, value, when, unless}]}.
var steps: Array[Dictionary] = []
## The words above the goal, or "" for none.
var heading := ""
var errors: Array[String] = []
var source := ""


## Reads the file's text. `terms` (a Terms object) is used to check the {Name}
## tags; leave it out to skip that check.
static func parse(json_text: String, source_name: String = "objectives.json", terms: RefCounted = null) -> RefCounted:
	var router: RefCounted = (load("res://scripts/story/objective_router.gd") as GDScript).new()
	router.source = source_name
	router._parse(json_text, terms)
	return router


func _parse(json_text: String, terms: RefCounted) -> void:
	var json := JSON.new()
	if json.parse(json_text) != OK:
		errors.append("%s: not valid JSON, line %d: %s" % [source, json.get_error_line(), json.get_error_message()])
		return
	var list: Variant = json.data.get("steps") if json.data is Dictionary else null
	if not list is Array:
		errors.append("%s: the file must hold { \"steps\": [ ... ] }" % source)
		return
	var above: Variant = json.data.get("heading", "")
	if above is String:
		heading = above
		_check_tags(above, "%s (heading)" % source, terms)
	else:
		errors.append("%s: \"heading\" must be text" % source)
	for entry in list:
		var step := _read_step(entry, terms)
		if not step.is_empty():
			steps.append(step)


## Reports any {Name} tag in `text` that `terms` doesn't know.
func _check_tags(text: String, where: String, terms: RefCounted) -> void:
	if terms != null:
		var problems: Array[String] = []
		terms.split(text, where, problems)
		errors.append_array(problems)


func _read_step(entry: Variant, terms: RefCounted) -> Dictionary:
	if not (entry is Dictionary and entry.get("id") is String and entry.get("text") is String):
		errors.append("%s: every step needs an \"id\" and a \"text\"" % source)
		return {}
	var id: String = entry["id"]
	_check_tags(entry["text"], "%s (%s)" % [source, id], terms)
	var targets: Array[Dictionary] = []
	var listed: Variant = entry.get("targets", [])
	if not listed is Array:
		errors.append("%s: step \"%s\": \"targets\" must be a list" % [source, id])
		listed = []
	for item in listed:
		var target := _read_target(item, id)
		if not target.is_empty():
			targets.append(target)
	return {
		"id": id, "text": entry["text"], "targets": targets,
		"when": _flags(entry, "when", id), "unless": _flags(entry, "unless", id),
	}


func _read_target(item: Variant, step_id: String) -> Dictionary:
	if not (item is Dictionary and item.get("map") is String):
		errors.append("%s: step \"%s\": every target needs a \"map\"" % [source, step_id])
		return {}
	var kind := ""
	for candidate in ["npc", "follow", "exit", "cell", "altar"]:
		if item.has(candidate):
			kind = candidate
	var value: Variant = item.get(kind) if kind != "" else null
	var ok: bool = (kind in ["npc", "follow", "exit"] and value is String and value != "") or (kind == "altar") \
		or (kind == "cell" and value is Array and value.size() == 2)
	if not ok:
		errors.append("%s: step \"%s\": a target needs \"npc\", \"follow\", \"exit\", \"cell\" or \"altar\"" % [source, step_id])
		return {}
	if kind == "cell":
		value = Vector2i(int(value[1]) - 1, int(value[0]) - 1)
	return {"map": item["map"], "kind": kind, "value": value, "when": _flags(item, "when", step_id), "unless": _flags(item, "unless", step_id)}


func _flags(entry: Dictionary, key: String, step_id: String) -> Array[String]:
	var out: Array[String] = []
	var value: Variant = entry.get(key, [])
	if not value is Array:
		errors.append("%s: step \"%s\": \"%s\" must be a list of story flags" % [source, step_id, key])
		return out
	for flag in value:
		if flag is String and flag != "":
			out.append(flag)
		else:
			errors.append("%s: step \"%s\": \"%s\" must hold only flag names" % [source, step_id, key])
	return out


## The step the story is at, or an empty dictionary.
func current_step(story: RefCounted) -> Dictionary:
	var found := {}
	for step in steps:
		if story.passes(step["when"], step["unless"]):
			found = step
	return found


## The step's targets whose own conditions pass.
func live_targets(step: Dictionary, story: RefCounted) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for target in step.get("targets", []):
		if story.passes(target["when"], target["unless"]):
			out.append(target)
	return out


## Where to put a marker on the map Ulun is on, for each live target: a
## tile position (the middle of the tile) in the map's own cell coordinates.
## `companion_of` takes a map name and returns that map's companion, or null.
## `spot_of` takes a villager's ID and returns where they are on this map now,
## or null.
func marker_points(step: Dictionary, story: RefCounted, map_name: String, companion_of: Callable, spot_of: Callable = Callable()) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for target in live_targets(step, story):
		var cell: Variant = null
		if target["kind"] == "follow" and spot_of.is_valid():
			var spot: Variant = spot_of.call(target["value"])
			if spot != null:
				out.append(spot)
				continue
		if target["map"] == map_name:
			cell = _target_cell(target, companion_of.call(map_name), story)
		else:
			var gate := exit_toward(map_name, target["map"], story, companion_of)
			if not gate.is_empty():
				cell = _exit_cell(gate)
		if cell != null and not Vector2(cell.x + 0.5, cell.y + 0.5) in out:
			out.append(Vector2(cell.x + 0.5, cell.y + 0.5))
	return out


## The active exit on `from_map` that leads toward `to_map`, found by walking
## the exits of the maps (shortest way first). Empty when there is none.
func exit_toward(from_map: String, to_map: String, story: RefCounted, companion_of: Callable) -> Dictionary:
	var first_exit := {from_map: {}}
	var queue: Array[String] = [from_map]
	while not queue.is_empty():
		var here: String = queue.pop_front()
		var companion: Variant = companion_of.call(here)
		if companion == null:
			continue
		for entry in companion.exits:
			if not story.passes(entry["when"], entry["unless"]):
				continue
			var next: String = entry["to"]
			if first_exit.has(next):
				continue
			first_exit[next] = entry if here == from_map else first_exit[here]
			if next == to_map:
				return first_exit[next]
			queue.append(next)
	return {}


func _exit_cell(entry: Dictionary) -> Vector2i:
	var cells: Array = entry["cells"]
	return cells[cells.size() / 2]


func _target_cell(target: Dictionary, companion: Variant, story: RefCounted) -> Variant:
	if companion == null:
		return null
	match target["kind"]:
		"cell":
			return target["value"]
		"altar":
			return companion.altar["cell"] if not companion.altar.is_empty() else null
		"npc", "follow":
			for entry in companion.npcs:
				if entry["id"] == target["value"] and story.passes(entry["when"], entry["unless"]):
					return entry["cell"]
		"exit":
			for entry in companion.exits:
				if entry["to"] == target["value"]:
					return _exit_cell(entry)
	return null
