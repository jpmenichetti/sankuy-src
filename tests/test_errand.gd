extends "res://tests/test_case.gd"
## A villager who walks somewhere for the story.

const ErrandWalker := preload("res://scripts/npc/errand_walker.gd")
const FAR := Vector2(-100, -100)


func _walker() -> RefCounted:
	return ErrandWalker.new(Vector2(0.5, 0.5), [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)] as Array[Vector2i])


func _run(walker: RefCounted, seconds: float, ulun: Vector2) -> void:
	for i in ceili(seconds * 60.0):
		walker.step(1.0 / 60.0, ulun, ConfigStore.npc)


func test_he_walks_the_whole_way_and_is_done() -> void:
	var walker := _walker()
	_run(walker, 0.2, FAR)
	assert_false(walker.standing, "on his way")
	assert_eq(walker.direction, Vector2.RIGHT, "looking where he goes")
	_run(walker, 5.0, FAR)
	assert_true(walker.is_done, "there")
	assert_eq(walker.position, Vector2(3.5, 0.5), "on the last cell")


func test_he_waits_only_for_ulun_in_front_of_him() -> void:
	var walker := _walker()
	_run(walker, 5.0, Vector2(2.0, 0.5))
	assert_false(walker.is_done, "Ulun is in the way")
	assert_true(walker.position.x < 2.0, "he never walks into him")
	_run(walker, 5.0, walker.position + Vector2(-0.4, 0.0))
	assert_true(walker.is_done, "Ulun behind him is no reason to stop")
