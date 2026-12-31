extends RefCounted
## The one save file. It holds {version, map, spot, hearts, flags}: the story
## flags are the progress, and loading is opening that map with them. `back`,
## when there, is where he returns after falling.
##
## A file that can't be used is renamed out of the way, never erased. From
## version 1 on, later chapters must read old saves: raise VERSION and convert
## in _upgrade when the format or the meaning of a flag changes.

const MapLoader := preload("res://scripts/level/map_loader.gd")

const VERSION := 1
const DEFAULT_PATH := "user://save.json"
const DAMAGED_SUFFIX := ".damaged"

var path := DEFAULT_PATH
## Where the maps a save may name are read from, besides the packed ones.
var levels_dir := ""
## Set when a damaged file couldn't be moved aside: nothing may overwrite it.
var _blocked := false


func _init(save_path: String = DEFAULT_PATH, levels: String = "") -> void:
	path = save_path
	levels_dir = levels


## {map, spot: Vector2i, hearts: int, flags: Array}, or {} when there is no
## usable save. A damaged one is set aside on the way.
func read() -> Dictionary:
	if not FileAccess.file_exists(path):
		return _recover()
	var save := _parsed(path)
	if save.is_empty():
		_set_aside()
	return save


## Writes to a second file and renames it over the save, so a crash leaves
## either the old save or the new one. False when it couldn't be written.
func write(save: Dictionary) -> bool:
	if _blocked:
		return false
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return false
	var spot: Vector2i = save["spot"]
	var data := {
		"version": VERSION, "map": save["map"], "spot": [spot.x, spot.y],
		"hearts": save["hearts"], "flags": save["flags"],
	}
	if save.has("back"):
		data["back"] = [save["back"].x, save["back"].y]
	file.store_string(JSON.stringify(data, "\t"))
	var failed := file.get_error() != OK
	file.close()
	return not failed and DirAccess.rename_absolute(temporary, path) == OK


## Windows removes the old save before moving the new one in. A crash in
## between leaves only the second file, which is then the save.
func _recover() -> Dictionary:
	var temporary := path + ".tmp"
	if not FileAccess.file_exists(temporary):
		return {}
	var save := _parsed(temporary)
	if not save.is_empty():
		DirAccess.rename_absolute(temporary, path)
	return save


func _parsed(file_path: String) -> Dictionary:
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(file_path)) != OK:
		return {}
	return _checked(json.data)


## The save in `data`, or {} when it isn't one this game can read.
func _checked(data: Variant) -> Dictionary:
	if not data is Dictionary:
		return {}
	var version: Variant = data.get("version")
	if not version is float or version != floorf(version) or version < 1 or version > VERSION:
		return {}
	data = _upgrade(data)
	var map: Variant = data.get("map")
	var spot: Variant = data.get("spot")
	var hearts: Variant = data.get("hearts")
	var flags: Variant = data.get("flags")
	if not (map is String and map.is_valid_identifier() and MapLoader.exists(map, levels_dir)):
		return {}
	if not _is_cell(spot):
		return {}
	if not (hearts is float and flags is Array and flags.all(func(flag: Variant) -> bool: return flag is String)):
		return {}
	var save := {"map": map, "spot": Vector2i(int(spot[0]), int(spot[1])), "hearts": int(hearts), "flags": flags}
	var back: Variant = data.get("back")
	if _is_cell(back):
		save["back"] = Vector2i(int(back[0]), int(back[1]))
	return save


static func _is_cell(value: Variant) -> bool:
	return value is Array and value.size() == 2 and value[0] is float and value[1] is float


## Turns an older version's data into this one's. Nothing to do yet.
func _upgrade(data: Dictionary) -> Dictionary:
	return data


func _set_aside() -> void:
	var stem := path.get_basename() + DAMAGED_SUFFIX
	var aside := "%s.%s" % [stem, path.get_extension()]
	var number := 2
	while FileAccess.file_exists(aside):
		aside = "%s%d.%s" % [stem, number, path.get_extension()]
		number += 1
	_blocked = DirAccess.rename_absolute(path, aside) != OK
