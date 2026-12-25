extends "res://tests/test_case.gd"
## The level builder: bodies, layers and heights.

const Grid := preload("res://scripts/level/level_grid.gd")
const Builder := preload("res://scripts/level/level_builder.gd")
const LevelConfig := preload("res://scripts/config/level_config.gd")
const VisionConfig := preload("res://scripts/config/vision_config.gd")


func test_walls_are_solid_and_block_sight_but_water_is_solid_only() -> void:
	var root := _build("#~TR\nP...")
	var level := LevelConfig.new()
	var solid := 1 << (level.solid_layer - 1)
	var sight := 1 << (level.blocks_sight_layer - 1)
	var wall := _body(root, "Walls")
	var water := _body(root, "WaterBlock")
	assert_eq(wall.collision_layer, solid | sight, "wall layers")
	assert_eq(water.collision_layer, solid, "water layer is solid only")
	assert_eq(_body(root, "Tree").collision_layer, solid | sight, "tree layers")
	assert_eq(_body(root, "Rock").collision_layer, solid | sight, "rock layers")
	_free(root)


func test_every_sight_blocker_reaches_the_ray_height() -> void:
	var vision := VisionConfig.new()
	var level := LevelConfig.new()
	level.wall_height = 0.3 # lower than the ray height, so the builder must raise them
	level.tree_height = 0.3
	level.rock_height = 0.3
	var root := _build("#TR\nP..", level)
	for name in ["Walls", "Tree", "Rock"]:
		var body := _body(root, name)
		var shape: Shape3D = body.get_child(0).shape
		var h: float = shape.size.y if shape is BoxShape3D else shape.height
		assert_true(body.position.y + h / 2.0 >= vision.sight_height + 0.1 - 0.0001, "%s top" % name)
	_free(root)


func test_wall_height_comes_from_config() -> void:
	var level := LevelConfig.new()
	level.wall_height = 2.5
	var root := _build("#\nP", level)
	assert_eq(_body(root, "Walls").get_child(0).shape.size.y, 2.5, "height")
	_free(root)


func test_neighbouring_walls_merge_into_one_body() -> void:
	var root := _build("####\nP...")
	var count := 0
	for child in root.get_children():
		if child.name.begins_with("Walls"):
			count += 1
	assert_eq(count, 1, "one body")
	assert_eq(_body(root, "Walls").get_child(0).shape.size.x, 4.0, "four tiles wide")
	_free(root)


func test_tile_positions_use_top_left_origin() -> void:
	var root := _build("..\nP#")
	assert_eq(_body(root, "Walls").position.x, 1.5, "column 1")
	assert_eq(_body(root, "Walls").position.z, 1.5, "row 1")
	_free(root)


func test_a_fence_tile_blocks_walking_and_not_sight() -> void:
	var root := _build("P-.")
	var level := LevelConfig.new()
	var fence := _body(root, "Fence")
	assert_eq(fence.collision_layer, 1 << (level.solid_layer - 1), "solid only")
	_free(root)


func test_a_well_tile_blocks_walking_and_not_sight() -> void:
	var root := _build("PO.")
	var level := LevelConfig.new()
	assert_eq(_body(root, "Well").collision_layer, 1 << (level.solid_layer - 1), "solid only")
	_free(root)


func test_green_and_grey_crop_tiles_make_no_collision_and_use_the_painted_rows() -> void:
	var root := _build("P=%")
	for child in root.get_children():
		assert_false(child is StaticBody3D, "no body for crops (found %s)" % child.name)
	var textures := []
	for child in root.get_children():
		if child is MeshInstance3D and child.mesh is PlaneMesh and child.mesh.material.albedo_texture != null:
			var file: String = child.mesh.material.albedo_texture.resource_path.get_file()
			if file.begins_with("crop_"):
				textures.append(file)
	textures.sort()
	assert_eq(textures, ["crop_green.png", "crop_grey.png"], "a painted picture under each kind of crop")
	assert_true(root.get_node_or_null("GreenPlants") == null, "no plant blocks when the rows are painted")
	_free(root)


func test_villager_and_exit_tiles_build_as_floor_with_no_body() -> void:
	var root := _build("PN>")
	for child in root.get_children():
		assert_false(child is StaticBody3D, "no body (found %s)" % child.name)
	_free(root)


func test_an_override_draws_another_tile_in_a_cell() -> void:
	var parent := Node3D.new()
	tree.root.add_child(parent)
	var grid := Grid.parse("P>.")
	var root := Builder.build(grid, parent, LevelConfig.new(), VisionConfig.new(), {Vector2i(1, 0): "R"})
	assert_true(_body(root, "Rock") != null, "the exit shows as a rock")
	assert_true(root.get_node_or_null("GreenPlants") == null, "no plants")
	parent.queue_free()


func test_a_grid_with_every_round_one_tile_builds() -> void:
	var root := _build("######\n#P=%-O\n#N>..~\n#TR...")
	assert_true(root.get_child_count() > 5, "built")
	_free(root)


func _build(text: String, level: LevelConfig = null) -> Node3D:
	var parent := Node3D.new()
	tree.root.add_child(parent)
	return Builder.build(Grid.parse(text), parent, level if level else LevelConfig.new(), VisionConfig.new())


func _body(root: Node3D, prefix: String) -> StaticBody3D:
	for child in root.get_children():
		if child.name.begins_with(prefix) and child is StaticBody3D:
			return child
	fail("no body named %s" % prefix)
	return StaticBody3D.new()


func _free(root: Node3D) -> void:
	root.get_parent().queue_free()


func test_ruins_props_block_walking_and_sight_as_the_plan_says() -> void:
	var root := _build("PAGD*")
	var solid := 1 << (LevelConfig.new().solid_layer - 1)
	var sight := 1 << (LevelConfig.new().blocks_sight_layer - 1)
	var layers := {}
	for child in root.get_children():
		if child.name in ["Altar", "Guardian", "SealedWall"]:
			layers[child.name] = child.collision_layer
		if child.name == "SunCarving":
			layers["Carving"] = child.get_node("Wall").collision_layer
	assert_eq(layers["Altar"], solid, "the altar blocks walking only")
	assert_eq(layers["Guardian"], solid, "a guardian blocks walking only")
	assert_eq(layers["SealedWall"], solid | sight, "a sealed wall blocks walking and sight")
	assert_eq(layers["Carving"], solid | sight, "a carving blocks walking and sight")
	_free(root)


func test_a_guardian_left_of_the_altar_is_not_flipped_and_one_on_the_right_is() -> void:
	var root := _build("GPAG")
	var flips := []
	for child in root.get_children():
		if "flipped" in child:
			flips.append([child.cell.x, child.flipped])
	flips.sort()
	assert_eq(flips, [[0, false], [3, true]], "mirrored so both blades point at the altar")
	_free(root)


func test_a_carving_faces_the_side_that_touches_floor() -> void:
	var root := _build("###\n#*#\n#.#\nP##")
	var carving: Node = null
	for child in root.get_children():
		if child.name == "SunCarving":
			carving = child
	assert_eq(carving.face, Vector2(0, 1), "its face looks down, into the floor tile")
	assert_true(carving.sight_point().y > carving.position.z, "the sight point is in front of the face")
	_free(root)
