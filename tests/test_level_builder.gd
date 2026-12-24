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
