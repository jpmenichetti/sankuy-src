extends "res://tests/test_case.gd"
## The dialog store: every file read, duplicates caught, reloading.

const StoreScript := preload("res://scripts/dialog/dialog_store.gd")
const FIXTURE := "user://dialog_fixture"
const TERMS := '{"terms": [{"id": "Ulun", "name": "Ulun", "icon": "🌱", "speaks": true}, {"id": "Sankan", "name": "Sankan", "icon": "🏡", "speaks": false}]}'


func _fresh_dir() -> String:
	var dir := ProjectSettings.globalize_path(FIXTURE)
	DirAccess.make_dir_recursive_absolute(dir)
	for file in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(file))
	_write("terms.json", TERMS)
	return dir


func _write(file: String, text: String) -> void:
	var handle := FileAccess.open(FIXTURE.path_join(file), FileAccess.WRITE)
	handle.store_string(text)
	handle.close()


func test_scenes_from_every_file_are_found_by_id() -> void:
	var dir := _fresh_dir()
	_write("farm.txt", "[a]\nULUN: one\n")
	_write("village.txt", "[b]\nULUN: two {Sankan}\n")
	var store := StoreScript.new()
	var errors := store.load_from(dir)
	assert_eq(errors, [] as Array[String], "no errors")
	assert_true(store.has_scene("a") and store.has_scene("b"), "both scenes")
	assert_eq(store.scene("b")["file"], "village.txt", "knows its file")
	assert_true(store.scene("nope").is_empty(), "unknown scene is empty")
	store.free()


func test_the_same_scene_id_in_two_files_names_both_files() -> void:
	var dir := _fresh_dir()
	_write("farm.txt", "[a]\nULUN: one\n")
	_write("village.txt", "[a]\nULUN: two\n")
	var store := StoreScript.new()
	var errors := store.load_from(dir)
	assert_eq(errors.size(), 1, "one error")
	assert_true(errors[0].contains("farm.txt") and errors[0].contains("village.txt"), errors[0])
	store.free()


func test_an_unknown_name_tag_or_speaker_is_reported_with_file_and_line() -> void:
	var dir := _fresh_dir()
	_write("farm.txt", "[a]\nULUN: hi {Nobody}\nGHOST: boo\n")
	var store := StoreScript.new()
	var errors := store.load_from(dir)
	assert_true(errors.any(func(l: String) -> bool: return l.contains("farm.txt:2") and l.contains("{Nobody}")), str(errors))
	assert_true(errors.any(func(l: String) -> bool: return l.contains("farm.txt:3") and l.contains("GHOST")), str(errors))
	store.free()


func test_a_speaker_with_speaks_false_is_an_error() -> void:
	var dir := _fresh_dir()
	_write("farm.txt", "[a]\nSANKAN: hi\n")
	var store := StoreScript.new()
	assert_true(store.load_from(dir).any(func(l: String) -> bool: return l.contains("can't speak")), "reported")
	store.free()


func test_reloading_after_a_file_changes_returns_the_new_text() -> void:
	var dir := _fresh_dir()
	_write("farm.txt", "[a]\nULUN: before\n")
	var store := StoreScript.new()
	store.load_from(dir)
	assert_eq(store.scene("a")["items"][0]["text"], "before", "first read")
	_write("farm.txt", "[a]\nULUN: after\n")
	store.load_from(dir)
	assert_eq(store.scene("a")["items"][0]["text"], "after", "second read")
	store.free()


func test_a_missing_terms_file_is_an_error() -> void:
	var dir := _fresh_dir()
	DirAccess.remove_absolute(dir.path_join("terms.json"))
	var store := StoreScript.new()
	assert_true(store.load_from(dir)[0].contains("terms.json"), "names the file")
	store.free()


func test_the_project_dialog_folder_loads_with_no_errors() -> void:
	var store := StoreScript.new()
	assert_eq(store.load_from("res://dialog"), [] as Array[String], "no errors")
	store.free()
