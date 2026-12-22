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
