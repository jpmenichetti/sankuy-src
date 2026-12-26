extends "res://tests/test_case.gd"
## The vision system node: the physics fan agrees with the grid fan, and the
## cone color fades on time.

const Grid := preload("res://scripts/level/level_grid.gd")
const GridCaster := preload("res://tests/grid_caster.gd")
const Builder := preload("res://scripts/level/level_builder.gd")
const Visibility := preload("res://systems/vision/visibility.gd")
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


func test_a_reloaded_sight_height_reaches_the_physics_rays() -> void:
	_world = Node3D.new()
	tree.root.add_child(_world)
	var vision := VisionConfig.new()
	var system: Node3D = VisionSystem.new()
	system.vision = vision
	system.target = _stub(Vector3(1.5, 0, 1.5))
	_world.add_child(system)
	await tree.physics_frame
	var before: Object = system._physics_caster()
	assert_true(system._physics_caster() == before, "same caster while nothing changes")
	vision.sight_height = vision.sight_height + 0.2
	var after: Object = system._physics_caster()
	assert_true(after != before, "a new sight height builds a new caster")
	assert_eq(after._height, vision.sight_height, "the caster uses the new height")
	_world.queue_free()


func _stub(at: Vector3) -> Node3D:
	var script := GDScript.new()
	script.source_code = STUB
	script.reload()
	var node := Node3D.new()
	node.set_script(script)
	_world.add_child(node)
	node.global_position = at
	return node


func test_shader_uniforms_follow_the_vision_system_and_config() -> void:
	var vision := VisionConfig.new()
	_world = Node3D.new()
	tree.root.add_child(_world)
	var target := _stub(Vector3(2.5, 0, 3.5))
	var material := ShaderMaterial.new()
	material.shader = load("res://systems/vision/vision_post.gdshader")
	var system: Node3D = VisionSystem.new()
	system.vision = vision
	system.target = target
	system.post_material = material
	_world.add_child(system)
	await tree.physics_frame
	await tree.physics_frame
	var grid := Grid.parse("......\n......\n......\n......\n......\n......", "open")
	system.refresh(GridCaster.new(grid))
	assert_eq(material.get_shader_parameter("ray_count"), 181, "ray count")
	assert_almost(material.get_shader_parameter("half_angle"), deg_to_rad(45.0), 0.0001, "half the cone angle in radians")
	assert_eq(material.get_shader_parameter("cone_range"), 8.0, "range")
	assert_eq(material.get_shader_parameter("player_position"), Vector2(2.5, 3.5), "player position")
	var distances: PackedFloat32Array = material.get_shader_parameter("distances")
	assert_eq(distances.size(), 256, "padded to the shader's array size")
	assert_true(distances[0] > 0.0 and distances[180] > 0.0, "first and last rays are filled in")
	vision.dimming = 0.9
	system.refresh(GridCaster.new(grid))
	assert_almost(material.get_shader_parameter("dimming"), 0.9, 0.0001, "dimming follows the config")
	_world.queue_free()


func test_two_points_on_one_wall_face_use_the_same_tile_even_at_the_cones_edge() -> void:
	var vision := VisionConfig.new()
	# A rock (0.9 wide) in tile (5, 3): its face toward the camera sits 0.05 inside the tile.
	var normal := Vector3(0, 0, 1)
	var a := Visibility.lit_point(Vector3(5.2, 0.4, 3.95), normal, vision.solid_height, vision.face_nudge)
	var b := Visibility.lit_point(Vector3(5.8, 0.9, 3.95), normal, vision.solid_height, vision.face_nudge)
	assert_eq(a, b, "the whole face is judged from one tile")
	assert_eq(a, Vector2(5.5, 3.5), "the middle of the rock's tile")
	var wall_a := Visibility.lit_point(Vector3(5.1, 0.4, 4.0), normal, vision.solid_height, vision.face_nudge)
	assert_eq(wall_a, Vector2(5.5, 3.5), "a full wall's face on the tile edge goes into the wall")


func test_without_snapping_a_solid_keeps_its_own_angle() -> void:
	var vision := VisionConfig.new()
	assert_false(vision.snap_solids, "the cone cuts across solids by default")
	var p := Visibility.lit_point(Vector3(5.9, 1.2, 3.1), Vector3.UP, vision.solid_height, vision.face_nudge, false)
	assert_eq(p, Vector2(5.9, 3.1), "its true spot")


func test_a_floor_point_keeps_its_own_position_so_the_soft_edge_stays() -> void:
	var vision := VisionConfig.new()
	var p := Visibility.lit_point(Vector3(5.2, 0.0, 3.7), Vector3.UP, vision.solid_height, vision.face_nudge)
	assert_eq(p, Vector2(5.2, 3.7), "the floor is not snapped")


func test_the_top_of_a_solid_uses_its_tile_center() -> void:
	var vision := VisionConfig.new()
	var p := Visibility.lit_point(Vector3(5.9, 1.2, 3.1), Vector3.UP, vision.solid_height, vision.face_nudge)
	assert_eq(p, Vector2(5.5, 3.5), "tile center")


func test_the_dimming_shader_loads_and_takes_the_solid_settings() -> void:
	var material := ShaderMaterial.new()
	material.shader = load("res://systems/vision/vision_post.gdshader")
	var names: Array = material.shader.get_shader_uniform_list().map(func(u: Dictionary) -> String: return u["name"])
	assert_true("solid_height" in names and "face_nudge" in names, "the shader has the new settings")
	var config := VisionConfig.new()
	config.face_nudge = 5.0
	assert_true(config.clamp_values().size() >= 1, "an out-of-range nudge is clamped")
