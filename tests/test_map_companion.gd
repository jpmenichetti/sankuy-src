extends "res://tests/test_case.gd"
## The companion file next to a map, checked against its grid.

const Grid := preload("res://scripts/level/level_grid.gd")
const Companion := preload("res://scripts/level/map_companion.gd")


func _grid(text: String) -> RefCounted:
	return Grid.parse(text, "m.txt")


func test_an_exit_entry_matches_any_tile_of_a_three_tile_exit() -> void:
	var grid := _grid("P..>>>\n.....>\n......\n>.....")
	var json := '{"exits": [{"at": [2, 6], "to": "village", "arrive": "from_farm"}, {"at": [4, 1], "to": "farm"}]}'
	var companion := Companion.parse(json, grid, "m.json")
	assert_eq(companion.messages, [] as Array[String], "no messages")
	assert_eq(companion.exits.size(), 2, "two exits")
	assert_eq(companion.exits[0]["cells"].size(), 4, "the touching tiles form one exit")
	assert_eq(companion.exit_at(Vector2i(3, 0))["to"], "village", "found from another tile of the exit")
	assert_eq(companion.exit_at(Vector2i(0, 3))["to"], "farm", "the lone exit")


func test_a_gt_with_no_companion_entry_names_its_line_and_column() -> void:
	var companion := Companion.parse("", _grid("P..\n..>"), "m.json")
	assert_eq(companion.messages.size(), 1, "one message")
	assert_true(companion.messages[0].contains("line 2, column 3"), companion.messages[0])
	assert_true(companion.messages[0].contains("m.json"), "names the file")


func test_an_exit_pointing_at_a_floor_tile_is_an_error() -> void:
	var companion := Companion.parse('{"exits": [{"at": [1, 1], "to": "x"}]}', _grid("P.>"), "m.json")
	assert_true(companion.messages.any(func(l: String) -> bool: return l.contains("line 1, column 1") and l.contains("not on a '>' tile")), str(companion.messages))
	assert_eq(companion.exits.size(), 0, "the exit is not kept")


func test_a_villager_is_listed_at_its_cell_with_its_scenes() -> void:
	var json := '{"npcs": [{"at": [1, 3], "id": "Ñay", "scenes": [{"scene": "after", "when": ["has_sword"]}, {"scene": "before"}]}]}'
	var companion := Companion.parse(json, _grid("P.N"), "m.json")
	assert_eq(companion.messages, [] as Array[String], "no messages")
	var npc: Dictionary = companion.npc_at(Vector2i(2, 0))
	assert_eq(npc["id"], "Ñay", "who")
	assert_eq(npc["scenes"].size(), 2, "two scenes")
	assert_eq(npc["scenes"][0]["when"], ["has_sword"] as Array[String], "when is a flag list")
	assert_eq(npc["scenes"][1]["when"], [] as Array[String], "empty when")


func test_when_and_unless_are_read_as_flag_lists() -> void:
	var json := '{"exits": [{"at": [1, 3], "to": "ruins", "when": ["stairs_open"], "unless": ["ruins_collapsed"], "hidden_as": "%", "closed_as": "R"}]}'
	var companion := Companion.parse(json, _grid("P.>"), "m.json")
	assert_eq(companion.messages, [] as Array[String], "no messages")
	var entry: Dictionary = companion.exits[0]
	assert_eq(entry["when"], ["stairs_open"] as Array[String], "when")
	assert_eq(entry["unless"], ["ruins_collapsed"] as Array[String], "unless")
	assert_eq(entry["hidden_as"], "%", "hidden_as")
	assert_eq(entry["closed_as"], "R", "closed_as")


func test_invalid_json_gives_one_message_naming_the_file_and_the_grid_still_loads() -> void:
	var grid := _grid("P..")
	var companion := Companion.parse("{ not json", grid, "broken.json")
	assert_eq(companion.messages.size(), 1, "one message")
	assert_true(companion.messages[0].contains("broken.json"), "names the file")
	assert_true(grid.is_valid(), "the grid is fine")


func test_an_arrival_on_an_exit_tile_is_an_error_naming_it() -> void:
	var companion := Companion.parse('{"arrivals": {"here": [1, 3], "ok": [1, 2]}, "exits": [{"at": [1, 3], "to": "x"}]}', _grid("P.>"), "m.json")
	assert_true(companion.messages.any(func(l: String) -> bool: return l.contains("here") and l.contains("exit tile")), str(companion.messages))
	assert_false(companion.arrivals.has("here"), "the bad arrival is dropped")
	assert_eq(companion.arrivals["ok"], Vector2i(1, 0), "a good one is kept, counted from the corner")


