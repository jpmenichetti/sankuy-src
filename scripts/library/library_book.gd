extends RefCounted
## The character library, read from library/library.txt. Pure parsing and
## deciding, no nodes. Every problem becomes a line in `errors` naming the
## file and line, and the rest of the book still loads.
##
## A file is a list of entries. Each starts with [Name] (a name from
## dialog/terms.json) and holds:
##   picture: library_ulun      the picture's file name, without .png
##   meaning: earth-hand        what the name means
##   @always                    a paragraph that shows from the start
##   @when flag | flag          a paragraph that shows once any of these flags is set
##   text lines...              the paragraph, with {Name} tags
##   # a note                   ignored
## A flag is a story flag such as has_sword, or seen:<scene> for a scene the
## player has watched. An entry shows once its first paragraph shows; every
## later paragraph whose flags are set is added below it, in file order.

const Terms := preload("res://scripts/dialog/terms.gd")

## Each: {"id", "line", "picture", "meaning", "paragraphs": Array[Dictionary]}.
## A paragraph is {"line", "always": bool, "when": Array[String], "text"}.
var entries: Array[Dictionary] = []
var errors: Array[String] = []
var source := ""
var terms: RefCounted


static func parse(text: String, file_name: String, name_terms: RefCounted) -> RefCounted:
	var book: RefCounted = (load("res://scripts/library/library_book.gd") as GDScript).new()
	book.source = file_name
	book.terms = name_terms
	book._parse(text)
	return book


func _parse(text: String) -> void:
	var header := RegEx.create_from_string("^\\[([^\\[\\]]+)\\]$")
	var entry: Dictionary = {}
	var paragraph: Dictionary = {}
	var lines := text.replace("\r", "").split("\n")
	for i in lines.size():
		var number := i + 1
		var line: String = lines[i].strip_edges()
		if line.begins_with("#"):
			continue
		if line == "":
			continue
		var found := header.search(line)
		if found:
			_close_paragraph(entry, paragraph)
			paragraph = {}
			_close_entry(entry)
			var id := found.get_string(1)
			if not terms.terms.has(id):
				errors.append("%s:%d: [%s] is not in %s" % [source, number, id, terms.source])
			entry = {"id": id, "line": number, "picture": "", "meaning": "", "paragraphs": []}
			continue
		if entry.is_empty():
			errors.append("%s:%d: this line comes before any [Name]" % [source, number])
			continue
		if line.begins_with("@"):
			_close_paragraph(entry, paragraph)
			paragraph = _open_paragraph(line, number)
			continue
		if paragraph.is_empty():
			if line.begins_with("picture:"):
				entry["picture"] = line.trim_prefix("picture:").strip_edges()
			elif line.begins_with("meaning:"):
				entry["meaning"] = line.trim_prefix("meaning:").strip_edges()
			else:
				errors.append("%s:%d: expected picture:, meaning:, @always or @when, got \"%s\"" % [source, number, line])
			continue
		paragraph["text"] = (paragraph["text"] + " " + line).strip_edges()
	_close_paragraph(entry, paragraph)
	_close_entry(entry)
	errors.append_array(check_tags())


func _open_paragraph(line: String, number: int) -> Dictionary:
	var paragraph := {"line": number, "always": false, "when": [], "text": ""}
	if line == "@always":
		paragraph["always"] = true
	elif line.begins_with("@when "):
		for flag in line.trim_prefix("@when ").split("|", false):
			paragraph["when"].append(flag.strip_edges())
	else:
		errors.append("%s:%d: a paragraph starts with \"@always\" or \"@when flag | flag\", got \"%s\"" % [source, number, line])
		paragraph["when"].append("")
	return paragraph


func _close_paragraph(entry: Dictionary, paragraph: Dictionary) -> void:
	if paragraph.is_empty() or entry.is_empty():
		return
	if paragraph["text"] == "":
		errors.append("%s:%d: this paragraph has no text" % [source, paragraph["line"]])
		return
	entry["paragraphs"].append(paragraph)


func _close_entry(entry: Dictionary) -> void:
	if entry.is_empty():
		return
	if entry["meaning"] == "":
		errors.append("%s:%d: [%s] has no meaning: line" % [source, entry["line"], entry["id"]])
	if entry["paragraphs"].is_empty():
		errors.append("%s:%d: [%s] has no paragraphs" % [source, entry["line"], entry["id"]])
		return
	entries.append(entry)


## What the library shows for this story, in file order. Each item is
## {"id", "name", "icon", "picture", "meaning", "paragraphs": Array of
## Array[Dictionary] pieces as Terms.split() returns}.
func visible_entries(story: RefCounted) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry in entries:
		if not terms.terms.has(entry["id"]):
			continue
		var paragraphs: Array = entry["paragraphs"]
		if not _shows(paragraphs[0], story):
			continue
		var shown: Array = []
		for paragraph in paragraphs:
			if _shows(paragraph, story):
				var problems: Array[String] = []
				shown.append(terms.split(paragraph["text"], "%s:%d" % [source, paragraph["line"]], problems))
		var term: Dictionary = terms.terms[entry["id"]]
		out.append({"id": entry["id"], "name": term["name"], "icon": term["icon"], "picture": entry["picture"], "meaning": entry["meaning"], "paragraphs": shown})
	return out


## Problems in {Name} tags inside paragraphs.
func check_tags() -> Array[String]:
	var problems: Array[String] = []
	for entry in entries:
		for paragraph in entry["paragraphs"]:
			terms.split(paragraph["text"], "%s:%d" % [source, paragraph["line"]], problems)
	return problems


func _shows(paragraph: Dictionary, story: RefCounted) -> bool:
	return paragraph["always"] or story.has_any(paragraph["when"])
