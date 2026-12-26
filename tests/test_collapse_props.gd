extends "res://tests/test_case.gd"
## The collapsed stairs: the caved-in hole in the field and the slabs in the ruins.

const StairsBlockage := preload("res://scripts/props/stairs_blockage.gd")
const CollapsedHole := preload("res://scripts/props/collapsed_hole.gd")


func test_the_collapsed_hole_blocks_walking_but_not_sight() -> void:
	var hole := CollapsedHole.new()
	hole.setup(Vector2i(3, 3), Vector2i(5, 4), ConfigStore.level)
	var body: StaticBody3D = hole.get_node("Blocker")
	var solid_bit: int = 1 << (ConfigStore.level.solid_layer - 1)
	var sight_bit: int = 1 << (ConfigStore.level.blocks_sight_layer - 1)
	assert_true((body.collision_layer & solid_bit) != 0, "walking is blocked")
	assert_eq(body.collision_layer & sight_bit, 0, "sight passes over it")
	assert_eq(hole.rect_max, Vector2i(5, 4), "covers the cells")
	hole.free()


func test_slabs_differ_in_size_and_a_cell_always_gets_the_same_pile() -> void:
	var specs := StairsBlockage.slab_specs(Vector2i(6, 4), ConfigStore.level)
	assert_true(specs.size() >= 2, "more than one slab")
	var sizes := {}
	for spec in specs:
		sizes[spec["size"]] = true
	assert_eq(sizes.size(), specs.size(), "no two slabs alike")
	assert_eq(StairsBlockage.slab_specs(Vector2i(6, 4), ConfigStore.level), specs, "stable per cell")
	assert_true(StairsBlockage.slab_specs(Vector2i(7, 4), ConfigStore.level) != specs, "cells differ")