func test_triggers_and_the_start_scene_are_read() -> void:
	var json := '{"start_scene": "intro", "title": "Farm", "time_of_day": "morning", "triggers": [{"cells": [[3, 4], [1, 2]], "scene": "tremor", "when": ["a"]}]}'
	var companion := Companion.parse(json, _grid("P...\n....\n...."), "m.json")
	assert_eq(companion.messages, [] as Array[String], "no messages")
	assert_eq(companion.start_scene, "intro", "start scene")
	assert_eq(companion.title, "Farm", "title")
	assert_eq(companion.time_of_day, "morning", "preset")
	assert_eq(companion.triggers[0]["min"], Vector2i(1, 0), "corners are sorted")
	assert_eq(companion.triggers[0]["max"], Vector2i(3, 2), "corners are sorted")


func test_a_villager_with_no_entry_and_a_cell_outside_the_map_are_reported() -> void:
	var companion := Companion.parse('{"triggers": [{"cells": [[9, 9], [9, 9]], "scene": "x"}]}', _grid("PN"), "m.json")
	assert_true(companion.messages.any(func(l: String) -> bool: return l.contains("'N' at line 1, column 2")), str(companion.messages))
	assert_true(companion.messages.any(func(l: String) -> bool: return l.contains("outside the map")), str(companion.messages))


func test_the_deer_clearing_companion_grants_the_sword_with_no_messages() -> void:
	var grid := Grid.load_level("test_clearing")
	var companion := Companion.load_for("test_clearing", grid)
	assert_eq(companion.messages, [] as Array[String], "no messages")
	assert_true(companion.grants_sword, "grants the sword")
	assert_false(Companion.load_for("test_field", Grid.load_level("test_field")).grants_sword, "the field does not")


func test_a_carving_is_linked_to_its_sealed_walls() -> void:
	var grid := _grid("P.*\n..D\n")
	var companion := Companion.parse('{"carvings": [{"at": [1, 3], "opens": [[2, 3]], "scene": "ruins_sun_carving"}], "altar": {}}', grid, "m.json")
	assert_eq(companion.messages, [] as Array[String], "no messages")
	var entry: Dictionary = companion.carving_at(Vector2i(2, 0))
	assert_eq(entry["opens"], [Vector2i(2, 1)] as Array[Vector2i], "opens the D")
	assert_eq(entry["scene"], "ruins_sun_carving", "its scene")


func test_a_carving_that_opens_a_non_sealed_cell_is_an_error_naming_it() -> void:
	var companion := Companion.parse('{"carvings": [{"at": [1, 3], "opens": [[2, 1]]}]}', _grid("P.*\n..D\n"), "m.json")
	assert_eq(companion.messages.size(), 1, "one message")
	assert_true(companion.messages[0].contains("line 2, column 1"), companion.messages[0])
	assert_true(companion.messages[0].contains("sealed wall"), companion.messages[0])


func test_an_altar_with_no_entry_and_a_carving_with_no_entry_are_errors() -> void:
	var companion := Companion.parse("", _grid("PA*\n"), "m.json")
	assert_eq(companion.messages.size(), 2, "one for each")
	assert_true(companion.messages[0].contains("line 1, column 3") or companion.messages[1].contains("line 1, column 3"), "the carving is named")
	assert_true(companion.messages[0].contains("line 1, column 2") or companion.messages[1].contains("line 1, column 2"), "the altar is named")


func test_an_altar_entry_is_read_with_its_scene() -> void:
	var companion := Companion.parse('{"altar": {"at": [1, 2], "scene": "ruins_find_sword", "unless": ["has_sword"]}}', _grid("PA.\n"), "m.json")
	assert_eq(companion.messages, [] as Array[String], "no messages")
	assert_eq(companion.altar["scene"], "ruins_find_sword", "the scene")
	assert_eq(companion.altar["unless"], ["has_sword"] as Array[String], "its condition")


