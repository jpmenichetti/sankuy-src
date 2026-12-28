extends "res://tests/test_case.gd"
## Cutting a sprite sheet into aligned frames.

const Fixtures := preload("res://tests/import_fixtures.gd")
const Sheet := preload("res://tools/import/sheet.gd")
const ImportConfig := preload("res://scripts/config/import_config.gd")

var config := ImportConfig.new()

# A 3:1 sheet (1200 x 400): four 300-wide columns, so the cells aren't square.
# Figures differ in height and in where their head sits within the column.
const HEIGHTS := [300, 285, 310, 296]
const HEAD_XS := [120, 170, 150, 135]


func _sheet() -> Image:
	return Fixtures.sheet(HEIGHTS, HEAD_XS, 300, 400, 380)


func test_frames_share_baseline_and_head_center() -> void:
	var result := Sheet.split_and_align(_sheet(), 4, config)
	assert_false(result.has("error"), "split succeeds: %s" % result.get("error", ""))
	if result.has("error"):
		return
	assert_eq(result.frames.size(), 4, "frame count")
	for i in result.frames.size():
		var frame: Image = result.frames[i]
		assert_eq(frame.get_size(), Vector2i(1024, 1024), "frame %d canvas" % i)
		assert_eq(Fixtures.lowest_opaque_row(frame), 1023, "frame %d feet on the bottom edge" % i)
		assert_almost(Fixtures.top_center_x(frame, 10), 512.0, 1.0, "frame %d head centered" % i)


func test_tallest_frame_sets_the_scale() -> void:
	var result := Sheet.split_and_align(_sheet(), 4, config)
	if result.has("error"):
		fail(result.error)
		return
	var tallest: Image = result.frames[2]
	var shorter: Image = result.frames[1]
	var ratio := float(shorter.get_used_rect().size.y) / tallest.get_used_rect().size.y
	assert_almost(ratio, 285.0 / 310.0, 0.01, "height ratio kept after scaling")
	assert_eq(tallest.get_used_rect().position.y, config.character_top_margin, "tallest frame fills the canvas")


func test_figure_crossing_a_column_is_an_error() -> void:
	# The last figure runs past its column's right edge (cut off by the sheet).
	var sheet := Fixtures.sheet(HEIGHTS, [120, 170, 150, 290], 300, 400, 380)
	var result := Sheet.split_and_align(sheet, 4, config)
	assert_true(result.has("error"), "crossing figure is reported")
	assert_true(str(result.get("error", "")).contains("frame 4"), "error names the frame")


func test_frame_count_is_respected() -> void:
	var sheet := Fixtures.sheet([300, 290, 305], [150, 150, 150], 300, 400, 380)
	var result := Sheet.split_and_align(sheet, 3, config)
	assert_eq(result.get("frames", []).size(), 3, "three frames")


func test_figures_packed_unevenly_are_cut_at_the_gaps_between_them() -> void:
	# A 600-wide sheet, so equal columns are 150 wide; the third figure spans
	# 330..470 and crosses the 450 line, but empty gaps separate all four.
	var sheet := _boxes(600, [[10, 120], [140, 300], [330, 470], [490, 590]])
	var result := Sheet.split_and_align(sheet, 4, config)
	assert_false(result.has("error"), "cut at the gaps: %s" % result.get("error", ""))
	assert_eq(result.get("frames", []).size(), 4, "four frames")


func test_figures_that_touch_each_other_are_still_an_error() -> void:
	# Only three separate figures where four are expected.
	var sheet := _boxes(600, [[10, 200], [200, 300], [330, 470], [490, 590]])
	var result := Sheet.split_and_align(sheet, 4, config)
	assert_true(result.has("error"), "reported")
	assert_true(str(result.get("error", "")).contains("3 separate figures"), "says how many it found: %s" % result.get("error", ""))


func test_a_stray_speck_between_the_figures_is_not_a_figure() -> void:
	var sheet := _boxes(600, [[10, 120], [140, 300], [330, 470], [490, 590]])
	sheet.fill_rect(Rect2i(596, 100, 2, 2), Color(0.4, 0.3, 0.2, 1.0))
	var result := Sheet.split_and_align(sheet, 4, config)
	assert_false(result.has("error"), "cut at the gaps: %s" % result.get("error", ""))
	assert_eq(result.get("frames", []).size(), 4, "four frames")


## A sheet with one figure per [left, right) span, all standing on one baseline.
func _boxes(width: int, spans: Array) -> Image:
	var image := Image.create_empty(width, 200, false, Image.FORMAT_RGBA8)
	for span in spans:
		image.fill_rect(Rect2i(span[0], 40, span[1] - span[0], 150), Color(0.4, 0.3, 0.2, 1.0))
	return image


func test_a_wide_figure_with_its_head_at_one_end_is_never_cut_off() -> void:
	# Four deer-like frames: a long low body with the head at the right end,
	# each 360 wide and 150 tall in a 400-wide column.
	var sheet := Image.create_empty(1600, 200, false, Image.FORMAT_RGBA8)
	for i in 4:
		var left := i * 400
		sheet.fill_rect(Rect2i(left + 20, 100, 360, 90), Color(0.5, 0.5, 0.5, 1.0)) # body and legs
		sheet.fill_rect(Rect2i(left + 300, 40, 80, 60), Color(0.5, 0.5, 0.5, 1.0)) # head
	var result := Sheet.split_and_align(sheet, 4, config)
	assert_false(result.has("error"), "splits: %s" % result.get("error", ""))
	if result.has("error"):
		return
	var head_xs: Array[float] = []
	for i in result.frames.size():
		var frame: Image = result.frames[i]
		var used := frame.get_used_rect()
		assert_true(used.position.x > 0 and used.end.x < frame.get_width(), "frame %d is not cut at the canvas edge" % i)
		assert_almost(float(used.size.x) / used.size.y, 360.0 / 150.0, 0.02, "frame %d keeps its shape" % i)
		assert_eq(Fixtures.lowest_opaque_row(frame), frame.get_height() - 1, "frame %d stands on the bottom edge" % i)
		head_xs.append(Fixtures.top_center_x(frame, 10))
	for x in head_xs:
		assert_almost(x, head_xs[0], 1.0, "every frame's head is at the same spot")
