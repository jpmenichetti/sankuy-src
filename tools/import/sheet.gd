extends RefCounted
## Cuts a sprite sheet into frames and aligns them so they don't jitter when
## played: every frame gets the same scale (set by the tallest frame), its
## feet on the canvas bottom, and its head on the canvas center line.

const ImportConfig := preload("res://scripts/config/import_config.gd")
const Canvas := preload("res://tools/import/canvas.gd")


## Returns {"frames": Array[Image]} on success or {"error": String}.
## The sheet is split into `frame_count` equal-width columns; cells don't
## need to be square.
static func split_and_align(sheet: Image, frame_count: int, config: ImportConfig) -> Dictionary:
	if frame_count < 1:
		return {"error": "frame count must be at least 1"}
	var column_width := sheet.get_width() / frame_count
	if column_width < 2:
		return {"error": "sheet is too narrow for %d frames" % frame_count}

	var figures: Array[Image] = []
	for i in frame_count:
		var cell := sheet.get_region(Rect2i(i * column_width, 0, column_width, sheet.get_height()))
		if _touches_side_edge(cell):
			return {"error": "frame %d touches the edge of its column, so the figure crosses into the next frame; fix the sheet or the frame count" % (i + 1)}
		var figure := Canvas.trim(cell)
		if figure == null:
			return {"error": "frame %d is empty" % (i + 1)}
		figures.append(figure)

	var tallest := 0
	for figure in figures:
		tallest = maxi(tallest, figure.get_height())
	var factor := Canvas.character_scale(tallest, config)
	var band_height := maxi(1, roundi(tallest * factor * config.head_band_fraction))

	var frames: Array[Image] = []
	for figure in figures:
		var resized := Canvas.scaled(figure, factor)
		var head_x := head_center_x(resized, band_height)
		frames.append(Canvas.place_on_character_canvas(resized, head_x, config))
	return {"frames": frames}


## Horizontal center of the opaque pixels in the top `band_height` rows of a
## trimmed figure (its head), weighted by alpha.
static func head_center_x(figure: Image, band_height: int) -> float:
	var total := 0.0
	var weighted := 0.0
	for y in mini(band_height, figure.get_height()):
		for x in figure.get_width():
			var a := figure.get_pixel(x, y).a
			total += a
			weighted += a * x
	return weighted / total if total > 0.0 else figure.get_width() / 2.0


static func _touches_side_edge(cell: Image) -> bool:
	var right := cell.get_width() - 1
	for y in cell.get_height():
		if cell.get_pixel(0, y).a > 0.0 or cell.get_pixel(right, y).a > 0.0:
			return true
	return false