func test_a_hidden_area_is_read_with_its_sections() -> void:
	var grid := _grid("P.....\n......\n......\n......")
	var json := '{"hidden_areas": [{"reveal": "carving:m:1,0", "sections": [{"cells": [[2, 1], [3, 6]], "enter": [[2, 1], [2, 3]]}, {"cells": [[4, 1], [4, 2]]}]}]}'
	var companion := Companion.parse(json, grid, "m.json")
	assert_eq(companion.messages, [] as Array[String], "no messages")
	assert_eq(companion.hidden_areas.size(), 1, "one area")
	var sections: Array = companion.hidden_areas[0]["sections"]
	assert_eq(sections.size(), 2, "two sections")
	assert_eq(sections[0]["min"], Vector2i(0, 1), "first corner")
	assert_eq(sections[0]["enter_max"], Vector2i(2, 1), "enter rectangle")
	assert_eq(sections[1]["enter_min"], sections[1]["min"], "enter defaults to the section")


func test_a_bad_hidden_area_names_its_cell_and_the_map_still_loads() -> void:
	var grid := _grid("P.....\n......\n......")
	var json := '{"hidden_areas": [{"reveal": "f", "sections": [{"cells": [[9, 9], [9, 10]]}, {"cells": [[2, 1], [3, 2]], "enter": [[1, 1], [2, 2]]}, {"cells": [[2, 1], [2, 2]]}, {"cells": [[2, 2], [3, 3]]}]}, {"sections": []}]}'
	var companion := Companion.parse(json, grid, "m.json")
	var text := "\n".join(companion.messages)
	assert_true(text.contains("outside the map"), text)
	assert_true(text.contains("must lie inside the section") and text.contains("line 2, column 1"), text)
	assert_true(text.contains("overlaps another hidden section at line 2, column 2"), text)
	assert_true(text.contains("needs a \"reveal\" flag"), text)
	assert_eq(companion.hidden_areas[0]["sections"].size(), 1, "only the good section stays")


func test_the_grey_ground_is_read_and_a_bad_one_is_reported() -> void:
	var grid := _grid("P.....\n......\n......")
	var good := Companion.parse('{"grey_ground": {"at": [2, 3], "radius": 2, "falloff": 3}}', grid, "m.json")
	assert_eq(good.messages, [] as Array[String], "no messages")
	assert_true(good.in_ring(Vector2i(3, 0)), "within the radius")
	assert_false(good.in_ring(Vector2i(5, 2)), "outside it")
	var bad := Companion.parse('{"grey_ground": {"at": [2, 3], "radius": 0}}', grid, "m.json")
	assert_true("\n".join(bad.messages).contains("line 2, column 3"), "names the cell")
	assert_true(bad.grey_ground.is_empty(), "ignored")


func test_the_time_of_day_can_follow_the_story() -> void:
	var one := Companion.parse('{"time_of_day": "morning"}', _grid("P.."), "m.json")
	assert_eq(one.preset_for(_story([])), "morning", "one word, as before")
	var json := '{"time_of_day": [{"preset": "morning"}, {"preset": "interior_dark", "when": ["b"]}, {"preset": "morning", "when": ["b", "c"]}]}'
	var many := Companion.parse(json, _grid("P.."), "m.json")
	assert_eq(many.messages, [] as Array[String], "no messages")
	assert_eq(many.preset_for(_story([])), "morning", "the first")
	assert_eq(many.preset_for(_story(["b"])), "interior_dark", "the second passes")
	assert_eq(many.preset_for(_story(["b", "c"])), "morning", "the last one that passes wins")
	var none := Companion.parse('{"time_of_day": [{"preset": "interior_dark", "when": ["x"]}, {"preset": "morning", "when": ["y"]}]}', _grid("P.."), "m.json")
	assert_eq(none.preset_for(_story([])), "interior_dark", "none passes: the first")


func test_an_unknown_preset_in_a_list_is_named_and_left_out() -> void:
	var companion := Companion.parse('{"time_of_day": [{"preset": "teatime"}, {"preset": "morning"}]}', _grid("P.."), "m.json")
	assert_eq(companion.messages.size(), 1, "one message")
	assert_true(companion.messages[0].contains("teatime") and companion.messages[0].contains("m.json"), companion.messages[0])
	assert_eq(companion.preset_for(_story([])), "morning", "the known one is used")


