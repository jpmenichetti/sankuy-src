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


func test_crop_tiles_make_no_collision_and_grow_plants_on_ridges() -> void:
	var root := _build("P=%")
	for child in root.get_children():
		assert_false(child is StaticBody3D and not child.has_meta("barrier"), "no body for crops (found %s)" % child.name)
	var crops := root.get_node_or_null("Crops")
	assert_true(crops != null, "the crop rows are built")
	if crops != null:
		assert_true(crops.get_node_or_null("Ridges") != null, "ridges under the green crop")
		assert_true(crops.get_node_or_null("GreyRidges") != null, "ridges under the grey crop")
	_free(root)


func test_villager_and_exit_tiles_build_as_floor_with_no_body() -> void:
	var root := _build("PN>")
	for child in root.get_children():
		assert_false(child is StaticBody3D and not child.has_meta("barrier"), "no body (found %s)" % child.name)
	_free(root)


func test_an_override_draws_another_tile_in_a_cell() -> void:
	var parent := Node3D.new()
	tree.root.add_child(parent)
	var grid := Grid.parse("P>.")
	var root := Builder.build(grid, parent, LevelConfig.new(), VisionConfig.new(), {Vector2i(1, 0): "R"})
	assert_true(_body(root, "Rock") != null, "the exit shows as a rock")
	assert_true(root.get_node_or_null("Crops") == null, "no crops")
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


const AncientWall := preload("res://scripts/props/ancient_wall.gd")
const MapLoader := preload("res://scripts/level/map_loader.gd")
const House := preload("res://scripts/props/house.gd")
const Companion := preload("res://scripts/level/map_companion.gd")
const DARK := '{"time_of_day": "interior_dark"}'


func _build_dark(text: String, json := DARK) -> Node3D:
	var parent := Node3D.new()
	tree.root.add_child(parent)
	var grid := Grid.parse(text)
	return Builder.build(grid, parent, LevelConfig.new(), VisionConfig.new(), {}, Companion.parse(json, grid, "m.json"))


func test_the_same_cell_always_makes_the_same_wall_blocks() -> void:
	var level := LevelConfig.new()
	var a := AncientWall.block_heights(Vector2i(7, 4), 1.0, level)
	var b := AncientWall.block_heights(Vector2i(7, 4), 1.0, level)
	var other := AncientWall.block_heights(Vector2i(8, 4), 1.0, level)
	assert_eq(a, b, "same cell, same blocks")
	assert_true(a != other, "a neighbour differs")
	for h in a:
		assert_true(h <= 1.0 + 0.0001, "never taller than the wall")


func test_a_dark_map_gets_worn_walls_with_the_old_colliders_and_a_grass_map_does_not() -> void:
	var map := "#####\n#P..#\n#...#\n#####"
	var dark := _build_dark(map)
	var plain := _build(map)
	var worn := 0
	var solid := 1 << (LevelConfig.new().solid_layer - 1)
	var sight := 1 << (LevelConfig.new().blocks_sight_layer - 1)
	for child in dark.get_children():
		if child is StaticBody3D and child.get_node_or_null("Worn") != null:
			worn += 1
			assert_eq(child.collision_layer, solid | sight, "blocks walking and sight like a plain wall")
			var shape: BoxShape3D = child.get_child(0).shape
			assert_eq(shape.size, Vector3(1, LevelConfig.new().wall_height, 1), "the same box")
	assert_true(worn > 0, "walls beside the floor are worn")
	for child in plain.get_children():
		assert_true(child.get_node_or_null("Worn") == null, "a grass map keeps plain walls")
	_free(dark)
	_free(plain)


func test_a_dark_map_has_no_grass_and_builds_without_any_pictures() -> void:
	var root := _build_dark("#####\n#P..#\n#####")
	var floor_node: MeshInstance3D = root.get_node("Floor")
	var material := (floor_node.mesh as PlaneMesh).material as StandardMaterial3D
	var expected: Color = Color.WHITE if ResourceLoader.exists("res://assets/textures/ruin_floor.png") else LevelConfig.new().ruin_floor_color
	assert_eq(material.albedo_color, expected, "the slab picture or stand-in color, not grass")
	_free(root)


