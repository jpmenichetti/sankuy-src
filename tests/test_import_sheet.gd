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
