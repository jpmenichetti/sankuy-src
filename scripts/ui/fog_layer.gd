extends TextureRect
## Clouds over the map picture: everywhere except the areas the story has
## lifted. The areas come in as a mask picture (white = clear) stretched over
## the whole map; the shader gives its edges round lobes, which only ever add
## cloud, and drifts two layers of the cloud picture. Without that picture the
## hidden parts are one flat color. Nothing is stored: the mask is rebuilt each
## time the map opens.

const SHADER := preload("res://systems/vision/map_fog.gdshader")
const CLOUDS := "res://assets/textures/map_clouds.png"

## Seconds the clouds have drifted. The menu pauses the game, not the map.
var drifted := 0.0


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
		if outline.size() >= 3:
			_fill(image, outline)
		var half_width: float = patch["line_width"] * width * 0.5
		for line in patch["lines"]:
			for k in line.size() - 1:
				_stroke(image, line[k] * scale, line[k + 1] * scale, half_width)
	return image


## Whitens every pixel whose middle is inside the polygon, row by row.
static func _fill(image: Image, outline: PackedVector2Array) -> void:
	for y in image.get_height():
		var at := y + 0.5
		var crossings: Array[float] = []
		for k in outline.size():
			var a := outline[k]
			var b := outline[(k + 1) % outline.size()]
			if (a.y <= at) != (b.y <= at):
				crossings.append(a.x + (at - a.y) / (b.y - a.y) * (b.x - a.x))
		crossings.sort()
		for k in range(0, crossings.size() - 1, 2):
			var from := clampi(ceili(crossings[k] - 0.5), 0, image.get_width())
			var to := clampi(floori(crossings[k + 1] - 0.5) + 1, 0, image.get_width())
			if to > from:
				image.fill_rect(Rect2i(from, y, to - from, 1), Color.WHITE)


## Whitens every pixel within `half_width` of the segment.
static func _stroke(image: Image, a: Vector2, b: Vector2, half_width: float) -> void:
	var pad := Vector2(half_width, half_width)
	var low := Vector2i((a.min(b) - pad).floor()).max(Vector2i.ZERO)
	var high := Vector2i((a.max(b) + pad).ceil()).min(image.get_size())
	for y in range(low.y, high.y):
		for x in range(low.x, high.x):
			var at := Vector2(x + 0.5, y + 0.5)
			if at.distance_to(Geometry2D.get_closest_point_to_segment(at, a, b)) <= half_width:
				image.set_pixel(x, y, Color.WHITE)


## Builds the mask for these patches and covers the whole layer with cloud.
## `config` is the menu's (config/menu.tres).
func show_fog(patches: Array[Dictionary], aspect: float, config: Resource) -> void:
	var height := maxi(int(round(config.fog_mask_size / aspect)), 1)
	var mask := ImageTexture.create_from_image(build_mask(patches, config.fog_mask_size, height))
	var shader_material := ShaderMaterial.new()
	shader_material.shader = SHADER
	shader_material.set_shader_parameter("mask", mask)
	shader_material.set_shader_parameter("aspect", aspect)
	shader_material.set_shader_parameter("fog_color", config.fog_color)
	shader_material.set_shader_parameter("softness", config.fog_edge_softness)
	shader_material.set_shader_parameter("ragged", config.cloud_ragged)
	shader_material.set_shader_parameter("sizes", Vector2(config.cloud_size, config.cloud_size_second))
	shader_material.set_shader_parameter("speeds", Vector2(config.cloud_speed, config.cloud_speed_second))
	var has_clouds := ResourceLoader.exists(CLOUDS)
	shader_material.set_shader_parameter("has_clouds", has_clouds)
	if has_clouds:
		shader_material.set_shader_parameter("clouds", load(CLOUDS))
	material = shader_material
	# The shader ignores the texture; a one-pixel white image gives the layer its area.
	texture = ImageTexture.create_from_image(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8))
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	drifted += delta
	if material != null:
		material.set_shader_parameter("drifted", drifted)
