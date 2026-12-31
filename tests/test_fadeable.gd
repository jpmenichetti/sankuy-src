extends "res://tests/test_case.gd"
## Roofs that fade when they hide Ulun, and the houses they belong to.

const Fade := preload("res://scripts/props/fadeable.gd")
const House := preload("res://scripts/props/house.gd")
const Grid := preload("res://scripts/level/level_grid.gd")
const Companion := preload("res://scripts/level/map_companion.gd")
const Builder := preload("res://scripts/level/level_builder.gd")

# The camera looks from +x, +z, so "toward the camera" is up and to +x, +z.
const TOWARD_CAMERA := Vector3(0.57, 0.58, 0.57)


func _roof(at: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = BoxMesh.new()
	tree.root.add_child(node)
	Fade.register(node, AABB(at, Vector3(2, 1, 2)))
	return node


func test_a_roof_between_the_camera_and_ulun_fades_and_comes_back() -> void:
	var roof := _roof(Vector3(5, 1.5, 5))
	var config := LevelConfig.new()
	# Ulun stands behind (north-west of) the roof, so the line to the camera crosses it.
	var behind := Vector3(5.3, 0.6, 5.3) - TOWARD_CAMERA * 1.0
	for i in 40:
		Fade.update([roof], behind, TOWARD_CAMERA, 0.05, config)
	assert_almost(roof.transparency, config.fade_transparency, 0.001, "see-through while he is behind it")
	var clear := Vector3(12, 0.6, 5.3)
	for i in 40:
		Fade.update([roof], clear, TOWARD_CAMERA, 0.05, config)
	assert_almost(roof.transparency, 0.0, 0.001, "solid again when he steps out")
	roof.queue_free()


func test_a_roof_not_in_the_line_stays_solid() -> void:
	var roof := _roof(Vector3(5, 1.5, 5))
	for i in 40:
		Fade.update([roof], Vector3(20, 0.6, 20), TOWARD_CAMERA, 0.05, LevelConfig.new())
	assert_eq(roof.transparency, 0.0, "untouched")
	roof.queue_free()


func test_fading_changes_neither_collision_nor_sight() -> void:
	var made := _village()
	var house: Node = made["root"].get_node("House")
	var layers_before: int = (house.get_node("Walls") as StaticBody3D).collision_layer
	var roof: Node3D = house.get_node("Roof")
	for i in 40:
		Fade.update([roof], Vector3(5, 0.6, 5) - TOWARD_CAMERA, TOWARD_CAMERA, 0.05, ConfigStore.level)
	assert_eq((house.get_node("Walls") as StaticBody3D).collision_layer, layers_before, "layers unchanged")
	made["holder"].queue_free()


func test_house_roofs_stay_solid_unless_the_config_lets_them_fade() -> void:
	var made := _village()
	var roof: Node3D = made["root"].get_node("House").get_node("Roof")
	assert_false(roof.is_in_group(Fade.GROUP), "a roof never fades by default")
	made["holder"].queue_free()
	var config: LevelConfig = ConfigStore.level.duplicate()
	config.house_roofs_fade = true
	var holder := Node3D.new()
	tree.root.add_child(holder)
	var grid := Grid.parse("....\n.##.\n.##.\n....", "v.txt")
	var companion := Companion.parse('{"buildings": [{"cells": [[2, 2], [3, 3]], "variant": 1}]}', grid, "v.json")
	var root := Builder.build(grid, holder, config, ConfigStore.vision, {}, companion)
	assert_true(root.get_node("House").get_node("Roof").is_in_group(Fade.GROUP), "it fades when switched on")
	holder.queue_free()


func _village() -> Dictionary:
	var rows: Array[String] = []
	for r in 10:
		rows.append("..........")
	rows[2] = "..####...."
	rows[3] = "..####...."
	var grid := Grid.parse("\n".join(rows), "v.txt")
	var json := '{"buildings": [{"cells": [[3, 3], [4, 6]], "variant": 2}]}'
	var companion := Companion.parse(json, grid, "v.json")
	var holder := Node3D.new()
	tree.root.add_child(holder)
	var root := Builder.build(grid, holder, ConfigStore.level, ConfigStore.vision, {}, companion)
	return {"holder": holder, "root": root, "companion": companion}


func test_a_building_replaces_its_wall_block_with_a_house_that_still_blocks() -> void:
	var made := _village()
	assert_eq(made["companion"].messages, [] as Array[String], "the map file is clean")
	var house: Node = made["root"].get_node("House")
	var body: StaticBody3D = house.get_node("Walls")
	var solid_bit: int = 1 << (ConfigStore.level.solid_layer - 1)
	var sight_bit: int = 1 << (ConfigStore.level.blocks_sight_layer - 1)
	assert_true((body.collision_layer & solid_bit) != 0 and (body.collision_layer & sight_bit) != 0, "blocks walking and sight")
	assert_eq(made["root"].find_children("Walls", "MeshInstance3D", false, false).size(), 0, "no plain wall drawn under it")
	made["holder"].queue_free()


func test_a_building_over_floor_or_with_an_unknown_variant_says_so() -> void:
	var grid := Grid.parse("....\n.##.\n.##.\n....", "v.txt")
	var floor_case := Companion.parse('{"buildings": [{"cells": [[1, 1], [2, 2]], "variant": 1}]}', grid, "v.json")
	assert_true(floor_case.messages.size() > 0 and "not a wall block" in floor_case.messages[0], "names the cell that is not a wall")
	var variant_case := Companion.parse('{"buildings": [{"cells": [[2, 2], [3, 3]], "variant": 7}]}', grid, "v.json")
	assert_true(variant_case.messages.size() > 0 and "variant" in variant_case.messages[0], "names the unknown variant")
	assert_eq(variant_case.buildings.size(), 0, "nothing is built from it")


func test_the_three_variants_have_three_different_roofs() -> void:
	assert_eq([House.roof_kind(1), House.roof_kind(2), House.roof_kind(3)], ["gable_x", "gable_z", "hip"], "three shapes")


func test_a_map_with_no_buildings_builds_as_before() -> void:
	var grid := Grid.parse("....\n.##.\n.##.\n....", "v.txt")
	var companion := Companion.parse("{}", grid, "v.json")
	var holder := Node3D.new()
	tree.root.add_child(holder)
	var root := Builder.build(grid, holder, ConfigStore.level, ConfigStore.vision, {}, companion)
	assert_false(root.has_node("House"), "no house")
	holder.queue_free()


func test_the_wells_roof_never_fades_but_a_tree_crown_does() -> void:
	var holder := Node3D.new()
	tree.root.add_child(holder)
	var grid := Grid.parse("....\n.O..\n..T.\n....", "w.txt")
	var root := Builder.build(grid, holder, ConfigStore.level, ConfigStore.vision, {}, Companion.parse("{}", grid, "w.json"))
	var fading := holder.get_tree().get_nodes_in_group(Fade.GROUP).filter(func(node: Node) -> bool: return root.is_ancestor_of(node))
	assert_true(root.get_node("Well").get_node("Roof") != null, "the well has its roof")
	assert_false(root.get_node("Well").get_node("Roof").is_in_group(Fade.GROUP), "which stays solid")
	assert_true(not fading.is_empty(), "the crown still fades")
	holder.queue_free()
