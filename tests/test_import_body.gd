extends "res://tests/test_case.gd"
## Placing pictures of Ulun holding the sword by his body.

const Body := preload("res://tools/import/body.gd")
const Canvas := preload("res://tools/import/canvas.gd")
const Sheet := preload("res://tools/import/sheet.gd")
const RequestFile := preload("res://tools/import/request_file.gd")
const ImportConfig := preload("res://scripts/config/import_config.gd")

var config := ImportConfig.new()


## A head (60 wide) on a trunk, `height` tall, with a bar `reach` long pointing
## right from its middle: the sword.
func _figure(height: int, reach: int, lean := 0) -> Image:
	var image := Image.create_empty(100 + reach + lean, height, false, Image.FORMAT_RGBA8)
	image.fill_rect(Rect2i(lean + 20, 0, 60, height / 3), Color.WHITE)
	image.fill_rect(Rect2i(30, height / 3, 40, height - height / 3), Color.WHITE)
	if reach > 0:
		image.fill_rect(Rect2i(70, height / 2, reach + 30, 10), Color.RED)
	return Canvas.trim(image)


func _reference() -> Image:
	return Canvas.character_view(_figure(400, 0), config)


func test_a_sword_neither_moves_nor_shrinks_him() -> void:
	var model := _reference()
	var placed := Body.place([_figure(400, 120)], model, false, config)
	var frame: Image = placed.frames[0]
	assert_eq(frame.get_used_rect().size.y, model.get_used_rect().size.y, "his height")
	var band := roundi(model.get_used_rect().size.y * config.head_band_fraction)
	var head := Sheet.head_center_x(frame.get_region(frame.get_used_rect()), band) + frame.get_used_rect().position.x
	var model_head := Sheet.head_center_x(model.get_region(model.get_used_rect()), band) + model.get_used_rect().position.x
	assert_almost(head - frame.get_width() / 2.0, model_head - model.get_width() / 2.0, 1.5, "his head, from the middle")
	assert_eq(placed.warnings.size(), 0, "same head")


func test_a_long_reach_widens_the_canvas() -> void:
	var placed := Body.place([_figure(400, 500)], _reference(), false, config)
	var frame: Image = placed.frames[0]
	assert_true(frame.get_width() > config.character_canvas_size, "wider: %d" % frame.get_width())
	assert_eq(frame.get_height(), config.character_canvas_size, "as tall as before")
	assert_true(frame.get_used_rect().end.x <= frame.get_width(), "the tip is inside")


func test_a_lean_keeps_the_feet_where_they_were() -> void:
	var placed := Body.place([_figure(400, 100), _figure(400, 100, 40)], _reference(), true, config)
	var middles: Array[float] = []
	for frame: Image in placed.frames:
		var bottom := frame.get_region(Rect2i(0, frame.get_height() - 40, frame.get_width(), 40)).get_used_rect()
		middles.append(bottom.get_center().x - frame.get_width() / 2.0)
	assert_almost(middles[0], middles[1], 2.0, "feet in place")
	assert_eq(placed.frames[0].get_width(), placed.frames[1].get_width(), "one canvas for the sheet")


func test_something_above_his_hair_is_reported() -> void:
	var odd := _figure(400, 0)
	odd.fill_rect(Rect2i(0, 0, odd.get_width(), 8), Color.RED)
	odd.crop(odd.get_width() + 200, odd.get_height())
	odd.fill_rect(Rect2i(0, 0, odd.get_width(), 8), Color.RED)
	assert_eq(Body.place([odd], _reference(), false, config).warnings.size(), 1)


func test_the_request_lines_are_read() -> void:
	var request := RequestFile.parse("Status: requested\nKind: character\nFiles to save in assets/incoming/:\n  - a.png\nImport:\n  - a.png: frames=4, body=farmer_side, feet\n")
	assert_eq(request.fixes["a.png"].body, "farmer_side")
	assert_true(request.fixes["a.png"].feet)
	assert_eq(request.fixes["a.png"].frames, 4)