func test_vines_are_grey_in_the_hall_and_green_in_a_corridor_section() -> void:
	var level := LevelConfig.new()
	level.ruin_vine_chance = 1.0
	var grid := Grid.parse("#####\n#P..#\n#####")
	var json := '{"time_of_day": "interior_dark", "hidden_areas": [{"reveal": "f", "sections": [{"cells": [[2, 3], [2, 4]], "green": 1.0}]}]}'
	var parent := Node3D.new()
	tree.root.add_child(parent)
	var root := Builder.build(grid, parent, level, VisionConfig.new(), {}, Companion.parse(json, grid, "m.json"))
	var hall: Array[Color] = []
	var corridor: Array[Color] = []
	for vine in root.find_children("Vine", "MeshInstance3D", true, false):
		var color: Color = vine.material_override.albedo_color
		var x: float = vine.get_parent().global_position.x
		if x < 1.0:
			hall.append(color)
		elif x > 2.0 and x < 4.0:
			corridor.append(color)
	assert_true(not hall.is_empty() and not corridor.is_empty(), "vines hang in both places")
	var greener: bool = corridor[0].g - corridor[0].r > hall[0].g - hall[0].r or corridor[0].b > hall[0].b
	assert_true(greener, "the corridor's vines are greener than the hall's")
	parent.queue_free()


const Rock := preload("res://scripts/props/rock.gd")


func test_the_same_cell_always_makes_the_same_rock_and_neighbors_differ() -> void:
	var level := LevelConfig.new()
	var a := Rock.look(Vector2i(4, 4), level)
	assert_eq(a, Rock.look(Vector2i(4, 4), level), "same cell, same rock")
	var b := Rock.look(Vector2i(5, 4), level)
	assert_true(a["size"] != b["size"] or a["turn"] != b["turn"] or a["lean"] != b["lean"], "a neighbour differs in size or rotation")


func test_a_rocks_collider_stays_inside_its_tile_and_blocks_walking_and_sight() -> void:
	var root := _build("R")
	var rock := _body(root, "Rock")
	var level := LevelConfig.new()
	var solid := 1 << (level.solid_layer - 1)
	var sight := 1 << (level.blocks_sight_layer - 1)
	assert_eq(rock.collision_layer, solid | sight, "blocks walking and sight")
	var shape: BoxShape3D = rock.get_child(0).shape
	assert_true(shape.size.x <= 1.0 and shape.size.z <= 1.0, "inside the tile")
	assert_true(rock.position.y + shape.size.y / 2.0 >= VisionConfig.new().sight_height + 0.1 - 0.0001, "reaches the ray height")
	assert_true(rock.get_node_or_null("RockLook") != null, "the worn picture is there")
	_free(root)


func test_only_the_stones_in_the_ring_use_the_ring_variant() -> void:
	var grid := Grid.parse("R.....R\n.......\n...P...")
	var json := '{"grey_ground": {"at": [1, 1], "radius": 2, "falloff": 3}}'
	var parent := Node3D.new()
	tree.root.add_child(parent)
	var root := Builder.build(grid, parent, LevelConfig.new(), VisionConfig.new(), {}, Companion.parse(json, grid, "m.json"))
	var ring := 0
	var plain := 0
	for child in root.get_children():
		if child.has_meta("ring"):
			if child.get_meta("ring"):
				ring += 1
				assert_true(child.find_child("Moss", true, false) != null, "ring stones have moss")
			else:
				plain += 1
	assert_eq(ring, 1, "the stone near the centre")
	assert_eq(plain, 1, "the far one is an ordinary rock")
	parent.queue_free()


func test_the_farm_ring_has_the_same_one_or_two_broken_stones_every_time() -> void:
	var loaded := MapLoader.load_map("farm")
	var found: Array = []
	for i in 2:
		var parent := Node3D.new()
		tree.root.add_child(parent)
		var root := Builder.build(loaded["grid"], parent, LevelConfig.new(), VisionConfig.new(), {}, loaded["companion"])
		var broken: Array = []
		for piece in root.find_children("Fallen", "MeshInstance3D", true, false):
			var body: Node = piece.get_parent().get_parent()
			broken.append((body as Node3D).position)
			assert_eq(piece.find_children("*", "CollisionShape3D", true, false).size(), 0, "a fallen piece blocks nothing")
		found.append(broken)
		parent.free()
	assert_true(found[0].size() >= 1 and found[0].size() <= 2, "one or two: %d" % found[0].size())
	assert_eq(found[0], found[1])


