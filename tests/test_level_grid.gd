extends "res://tests/test_case.gd"
## The pure level parser.

const Grid := preload("res://scripts/level/level_grid.gd")


func test_small_room_parses_walls_and_start() -> void:
	var grid := Grid.parse("###\n#P#\n###", "room.txt")
	assert_true(grid.is_valid(), "no errors")
	var walls := 0
	for row in grid.rows:
		walls += row.count("#")
	assert_eq(walls, 8, "eight walls")
	assert_eq(grid.start_cell(), Vector2i(1, 1), "start cell")
	assert_eq(Grid.world_position(grid.start_cell()), Vector3(1.5, 0, 1.5), "start world position")


func test_crlf_matches_lf() -> void:
	var lf := Grid.parse("###\n#P#\n###")
	var crlf := Grid.parse("###\r\n#P#  \r\n###\r\n")
	assert_eq(crlf.rows, lf.rows, "same rows")
	assert_eq(crlf.start_cell(), lf.start_cell(), "same start")
	assert_eq(crlf.warnings.size(), 0, "trailing spaces are not a warning")


func test_missing_start_is_an_error_naming_the_file() -> void:
	var grid := Grid.parse("###\n#.#\n###", "a.txt")
	assert_false(grid.is_valid(), "invalid")
	assert_true(grid.errors[0].contains("a.txt"), "names the file")


func test_two_starts_report_both_positions() -> void:
	var grid := Grid.parse("P..\n..P", "b.txt")
	assert_false(grid.is_valid(), "invalid")
	assert_true(grid.errors[0].contains("line 1, column 1"), "first position")
	assert_true(grid.errors[0].contains("line 2, column 3"), "second position")


func test_unknown_character_warns_with_line_and_column_and_becomes_floor() -> void:
	var grid := Grid.parse("P....\n.....\n....Q", "c.txt")
	assert_true(grid.warnings[0].contains("unknown character 'Q' at line 3, column 5"), grid.warnings[0])
	assert_eq(grid.tile_at(4, 2), ".", "becomes floor")
	assert_true(grid.is_valid(), "still valid")


func test_ragged_row_is_padded_with_a_warning() -> void:
	var grid := Grid.parse("P...\n..\n....", "d.txt")
	assert_eq(grid.rows[1], "....", "padded")
	assert_true(grid.warnings[0].contains("line 2"), "warning names the line")


func test_later_milestone_characters_are_floor_with_a_note() -> void:
	var grid := Grid.parse("P.C", "e.txt")
	assert_true(grid.is_valid(), "not an error")
	assert_eq(grid.warnings.size(), 0, "not a warning")
	assert_eq(grid.tile_at(2, 0), ".", "floor")
	assert_true(grid.notes[0].contains("later milestone"), "note")


func test_deer_spawns_are_listed_in_reading_order_and_drawn_as_floor() -> void:
	var grid := Grid.parse("P..E\n.E..", "deer.txt")
	assert_true(grid.is_valid(), "valid")
	assert_eq(grid.enemies, [Vector2i(3, 0), Vector2i(1, 1)] as Array[Vector2i], "both spawns, in reading order")
	assert_eq(grid.tile_at(3, 0), ".", "a spawn is floor")
	assert_eq(grid.notes.size(), 0, "no 'later milestone' note for E")


func test_a_level_without_deer_has_no_spawns() -> void:
	var grid := Grid.parse("P..", "none.txt")
	assert_true(grid.is_valid(), "valid")
	assert_eq(grid.enemies.size(), 0, "no spawns")


func test_the_test_clearing_is_valid_with_one_start_and_three_deer() -> void:
	var grid := Grid.load_level("test_clearing")
	assert_eq(grid.errors, [] as Array[String], "no errors")
	assert_eq(grid.warnings, [] as Array[String], "no warnings")
	assert_eq(grid.starts.size(), 1, "one start")
	assert_eq(grid.enemies.size(), 3, "three deer")


