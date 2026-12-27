extends "res://tests/test_case.gd"
## The painted ground shapes, the small details and the standing stone.

const Grid := preload("res://scripts/level/level_grid.gd")
const Ground := preload("res://scripts/props/ground.gd")
const Details := preload("res://scripts/props/ground_details.gd")
const Stone := preload("res://scripts/props/standing_stone.gd")
const GroundConfig := preload("res://scripts/config/ground_config.gd")
const LevelConfig := preload("res://scripts/config/level_config.gd")
const Companion := preload("res://scripts/level/map_companion.gd")
const MapLoader := preload("res://scripts/level/map_loader.gd")
const Crops := preload("res://scripts/props/crops.gd")


func _inside(cells: Array) -> Callable:
	return func(cell: Vector2i) -> bool: return cell in cells


func test_an_outer_corner_is_rounded_and_the_middle_is_filled() -> void:
	var one := _inside([Vector2i(2, 2)])
	assert_true(Ground.covered(one, Vector2(2.5, 2.5), 0.45), "middle")
	assert_false(Ground.covered(one, Vector2(2.03, 2.03), 0.45), "corner left uncovered")
	assert_true(Ground.covered(one, Vector2(2.5, 2.03), 0.45), "middle of an edge")


func test_a_straight_run_has_no_notches_and_an_inner_corner_is_filled() -> void:
	var run := _inside([Vector2i(2, 2), Vector2i(3, 2)])
	assert_true(Ground.covered(run, Vector2(3.0, 2.03), 0.45), "where two tiles meet")
	var bend := _inside([Vector2i(2, 2), Vector2i(3, 2), Vector2i(3, 3)])
	assert_true(Ground.covered(bend, Vector2(2.97, 3.03), 0.45), "inside the bend")
	assert_false(Ground.covered(bend, Vector2(2.5, 3.5), 0.45), "the far tile stays grass")


func test_the_mask_paints_paths_soil_grey_and_worn_earth() -> void:
	var config := GroundConfig.new()
	var grid := Grid.parse("P.....\n.::...\n......\n.==%%.\n......")
	var mask := Ground.mask(grid, {}, [{"at": Vector2(5.5, 0.5), "radius": 1.0}], config)
	var at := func(x: float, y: float) -> Color: return mask.get_pixel(int(x * config.mask_pixels_per_tile), int(y * config.mask_pixels_per_tile))
	assert_almost(at.call(1.5, 1.5).g, 1.0, 0.01, "trail")
	assert_almost(at.call(1.02, 1.02).g, 0.0, 0.01, "rounded corner")
	assert_almost(at.call(1.5, 3.5).b, 1.0, 0.01, "soil")
	assert_true(at.call(1.5, 3.5).a < 0.2, "healthy soil")
	assert_true(at.call(4.5, 3.5).a > 0.8, "grey soil")
	var between: float = at.call(3.0, 3.5).a
	assert_true(between > 0.2 and between < 0.8, "fades at the join: %s" % between)
	assert_true(at.call(5.5, 0.5).g > 0.5, "worn earth")


func test_details_repeat_by_cell_and_stay_off_paths_soil_water_and_buildings() -> void:
	var config := GroundConfig.new()
	config.detail_group_chance = 1.0
	var cell := Vector2i(3, 4)
	var first := Details.details_for(cell, ".", config)
	assert_false(first.is_empty(), "details on grass")
	assert_eq(Details.details_for(cell, ".", config), first, "same cell, same details")
	assert_true(Details.details_for(Vector2i(4, 4), ".", config) != first, "a neighbour differs")
	for tile in [">", ":", "=", "%", "~", "#", "X", "R", " "]:
		assert_eq(Details.details_for(cell, tile, config), [], "none on %s" % tile)


func test_a_standing_stone_repeats_by_cell() -> void:
	var config := LevelConfig.new()
	var a := Stone.look(Vector2i(3, 4), 1.1, config)
	assert_eq(Stone.look(Vector2i(3, 4), 1.1, config), a)
	assert_true(Stone.look(Vector2i(4, 4), 1.1, config) != a)
	var built := Stone.make_visual(Vector2i(3, 4), 1.1, config)
	for part in ["Stone", "Cracks", "Moss"]:
		assert_true(built.find_child(part, true, false) != null, "has " + part)
	built.free()


func test_only_leaves_fall_under_a_tree() -> void:
	var config := GroundConfig.new()
	config.leaves_under_trees_chance = 1.0
	for detail: Dictionary in Details.details_for(Vector2i(3, 4), "T", config):
		assert_eq(detail["kind"], "leaves")
	assert_false(Details.details_for(Vector2i(3, 4), "T", config).is_empty())


func test_earth_is_worn_at_house_doors_wells_and_exits() -> void:
	var config := GroundConfig.new()
	var grid := Grid.parse("P.....\n.###..\n.###.O\n......\n....>.")
	var companion := Companion.parse('{"buildings": [{"cells": [[2, 2], [3, 4]], "variant": 1}], "exits": [{"at": [5, 5], "to": "farm"}]}', grid, "m.json")
	var patches := Ground.worn_patches(grid, {}, companion, config)
	assert_eq(patches.size(), 3, "well, exit, door")
	var spots: Array = patches.map(func(p: Dictionary) -> Vector2: return p["at"])
	assert_true(Vector2(5.5, 2.5) in spots, "the well")
	assert_true(Vector2(4.5, 4.5) in spots, "the exit")
	assert_true(spots.any(func(at: Vector2) -> bool: return at.y > 3.0 and at.x > 1.0 and at.x < 4.0), "the door, south of the house")