func test_the_village_details_get_colliders_that_block_walking_but_not_sight() -> void:
	var grid := Grid.parse("#####\n#Pbs#\n#.:g#\n#####")
	var parent := Node3D.new()
	tree.root.add_child(parent)
	var root := Builder.build(grid, parent, LevelConfig.new(), VisionConfig.new())
	var solid_bit: int = 1 << (LevelConfig.new().solid_layer - 1)
	var sight_bit: int = 1 << (LevelConfig.new().blocks_sight_layer - 1)
	var details: Array = root.find_children("*", "StaticBody3D", true, false).filter(func(n: Node) -> bool: return n.has_meta("detail"))
	assert_eq(details.size(), 2, "a bush and a stump")
	for body in details:
		assert_true((body.collision_layer & solid_bit) != 0, "blocks walking")
		assert_eq(body.collision_layer & sight_bit, 0, "not sight")
	parent.queue_free()


func test_the_well_has_a_roof_a_rope_a_bucket_and_stains() -> void:
	var grid := Grid.parse("#####\n#PO.#\n#####")
	var parent := Node3D.new()
	tree.root.add_child(parent)
	var root := Builder.build(grid, parent, LevelConfig.new(), VisionConfig.new())
	var well: Node = root.get_node("Well")
	for part in ["Roof", "Rope", "Bucket", "Stain"]:
		assert_true(well.has_node(part), "the well has a %s" % part)
	parent.queue_free()


func test_every_house_has_a_front_unlike_the_thatch_and_keeps_its_roof_size() -> void:
	var level := LevelConfig.new()
	for variant in [1, 2, 3]:
		var house := House.new()
		house.setup(Vector2i(0, 0), Vector2i(5, 2), variant, level, 0.5, 3)
		tree.root.add_child(house)
		var roof: Node3D = house.get_node("Roof")
		var thatch: Material = (roof.find_child("Slopes", true, false) as MeshInstance3D).material_override
		var fronts := roof.find_children("Front", "Node3D", true, false)
		assert_true(not fronts.is_empty(), "variant %d has a front" % variant)
		var fill: MeshInstance3D = fronts[0].get_child(0)
		assert_true((fill.material_override as StandardMaterial3D).albedo_texture != (thatch as StandardMaterial3D).albedo_texture or (fill.material_override as StandardMaterial3D).albedo_color != (thatch as StandardMaterial3D).albedo_color, "not thatch")
		var bounds := AABB()
		for mesh: MeshInstance3D in roof.find_children("*", "MeshInstance3D", true, false):
			if mesh.name != "Chimney":
				var box := house.global_transform.affine_inverse() * mesh.global_transform * mesh.get_aabb()
				bounds = box if bounds.size == Vector3.ZERO else bounds.merge(box)
		var overhang := level.house_roof_overhang
		assert_true(bounds.size.x <= 6.0 + overhang * 2.0 + 0.3 and bounds.size.z <= 3.0 + overhang * 2.0 + 0.3, "variant %d no wider: %s" % [variant, bounds.size])
		var tallest := 1.08 * level.house_roof_height * (1.25 if variant == 2 else 1.0)
		assert_true(bounds.end.y <= house.get_node("Walls").position.y * 2.0 + tallest + 0.25, "variant %d no taller: %s" % [variant, bounds.end.y])
		assert_eq(house.find_children("*", "CollisionShape3D", true, false).size(), 1, "only the walls block")
		house.free()


func test_every_front_window_of_the_second_house_has_two_shutters() -> void:
	var house := House.new()
	house.setup(Vector2i(0, 0), Vector2i(5, 2), 2, LevelConfig.new(), 0.5, 3)
	tree.root.add_child(house)
	var front_z: float = (house.get_node("Door") as Node3D).position.z
	var windows := 0
	var shutters := 0
	for child: MeshInstance3D in house.find_children("*", "MeshInstance3D", false, false):
		var size: Variant = (child.mesh as BoxMesh).size if child.mesh is BoxMesh else null
		windows += int(size == Vector3(0.4, 0.4, 0.05) and is_equal_approx(child.position.z, front_z))
		shutters += int(size == Vector3(0.16, 0.42, 0.04))
	assert_true(windows >= 2, "several front windows: %d" % windows)
	assert_eq(shutters, windows * 2)
	house.free()


