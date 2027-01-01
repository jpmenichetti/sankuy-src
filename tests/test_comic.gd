extends "res://tests/test_case.gd"
## The comic as a node: its pictures, where its page sits and what the grey takes.

const Comic := preload("res://scripts/ui/comic.gd")
const Timeline := preload("res://scripts/story/comic_timeline.gd")


func _comic() -> Control:
	var comic: Control = Comic.new()
	comic.set_process(false)
	tree.root.add_child(comic)
	comic.set_process(false)
	await tree.process_frame
	return comic


func test_every_picture_named_in_the_file_exists() -> void:
	var timeline: RefCounted = Timeline.load_from()
	for page: Dictionary in timeline.pages:
		for frame: Dictionary in page["frames"]:
			if frame.has("picture"):
				assert_true(ResourceLoader.exists(Comic.PICTURES % frame["picture"]), frame["picture"])


func test_the_page_keeps_its_shape_in_the_middle_of_any_window() -> void:
	var page := Vector2(1600, 900)
	for screen: Vector2 in [Vector2(1280, 960), Vector2(2520, 1080), Vector2(1600, 900)]:
		var rect := Comic.page_rect(screen, page)
		assert_almost(rect.size.x / rect.size.y, page.x / page.y, 0.001)
		assert_true(rect.get_center().is_equal_approx(screen * 0.5), "centered in %s" % screen)
		assert_true(rect.size.x <= screen.x + 0.01 and rect.size.y <= screen.y + 0.01)


func test_the_grey_takes_the_leaf_then_the_beans_before_the_morning() -> void:
	var comic: Control = await _comic()
	while comic.timeline.page < 2 or comic.timeline.shown < 2:
		comic.advance(0.05)
	assert_eq([comic.drained("beans"), comic.drained("leaf")], [0.0, 0.0])
	while comic.timeline.drain < 0.2:
		comic.advance(0.05)
	assert_true(comic.drained("leaf") > 0.0, "the leaf goes first")
	assert_eq(comic.drained("beans"), 0.0)
	while comic.timeline.phase != Timeline.Phase.MORNING:
		comic.advance(0.05)
	assert_eq([comic.drained("beans"), comic.drained("leaf")], [1.0, 1.0])
	comic.queue_free()
	await tree.process_frame


func test_it_grows_the_last_frame_and_leaves() -> void:
	var comic: Control = await _comic()
	var heard := [0, 0]
	comic.morning.connect(func() -> void: heard[0] += 1)
	comic.finished.connect(func() -> void: heard[1] += 1)
	var seconds := 0.0
	while heard[1] == 0 and seconds < 90.0:
		comic.advance(0.05)
		seconds += 0.05
	assert_eq(heard, [1, 1])
	await tree.process_frame
	assert_false(is_instance_valid(comic))
