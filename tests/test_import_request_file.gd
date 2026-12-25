extends "res://tests/test_case.gd"
## Reading and updating request files.

const Fixtures := preload("res://tests/import_fixtures.gd")
const RequestFile := preload("res://tools/import/request_file.gd")


func test_parses_kind_files_and_fixes() -> void:
	var text := Fixtures.request_text("character", ["a_front.png", "a_back.png", "a_walk_side.png   # sheet"],
		["a_back.png: mirror", "a_walk_side.png: frames=4"])
	var request := RequestFile.parse(text)
	assert_false(request.has("error"), str(request.get("error", "")))
	assert_eq(request.get("status"), "requested", "status")
	assert_eq(request.get("kind"), "character", "kind")
	assert_eq(request.get("files"), ["a_front.png", "a_back.png", "a_walk_side.png"], "files without comments")
	assert_eq(request.get("fixes", {}).get("a_back.png", {}).get("mirror"), true, "mirror fix")
	assert_eq(request.get("fixes", {}).get("a_walk_side.png", {}).get("frames"), 4, "frames fix")


func test_unknown_fix_is_an_error() -> void:
	var request := RequestFile.parse(Fixtures.request_text("character", ["a.png"], ["a.png: rotate"]))
	assert_true(str(request.get("error", "")).contains("rotate"), "names the unknown fix")


func test_fix_for_an_unlisted_file_is_an_error() -> void:
	var request := RequestFile.parse(Fixtures.request_text("character", ["hero_back.png"], ["hero_bak.png: mirror"]))
	assert_true(str(request.get("error", "")).contains("hero_bak.png"), "names the unlisted file")


func test_illustration_is_a_known_kind() -> void:
	var request := RequestFile.parse(Fixtures.request_text("illustration", ["valley_map.png"]))
	assert_false(request.has("error"), "illustration parses")
	assert_eq(request.get("kind"), "illustration", "kind")


func test_unknown_kind_is_an_error() -> void:
	var request := RequestFile.parse(Fixtures.request_text("sprite", ["a.png"]))
	assert_true(request.has("error"), "unknown kind is reported")


func test_status_update_changes_only_the_status_value() -> void:
	var text := Fixtures.request_text("ui", ["icon.png"])
	var updated := RequestFile.with_status(text, "received")
	assert_true(updated.contains("Status: received            # requested / received / done"), "status value replaced, comment kept")
	assert_true(updated.contains("Status: this line is part of a prompt and must not change."), "prompt text untouched")
	assert_eq(RequestFile.with_status(updated, "requested"), text, "only the status value differs")


func test_parses_the_real_farmer_request() -> void:
	var request := RequestFile.parse(FileAccess.get_file_as_string("res://assets/requests/farmer.md"))
	assert_false(request.has("error"), str(request.get("error", "")))
	assert_eq(request.get("kind"), "character", "kind")
	assert_eq(request.get("status"), "done", "status")
	assert_eq(request.get("files"), ["farmer_front.png", "farmer_back.png", "farmer_side.png", "farmer_walk_side.png"], "files")
	var fixes: Dictionary = request.get("fixes", {})
	assert_eq(fixes.get("farmer_back.png", {}).get("mirror"), true, "back view is mirrored")
	assert_eq(fixes.get("farmer_walk_side.png", {}).get("frames"), 4, "walk sheet has 4 frames")
