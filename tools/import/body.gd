extends RefCounted
## Places pictures of a character who holds something by his body, not by the
## whole drawing: the same height as a picture already imported (the
## reference), with his head (or his feet) where the reference has them. The
## canvas widens as far as it must, the same on both sides so that its middle
## is still the middle of the character; nothing is shrunk to fit.

const ImportConfig := preload("res://scripts/config/import_config.gd")
const Canvas := preload("res://tools/import/canvas.gd")
const Sheet := preload("res://tools/import/sheet.gd")


## `figures` are trimmed; they share one scale, set by the tallest. Returns
## {"frames": Array[Image], "warnings": Array[String]} or {"error": String}.
static func place(figures: Array[Image], reference: Image, by_feet: bool, config: ImportConfig) -> Dictionary:
	var used := reference.get_used_rect()
	if used.size.y == 0:
		return {"error": "the reference picture is empty"}
	var model := reference.get_region(used)
	var band := maxi(1, roundi(used.size.y * config.head_band_fraction))
	var tallest := 0
	for figure in figures:
		tallest = maxi(tallest, figure.get_height())
	var factor := float(used.size.y) / tallest
	# Where the reference's head or feet are, from the middle of its canvas.
	var at := used.position.x + _anchor(model, band, by_feet) - reference.get_width() / 2.0

	var resized: Array[Image] = []
	var lefts: Array[int] = []
	var half := config.character_canvas_size / 2
	var warnings: Array[String] = []
	var head_width := _width_of_top(model, band)
	for i in figures.size():
		var figure := Canvas.scaled(figures[i], factor)
		var left := roundi(at - _anchor(figure, band, by_feet))
		resized.append(figure)
		lefts.append(left)
		half = maxi(half, maxi(-left, left + figure.get_width()))
		var off := absf(_width_of_top(figure, band) - head_width) / head_width
		if off > config.head_width_tolerance:
			warnings.append("frame %d: the top of the figure is %d%% wider or narrower than the reference's head (something above the hair, or a different size)" % [i + 1, roundi(off * 100.0)])

	var frames: Array[Image] = []
	for i in resized.size():
		var canvas := Image.create_empty(half * 2, config.character_canvas_size, false, Image.FORMAT_RGBA8)
		var y := config.character_canvas_size - resized[i].get_height()
		canvas.blend_rect(resized[i], Rect2i(Vector2i.ZERO, resized[i].get_size()), Vector2i(half + lefts[i], y))
		frames.append(canvas)
	return {"frames": frames, "warnings": warnings}


## The middle of the figure's top or bottom band, weighted by alpha.
static func _anchor(figure: Image, band: int, by_feet: bool) -> float:
	if not by_feet:
		return Sheet.head_center_x(figure, band)
	var height := mini(band, figure.get_height())
	var bottom := figure.get_region(Rect2i(0, figure.get_height() - height, figure.get_width(), height))
	return Sheet.head_center_x(bottom, height)


static func _width_of_top(figure: Image, band: int) -> float:
	var used := figure.get_region(Rect2i(0, 0, figure.get_width(), mini(band, figure.get_height()))).get_used_rect()
	return maxf(1.0, used.size.x)
