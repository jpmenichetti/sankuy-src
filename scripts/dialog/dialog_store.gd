extends Node
## Every scene in dialog/, read from the text files, with the names from
## dialog/terms.json. Registered as the autoload `Dialog`; tests make their
## own with load_from(). Reloading (F5) reads the files again.
##
## Files come from the repo's dialog/ folder next to the exported app when
## it exists (so a line can be edited without a new build), else from the
## packed copy.

const Parser := preload("res://scripts/dialog/dialog_parser.gd")
const Objectives := preload("res://scripts/story/objective_router.gd")
const Terms := preload("res://scripts/dialog/terms.gd")
const PACKED_DIR := "res://dialog"

signal reloaded

## scene id -> {"id", "file", "line", "items"}
var scenes := {}
var terms: RefCounted = Terms.parse('{"terms": []}')
## The objective steps from objectives.json (an empty router when the file is missing).
var objectives: RefCounted = Objectives.parse('{"steps": []}')
## Every problem found in the files, as lines naming file and line.
var errors: Array[String] = []
## The folder read right now.
var dir := ""

var _override_dir := ""


func _ready() -> void:
	_override_dir = exported_app_dialog_dir()
	reload()


## The repo's dialog folder next to the exported app (build/Sankuy.app ->
## dialog/), or "" when running from the project or when it isn't there.
static func exported_app_dialog_dir() -> String:
	var config_dir: String = (load("res://scripts/autoload/config_store.gd") as GDScript).exported_app_config_dir()
	if config_dir == "":
		return ""
	var candidate := config_dir.get_base_dir().path_join("dialog")
	return candidate if DirAccess.dir_exists_absolute(candidate) else ""


## Reads the files again. Returns the problems found (also kept in `errors`).
func reload() -> Array[String]:
	return load_from(_override_dir if _override_dir != "" else PACKED_DIR)


## Reads every .txt scene file and terms.json in `folder`.
func load_from(folder: String) -> Array[String]:
	dir = folder
	scenes = {}
	errors = []
	var terms_path := folder.path_join("terms.json")
	if FileAccess.file_exists(terms_path):
		terms = Terms.parse(FileAccess.get_file_as_string(terms_path), "terms.json")
		errors.append_array(terms.errors)
	else:
		terms = Terms.parse('{"terms": []}')
		errors.append("terms.json was not found in %s" % folder)
	var objectives_path := folder.path_join("objectives.json")
	if FileAccess.file_exists(objectives_path):
		objectives = Objectives.parse(FileAccess.get_file_as_string(objectives_path), "objectives.json", terms)
		errors.append_array(objectives.errors)
	else:
		objectives = Objectives.parse('{"steps": []}')
	var files: Array[String] = []
	var listing := DirAccess.open(folder)
	if listing:
		for file in listing.get_files():
			if file.ends_with(".txt"):
				files.append(file)
	files.sort()
	for file in files:
		var parsed: RefCounted = Parser.parse(FileAccess.get_file_as_string(folder.path_join(file)), file)
		errors.append_array(parsed.errors)
		for id in parsed.scenes:
			if scenes.has(id):
				errors.append("scene [%s] is in both %s and %s; scene IDs must be unique" % [id, scenes[id]["file"], file])
			else:
				scenes[id] = parsed.scenes[id]
	_check_scenes()
	reloaded.emit()
	return errors


func has_scene(id: String) -> bool:
	return scenes.has(id)


func scene(id: String) -> Dictionary:
	return scenes.get(id, {})


## Speakers and {Tags} that aren't in terms.json, found when the files are
## read so a mistake shows up on screen before the scene plays.
func _check_scenes() -> void:
	for id in scenes:
		var entry: Dictionary = scenes[id]
		for item in entry["items"]:
			var where := "%s:%d" % [entry["file"], item["line"]]
			if item["type"] == "line":
				terms.resolve_speaker(item["speaker"], where, errors)
				terms.split(item["text"], where, errors)
			elif item["type"] == "choice":
				for option in item["options"]:
					terms.split(option["label"], where, errors)
