extends RefCounted
## The areas of the valley picture, read from library/valley.json. Pure
## parsing and deciding, no nodes. Every problem becomes a line in `errors`
## naming the file, and the map still loads with the areas that are fine.
##
## Positions are fractions of the picture: [0, 0] is its top-left corner and
## [1, 1] its bottom-right. An area has:
##   id           a short name
##   maps         the game maps (levels/<name>.txt) that are inside it
##   lifts_when   flags; the fog lifts once any is set (none: it never lifts)
##   outline      the fog patch that lifts, as a polygon of points
##   lines        or thin patches (streams), as lists of points, drawn as
##   line_width   lines this wide
##   marker       where Ulun's marker sits while he is on one of its maps
##   place        an icon with a name: "term" (a name from dialog/terms.json)
##                or "label" (plain text, with "icon" naming assets/ui/icon_<it>.png),
##                "at" the spot, and "named_when"
##                flags that show it faintly before the area is visited

const KNOWN_AREA_FIELDS := ["id", "maps", "lifts_when", "outline", "lines", "line_width", "marker", "place"]

## Name of the picture in assets/illustrations/, without .png.
var picture := ""
## Each: {"id", "maps", "lifts_when", "outline": PackedVector2Array,
## "lines": Array[PackedVector2Array], "line_width": float, "marker": Vector2
## or null, "place": Dictionary or empty}.
var areas: Array[Dictionary] = []
var errors: Array[String] = []
var source := ""


static func parse(json_text: String, file_name: String) -> RefCounted:
	var map: RefCounted = (load("res://scripts/library/valley_map.gd") as GDScript).new()
	map.source = file_name
	map._parse(json_text)
	return map


func _parse(json_text: String) -> void:
	var json := JSON.new()
	if json.parse(json_text) != OK:
		errors.append("%s: not valid JSON, line %d: %s" % [source, json.get_error_line(), json.get_error_message()])
		return
	if not json.data is Dictionary or not json.data.get("areas") is Array:
		errors.append("%s: the file must be { \"picture\": ..., \"areas\": [ ... ] }" % source)
		return
	picture = str(json.data.get("picture", ""))
	var seen := {}
	for entry in json.data["areas"]:
		if not (entry is Dictionary and entry.get("id") is String and entry["id"] != ""):
			errors.append("%s: every area needs an \"id\"" % source)
			continue
		var id: String = entry["id"]
		if seen.has(id):
			errors.append("%s: the area \"%s\" is listed twice" % [source, id])
			continue
		seen[id] = true
		for field in entry:
			if field not in KNOWN_AREA_FIELDS:
				errors.append("%s: area \"%s\" has an unknown field \"%s\"" % [source, id, field])
		var area := _read_area(id, entry)
		if not area.is_empty():
			areas.append(area)


func _read_area(id: String, entry: Dictionary) -> Dictionary:
	var area := {"id": id, "maps": _strings(entry.get("maps", [])), "lifts_when": _strings(entry.get("lifts_when", [])),
		"outline": PackedVector2Array(), "lines": [] as Array[PackedVector2Array], "line_width": float(entry.get("line_width", 0.015)),
		"marker": null, "place": {}}
	if entry.has("outline"):
		var points := _points(entry["outline"], id, "outline")
		if points.size() < 3:
			errors.append("%s: area \"%s\": an outline needs at least 3 points" % [source, id])
		else:
			area["outline"] = points
	if entry.has("lines"):
		if not entry["lines"] is Array:
			errors.append("%s: area \"%s\": lines must be a list of lists of points" % [source, id])
		else:
			for line in entry["lines"]:
				var points := _points(line, id, "lines")
				if points.size() < 2:
					errors.append("%s: area \"%s\": a line needs at least 2 points" % [source, id])
				else:
					area["lines"].append(points)
	if entry.has("marker"):
		var marker := _points([entry["marker"]], id, "marker")
		if marker.size() == 1:
			area["marker"] = marker[0]
	if entry.has("place"):
		area["place"] = _read_place(id, entry["place"])
	return area


func _read_place(id: String, raw: Variant) -> Dictionary:
	if not raw is Dictionary or not (raw.has("term") or raw.has("label")):
		errors.append("%s: area \"%s\": a place needs a \"term\" or a \"label\"" % [source, id])
		return {}
	var at := _points([raw.get("at", null)], id, "place at")
	if at.size() != 1:
		errors.append("%s: area \"%s\": a place needs \"at\": [x, y]" % [source, id])
		return {}
	return {"term": str(raw.get("term", "")), "label": str(raw.get("label", "")), "icon": str(raw.get("icon", "")), "at": at[0], "named_when": _strings(raw.get("named_when", []))}


func _strings(raw: Variant) -> Array[String]:
	var out: Array[String] = []
	if raw is Array:
		for item in raw:
			out.append(str(item))
	return out


## A list of [x, y] pairs between 0 and 1 as points. A bad pair is reported
## and left out.
func _points(raw: Variant, id: String, field: String) -> PackedVector2Array:
	var out := PackedVector2Array()
	if not raw is Array:
		errors.append("%s: area \"%s\": %s must be a list of [x, y] points" % [source, id, field])
		return out
	for pair in raw:
		if pair is Array and pair.size() == 2 and (pair[0] is float or pair[0] is int) and (pair[1] is float or pair[1] is int) \
				and pair[0] >= 0.0 and pair[0] <= 1.0 and pair[1] >= 0.0 and pair[1] <= 1.0:
			out.append(Vector2(pair[0], pair[1]))
		else:
			errors.append("%s: area \"%s\": %s has a point that is not [x, y] between 0 and 1: %s" % [source, id, field, str(pair)])
	return out


## The area with this id, or an empty dictionary.
func area(id: String) -> Dictionary:
	for candidate in areas:
		if candidate["id"] == id:
			return candidate
	return {}


## True when the area's fog is lifted: any of its lift flags is set.
func is_lifted(candidate: Dictionary, story: RefCounted) -> bool:
	return story.has_any(candidate["lifts_when"])


## The ids of every lifted area.
func lifted_ids(story: RefCounted) -> Array[String]:
	var out: Array[String] = []
	for candidate in areas:
		if is_lifted(candidate, story):
			out.append(candidate["id"])
	return out


## The fog patches that are clear for this story: each {"id", "outline", "lines",
## "line_width"} of a lifted area that has an outline or lines.
func clear_patches(story: RefCounted) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for candidate in areas:
		if is_lifted(candidate, story) and (candidate["outline"].size() >= 3 or not candidate["lines"].is_empty()):
			out.append(candidate)
	return out


## The area that holds this game map, or an empty dictionary (a test map has none).
func area_for_map(map_name: String) -> Dictionary:
	for candidate in areas:
		if map_name in candidate["maps"]:
			return candidate
	return {}


## The icons and names to draw: each {"area", "term", "label", "icon", "at",
## "visited": bool}.
## A place shows fully once its area is lifted, faintly while it is only named,
## and not at all before that.
func places(story: RefCounted) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for candidate in areas:
		var place: Dictionary = candidate["place"]
		if place.is_empty():
			continue
		var visited := is_lifted(candidate, story)
		if visited or story.has_any(place["named_when"]):
			out.append({"area": candidate["id"], "term": place["term"], "label": place["label"], "icon": place["icon"], "at": place["at"], "visited": visited})
	return out
