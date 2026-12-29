extends "res://tests/test_case.gd"
## Every paragraph in library/library.txt matches the approved docs/library.md
## word for word, once names are written as {Tags}, and carries the flags the
## approved file names. This test reads the approved file its own way, so a
## slip in the conversion shows up here.

const Book := preload("res://scripts/library/library_book.gd")
const Terms := preload("res://scripts/dialog/terms.gd")
const APPROVED := "res://docs/library.md"
const VARIATION_SELECTOR := "\ufe0f"


## Approved entries: [{"name", "meaning", "paragraphs": [{"flags": Array, "text"}]}].
func _approved(terms: RefCounted) -> Array:
	var entries: Array = []
	var current: Dictionary = {}
	var flags: Array = []
	var capture := false
	for raw in FileAccess.get_file_as_string(APPROVED).split("\n"):
		var line: String = raw.strip_edges()
		if line.begins_with("## "):
			current = {"name": _name_of(line.trim_prefix("## ")), "meaning": "", "paragraphs": []}
			entries.append(current)
			capture = true
		elif current.is_empty():
			continue
		elif line.begins_with("Name:"):
			current["meaning"] = line.trim_prefix("Name:").strip_edges().trim_prefix("\"").trim_suffix("\"")
		elif line.begins_with("**") and not line.begins_with("**How"):
			flags = _flags_of(line)
		elif line.begins_with("> ") and capture:
			current["paragraphs"].append({"flags": flags, "text": _tag_names(line.trim_prefix("> "), terms)})
	return entries


func _name_of(heading: String) -> String:
	var words := heading.replace(VARIATION_SELECTOR, "").split(" ", false)
	return words[words.size() - 1]


## The story flags a heading line asks for: the backticked words, except "M5".
## has_sword is a flag; every other word is a scene, so it is seen:<scene>.
func _flags_of(line: String) -> Array:
	var out: Array = []
	for found in RegEx.create_from_string("`([^`]+)`").search_all(line):
		for word in found.get_string(1).split(",", false):
			var id := word.strip_edges()
			if id == "M5" or id == "":
				continue
			out.append(id if id == "has_sword" else "seen:" + id)
	return out


func _tag_names(text: String, terms: RefCounted) -> String:
	var out := text
	for id in terms.terms:
		if id == "scale":
			continue
		out = RegEx.create_from_string("\\b%s\\b" % id).sub(out, "{%s}" % id, true)
	return out


func test_every_approved_paragraph_is_in_the_library_file_with_the_same_flags() -> void:
	var terms := Terms.parse(FileAccess.get_file_as_string("res://dialog/terms.json"))
	var book := Book.parse(FileAccess.get_file_as_string("res://library/library.txt"), "library.txt", terms)
	assert_eq(book.errors, [], "library.txt is clean")
	var approved := _approved(terms)
	assert_eq(approved.size(), 7, "seven approved entries")
	assert_eq(book.entries.size(), approved.size(), "the same number of entries")
	for i in mini(approved.size(), book.entries.size()):
		var want: Dictionary = approved[i]
		var have: Dictionary = book.entries[i]
		assert_eq(have["id"], want["name"], "entry %d is %s" % [i, want["name"]])
		assert_eq(have["meaning"], want["meaning"], "%s: the meaning of the name" % want["name"])
		assert_eq(have["paragraphs"].size(), want["paragraphs"].size(), "%s: paragraph count" % want["name"])
		for j in mini(want["paragraphs"].size(), have["paragraphs"].size()):
			assert_eq(have["paragraphs"][j]["text"], want["paragraphs"][j]["text"], "%s paragraph %d text" % [want["name"], j + 1])
			var flags: Array = have["paragraphs"][j]["when"]
			if have["paragraphs"][j]["always"]:
				flags = ["always"]
			var expected: Array = want["paragraphs"][j]["flags"]
			if expected.is_empty():
				expected = ["always"]
			flags.sort()
			expected.sort()
			assert_eq(flags, expected, "%s paragraph %d flags" % [want["name"], j + 1])
