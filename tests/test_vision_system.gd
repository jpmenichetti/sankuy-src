extends "res://tests/test_case.gd"
## The vision system node: the physics fan agrees with the grid fan, and the
## cone color fades on time.

const Grid := preload("res://scripts/level/level_grid.gd")
const GridCaster := preload("res://tests/grid_caster.gd")
const Builder := preload("res://scripts/level/level_builder.gd")
const VisionSystem := preload("res://systems/vision/vision_system.gd")
const VisionConfig := preload("res://scripts/config/vision_config.gd")
const LevelConfig := preload("res://scripts/config/level_config.gd")

const STUB := "extends Node3D\nvar direction := Vector3.RIGHT\nfunc look_direction() -> Vector3:\n\treturn direction\n"

var _world: Node3D


func test_physics_fan_matches_the_grid_fan() -> void:
	var rows: Array[String] = []
	for r in 14:
		var line := ".".repeat(16)
		if r == 7:
			line[6] = "#"
		if r == 5:
			line[4] = "R"
		if r == 9:
			line[5] = "~"
		rows.append(line)
	var grid := Grid.parse("\n".join(rows), "physics")
	_world = Node3D.new()
	tree.root.add_child(_world)
	var vision := VisionConfig.new()
	Builder.build(grid, _world, LevelConfig.new(), vision)
	var target := _stub(Vector3(1.5, 0, 7.5))
	var system: Node3D = VisionSystem.new()
	system.vision = vision
	system.target = target
	_world.add_child(system)
	await tree.physics_frame
	await tree.physics_frame
	system.refresh()
	var grid_system: Node3D = VisionSystem.new()
	grid_system.vision = vision
	grid_system.target = target
	_world.add_child(grid_system)
	grid_system.refresh(GridCaster.new(grid))
	var mismatches := 0
	for x in range(2, 15):
		for z in range(1, 13):
			var p := Vector2(x + 0.5, z + 0.5)
			if system.visibility.is_point_visible(p) != grid_system.visibility.is_point_visible(p):
				mismatches += 1
	assert_true(mismatches <= 2, "physics and grid agree (%d points differ)" % mismatches)
	assert_false(system.visibility.is_point_visible(Vector2(8.5, 7.5)), "wall hides what is behind it")
	assert_true(system.visibility.is_point_visible(Vector2(4.5, 7.5)), "open ground in front is seen")
	_world.queue_free()


func test_color_fades_to_gold_in_the_configured_time() -> void:
	var vision := VisionConfig.new()
	vision.color_transition_seconds = 1.0
	var system: Node3D = VisionSystem.new()
	system.vision = vision
	system.cone_color = vision.pale_color
	system.set_gold(true)
	for i in 30:
		system.advance_color(1.0 / 60.0)
	var halfway: Color = vision.pale_color.lerp(vision.gold_color, 0.5)
	assert_almost(system.cone_color.r, halfway.r, 0.01, "halfway at half the time (r)")
	assert_almost(system.cone_color.b, halfway.b, 0.01, "halfway at half the time (b)")
	for i in 30:
		system.advance_color(1.0 / 60.0)
	assert_almost(system.cone_color.b, vision.gold_color.b, 0.001, "gold after the full time")
	system.set_gold(false)
	for i in 60:
		system.advance_color(1.0 / 60.0)
	assert_almost(system.cone_color.b, vision.pale_color.b, 0.001, "back to pale")
	system.free()


func _stub(at: Vector3) -> Node3D:
	var script := GDScript.new()
	script.source_code = STUB
	script.reload()
	var node := Node3D.new()
	node.set_script(script)
	_world.add_child(node)
	node.global_position = at
	return node
