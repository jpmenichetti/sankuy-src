extends RefCounted
## The settings file: {music, sounds}, each a volume step from 0 to MOST. Kept
## apart from the save, so New game doesn't reset it. Written like the save
## (see save_store.gd); a file that can't be read just gives the defaults.

const DEFAULT_PATH := "user://settings.json"
const KINDS := ["music", "sounds"]
const MOST := 10

var path := DEFAULT_PATH


func _init(file_path: String = DEFAULT_PATH) -> void:
	path = file_path


## {music: int, sounds: int}. Whatever can't be read takes its step from
## `starting`, else the loudest.
func read(starting := {}) -> Dictionary:
	var data := _parsed(path)
	if not FileAccess.file_exists(path):
		# Windows removes the old file before moving the new one in.
		data = _parsed(path + ".tmp")
	var out := {}
	for kind in KINDS:
		var value: Variant = data.get(kind)
		out[kind] = clampi(int(value), 0, MOST) if value is float else starting.get(kind, MOST)
	return out


func write(values: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(values, "\t"))
	var failed := file.get_error() != OK
	file.close()
	return not failed and DirAccess.rename_absolute(temporary, path) == OK


static func _parsed(file_path: String) -> Dictionary:
	if not FileAccess.file_exists(file_path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(file_path)) != OK or not json.data is Dictionary:
		return {}
	return json.data
