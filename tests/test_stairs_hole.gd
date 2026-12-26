extends "res://tests/test_case.gd"
## The hidden stairs of the field: the hole, the grey ground and the way down.

const Grid := preload("res://scripts/level/level_grid.gd")
const Ground := preload("res://scripts/props/ground.gd")
const Companion := preload("res://scripts/level/map_companion.gd")
const Builder := preload("res://scripts/level/level_builder.gd")
const MapLoader := preload("res://scripts/level/map_loader.gd")
const StoryFlags := preload("res://scripts/story/story_flags.gd")



func _map() -> Array:
	var rows: Array[String] = []
	for r in 10:
		rows.append("..........")
	rows[3] = "...>>>...."
	var grid := Grid.parse("\n".join(rows), "m.txt")
	var companion := Companion.parse('{"exits": [{"at": [4, 4], "to": "ruins", "when": ["stairs_open"], "hidden_as": "."}], "grey_ground": {"at": [4, 5], "radius": 3, "falloff": 2}, "stairs_hole": {"cells": [[4, 4], [5, 6]], "when": ["stairs_open"], "collapsed": ["ruins_collapsed"]}}', grid, "m.json")
	return [grid, companion]


func _build(flags: Array) -> Dictionary:
	var made := _map()
	var story := StoryFlags.new()
	for flag in flags:
		story.set_flag(flag)
	var holder := Node3D.new()
	tree.root.add_child(holder)
	var overrides := MapLoader.exit_overrides(made[1], story)
	var root := Builder.build(made[0], holder, ConfigStore.level, ConfigStore.vision, overrides, made[1])
	return {"holder": holder, "root": root, "companion": made[1], "overrides": overrides}


func test_the_map_file_is_clean() -> void:
	var made := _map()
	assert_eq(made[1].messages, [] as Array[String], "no messages")


func test_before_stairs_open_there_is_no_hole_and_the_ground_is_closed() -> void:
	var built := _build([])
	assert_eq(built["root"].get_tree().get_nodes_in_group("stairs_hole").size(), 0, "no hole yet")
	assert_true(built["overrides"].get(Vector2i(3, 3), ".") != "H", "the ground is not cut")
	built["holder"].queue_free()


func test_after_the_flag_the_hole_is_there_finished_even_when_the_map_is_rebuilt() -> void:
	var first := _build(["stairs_open"])
	var hole: Node3D = first["root"].get_node("StairsHole")
	assert_true(hole != null and hole.visible, "the hole is built")
	assert_eq(hole.get_node("Steps").scale.y, 1.0, "steps are up, nothing replays")
	assert_eq(first["overrides"][Vector2i(3, 3)], "H", "the ground under it is left out")
	first["holder"].queue_free()
	var second := _build(["stairs_open"])
	assert_eq(second["root"].get_node("StairsHole").get_node("Steps").scale.y, 1.0, "a rebuilt map shows it finished")
	second["holder"].queue_free()


func test_the_exit_tiles_sit_on_the_doorway_row_of_the_steps() -> void:
	var built := _build(["stairs_open"])
	var hole: Node3D = built["root"].get_node("StairsHole")
	var exit_cells: Array = built["companion"].exits[0]["cells"]
	for cell in exit_cells:
		assert_eq(cell.y, hole.rect_min.y, "the doorway is the north row of the hole")
	assert_true(built["companion"].exit_at(exit_cells[0])["to"] == "ruins", "it leads to the ruins as before")
	built["holder"].queue_free()


func test_ulun_sinks_as_he_walks_down_and_is_not_lowered_outside() -> void:
	var built := _build(["stairs_open"])
	var hole: Node3D = built["root"].get_node("StairsHole")
	assert_eq(hole.drop_at(Vector3(0.5, 0, 0.5)), 0.0, "level ground away from the hole")
	var top: float = hole.drop_at(Vector3(5.5, 0, hole.rect_max.y + 0.95))
	var bottom: float = hole.drop_at(Vector3(5.5, 0, hole.rect_min.y + 0.05))
	assert_true(top > bottom and bottom < -0.5, "deeper toward the doorway")
	built["holder"].queue_free()


func test_the_grey_ground_is_drawn_around_the_old_stones() -> void:
	var made := _map()
	var drawn := Ground.material(made[0], {}, made[1], ConfigStore.level, ConfigStore.ground)
	assert_eq(drawn.get_shader_parameter("grey_centre"), Vector2(4.5, 3.5), "middle of the ring")
	assert_eq(drawn.get_shader_parameter("grey_radius"), 3.0)
	assert_eq(drawn.get_shader_parameter("grey_falloff"), 2.0)
	assert_eq(drawn.get_shader_parameter("grey_strength"), ConfigStore.level.grey_ground_strength)


func test_after_the_collapse_the_override_marks_the_hole_as_caved_in() -> void:
	var built := _build(["stairs_open", "ruins_collapsed"])
	assert_eq(built["overrides"][Vector2i(3, 3)], "C", "collapsed marker")
	built["holder"].queue_free()


func test_the_stairs_open_without_cracks_and_finish_once() -> void:
	MessageOverlay.clear_all()
	var game: Node = load("res://scenes/game.tscn").instantiate()
	game.level_name = "farm"
	tree.root.add_child(game)
	await tree.physics_frame
	await tree.physics_frame
	game.ulun.finish_walk()
	game.runner.skip()
	var finished: Array = []
	var cracks: int = game.map_root.find_children("Cracks*", "", true, false).size() # the standing stones have their own
	game._on_event("open_stairs", [], func() -> void: finished.append(true))
	assert_eq(game.map_root.find_children("Cracks*", "", true, false).size(), cracks, "no new crack lines")
	var level := ConfigStore.level
	await tree.create_timer(level.stairs_break_seconds + level.slab_fall_seconds + level.steps_rise_seconds + 0.3).timeout
	assert_true(game.story.has("stairs_open"), "the flag is set")
	assert_eq(finished.size(), 1, "finished once")
	assert_true(game.map_root.find_child("StairsHole", true, false) != null, "the hole is there")
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame
