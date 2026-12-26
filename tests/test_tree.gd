extends "res://tests/test_case.gd"
## Trees: the same cell always looks the same, the trunk is the collider, the
## dry kind has no crown, and the invisible barrier keeps everyone in the map.

const Grid := preload("res://scripts/level/level_grid.gd")
const Builder := preload("res://scripts/level/level_builder.gd")
const TreeProp := preload("res://scripts/props/tree.gd")
const LevelConfig := preload("res://scripts/config/level_config.gd")
const VisionConfig := preload("res://scripts/config/vision_config.gd")


func _build(text: String) -> Node3D:
	var parent := Node3D.new()
	tree.root.add_child(parent)
	return Builder.build(Grid.parse(text), parent, LevelConfig.new(), VisionConfig.new())


func _trees(root: Node3D) -> Array:
	var out: Array = []
	for child in root.get_children():
		if child is StaticBody3D and child.has_meta("kind"):
			out.append(child)
	return out


func _free(root: Node3D) -> void:
	root.get_parent().queue_free()


func test_the_same_cell_always_looks_the_same_and_neighbours_differ() -> void:
	var config := LevelConfig.new()
	var a := TreeProp.look(Vector2i(3, 4), "T", config)
	var b := TreeProp.look(Vector2i(3, 4), "T", config)
	var c := TreeProp.look(Vector2i(4, 4), "T", config)
	assert_eq(a, b, "same cell, same look")
	assert_true(a != c, "neighbouring cells differ")


func test_the_collider_stands_where_the_trunk_stands() -> void:
	var config := LevelConfig.new()
	var root := _build("TY\ny X")
	var found := 0
	for body in _trees(root):
		var kind: String = body.get_meta("kind")
		var cell := Vector2i(int(body.position.x), int(body.position.z))
		var expected := TreeProp.trunk_position(cell, kind, config)
		assert_almost(body.position.x, expected.x, 0.001, "trunk x for " + kind)
		assert_almost(body.position.z, expected.y, 0.001, "trunk z for " + kind)
		found += 1
	assert_eq(found, 4, "four trees")
	_free(root)


func test_a_dry_tree_has_no_crown_and_a_green_one_has() -> void:
	var root := _build("TX")
	for body in _trees(root):
		var crowns: Array = body.find_children("Crown", "MeshInstance3D", true, false)
		if body.get_meta("kind") == "X":
			assert_eq(crowns.size(), 0, "dry tree has no crown")
		else:
			assert_eq(crowns.size(), 1, "green tree has a crown")
	_free(root)


func test_a_map_of_only_the_old_tree_character_still_builds() -> void:
	var root := _build("TTT\nTTT")
	assert_eq(_trees(root).size(), 6, "six trees")
	_free(root)


func test_the_new_tree_characters_parse_without_warnings() -> void:
	var grid := Grid.parse("TYyX")
	assert_eq(grid.warnings.size(), 0, "no warnings")


func test_four_invisible_barriers_stand_just_outside_the_map() -> void:
	var root := _build("...\n...")
	var barriers := 0
	for child in root.get_children():
		if child is StaticBody3D and child.has_meta("barrier"):
			barriers += 1
			var p: Vector3 = child.position
			var outside: bool = p.x < 0.0 or p.x > 3.0 or p.z < 0.0 or p.z > 2.0
			assert_true(outside, "barrier is outside the map: %s" % p)
	assert_eq(barriers, 4, "four barriers")
	_free(root)


func test_a_leafy_broad_tree_has_one_crown_that_can_fade_and_repeats_by_cell() -> void:
	var config := LevelConfig.new()
	var meshes: Array = []
	for cell in [Vector2i(3, 4), Vector2i(3, 4), Vector2i(4, 4)]:
		var parent := Node3D.new()
		tree.root.add_child(parent)
		var body := TreeProp.build(parent, cell, "T", 0.6, 3, config, true)
		var crowns: Array = body.find_children("Crown", "MeshInstance3D", true, false)
		assert_eq(crowns.size(), 1, "one crown mesh")
		assert_true(crowns[0].has_meta("fade_material"), "registered for fading")
		meshes.append((crowns[0] as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
		parent.free()
	assert_eq(meshes[0], meshes[1], "same cell, same crown")
	assert_true(meshes[0] != meshes[2], "a neighbour differs")