func test_the_real_test_field_is_valid_with_one_start() -> void:
	var grid := Grid.load_level("test_field")
	assert_eq(grid.errors, [] as Array[String], "no errors")
	assert_eq(grid.warnings, [] as Array[String], "no warnings")
	assert_eq(grid.starts.size(), 1, "one start")


func test_missing_level_file_is_an_error() -> void:
	var grid := Grid.load_level("does_not_exist")
	assert_false(grid.is_valid(), "invalid")
	assert_true(grid.errors[0].contains("does_not_exist.txt"), "names the file")


func test_crops_fence_and_well_keep_their_characters_with_no_later_note() -> void:
	var grid := Grid.parse("P=%-O", "farm.txt")
	assert_true(grid.is_valid(), "valid")
	assert_eq(grid.rows[0], ".=%-O", "rows keep the characters (the start is floor)")
	assert_eq(grid.notes.size(), 0, "no 'later' note")
	assert_eq(grid.warnings.size(), 0, "no warning")


func test_touching_exit_tiles_are_one_exit() -> void:
	var grid := Grid.parse("P..>>\n....>\n.....\n>....", "e.txt")
	assert_eq(grid.exit_cells.size(), 4, "four exit tiles")
	var groups: Array = grid.exit_groups()
	assert_eq(groups.size(), 2, "two exits")
	assert_eq(groups[0].size(), 3, "three touching tiles")
	assert_eq(groups[0][0], Vector2i(3, 0), "listed from its first tile")
	assert_eq(groups[1], [Vector2i(0, 3)] as Array[Vector2i], "the lone tile")


func test_villager_spots_are_listed_in_reading_order() -> void:
	var grid := Grid.parse("P.N\nN..", "n.txt")
	assert_eq(grid.npcs, [Vector2i(2, 0), Vector2i(0, 1)] as Array[Vector2i], "both spots")


func test_the_ruins_tiles_parse_with_no_later_note() -> void:
	var grid: RefCounted = Grid.parse("P.AG\n.D*.\n", "r.txt")
	assert_true(grid.is_valid(), "valid")
	assert_eq(grid.notes.size(), 0, "no later-milestone note")
	assert_eq(grid.warnings.size(), 0, "no warnings")
	assert_eq(grid.altars, [Vector2i(2, 0)] as Array[Vector2i], "the altar")
	assert_eq(grid.guardians, [Vector2i(3, 0)] as Array[Vector2i], "the guardian")
	assert_eq(grid.sealed_cells, [Vector2i(1, 1)] as Array[Vector2i], "the sealed wall")
	assert_eq(grid.carvings, [Vector2i(2, 1)] as Array[Vector2i], "the carving")
	assert_eq(grid.tile_at(2, 0), "A", "the row keeps the character")


func test_the_village_details_parse_with_no_warning_and_keep_their_characters() -> void:
	var grid := Grid.parse("P:bgsw\n......", "t.txt")
	assert_eq(grid.warnings, [] as Array[String], "no warnings")
	assert_eq(grid.notes, [] as Array[String], "no later-milestone notes")
	for ch in ":bgsw":
		assert_true(ch in "".join(grid.rows), "%s is kept" % ch)


func test_details_that_block_walking_also_block_the_deer() -> void:
	var Terrain := load("res://scripts/enemies/deer_terrain.gd")
	for tile in ["b", "s", "w"]:
		assert_true(tile in Terrain.BLOCKING, "%s blocks" % tile)
	for tile in [":", "g"]:
		assert_false(tile in Terrain.BLOCKING, "%s does not" % tile)


func test_the_real_village_and_farm_files_are_clean() -> void:
	for name in ["village", "farm"]:
		var loaded: Dictionary = (load("res://scripts/level/map_loader.gd") as GDScript).load_map(name)
		assert_eq(loaded["messages"], [] as Array[String], "%s has no messages" % name)
