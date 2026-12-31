extends "res://tests/test_case.gd"
## The first hints (look, then move) and a voice from off screen.

const ControlHints := preload("res://scripts/ui/control_hints.gd")
const DialogBox := preload("res://scripts/ui/dialog_box.gd")
const Story := preload("res://scripts/story/story_flags.gd")


class Walker extends Node3D:
	var look := {"device": 0}
	var direction := Vector3.RIGHT

	func look_direction() -> Vector3:
		return direction


func test_the_look_hint_comes_first_then_the_move_hint_and_neither_returns() -> void:
	var walker := Walker.new()
	var hints: Control = ControlHints.new()
	hints.ulun = walker
	hints.story = Story.new()
	hints.set_process(false)
	tree.root.add_child(walker)
	tree.root.add_child(hints)
	hints.advance(1.0)
	assert_eq(hints.shown_text(), "", "nothing before the opening is over")
	hints.active = true
	hints.advance(1.0)
	assert_true(hints.shown_text().contains("look"), "looking first")
	walker.position.x = 5.0
	hints.advance(1.0)
	assert_eq(hints.current(), ControlHints.LOOK_FLAG, "walking does not finish the look lesson")
	for i in 4:
		walker.direction = walker.direction.rotated(Vector3.UP, deg_to_rad(40.0))
		hints.advance(0.1)
	assert_eq(hints.current(), ControlHints.MOVE_FLAG, "then moving")
	hints.advance(1.0)
	assert_true(hints.shown_text().contains("walk"), "the move hint shows")
	for i in 5:
		walker.position.x += 0.5
		hints.advance(0.1)
	hints.advance(1.0)
	assert_eq(hints.current(), "", "both done")
	assert_eq(hints.shown_text(), "", "and gone")
	hints.free()
	walker.free()


func test_a_speaker_off_screen_is_heard_from_that_edge() -> void:
	var box: Control = DialogBox.new()
	tree.root.add_child(box)
	var screen := box.get_viewport_rect().size
	box.point_at(Vector2(screen.x + 900.0, screen.y + 500.0))
	assert_eq(box._anchor, screen - Vector2.ONE * box.config.box_margin, "held at the corner on her side")
	box.free()
