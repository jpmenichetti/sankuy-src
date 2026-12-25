extends "res://tests/test_case.gd"
## Loading the library files from a folder, every time.

const Files := preload("res://scripts/library/library_files.gd")
const Terms := preload("res://scripts/dialog/terms.gd")
const TERMS_JSON := '{"terms": [{"id": "Ulun", "name": "Ulun", "icon": "🌱", "speaks": true}]}'

var _dir := ""


func _fixture(book: String, map: String) -> String:
	_dir = "user://library_fixture"
	DirAccess.make_dir_recursive_absolute(_dir)
	var f := FileAccess.open(_dir.path_join("library.txt"), FileAccess.WRITE)
	f.store_string(book)
	f.close()
	f = FileAccess.open(_dir.path_join("valley.json"), FileAccess.WRITE)
	f.store_string(map)
	f.close()
	return _dir


func test_reads_both_files() -> void:
	var folder := _fixture("[Ulun]\npicture: library_ulun\nmeaning: x\n@always\nHello.\n", '{"picture": "valley_map", "areas": []}')
	var loaded := Files.load_all(Terms.parse(TERMS_JSON), folder)
	assert_eq(loaded["errors"].size(), 0, str(loaded["errors"]))
	assert_eq(loaded["book"].entries.size(), 1)


func test_reads_again_each_time() -> void:
	var folder := _fixture("[Ulun]\npicture: a\nmeaning: x\n@always\nOne.\n", '{"areas": []}')
	var terms := Terms.parse(TERMS_JSON)
	assert_eq(Files.load_all(terms, folder)["book"].entries.size(), 1)
	_fixture("[Ulun]\npicture: a\nmeaning: x\n@always\nOne.\n[Ulun]\npicture: b\nmeaning: y\n@always\nTwo.\n", '{"areas": []}')
	var again := Files.load_all(terms, folder)
	assert_eq(again["book"].entries.size(), 2, "the edit shows up on the next read")


func test_missing_folder_reports_both_files() -> void:
	var loaded := Files.load_all(Terms.parse(TERMS_JSON), "user://no_such_library_folder")
	assert_eq(loaded["errors"].size() >= 2, true)
	assert_eq(loaded["book"].entries.size(), 0)


func test_packed_copy_loads_clean() -> void:
	var terms := Terms.parse(FileAccess.get_file_as_string("res://dialog/terms.json"))
	var loaded := Files.load_all(terms, Files.PACKED_DIR)
	assert_eq(loaded["errors"].size(), 0, str(loaded["errors"]))
