extends RefCounted
## Reads library/library.txt and library/valley.json from disk every time it is
## asked, so an edit shows the next time the menu opens. Files come from the
## repo's library/ folder next to the exported app when it exists, else from
## the packed copy.

const Book := preload("res://scripts/library/library_book.gd")
const ValleyMap := preload("res://scripts/library/valley_map.gd")
const PACKED_DIR := "res://library"
const BOOK_FILE := "library.txt"
const MAP_FILE := "valley.json"

## {"book": library book, "map": valley map, "errors": Array[String], "dir": String}
## `terms` resolves the {Name} tags. `folder` overrides where to read (tests).


static func load_all(terms: RefCounted, folder: String = "") -> Dictionary:
	var dir := folder if folder != "" else source_dir()
	var errors: Array[String] = []
	var book_text := _read(dir.path_join(BOOK_FILE), errors)
	var map_text := _read(dir.path_join(MAP_FILE), errors)
	var book: RefCounted = Book.parse(book_text, BOOK_FILE, terms)
	var valley: RefCounted = ValleyMap.parse(map_text if map_text != "" else "{}", MAP_FILE)
	errors.append_array(book.errors)
	errors.append_array(valley.errors)
	return {"book": book, "map": valley, "errors": errors, "dir": dir}


## The repo's library folder next to the exported app (build/Sankuy.app ->
## library/), or the packed copy.
static func source_dir() -> String:
	var config_dir: String = (load("res://scripts/autoload/config_store.gd") as GDScript).exported_app_config_dir()
	if config_dir != "":
		var candidate := config_dir.get_base_dir().path_join("library")
		if DirAccess.dir_exists_absolute(candidate):
			return candidate
	return PACKED_DIR


static func _read(path: String, errors: Array[String]) -> String:
	if not FileAccess.file_exists(path):
		errors.append("%s was not found" % path.get_file())
		return ""
	return FileAccess.get_file_as_string(path)
