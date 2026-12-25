extends "res://tests/test_case.gd"
## Story flags and their when / unless checks.

const Story := preload("res://scripts/story/story_flags.gd")


func test_when_fails_until_the_flag_is_set() -> void:
	var story := Story.new()
	assert_false(story.passes(["a"], []), "a is not set")
	story.set_flag("a")
	assert_true(story.passes(["a"], []), "a is set")


func test_unless_passes_until_the_flag_is_set() -> void:
	var story := Story.new()
	assert_true(story.passes([], ["b"]), "b is not set")
	story.set_flag("b")
	assert_false(story.passes([], ["b"]), "b is set")


func test_every_when_flag_is_needed_and_any_unless_flag_blocks() -> void:
	var story := Story.new()
	story.set_flag("a")
	assert_false(story.passes(["a", "c"], []), "c is missing")
	story.set_flag("c")
	assert_true(story.passes(["a", "c"], []), "both set")
	story.set_flag("x")
	assert_false(story.passes(["a"], ["x", "y"]), "x blocks")


func test_empty_lists_always_pass() -> void:
	assert_true(Story.new().passes([], []), "nothing needed")


func test_a_scene_marked_seen_is_remembered_and_flags_can_be_cleared() -> void:
	var story := Story.new()
	assert_false(story.seen("a"), "not seen")
	story.mark_seen("a")
	assert_true(story.seen("a"), "seen")
	assert_true(story.has("seen:a"), "stored as seen:a")
	story.set_flag("has_sword")
	story.clear_flag("has_sword")
	assert_false(story.has("has_sword"), "cleared")
