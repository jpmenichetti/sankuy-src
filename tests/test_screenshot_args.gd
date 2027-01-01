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


func test_play_argument_names_a_scene_and_how_many_lines_to_read_first() -> void:
	assert_eq(Screenshot.parse_play(PackedStringArray(["--play=village_yalan_legend:3"])), {"scene": "village_yalan_legend", "lines": 3})
	assert_eq(Screenshot.parse_play(PackedStringArray(["--play=field_too_early"])), {"scene": "field_too_early", "lines": 0})
	assert_eq(Screenshot.parse_play(PackedStringArray(["--play="])), {})
	assert_eq(Screenshot.parse_play(PackedStringArray([])), {})


func test_map_argument_names_a_level() -> void:
	assert_eq(Screenshot.parse_map(PackedStringArray(["--map=village"])), "village")
	assert_eq(Screenshot.parse_map(PackedStringArray(["--map=village@from_ruins"])), "village@from_ruins")
	assert_eq(Screenshot.parse_map(PackedStringArray([])), "")


func test_a_map_that_is_not_a_plain_name_is_ignored() -> void:
	assert_eq(Screenshot.parse_map(PackedStringArray(["--map="])), "")
	assert_eq(Screenshot.parse_map(PackedStringArray(["--map=../secret"])), "")


func test_look_argument_gives_a_direction_on_the_ground() -> void:
	assert_eq(Screenshot.parse_look(PackedStringArray(["--look=1,0"])), Vector2(1, 0))
	assert_almost(Screenshot.parse_look(PackedStringArray(["--look=-3,4"])).x, -0.6, 0.0001)
	assert_eq(Screenshot.parse_look(PackedStringArray([])), Vector2.ZERO)


func test_a_bad_look_argument_is_ignored() -> void:
	for bad in ["--look=", "--look=north", "--look=0,0", "--look=1", "--look=1,2,3", "--look=a,b"]:
		assert_eq(Screenshot.parse_look(PackedStringArray([bad])), Vector2.ZERO, bad)


func test_reads_how_far_into_the_comic() -> void:
	for case: Array in [[[], -1.0], [["--comic=12.5"], 12.5], [["--comic=-3"], 0.0], [["--comic=abc"], -1.0]]:
		assert_eq(Screenshot.parse_comic(PackedStringArray(case[0])), case[1], str(case[0]))
