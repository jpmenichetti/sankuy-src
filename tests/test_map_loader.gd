extends "res://tests/test_case.gd"
## The data side of changing maps.

const Loader := preload("res://scripts/level/map_loader.gd")
const Companion := preload("res://scripts/level/map_companion.gd")
const Grid := preload("res://scripts/level/level_grid.gd")
const Story := preload("res://scripts/story/story_flags.gd")


func _exit_json() -> String:
	return '{"exits": [{"at": [1, 3], "to": "x", "when": ["open"], "unless": ["shut"], "hidden_as": "%", "closed_as": "R"}]}'


func test_the_split_spec_separates_a_map_from_its_arrival() -> void:
	assert_eq(Loader.split_spec("village@from_ruins"), ["village", "from_ruins"] as Array[String], "with an arrival")
	assert_eq(Loader.split_spec("farm"), ["farm", ""] as Array[String], "without")


func test_an_exit_is_hidden_until_its_when_flags_are_set_and_closed_after_its_unless_flags() -> void:
	var grid := Grid.parse("P.>")
	var companion := Companion.parse(_exit_json(), grid, "m.json")
	var story := Story.new()
	var cell := Vector2i(2, 0)
	assert_eq(Loader.exit_overrides(companion, story), {cell: "%"}, "hidden before the flag")
	assert_true(Loader.exit_under(companion, cell, story).is_empty(), "can't be used")
	story.set_flag("open")
	assert_eq(Loader.exit_overrides(companion, story), {}, "drawn as itself once open")
	assert_false(Loader.exit_under(companion, cell, story).is_empty(), "can be used")
	story.set_flag("shut")
	assert_eq(Loader.exit_overrides(companion, story), {cell: "R"}, "closed afterwards")
	assert_true(Loader.exit_under(companion, cell, story).is_empty(), "can't be used again")


func test_an_unknown_arrival_names_itself_and_lands_on_the_start() -> void:
	var grid := Grid.parse("P..")
	var companion := Companion.parse('{"arrivals": {"here": [1, 3]}}', grid, "m.json")
	var messages: Array[String] = []
	assert_eq(Loader.arrival_cell(grid, companion, "here", "m", messages), Vector2i(2, 0), "a known arrival")
	assert_eq(messages.size(), 0, "no message")
	assert_eq(Loader.arrival_cell(grid, companion, "nowhere", "m", messages), Vector2i(0, 0), "the start instead")
	assert_true(messages[0].contains("nowhere"), messages[0])
	assert_eq(Loader.arrival_cell(grid, companion, "", "m", messages), Vector2i(0, 0), "no name means the start")


func test_a_trigger_fires_inside_its_corners_until_its_scene_is_seen() -> void:
	var grid := Grid.parse("P...\n....")
	var companion := Companion.parse('{"triggers": [{"cells": [[1, 2], [2, 3]], "scene": "boom", "when": ["a"]}]}', grid, "m.json")
	var story := Story.new()
	assert_true(Loader.trigger_under(companion, Vector2i(1, 0), story).is_empty(), "the flag isn't set")
	story.set_flag("a")
	assert_true(Loader.trigger_under(companion, Vector2i(0, 0), story).is_empty(), "outside the corners")
	assert_eq(Loader.trigger_under(companion, Vector2i(2, 1), story)["scene"], "boom", "inside the corners")
	story.mark_seen("boom")
	assert_true(Loader.trigger_under(companion, Vector2i(2, 1), story).is_empty(), "fires once")


func test_a_broken_grid_gives_the_fallback_floor_with_its_messages() -> void:
	var loaded := Loader.load_map("no_such_map")
	assert_true(loaded["grid"].is_valid(), "the fallback floor is valid")
	assert_true(loaded["messages"].any(func(l: String) -> bool: return l.contains("no_such_map.txt")), "names the file")
	assert_false(Loader.exists("no_such_map"), "does not exist")
	assert_true(Loader.exists("test_clearing"), "the clearing exists")
