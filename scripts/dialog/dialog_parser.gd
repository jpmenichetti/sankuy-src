extends RefCounted
## Turns the text of a dialog file into scenes. Pure parsing, no nodes.
##
## A file is a list of scenes. Each starts with [scene_id] and holds:
##   SPEAKER: text            a spoken line (text may hold {Name} tags)
##   > choice: A -> a | B -> b   a choice; each option names the scene it plays
##   # [event args] prose      a stage direction that starts a game event
##   # prose                   a note for the reader, never shown or played
## A line, choice or event may end with `@when flag,flag` and/or `@unless flag`:
## it then plays only when every `when` flag is set and no `unless` flag is.
## A line may also end with `@spirit voice` (only the sword's eye glows, the
## spirit isn't seen) `@spirit faint` (he is fainter than usual) or `@spirit
## afraid` (he and the eye flicker, like a light about to go out).
## Every problem becomes a line in `errors` naming the file and line.

## What parse() records for each item of a scene:
##   {"type": "line", "speaker": "ULUN", "text": "...", "line": 12}
##   {"type": "choice", "options": [{"label": "Take it", "scene": "b"}], "line": 12}
##   {"type": "event", "name": "shake", "args": [], "note": "prose", "line": 12}
##   {"type": "note", "text": "prose", "line": 12}

const SPIRIT_MARKS := ["voice", "faint", "afraid"]

## scene id -> {"id", "file", "line", "items": Array[Dictionary]}
var scenes := {}
var errors: Array[String] = []
var source := ""


static func parse(text: String, file_name: String) -> RefCounted:
	var parser: RefCounted = (load("res://scripts/dialog/dialog_parser.gd") as GDScript).new()
	parser.source = file_name
	parser._parse(text)
	return parser


func _parse(text: String) -> void:
	var header := RegEx.create_from_string("^\\[([A-Za-z0-9_]+)\\]$")
	var spoken := RegEx.create_from_string("^([\\p{L}\\p{N}_]+):\\s*(.*)$")
	var direction := RegEx.create_from_string("^#\\s*\\[([A-Za-z_]+)([^\\]]*)\\]\\s*(.*)$")
	var current: Dictionary = {}
	var lines := text.replace("\r", "").split("\n")
	for i in lines.size():
		var number := i + 1
		var line: String = lines[i].strip_edges()
		if line == "":
			continue
		var found := header.search(line)
		if found:
			var id := found.get_string(1)
			if scenes.has(id):
				errors.append("%s:%d: scene [%s] is already defined at line %d of %s" % [source, number, id, scenes[id]["line"], source])
				current = {"items": []}
			else:
				current = {"id": id, "file": source, "line": number, "items": []}
				scenes[id] = current
			continue
		if current.is_empty():
			errors.append("%s:%d: this line comes before any [scene_id]" % [source, number])
			continue
		var conditions := _take_conditions(line, number)
		line = conditions["line"]
		if line.begins_with("#"):
			var event := direction.search(line)
			if event:
				var args: Array[String] = []
				for word in event.get_string(2).strip_edges().split(" ", false):
					args.append(word)
				current["items"].append({"type": "event", "name": event.get_string(1), "args": args, "note": event.get_string(3), "line": number})
			else:
				current["items"].append({"type": "note", "text": line.trim_prefix("#").strip_edges(), "line": number})
		elif line.begins_with(">"):
			_parse_choice(line, number, current)
		else:
			var speech := spoken.search(line)
			if speech == null or speech.get_string(2) == "":
				errors.append("%s:%d: expected SPEAKER: text, a > choice, or a # direction, got \"%s\"" % [source, number, line])
				continue
			current["items"].append({"type": "line", "speaker": speech.get_string(1), "text": speech.get_string(2), "line": number})
		_attach(current, conditions, number)


## Cuts trailing `@when ...` / `@unless ...` / `@spirit ...` off a line. Returns
## the line without them, the flag lists and the spirit mark found.
func _take_conditions(line: String, number: int) -> Dictionary:
	var out := {"line": line, "when": [], "unless": [], "spirit": ""}
	var tail := RegEx.create_from_string("\\s@(when|unless|spirit)(?:\\s+(\\S+))?\\s*$")
	var flag := RegEx.create_from_string("^[A-Za-z0-9_:.\\-]+(,[A-Za-z0-9_:.\\-]+)*$")
	while true:
		var found := tail.search(out["line"])
		if found == null:
			break
		var value := found.get_string(2)
		if found.get_string(1) == "spirit":
			if value in SPIRIT_MARKS:
				out["spirit"] = value
			else:
				errors.append("%s:%d: @spirit must be \"@spirit voice\", \"@spirit faint\" or \"@spirit afraid\" (got \"%s\")" % [source, number, value])
		elif value == "" or not flag.search(value):
			errors.append("%s:%d: @%s needs flags like \"@%s has_sword,seen:x\" (got \"%s\")" % [source, number, found.get_string(1), found.get_string(1), value])
		else:
			out[found.get_string(1)].append_array(value.split(","))
		out["line"] = out["line"].substr(0, found.get_start())
	return out


func _attach(scene: Dictionary, conditions: Dictionary, number: int) -> void:
	if scene["items"].is_empty():
		return
	var item: Dictionary = scene["items"].back()
	if conditions["spirit"] != "":
		if item["type"] == "line":
			item["spirit"] = conditions["spirit"]
		else:
			errors.append("%s:%d: @spirit only goes on a spoken line" % [source, number])
	if not conditions["when"].is_empty():
		item["when"] = conditions["when"]
	if not conditions["unless"].is_empty():
		item["unless"] = conditions["unless"]


func _parse_choice(line: String, number: int, scene: Dictionary) -> void:
	var body := line.trim_prefix(">").strip_edges()
	if not body.begins_with("choice:"):
		errors.append("%s:%d: a line starting with > must be \"> choice: Label -> scene | Label -> scene\"" % [source, number])
		return
	var options: Array[Dictionary] = []
	for part in body.trim_prefix("choice:").split("|"):
		var pair := part.split("->")
		if pair.size() != 2 or pair[0].strip_edges() == "" or pair[1].strip_edges() == "":
			errors.append("%s:%d: the choice option \"%s\" must look like \"Label -> scene_id\"" % [source, number, part.strip_edges()])
			continue
		options.append({"label": pair[0].strip_edges(), "scene": pair[1].strip_edges()})
	if options.is_empty():
		return
	scene["items"].append({"type": "choice", "options": options, "line": number})
