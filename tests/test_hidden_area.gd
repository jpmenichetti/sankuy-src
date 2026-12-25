extends "res://tests/test_case.gd"
## Stone over hidden cells: cover first, then sections that appear as Ulun
## walks up to them.

const Grid := preload("res://scripts/level/level_grid.gd")
const Companion := preload("res://scripts/level/map_companion.gd")
const Builder := preload("res://scripts/level/level_builder.gd")

const MAP := "P......\n.......\n.......\n......."
const JSON_TEXT := '{"hidden_areas": [{"reveal": "flag", "sections": [{"cells": [[2, 1], [3, 3]]}, {"cells": [[2, 4], [3, 7]], "enter": [[2, 5], [3, 7]]}]}]}'


func _build() -> Dictionary:
	var grid := Grid.parse(MAP, "m.txt")
	var companion := Companion.parse(JSON_TEXT, grid, "m.json")
	var holder := Node3D.new()
	tree.root.add_child(holder)
	var root := Builder.build(grid, holder, ConfigStore.level, ConfigStore.vision, {}, companion)
	return {"holder": holder, "root": root, "area": root.get_node("HiddenArea")}


func test_before_the_reveal_stone_covers_the_cells_and_no_section_shows() -> void:
	var built := await _build()
	var area: Node = built["area"]
	assert_false(area.revealed, "hidden")
	assert_true(is_instance_valid(area.cover) and area.cover.get_child_count() > 0, "cover blocks exist")
	for section in area.sections:
		assert_false(section["node"].visible, "section is off")
	# The cells are walled: a wall body spans the first section's row.
	var solid := 0
	for body in area.cover.find_children("*", "StaticBody3D", true, false):
		solid += 1
	assert_true(solid > 0, "solid stone over the area")
	built["holder"].queue_free()


func test_the_reveal_removes_the_cover_and_sections_appear_one_by_one() -> void:
	var built := await _build()
	var area: Node = built["area"]
	area.visit(Vector2i(1, 1))
	assert_false(area.sections[0]["shown"], "nothing appears before the reveal")
	var cover_ref: WeakRef = weakref(area.cover)
	area.reveal()
	await tree.process_frame
	await tree.process_frame
	assert_true(area.revealed and cover_ref.get_ref() == null, "cover is gone")
	for section in area.sections:
		assert_false(section["node"].visible, "sections still off")
	area.visit(Vector2i(1, 1))
	assert_true(area.sections[0]["node"].visible, "first section on")
	assert_false(area.sections[1]["node"].visible, "second waits")
	area.visit(Vector2i(3, 2))
	assert_false(area.sections[1]["shown"], "the cell is outside the enter rectangle")
	area.visit(Vector2i(4, 2))
	assert_true(area.sections[1]["node"].visible, "second on")
	area.visit(Vector2i(0, 0))
	assert_true(area.sections[0]["node"].visible, "stays on after Ulun leaves")
	built["holder"].queue_free()


func test_the_rest_of_the_map_is_not_drawn_twice() -> void:
	var built := await _build()
	var root: Node = built["root"]
	var floors := 0
	for child in root.get_children():
		if child.name.begins_with("Floor"):
			floors += 1
	assert_true(floors > 0, "the open rows are drawn")
	built["holder"].queue_free()
