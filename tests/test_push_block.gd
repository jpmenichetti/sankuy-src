extends "res://tests/test_case.gd"
## The fallen block: it slides only along its track.

const PushBlock := preload("res://scripts/props/push_block.gd")
const Grid := preload("res://scripts/level/level_grid.gd")
const REACH := 0.4

var _grid: RefCounted


func _block(start := 1) -> Node:
	_grid = Grid.parse("P......\n.......\n.......", "m.txt")
	var block := PushBlock.new()
	var track: Array[Vector2i] = [Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1)]
	block.setup("b", track, start, _grid, ConfigStore.puzzle, 3)
	tree.root.add_child(block)
	return block


func test_it_moves_along_its_track_both_ways() -> void:
	var block := _block()
	assert_eq(block.next_for(Vector2(2.7, 1.5), Vector2.RIGHT, REACH), 2, "pushed right")
	assert_eq(block.next_for(Vector2(4.3, 1.5), Vector2.LEFT, REACH), 0, "pushed left")
	block.free()


func test_other_pushes_do_nothing() -> void:
	var block := _block()
	assert_eq(block.next_for(Vector2(3.5, 0.7), Vector2.DOWN, REACH), -1, "off its track")
	assert_eq(block.next_for(Vector2(2.7, 1.5), Vector2.LEFT, REACH), -1, "walking away")
	assert_eq(block.next_for(Vector2(2.7, 1.5), Vector2.ZERO, REACH), -1, "standing still")
	assert_eq(block.next_for(Vector2(1.0, 1.5), Vector2.RIGHT, REACH), -1, "too far away")
	block.place(2)
	assert_eq(block.next_for(Vector2(3.7, 1.5), Vector2.RIGHT, REACH), -1, "past the end")
	block.free()


func test_it_takes_a_moment_of_leaning_and_then_its_new_cell() -> void:
	var block := _block()
	var from := Vector2(2.7, 1.5)
	block.lean(from, Vector2.RIGHT, REACH, ConfigStore.puzzle.push_hold_seconds * 0.6)
	block.lean(from, Vector2.ZERO, REACH, 0.01)
	block.lean(from, Vector2.RIGHT, REACH, ConfigStore.puzzle.push_hold_seconds * 0.6)
	assert_false(block.sliding, "letting go starts over")
	var ends: Array = []
	block.moved.connect(func(index: int) -> void: ends.append(index))
	block.lean(from, Vector2.RIGHT, REACH, ConfigStore.puzzle.push_hold_seconds * 0.6)
	assert_true(block.sliding, "now it slides")
	assert_true(_grid.is_open_floor(Vector2i(3, 1)) and not _grid.is_open_floor(Vector2i(4, 1)), "the grid knows")
	for i in ceili(ConfigStore.puzzle.push_slide_seconds * 60.0) + 5:
		await tree.physics_frame
	assert_eq(ends, [2], "it arrives")
	assert_almost(block.position.x, 4.5, 0.001, "on its cell")
	block.free()
