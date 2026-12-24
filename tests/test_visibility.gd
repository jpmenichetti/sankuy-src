extends "res://tests/test_case.gd"
## What the vision fan sees on grids, using the grid caster (no physics).

const Grid := preload("res://scripts/level/level_grid.gd")
const GridCaster := preload("res://tests/grid_caster.gd")
const RayFan := preload("res://systems/vision/ray_fan.gd")
const Visibility := preload("res://systems/vision/visibility.gd")
const VisionConfig := preload("res://scripts/config/vision_config.gd")

const ORIGIN := Vector2(1.5, 10.5)


## A 20 x 20 open field, with `edits` {Vector2i(column, row): char} applied.
func _field(edits: Dictionary = {}) -> RefCounted:
	var rows: Array[String] = []
	for r in 20:
		var line := ".".repeat(20)
		for cell in edits:
			if cell.y == r:
				line[cell.x] = edits[cell]
		rows.append(line)
	return Grid.parse("\n".join(rows), "field")


func _scan(grid: RefCounted, origin: Vector2, facing_degrees: float, config: VisionConfig = null) -> RefCounted:
	var visibility := Visibility.new()
	RayFan.scan(GridCaster.new(grid), visibility, origin, deg_to_rad(facing_degrees), config if config else VisionConfig.new())
	return visibility


func _from(distance: float, degrees_off: float, facing_degrees: float = 0.0, origin: Vector2 = ORIGIN) -> Vector2:
	return origin + Vector2.from_angle(deg_to_rad(facing_degrees + degrees_off)) * distance


func test_open_floor_range() -> void:
	var v := _scan(_field(), ORIGIN, 0.0)
	assert_true(v.is_point_visible(_from(5.0, 0.0)), "5 tiles ahead")
	assert_false(v.is_point_visible(_from(9.0, 0.0)), "9 tiles ahead is past range 8")


func test_cone_angle() -> void:
	var v := _scan(_field(), ORIGIN, 0.0)
	assert_false(v.is_point_visible(_from(5.0, 50.0)), "50 degrees is outside")
	assert_true(v.is_point_visible(_from(5.0, 40.0)), "40 degrees is inside")


func test_wall_blocks_what_is_behind_it() -> void:
	var v := _scan(_field({Vector2i(5, 10): "#"}), ORIGIN, 0.0)
	assert_true(v.is_point_visible(_from(2.0, 0.0)), "2 tiles ahead, before the wall")
	assert_false(v.is_point_visible(_from(5.0, 0.0)), "5 tiles ahead, behind the wall")


func test_cannot_see_around_a_corner() -> void:
	var edits := {}
	for c in 9:
		edits[Vector2i(c, 9)] = "#"
	for c in 6:
		edits[Vector2i(c, 11)] = "#"
	edits[Vector2i(7, 10)] = "#"
	var v := _scan(_field(edits), Vector2(2.5, 10.5), 0.0)
	assert_false(v.is_point_visible(Vector2(6.5, 13.5)), "around the corner")
	assert_true(v.is_point_visible(Vector2(5.5, 10.5)), "down the corridor")


func test_water_does_not_block_sight() -> void:
	var v := _scan(_field({Vector2i(3, 10): "~", Vector2i(4, 10): "~"}), ORIGIN, 0.0)
	assert_true(v.is_point_visible(_from(5.0, 0.0)), "across the water")


func test_near_radius_is_always_visible() -> void:
	var v := _scan(_field(), ORIGIN, 0.0)
	assert_true(v.is_point_visible(_from(0.8, 180.0)), "just behind")
	assert_false(v.is_point_visible(_from(2.0, 180.0)), "further behind is not")


func test_sight_stops_at_the_front_face_even_though_the_shader_adds_a_bleed() -> void:
	var v := _scan(_field({Vector2i(5, 10): "#"}), ORIGIN, 0.0)
	assert_true(v.wall_bleed > 0.0, "a display bleed exists")
	assert_false(v.is_point_visible(Vector2(5.3, 10.5)), "0.3 behind the front face is not seen")
	assert_true(v.is_point_visible(Vector2(4.7, 10.5)), "0.3 in front of it is")


func test_rock_blocks_sight() -> void:
	var v := _scan(_field({Vector2i(5, 10): "R"}), ORIGIN, 0.0)
	assert_false(v.is_point_visible(Vector2(6.5, 10.5)), "behind the rock")


func test_looking_along_minus_x_classifies_both_sides_of_the_wrap() -> void:
	var origin := Vector2(10.5, 10.5)
	var v := _scan(_field(), origin, 180.0)
	assert_true(v.is_point_visible(Vector2(6.5, 10.2)), "just above the axis")
	assert_true(v.is_point_visible(Vector2(6.5, 10.8)), "just below the axis")
	assert_false(v.is_point_visible(Vector2(14.5, 10.5)), "behind")


func test_config_changes_change_the_next_fan() -> void:
	var config := VisionConfig.new()
	var grid := _field()
	assert_eq(_scan(grid, ORIGIN, 0.0, config).ray_count(), 181, "default rays")
	config.ray_count = 91
	config.cone_angle_degrees = 60.0
	var v := _scan(grid, ORIGIN, 0.0, config)
	assert_eq(v.ray_count(), 91, "new ray count")
	assert_almost(v.half_angle, deg_to_rad(30.0), 0.0001, "new half angle")
	assert_false(v.is_point_visible(_from(5.0, 40.0)), "40 degrees is now outside")