func test_a_map_is_ancient_by_its_light_or_by_its_look() -> void:
	assert_true(Companion.parse('{"time_of_day": "interior_dark"}', _grid("P.."), "m.json").is_ancient(), "by its light")
	assert_false(Companion.parse('{"time_of_day": "interior_dark", "look": "house"}', _grid("P.."), "m.json").is_ancient(), "a dark house is not")
	assert_true(Companion.parse('{"time_of_day": "morning", "look": "ancient"}', _grid("P.."), "m.json").is_ancient(), "by its look")
	assert_eq(Companion.parse('{"look": "castle"}', _grid("P.."), "m.json").messages.size(), 1, "an unknown look is reported")


func test_water_and_crop_rows_follow_the_story() -> void:
	var json := '{"water_grey": [{"value": 1}, {"value": 0.2, "when": ["clean"]}], "green_rows": [{"cells": [[1, 2], [1, 3]], "when": ["clean"]}]}'
	var grid := _grid("P%%%")
	var companion := Companion.parse(json, grid, "m.json")
	assert_eq(companion.messages, [] as Array[String], "no messages")
	assert_almost(companion.grey_water_for(_story([])), 1.0, 0.001, "grey")
	assert_almost(companion.grey_water_for(_story(["clean"])), 0.2, 0.001, "clear")
	assert_eq(companion.green_row_cells(grid, _story([])).size(), 0, "no green yet")
	assert_eq(companion.green_row_cells(grid, _story(["clean"])), [Vector2i(1, 0), Vector2i(2, 0)] as Array[Vector2i], "the listed rows")
	assert_almost(Companion.parse('{"water_grey": 0.5}', grid, "m.json").grey_water_for(_story([])), 0.5, 0.001, "one number")
	assert_almost(Companion.parse("", grid, "m.json").grey_water_for(_story([])), 0.0, 0.001, "clear when not given")


func test_a_bad_checkpoint_or_enemy_names_the_file_and_the_cell() -> void:
	for case in [
		['{"checkpoints": [{"cells": [[1, 1], [9, 9]], "return": [1, 1]}]}', "[9, 9]"],
		['{"checkpoints": [{"cells": [[1, 1], [1, 2]], "return": [1, 4]}]}', "line 1, column 4"],
		['{"enemies": [{"at": [1, 2], "id": "a"}]}', "line 1, column 2"],
		['{"enemies": [{"at": [1, 3]}]}', "line 1, column 3"],
	]:
		var companion := Companion.parse(case[0], _grid("P.E#"), "m.json")
		assert_eq(companion.messages.size(), 1, "one message for " + case[0])
		if companion.messages.size() == 1:
			assert_true(companion.messages[0].contains(case[1]) and companion.messages[0].contains("m.json"), companion.messages[0])
		assert_true(companion.checkpoints.is_empty() and companion.enemies.is_empty(), "and it is left out")


func test_a_bad_block_statue_or_thing_to_look_at_is_named_and_left_out() -> void:
	for case in [
		['{"push_blocks": [{"id": "b", "track": [[1, 1], [1, 3]]}]}', "touching cells"],
		['{"push_blocks": [{"id": "b", "track": [[1, 1]]}]}', "touching cells"],
		['{"push_blocks": [{"id": "b", "track": [[1, 3], [1, 4]]}]}', "line 1, column 4"],
		['{"push_blocks": [{"id": "b", "track": [[1, 1], [1, 2]], "start": 2}]}', "start"],
		['{"examine": [{"at": [1, 2], "kind": "hat", "scene": "x"}]}', "line 1, column 2"],
		['{"examine": [{"at": [1, 4], "kind": "toys", "scene": "x"}]}', "line 1, column 4"],
		['{"watching_hall": {"statues": [[1, 2]], "raise": [[1, 1], [1, 2]], "lift": [[1, 1], [1, 2]], "ahead": [1, 1]}}', "back"],
	]:
		var companion := Companion.parse(case[0], _grid("P..#"), "m.json")
		assert_true(companion.messages.any(func(message: String) -> bool: return message.contains(case[1]) and message.contains("m.json")), "%s: %s" % [case[0], companion.messages])
		assert_true(companion.push_blocks.is_empty() and companion.examine.is_empty() and companion.watching_hall.is_empty(), "left out: " + case[0])


func _story(flags: Array) -> RefCounted:
	var story: RefCounted = load("res://scripts/story/story_flags.gd").new()
	for flag in flags:
		story.set_flag(flag)
	return story
