extends RefCounted
## The parts of the chapter the F8 test key jumps to, from
## config/chapter_parts.json. Each names its map, its arrival spot and the
## story flags added since the part before it.

const FILE := "res://config/chapter_parts.json"

## Each: {name, map, arrive, flags (all of them, not only the added ones)}.
var parts: Array[Dictionary] = []
var errors: Array[String] = []


static func load_file(path: String = FILE) -> RefCounted:
	return parse(FileAccess.get_file_as_string(path), path.get_file())


static func parse(text: String, source: String) -> RefCounted:
	var out: RefCounted = (load("res://scripts/story/chapter_parts.gd") as GDScript).new()
	var data: Variant = JSON.parse_string(text)
	if not (data is Dictionary and data.get("parts") is Array):
		out.errors.append("%s: the file must hold { \"parts\": [ ... ] }" % source)
		return out
	var flags: Array[String] = []
	for entry in data["parts"]:
		if not (entry is Dictionary and entry.get("name") is String and entry.get("map") is String and entry.get("adds", []) is Array):
			out.errors.append("%s: every part needs a \"name\", a \"map\" and \"adds\" (a list of story flags)" % source)
			continue
		for flag in entry.get("adds", []):
			flags.append(str(flag))
		out.parts.append({"name": entry["name"], "map": entry["map"], "arrive": entry.get("arrive", ""), "flags": flags.duplicate()})
	return out
