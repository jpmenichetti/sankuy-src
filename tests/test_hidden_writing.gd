extends "res://tests/test_case.gd"
## The wall whose letters only the gold cone shows.

const HiddenWriting := preload("res://scripts/props/hidden_writing.gd")


func _wall() -> Node:
	var wall := HiddenWriting.new()
	wall.setup(Vector2i(2, 0), Vector2i(10, 0), ConfigStore.puzzle, ConfigStore.level)
	return wall


func test_only_the_lit_part_shows() -> void:
	var wall := _wall()
	wall.show_light(func(_at: Vector2) -> bool: return false, 5.0)
	assert_eq(wall.shown_share(), 0.0, "nothing without gold light")
	wall.show_light(func(at: Vector2) -> bool: return at.x < 5.0, 5.0)
	assert_almost(wall.shown_share(), 1.0 / 3.0, 0.03, "the first line")
	assert_eq(wall.lit[HiddenWriting.SAMPLES - 1], 0.0, "not the last")
	wall.show_light(func(_at: Vector2) -> bool: return false, 5.0)
	assert_eq(wall.shown_share(), 0.0, "and it goes again")
	wall.free()


func test_the_lines_stand_side_by_side_in_front_of_the_wall() -> void:
	var wall := _wall()
	assert_eq([0, 1, 2].map(func(line: int) -> float: return wall.line_point(line).x), [3.5, 6.5, 9.5])
	assert_true(wall.line_point(0).y > 1.0, "on the floor side")
	wall.free()


func test_a_line_fills_and_a_wrong_number_does_nothing() -> void:
	var wall := _wall()
	wall.fill_line(7, 0.0)
	wall.fill_line(-1, 0.0)
	assert_eq(wall.fill, PackedFloat32Array([0, 0, 0]), "no such line")
	wall.fill_line(1, 0.0)
	assert_eq(wall.fill, PackedFloat32Array([0, 1, 0]), "the second")
	wall.free()


func test_the_shader_reads_the_same_number_of_strips() -> void:
	assert_true(HiddenWriting.SHADER.code.contains("SAMPLES = %d;" % HiddenWriting.SAMPLES), "SAMPLES matches the shader")
