extends "res://tests/test_case.gd"
## Background removal and placement on the character canvas.

const Fixtures := preload("res://tests/import_fixtures.gd")
const Background := preload("res://tools/import/background.gd")
const Canvas := preload("res://tools/import/canvas.gd")
const ImportConfig := preload("res://scripts/config/import_config.gd")

var config := ImportConfig.new()


func test_magenta_background_is_removed_without_pink_fringe() -> void:
	var clean := Background.remove(Fixtures.disc_on(Fixtures.MAGENTA), config)
	_assert_corners_clear(clean)
	assert_eq(clean.get_pixel(300, 300).a, 1.0, "figure center stays opaque")
	var tinted := _count_tinted_edge_pixels(clean)
	assert_eq(tinted, 0, "edge pixels with a strong magenta tint")


func test_off_magenta_background_is_removed() -> void:
	var clean := Background.remove(Fixtures.disc_on(Color.html("#F804F6")), config)
	_assert_corners_clear(clean)
	assert_eq(clean.get_pixel(300, 300).a, 1.0, "figure center stays opaque")
	assert_eq(_count_tinted_edge_pixels(clean), 0, "edge pixels with a strong magenta tint")


func test_light_interior_colors_stay_opaque() -> void:
	# Skin and light colors are fairly close to magenta; inside the figure
	# they must not turn see-through.
	var image := Fixtures.disc_on(Fixtures.MAGENTA)
	image.fill_rect(Rect2i(250, 250, 100, 100), Color(0.96, 0.74, 0.55))
	image.fill_rect(Rect2i(250, 360, 100, 20), Color(0.9, 0.45, 0.75))
	var clean := Background.remove(image, config)
	assert_eq(clean.get_pixel(300, 300), Color8(245, 189, 140), "skin patch is unchanged")
	assert_eq(clean.get_pixel(300, 370).a, 1.0, "pink detail stays opaque")


func test_transparent_image_keeps_its_alpha_and_magenta_details() -> void:
	var image := Image.create_empty(200, 200, false, Image.FORMAT_RGBA8)
	image.fill_rect(Rect2i(50, 50, 100, 100), Color(0.3, 0.6, 0.3))
	image.fill_rect(Rect2i(50, 95, 100, 10), Fixtures.MAGENTA)
	var clean := Background.remove(image, config)
	assert_eq(clean.get_pixel(100, 100), Fixtures.MAGENTA, "magenta stripe inside the figure is kept")
	assert_eq(clean.get_pixel(60, 60).a, 1.0, "figure stays opaque")
	assert_eq(clean.get_pixel(10, 10).a, 0.0, "background stays transparent")


func test_character_view_sits_on_the_canvas_bottom() -> void:
	var clean := Background.remove(Fixtures.disc_on(Fixtures.MAGENTA), config)
	var placed := Canvas.character_view(clean, config)
	assert_eq(placed.get_size(), Vector2i(1024, 1024), "character canvas size")
	assert_eq(Fixtures.lowest_opaque_row(placed), 1023, "lowest opaque row is the bottom edge")
	var used := placed.get_used_rect()
	assert_eq(used.position.y, config.character_top_margin, "figure fills the height below the top margin")
	assert_almost(used.position.x + used.size.x / 2.0, 512.0, 1.0, "figure is centered")


func _assert_corners_clear(image: Image) -> void:
	var last := image.get_width() - 1
	for corner in [Vector2i(0, 0), Vector2i(last, 0), Vector2i(0, last), Vector2i(last, last)]:
		assert_eq(image.get_pixelv(corner).a, 0.0, "corner %s is transparent" % corner)


## Visible pixels whose red and blue both clearly exceed green: leftover magenta.
func _count_tinted_edge_pixels(image: Image) -> int:
	var count := 0
	for y in image.get_height():
		for x in image.get_width():
			var c := image.get_pixel(x, y)
			if c.a > 0.1 and minf(c.r, c.b) - c.g > 0.15:
				count += 1
	return count
