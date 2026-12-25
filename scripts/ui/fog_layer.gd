extends TextureRect
## Fog over the map picture: a flat grey tint everywhere except the areas the
## story has lifted. The areas come in as a small mask picture (white = clear)
## stretched over the whole map, so the edge is soft. Nothing is stored: the
## mask is rebuilt each time the map opens.

const SHADER := preload("res://systems/vision/map_fog.gdshader")


## A grey-scale picture `width` x `height`: white inside every patch's outline
## and along its lines, black elsewhere. Points in the patches are fractions
## of the picture (0 to 1); a line's width is a fraction of the picture's width.
static func build_mask(patches: Array[Dictionary], width: int, height: int) -> Image:
	var image := Image.create(width, height, false, Image.FORMAT_L8)
	image.fill(Color.BLACK)
	var scale := Vector2(width, height)
	for patch in patches:
		var outline := PackedVector2Array()
		for point in patch["outline"]:
			outline.append(point * scale)
		var lines: Array[PackedVector2Array] = []
		for line in patch["lines"]:
			var scaled := PackedVector2Array()
			for point in line:
				scaled.append(point * scale)
			lines.append(scaled)
		var half_width: float = patch["line_width"] * width * 0.5
		var box := _bounds(outline, lines, half_width, width, height)
		for y in range(box.position.y, box.end.y):
			for x in range(box.position.x, box.end.x):
				var at := Vector2(x + 0.5, y + 0.5)
				if _covers(at, outline, lines, half_width):
					image.set_pixel(x, y, Color.WHITE)
	return image


static func _covers(at: Vector2, outline: PackedVector2Array, lines: Array[PackedVector2Array], half_width: float) -> bool:
	if outline.size() >= 3 and Geometry2D.is_point_in_polygon(at, outline):
		return true
	for line in lines:
		for i in line.size() - 1:
			if at.distance_to(Geometry2D.get_closest_point_to_segment(at, line[i], line[i + 1])) <= half_width:
				return true
	return false


static func _bounds(outline: PackedVector2Array, lines: Array[PackedVector2Array], pad: float, width: int, height: int) -> Rect2i:
	var low := Vector2(width, height)
	var high := Vector2.ZERO
	var all := outline.duplicate()
	for line in lines:
		all.append_array(line)
	for point in all:
		low = low.min(point - Vector2(pad, pad))
		high = high.max(point + Vector2(pad, pad))
	var left := clampi(floori(low.x), 0, width)
	var top := clampi(floori(low.y), 0, height)
	var right := clampi(ceili(high.x) + 1, 0, width)
	var bottom := clampi(ceili(high.y) + 1, 0, height)
	return Rect2i(left, top, maxi(right - left, 0), maxi(bottom - top, 0))


## Builds the mask for these patches and covers the whole layer with the fog.
func show_fog(patches: Array[Dictionary], mask_width: int, aspect: float, fog_color: Color, softness: float) -> void:
	var height := maxi(int(round(mask_width / aspect)), 1)
	var mask := ImageTexture.create_from_image(build_mask(patches, mask_width, height))
	var shader_material := ShaderMaterial.new()
	shader_material.shader = SHADER
	shader_material.set_shader_parameter("mask", mask)
	shader_material.set_shader_parameter("fog_color", fog_color)
	shader_material.set_shader_parameter("softness", softness)
	material = shader_material
	# The shader ignores the texture; a one-pixel white image gives the layer its area.
	texture = ImageTexture.create_from_image(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8))
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