func test_the_farm_grows_less_and_drier_toward_the_old_stones() -> void:
	var config := GroundConfig.new()
	var loaded := MapLoader.load_map("farm")
	var grid: RefCounted = loaded["grid"]
	var companion: RefCounted = loaded["companion"]
	var centre: Vector2i = companion.grey_ground["center"]
	var near := Details.about_cell(centre + Vector2i(0, -7), grid, companion, [], config)
	var far := Details.about_cell(centre + Vector2i(0, -25), grid, companion, [], config)
	assert_true(near["density"] < far["density"] * 0.5, "fewer near: %s, %s" % [near["density"], far["density"]])
	assert_true(near["dry"] > far["dry"], "drier near")
	assert_eq(Details.about_cell(centre, grid, companion, [], config)["density"], 0.0, "none among the stones")


func test_bad_ground_settings_name_the_file_and_field_and_keep_the_usual() -> void:
	var grid := Grid.parse("P..")
	var companion := Companion.parse('{"ground": {"dryness": 4, "flowers": "many", "greenness": 0.5}}', grid, "m.json")
	var said := " ".join(companion.messages)
	assert_true(said.contains("m.json") and said.contains("dryness") and said.contains("flowers"), said)
	assert_eq(companion.ground, {"dryness": 0.0, "greenness": 0.5, "flowers": 1.0})


func test_the_grey_is_painted_before_paths_and_trails() -> void:
	var code: String = Ground.SHADER.code
	var grey := code.find("mix(color, dead, grey")
	assert_true(grey > 0, "the grey is painted")
	assert_true(grey < code.find("painted.g)"), "trails lie over the grey")
	assert_true(grey < code.find("painted.r)"), "paths lie over the grey")


func test_ridges_stop_inside_a_rounded_field_end() -> void:
	var config := GroundConfig.new()
	var level := LevelConfig.new()
	var cells := {Vector2i(2, 2): true}
	var inside := func(cell: Vector2i) -> bool: return cells.has(cell)
	for z: float in [0.27, 0.73]:
		var inset := Crops.ridge_inset(cells, Vector2i(2, 2), -1, z, level, config)
		assert_true(inset > 0.0, "pulled in")
		assert_true(Ground.covered(inside, Vector2(2.0 + inset, 2.0 + z), config.corner_radius), "on the soil")
	cells[Vector2i(1, 2)] = true
	assert_eq(Crops.ridge_inset(cells, Vector2i(2, 2), -1, 0.27, level, config), 0.0, "no end, no pull")


func test_a_resting_stone_has_a_green_patch_with_its_own_plants() -> void:
	var grid := Grid.parse("#########\n#P......#\n#.......#\n#.......#\n#########\n")
	var companion := Companion.parse('{"resting_places": [{"at": [3, 5], "kind": "stone"}, {"at": [2, 2], "kind": "bench"}]}', grid, "m.json")
	assert_eq(companion.messages, [], "no messages")
	assert_eq(Ground.green_spots(companion), [Vector2(4.5, 2.5)] as Array[Vector2], "around the stone, not the bench")
	var material := Ground.material(grid, {}, companion, ConfigStore.level, ConfigStore.ground)
	assert_eq(material.get_shader_parameter("green_count"), 1, "the ground draws it")
	var plants := Details.green_details(Vector2(4.5, 2.5), ConfigStore.rest, ConfigStore.ground)
	assert_eq(plants.size(), ConfigStore.rest.green_plants, "as many as the config says")
	for plant in plants:
		var away: float = plant["at"].distance_to(Vector2(4.5, 2.5))
		assert_true(away > 0.55 and away < ConfigStore.rest.green_radius_tiles, "beside the stone, on the patch")


## Repainting only around what changed must give the same picture as painting
## the whole map, for every change a player can cause.
func test_repainting_a_changed_map_matches_painting_it_whole() -> void:
	var config := GroundConfig.new()
	for row in [["farm", [], ["stairs_open"]], ["wood", [], ["door:wood:eyes"]],
			["village", [], ["seen:village_kalnal_after"]], ["farm", ["stairs_open"], ["stairs_open", "ruins_collapsed"]]]:
		var loaded := MapLoader.load_map(row[0])
		var grid: RefCounted = loaded["grid"]
		var companion: RefCounted = loaded["companion"]
		var before := MapLoader.exit_overrides(companion, _flags(row[1]))
		var after := MapLoader.exit_overrides(companion, _flags(row[2]))
		assert_true(before != after, "%s changes" % row[0])
		Ground.painted(grid, before, companion, config)
		var again := Ground.painted(grid, after, companion, config)
		var whole := Ground.mask(grid, after, Ground.worn_patches(grid, after, companion, config), config)
		assert_true(again.get_data() == whole.get_data(), "%s with %s" % [row[0], row[2]])


func _flags(flags: Array) -> RefCounted:
	var story := preload("res://scripts/story/story_flags.gd").new()
	for flag in flags:
		story.set_flag(flag)
	return story
