extends RefCounted
## Cuts a sprite sheet into frames and aligns them so they don't jitter when
## played: every frame gets the same scale (set by the tallest frame), its
## feet on the canvas bottom, and its head on the canvas center line.

const ImportConfig := preload("res://scripts/config/import_config.gd")
const Canvas := preload("res://tools/import/canvas.gd")

## A piece between two gaps with this little of the biggest figure's pixels is
## a stray speck, not a figure.
const SPECK_SHARE := 0.01


## Returns {"figures": Array[Image]} (each frame trimmed) or {"error": String}.
## The sheet is split into `frame_count` equal-width columns; cells don't
## need to be square. When a figure crosses its column but empty gaps still
## separate every figure (image tools often pack frames unevenly), the sheet
## is cut at those gaps instead.
static func split(sheet: Image, frame_count: int) -> Dictionary:
	if frame_count < 1:
		return {"error": "frame count must be at least 1"}
	var column_width := sheet.get_width() / frame_count
	if column_width < 2:
		return {"error": "sheet is too narrow for %d frames" % frame_count}

	var cut := _cut_in_columns(sheet, frame_count, column_width)
	if cut.has("error") and cut.get("crossing", false):
		var by_gaps := _cut_at_gaps(sheet, frame_count)
		if not by_gaps.has("error") or by_gaps.get("found", 0) > 0:
			cut = by_gaps
	if cut.has("error"):
		return {"error": cut.error}
	return {"figures": cut.figures}


## Returns {"frames": Array[Image]} on success or {"error": String}.
static func split_and_align(sheet: Image, frame_count: int, config: ImportConfig) -> Dictionary:
	var cut := split(sheet, frame_count)
	if cut.has("error"):
		return cut
	var figures: Array[Image] = cut.figures

	var tallest := 0
	for figure in figures:
		tallest = maxi(tallest, figure.get_height())
	var factor := Canvas.character_scale(tallest, config)
	var band_height := maxi(1, roundi(tallest * factor * config.head_band_fraction))

	# Every frame puts its head at the same canvas x, so the walk doesn't
	# jitter. A wide figure (an animal with its head at one end) shrinks until
	# every frame fits between the side margins; then the head stays centered
	# when that fits, or all frames shift together.
	var size := config.character_canvas_size
	var room := size - 2 * config.character_side_margin
	var placed := _scale_and_measure(figures, factor, band_height)
	if placed.left + placed.right > room:
		var fit: float = room / (placed.left + placed.right)
		placed = _scale_and_measure(figures, factor * fit, maxi(1, roundi(band_height * fit)))
	var head_at := clampf(size / 2.0, config.character_side_margin + placed.left, size - config.character_side_margin - placed.right)

	var frames: Array[Image] = []
	for i in figures.size():
		frames.append(Canvas.place_on_character_canvas(placed.resized[i], placed.heads[i], config, head_at))
	return {"frames": frames}


## Scales every figure and measures where its head is and how far the
## figures reach left and right of their heads.
static func _scale_and_measure(figures: Array[Image], factor: float, band_height: int) -> Dictionary:
	var resized: Array[Image] = []
	var heads: Array[float] = []
	var left := 0.0
	var right := 0.0
	for figure in figures:
		var scaled_figure := Canvas.scaled(figure, factor)
		var head := head_center_x(scaled_figure, band_height)
		resized.append(scaled_figure)
		heads.append(head)
		left = maxf(left, head)
		right = maxf(right, scaled_figure.get_width() - head)
	return {"resized": resized, "heads": heads, "left": left, "right": right}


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


## Equal columns. {"figures"} or {"error", "crossing": bool}.
static func _cut_in_columns(sheet: Image, frame_count: int, column_width: int) -> Dictionary:
	var figures: Array[Image] = []
	for i in frame_count:
		var cell := sheet.get_region(Rect2i(i * column_width, 0, column_width, sheet.get_height()))
		if _touches_side_edge(cell):
			return {"crossing": true, "error": "frame %d touches the edge of its column, so the figure crosses into the next frame; fix the sheet or the frame count" % (i + 1)}
		var figure := Canvas.trim(cell)
		if figure == null:
			return {"error": "frame %d is empty" % (i + 1)}
		figures.append(figure)
	return {"figures": figures}


## Cuts at fully empty columns between figures. {"figures"} or {"error",
## "found": number of separate figures seen}.
static func _cut_at_gaps(sheet: Image, frame_count: int) -> Dictionary:
	var spans: Array[Vector2i] = [] # [first column, last column + 1]
	var start := -1
	for x in sheet.get_width() + 1:
		var filled := x < sheet.get_width() and _column_has_figure(sheet, x)
		if filled and start < 0:
			start = x
		elif not filled and start >= 0:
			spans.append(Vector2i(start, x))
			start = -1
	spans = _without_specks(sheet, spans)
	if spans.size() != frame_count:
		return {"found": spans.size(), "error": "found %d separate figures where %d frames were expected; space the figures apart in the sheet or fix the frame count" % [spans.size(), frame_count]}
	if spans[0].x == 0 or spans[-1].y == sheet.get_width():
		var which := 1 if spans[0].x == 0 else frame_count
		return {"found": spans.size(), "error": "frame %d touches the edge of the sheet, so the figure may be cut off; fix the sheet" % which}
	var figures: Array[Image] = []
	for span in spans:
		figures.append(Canvas.trim(sheet.get_region(Rect2i(span.x, 0, span.y - span.x, sheet.get_height()))))
	return {"figures": figures}


static func _without_specks(sheet: Image, spans: Array[Vector2i]) -> Array[Vector2i]:
	var sizes: Array[int] = []
	var biggest := 0
	for span in spans:
		var count := 0
		for x in range(span.x, span.y):
			for y in sheet.get_height():
				if sheet.get_pixel(x, y).a > 0.0:
					count += 1
		sizes.append(count)
		biggest = maxi(biggest, count)
	var kept: Array[Vector2i] = []
	for i in spans.size():
		if sizes[i] >= biggest * SPECK_SHARE:
			kept.append(spans[i])
	return kept


static func _column_has_figure(sheet: Image, x: int) -> bool:
	for y in sheet.get_height():
		if sheet.get_pixel(x, y).a > 0.0:
			return true
	return false


static func _touches_side_edge(cell: Image) -> bool:
	var right := cell.get_width() - 1
	for y in cell.get_height():
		if cell.get_pixel(0, y).a > 0.0 or cell.get_pixel(right, y).a > 0.0:
			return true
	return false
