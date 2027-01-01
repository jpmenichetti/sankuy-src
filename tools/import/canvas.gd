extends RefCounted
## Trimming, scaling and placing figures on the standard canvases.

const ImportConfig := preload("res://scripts/config/import_config.gd")
const Background := preload("res://tools/import/background.gd")


## Crops the image to its non-transparent pixels. Returns null if it is empty.
static func trim(image: Image) -> Image:
	var used := image.get_used_rect()
	if used.size.x == 0 or used.size.y == 0:
		return null
	return image.get_region(used)


## Resizes by a uniform factor, keeping edge colors clean.
static func scaled(image: Image, factor: float) -> Image:
	var result := image.duplicate() as Image
	var w := maxi(1, roundi(image.get_width() * factor))
	var h := maxi(1, roundi(image.get_height() * factor))
	if w != image.get_width() or h != image.get_height():
		# Spread edge colors into transparent pixels first, so resizing doesn't
		# pull in the (black) color of fully transparent pixels.
		result.fix_alpha_edges()
		result.resize(w, h, Image.INTERPOLATE_LANCZOS)
	return result


## Scale that makes a figure of this height fill the character canvas height
## minus the top margin.
static func character_scale(figure_height: int, config: ImportConfig) -> float:
	var target := config.character_canvas_size - config.character_top_margin
	return float(target) / figure_height


## Puts a trimmed figure on an empty character canvas with its lowest row on
## the bottom edge. The figure's `anchor_in_figure` x lands on canvas x
## `anchor_at` (the canvas center when not given).
static func place_on_character_canvas(figure: Image, anchor_in_figure: float, config: ImportConfig, anchor_at: float = -1.0) -> Image:
	var size := config.character_canvas_size
	var canvas := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	if anchor_at < 0.0:
		anchor_at = size / 2.0
	var x := roundi(anchor_at - anchor_in_figure)
	var y := size - figure.get_height()
	canvas.blend_rect(figure, Rect2i(Vector2i.ZERO, figure.get_size()), Vector2i(x, y))
	return canvas


## Trims a character view, scales it to the canvas height and centers it.
static func character_view(image: Image, config: ImportConfig) -> Image:
	var figure := trim(image)
	if figure == null:
		return null
	var factor := character_scale(figure.get_height(), config)
	var max_factor := float(config.character_canvas_size) / figure.get_width()
	figure = scaled(figure, minf(factor, max_factor))
	return place_on_character_canvas(figure, figure.get_width() / 2.0, config)


## Trims a UI icon and centers it on the UI square with padding.
static func ui_icon(image: Image, config: ImportConfig) -> Image:
	var figure := trim(image)
	if figure == null:
		return null
	var inner := config.ui_size - 2 * config.ui_padding
	figure = scaled(figure, float(inner) / maxi(figure.get_width(), figure.get_height()))
	var canvas := Image.create_empty(config.ui_size, config.ui_size, false, Image.FORMAT_RGBA8)
	var offset := (Vector2i(config.ui_size, config.ui_size) - figure.get_size()) / 2
	canvas.blend_rect(figure, Rect2i(Vector2i.ZERO, figure.get_size()), offset)
	return canvas


## Crops a texture to a centered square and resizes it. No keying or trimming:
## textures fill their whole square.
static func texture(image: Image, config: ImportConfig) -> Image:
	var side := mini(image.get_width(), image.get_height())
	var origin := (image.get_size() - Vector2i(side, side)) / 2
	var square := image.get_region(Rect2i(origin, Vector2i(side, side)))
	square.resize(config.texture_size, config.texture_size, Image.INTERPOLATE_LANCZOS)
	return square


## A layer of a full-screen picture: the whole canvas is kept, so the layers
## line up. The key color becomes see-through, and it is scaled down so its long
## side is at most `layer_max_size`.
static func layer(image: Image, config: ImportConfig) -> Image:
	var picture: Image
	if image.detect_alpha() == Image.ALPHA_NONE and not Background.has_key_border(image, config):
		picture = image.duplicate() as Image
	else:
		picture = Background.remove(image, config)
	return _capped(picture, config.layer_max_size)


## A picture that is shown whole (a map) or as a figure (a portrait). An image
## with no transparency and no key-colored border is kept as it is. Any other
## has its background removed, which also cleans a leftover key color at the edges, and
## is trimmed to its figure. Either way it keeps its aspect ratio, is scaled
## down so its long side is at most `illustration_max_size`, and is never
## scaled up. Returns null for an image that is empty after cleaning.
static func illustration(image: Image, config: ImportConfig) -> Image:
	var picture: Image
	if image.detect_alpha() == Image.ALPHA_NONE and not Background.has_key_border(image, config):
		picture = image.duplicate() as Image
	else:
		picture = trim(Background.remove(image, config))
		if picture == null:
			return null
	return _capped(picture, config.illustration_max_size)


static func _capped(picture: Image, max_size: int) -> Image:
	var longest := maxi(picture.get_width(), picture.get_height())
	if longest > max_size:
		var factor := float(max_size) / longest
		if picture.detect_alpha() == Image.ALPHA_NONE:
			picture.resize(roundi(picture.get_width() * factor), roundi(picture.get_height() * factor), Image.INTERPOLATE_LANCZOS)
		else:
			picture = scaled(picture, factor)
	return picture
