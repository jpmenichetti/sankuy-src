extends RefCounted
## The one save file. It holds {version, map, spot, hearts, flags}: the story
## flags are the progress, and loading is opening that map with them.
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
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) == OK:
		var save := _checked(json.data)
		if not save.is_empty():
			return save
	_set_aside()
	return {}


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
	file.store_string(JSON.stringify({
		"version": VERSION, "map": save["map"], "spot": [spot.x, spot.y],
		"hearts": save["hearts"], "flags": save["flags"],
	}, "\t"))
	var failed := file.get_error() != OK
	file.close()
	return not failed and DirAccess.rename_absolute(temporary, path) == OK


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
	if not (spot is Array and spot.size() == 2 and spot[0] is float and spot[1] is float):
		return {}
	if not (hearts is float and flags is Array and flags.all(func(flag: Variant) -> bool: return flag is String)):
		return {}
	return {"map": map, "spot": Vector2i(int(spot[0]), int(spot[1])), "hearts": int(hearts), "flags": flags}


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
