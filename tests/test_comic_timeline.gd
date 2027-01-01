extends "res://tests/test_case.gd"
## The order and timing of the comic, with nothing drawn.

const Timeline := preload("res://scripts/story/comic_timeline.gd")
const STEP := 0.05


func _timeline() -> RefCounted:
	var timeline: RefCounted = Timeline.load_from()
	timeline.start()
	return timeline


## Steps until `done` is true or 120 seconds pass; returns the seconds taken.
func _run(timeline: RefCounted, done: Callable) -> float:
	var seconds := 0.0
	while not done.call() and seconds < 120.0:
		timeline.advance(STEP)
		seconds += STEP
	return seconds


func test_left_alone_the_twelve_frames_come_in_order() -> void:
	var timeline: RefCounted = Timeline.load_from()
	var ids: Array[String] = []
	var mornings := [0]
	timeline.frame_shown.connect(func(frame: Dictionary) -> void: ids.append(frame["id"]))
	timeline.morning_started.connect(func(_frame: Dictionary) -> void: mornings[0] += 1)
	timeline.start()
	var seconds := _run(timeline, timeline.is_over)
	assert_eq(timeline.problems, [] as Array[String])
	assert_eq(ids, ["stones", "hand", "home", "drip", "well", "bucket", "story", "eyes", "beans", "leaf", "ash", "morning"] as Array[String])
	assert_eq(mornings[0], 1)
	assert_true(seconds > 45.0 and seconds < 65.0, "took %s s" % seconds)


func test_a_press_brings_the_next_frame_and_turns_a_full_page() -> void:
	var timeline := _timeline()
	timeline.press()
	timeline.release()
	assert_eq([timeline.page, timeline.shown], [0, 2])
	timeline.press()
	timeline.release()
	timeline.press()
	timeline.release()
	assert_eq(timeline.phase, Timeline.Phase.HOLD)
	timeline.press()
	assert_eq([timeline.page, timeline.shown], [1, 1])


func test_holding_skips_and_letting_go_sooner_does_not() -> void:
	var timeline := _timeline()
	var skips := [0]
	timeline.skipped.connect(func() -> void: skips[0] += 1)
	timeline.press()
	for i in 10:
		timeline.advance(STEP)
	timeline.release()
	for i in 30:
		timeline.advance(STEP)
	assert_eq(skips[0], 0)
	timeline.press()
	for i in 25:
		timeline.advance(STEP)
	assert_eq(skips[0], 1)
	assert_true(timeline.is_over())


func test_pressing_again_and_again_still_runs_the_whole_drain() -> void:
	var timeline := _timeline()
	_run(timeline, func() -> bool: return timeline.page == 2 and timeline.shown == 3)
	timeline.press()
	timeline.release()
	assert_eq(timeline.phase, Timeline.Phase.DRAIN)
	var seconds := 0.0
	while not timeline.is_over() and seconds < 20.0:
		timeline.press()
		timeline.release()
		timeline.advance(STEP)
		seconds += STEP
	assert_eq(timeline.drain, 1.0)
	assert_almost(seconds, 4.0, 0.1)
	assert_eq(timeline.phase, Timeline.Phase.MORNING)


func test_a_broken_file_is_reported_and_ends_at_once() -> void:
	for text: String in ["not json", "{\"pages\": [{\"frames\": [{\"id\": \"x\"}]}]}", "{}"]:
		var path := "user://test_comic.json"
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string(text)
		file.close()
		var timeline: RefCounted = Timeline.load_from(path)
		var skips := [0]
		timeline.skipped.connect(func() -> void: skips[0] += 1)
		timeline.start()
		assert_eq(timeline.problems.size(), 1, text)
		assert_eq(skips[0], 1, text)


func test_the_frames_of_a_page_fit_it_and_do_not_overlap() -> void:
	var timeline: RefCounted = Timeline.load_from()
	var page := Rect2(Vector2.ZERO, Vector2(timeline.data["page"][0], timeline.data["page"][1]))
	for entry: Dictionary in timeline.pages:
		var rects: Array[Rect2] = []
		for frame: Dictionary in entry["frames"]:
			var r: Array = frame["rect"]
			var rect := Rect2(r[0], r[1], r[2], r[3])
			assert_true(page.encloses(rect), "%s leaves the page" % frame["id"])
			for other in rects:
				assert_false(rect.intersects(other), "%s overlaps another" % frame["id"])
			rects.append(rect)
