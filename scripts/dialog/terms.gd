extends RefCounted
## The names in dialog/terms.json: ID, display name, icon, and whether the
## name can speak. Resolves a speaker label to its name and cuts a line of
## text into plain text and {Name} pieces so the dialog box can draw each
## icon its own way. Pure, no nodes.

## id -> {"id", "name", "icon", "speaks"}
var terms := {}
var errors: Array[String] = []
var source := ""


## Speaks without a name or an icon: the villagers of Sankan.
const UNNAMED_SPEAKER := "VILLAGER"


static func parse(json_text: String, file_name: String = "terms.json") -> RefCounted:
	var result: RefCounted = (load("res://scripts/dialog/terms.gd") as GDScript).new()
	result.source = file_name
	result._parse(json_text)
	return result


func _parse(json_text: String) -> void:
	var json := JSON.new()
	if json.parse(json_text) != OK:
		errors.append("%s: not valid JSON, line %d: %s" % [source, json.get_error_line(), json.get_error_message()])
		return
	var list: Variant = json.data.get("terms") if json.data is Dictionary else null
	if not list is Array:
		errors.append("%s: the file must be { \"terms\": [ ... ] }" % source)
		return
	for entry in list:
		if not (entry is Dictionary and entry.get("id") is String and entry["id"] != ""):
			errors.append("%s: every term needs an \"id\"" % source)
			continue
		var id: String = entry["id"]
		if terms.has(id):
			errors.append("%s: the name \"%s\" is listed twice" % [source, id])
			continue
		terms[id] = {
			"id": id,
			"name": str(entry.get("name", id)),
			"icon": str(entry.get("icon", "")),
			"speaks": entry.get("speaks", false) == true,
		}


## A name in lower case without accents, for picture file names: "Ñay" is
## "nay", so its icon is assets/ui/icon_nay.png and its picture nay_front.png.
static func slug(id: String) -> String:
	var out := id.to_lower()
	for pair in [["ñ", "n"], ["á", "a"], ["é", "e"], ["í", "i"], ["ó", "o"], ["ú", "u"], ["ü", "u"]]:
		out = out.replace(pair[0], pair[1])
	return out


## The term a speaker label names (case doesn't matter), or an empty
## dictionary. A missing speaker or one that can't speak adds an error naming
## `where` ("file:line") to `problems`.
func resolve_speaker(label: String, where: String, problems: Array[String]) -> Dictionary:
	var wanted := label.to_lower()
	if wanted == UNNAMED_SPEAKER.to_lower():
		return {} # an unnamed villager: no name, no icon
	for id in terms:
		if id.to_lower() == wanted:
			if not terms[id]["speaks"]:
				problems.append("%s: %s is in %s but can't speak (set \"speaks\": true)" % [where, label, source])
				return {}
			return terms[id]
	problems.append("%s: the speaker %s is not in %s" % [where, label, source])
	return {}


## Cuts text into pieces: {"kind": "text", "text"} and {"kind": "name", "id",
## "name", "icon"}. A {Tag} that isn't in the terms adds an error naming
## `where` to `problems` and stays in the text as it was written.
func split(text: String, where: String, problems: Array[String]) -> Array[Dictionary]:
	var pieces: Array[Dictionary] = []
	var tag := RegEx.create_from_string("\\{([^{}]+)\\}")
	var at := 0
	for found in tag.search_all(text):
		if found.get_start() > at:
			_add_text(pieces, text.substr(at, found.get_start() - at))
		var id := found.get_string(1)
		if terms.has(id):
			var term: Dictionary = terms[id]
			pieces.append({"kind": "name", "id": id, "name": term["name"], "icon": term["icon"]})
		else:
			problems.append("%s: {%s} is not in %s" % [where, id, source])
			_add_text(pieces, found.get_string())
		at = found.get_end()
	if at < text.length():
		_add_text(pieces, text.substr(at))
	return pieces


func _add_text(pieces: Array[Dictionary], text: String) -> void:
	if not pieces.is_empty() and pieces.back()["kind"] == "text":
		pieces.back()["text"] += text
	else:
		pieces.append({"kind": "text", "text": text})
