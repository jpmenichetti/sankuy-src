extends "res://tests/test_case.gd"
## The painted ground shapes, the small details and the standing stone.

const Grid := preload("res://scripts/level/level_grid.gd")
const Ground := preload("res://scripts/props/ground.gd")
const Details := preload("res://scripts/props/ground_details.gd")
const Stone := preload("res://scripts/props/standing_stone.gd")
const GroundConfig := preload("res://scripts/config/ground_config.gd")
const LevelConfig := preload("res://scripts/config/level_config.gd")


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
	var mask := Ground.mask(grid, {}, [{"center": Vector2i(5, 0), "radius": 1.0}], config)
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
	for tile in [">", ":", "=", "%", "~", "#", "T", "R"]:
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
