extends "res://tests/test_case.gd"
## Reading the --screenshot=<path> argument.

const Screenshot := preload("res://scripts/autoload/screenshot.gd")


func test_no_arguments_means_no_screenshot() -> void:
	assert_eq(Screenshot.parse_target(PackedStringArray()), {}, "no screenshot without the argument")
	assert_eq(Screenshot.parse_target(PackedStringArray(["--dir=res://tests"])), {}, "other arguments are ignored")


func test_reads_the_target_path() -> void:
	var target := Screenshot.parse_target(PackedStringArray(["--screenshot=/tmp/x.png"]))
	assert_eq(target.get("path"), "/tmp/x.png", "target path")


func test_empty_path_is_an_error() -> void:
	var target := Screenshot.parse_target(PackedStringArray(["--screenshot="]))
	assert_true(target.has("error"), "empty path is reported")
	assert_false(target.has("path"), "no screenshot is taken")


func test_menu_argument_names_a_known_screen() -> void:
	assert_eq(Screenshot.parse_menu(PackedStringArray(["--menu=map"])), "map")
	assert_eq(Screenshot.parse_menu(PackedStringArray(["--screenshot=a.png", "--menu=library"])), "library")


func test_unknown_or_missing_menu_gives_nothing() -> void:
	assert_eq(Screenshot.parse_menu(PackedStringArray(["--menu=quit"])), "")
	assert_eq(Screenshot.parse_menu(PackedStringArray([])), "")


func test_story_argument_splits_flags() -> void:
	assert_eq(Screenshot.parse_story(PackedStringArray(["--story=has_sword, visited:farm,seen:river_kalnal"])), ["has_sword", "visited:farm", "seen:river_kalnal"] as Array[String])
	assert_eq(Screenshot.parse_story(PackedStringArray([])).size(), 0)