func _nay_house(level: LevelConfig) -> Node3D:
	var house := House.new()
	house.setup(Vector2i(0, 0), Vector2i(5, 3), 4, level, 0.5, 3)
	tree.root.add_child(house)
	return house


func _named(house: Node3D, prefix: String) -> Array:
	return house.find_children("%s*" % prefix, "MeshInstance3D", true, false)


func test_the_fourth_house_has_one_window_left_of_its_door() -> void:
	var house := _nay_house(LevelConfig.new())
	var door: MeshInstance3D = house.get_node("Door")
	var frame: MeshInstance3D = house.get_node("DoorFrame")
	var windows: Array = house.front_windows
	assert_eq(windows.size(), 1, "one front window")
	var window: MeshInstance3D = windows[0]
	var half: float = (window.mesh as BoxMesh).size.x / 2.0
	assert_true(window.position.x + half < door.position.x - (frame.mesh as BoxMesh).size.x / 2.0, "left of the door, clear of its frame")
	assert_true(window.position.x - half > 0.0, "and inside the wall")
	var right_wall := _named(house, "Window").filter(func(node: Node3D) -> bool: return node.position.x > 5.9)
	assert_eq(right_wall.size(), 0, "none on the right wall")
	house.free()


func test_the_fourth_house_has_a_long_plain_roof_firewood_and_baskets() -> void:
	var level := LevelConfig.new()
	var house := _nay_house(level)
	var roof: Node3D = house.get_node("Roof")
	assert_true(roof.find_children("Front", "Node3D", true, false).is_empty(), "no gable over the door")
	assert_false(roof.has_node("Chimney"), "no chimney")
	var ridge := roof.find_children("*", "MeshInstance3D", true, false).filter(func(node: MeshInstance3D) -> bool: return node.mesh is CylinderMesh)
	assert_true(ridge.size() > 1, "a ridge, not a point")
	var slopes: MeshInstance3D = roof.get_node("Slopes")
	assert_true(slopes.mesh.get_aabb().end.y <= level.nay_house_roof_height * 1.08 + 0.1, "low")
	assert_false(_named(house, "Woodpile").is_empty(), "firewood")
	var baskets := house.find_children("Basket*", "Node3D", false, false)
	assert_eq(baskets.size(), 2, "two baskets")
	for basket: Node3D in baskets:
		assert_true(basket.position.z > 4.0, "out in front, where trees don't hide them")
		assert_true(basket.position.x > (house.get_node("Door") as Node3D).position.x + 0.5, "to the right of the door, as in the comic")
	assert_eq(house.find_children("*", "CollisionShape3D", true, false).size(), 1, "only the walls block")
	house.free()


func test_a_house_window_can_be_lit_and_put_out() -> void:
	var house := _nay_house(LevelConfig.new())
	var window: MeshInstance3D = house.front_windows[0]
	var dark := window.material_override as StandardMaterial3D
	house.set_lit(true)
	var lit := window.material_override as StandardMaterial3D
	assert_eq(lit.shading_mode, BaseMaterial3D.SHADING_MODE_UNSHADED, "bright whatever the sun does")
	assert_eq(lit.transparency, BaseMaterial3D.TRANSPARENCY_DISABLED, "and not painted over by the dimming")
	house.set_lit(false)
	assert_eq(window.material_override, dark, "dark again")
	house.free()


func test_the_third_house_keeps_its_gable() -> void:
	var house := House.new()
	house.setup(Vector2i(0, 0), Vector2i(5, 2), 3, LevelConfig.new(), 0.5, 3)
	tree.root.add_child(house)
	assert_eq(house.get_node("Roof").find_children("Front", "Node3D", true, false).size(), 1)
	assert_true(house.find_children("Basket*", "Node3D", false, false).is_empty())
	house.free()
