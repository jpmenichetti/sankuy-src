extends "res://tests/test_case.gd"
## The save file on disk. Uses its own folder, never the player's save.

const SaveStore := preload("res://scripts/save/save_store.gd")
const FOLDER := "user://test_save_store"
const FILE := FOLDER + "/save.json"

const SAVE := {"map": "wood", "spot": Vector2i(4, 14), "hearts": 2, "flags": ["has_sword", "chest:wood_path"]}


func _fresh() -> RefCounted:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	for name in DirAccess.get_files_at(FOLDER):
		DirAccess.remove_absolute(FOLDER.path_join(name))
	return SaveStore.new(FILE)


func _put(text: String) -> void:
	var file := FileAccess.open(FILE, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _files() -> Array:
	var out: Array = Array(DirAccess.get_files_at(FOLDER))
	out.sort()
	return out


func test_what_is_written_reads_back() -> void:
	var store := _fresh()
	assert_true(store.write(SAVE), "written")
	assert_eq(SaveStore.new(FILE).read(), SAVE)
	assert_true(store.write(SAVE), "written over")
	assert_eq(_files(), ["save.json"], "no temporary file is left")


func test_no_file_is_no_save_and_creates_nothing() -> void:
	var store := _fresh()
	assert_eq(store.read(), {})
	assert_eq(_files(), [])


func test_a_damaged_save_is_kept_aside() -> void:
	var good := {"version": 1, "map": "wood", "spot": [4, 14], "hearts": 3, "flags": []}
	var bad := ["{not json", "[1, 2]", ""]
	for change in [["version", 99], ["version", 1.5], ["map", "nowhere"], ["map", "../wood"], ["spot", [1]], ["hearts", "3"], ["flags", [1]], ["flags", null]]:
		var data := good.duplicate(true)
		data[change[0]] = change[1]
		bad.append(JSON.stringify(data))
	for missing in good:
		var data := good.duplicate(true)
		data.erase(missing)
		bad.append(JSON.stringify(data))
	for text: String in bad:
		var store := _fresh()
		_put(text)
		assert_eq(store.read(), {}, "not used: " + text)
		assert_eq(_files(), ["save.damaged.json"], "set aside: " + text)
		assert_eq(FileAccess.get_file_as_string(FOLDER + "/save.damaged.json"), text, "as it was")


func test_a_second_damaged_save_does_not_replace_the_first() -> void:
	var store := _fresh()
	_put("one")
	store.read()
	_put("two")
	store.read()
	assert_eq(_files(), ["save.damaged.json", "save.damaged2.json"])
	assert_eq(FileAccess.get_file_as_string(FOLDER + "/save.damaged.json"), "one")


func test_a_save_left_in_the_second_file_is_recovered() -> void:
	var store := _fresh()
	store.write(SAVE)
	DirAccess.rename_absolute(FILE, FILE + ".tmp")
	assert_eq(store.read(), SAVE)
	assert_eq(_files(), ["save.json"])


func test_a_half_written_second_file_is_no_save() -> void:
	var store := _fresh()
	var file := FileAccess.open(FILE + ".tmp", FileAccess.WRITE)
	file.store_string("{\"version\": 1, \"ma")
	file.close()
	assert_eq(store.read(), {})


func test_the_restart_point_reads_back() -> void:
	var save := SAVE.duplicate()
	save["back"] = Vector2i(3, 9)
	_fresh().write(save)
	assert_eq(SaveStore.new(FILE).read(), save)
