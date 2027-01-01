extends Control
## The painted valley of the title screen: four layers that drift a little,
## cropped to fill the window and never stretched. A layer whose picture isn't
## there yet shows as a flat stand-in. It also owns Ulun's picture, which the
## title screen draws over the cone.

const LAYERS: Array[String] = ["sky", "hills", "village", "foreground"]
const DIR := "res://assets/illustrations/landing_%s.png"
const ULUN := "res://assets/characters/farmer_back_side.png"
const STAND_IN_SIZE := Vector2i(480, 270)

var config: Resource
var layout: RefCounted
## Layer name -> its TextureRect, back to front.
var layers := {}
## Ulun, not a child of this node.
var ulun: TextureRect
var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for layer in LAYERS:
		var picture := _picture_rect()
		picture.name = layer
		var path := DIR % layer
		picture.texture = load(path) if ResourceLoader.exists(path) else _stand_in(layer)
		add_child(picture)
		layers[layer] = picture
	ulun = _picture_rect()
	ulun.texture = load(ULUN)
	ulun.flip_h = layout.ulun_mirror
	resized.connect(place)
	place()


## Moves the drift on by `delta` seconds.
func step(delta: float) -> void:
	_time += delta
	place()


func place() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	for i in LAYERS.size():
		var picture: TextureRect = layers[LAYERS[i]]
		var shape := picture.texture.get_size()
		var cover: float = maxf(size.x / shape.x, size.y / shape.y) * (1.0 + config.overscan)
		picture.size = shape * cover
		# Along the bottom, so a wide window crops the sky and keeps the rise.
		picture.position = Vector2((size.x - picture.size.x) / 2.0 + drift_of(i), size.y - picture.size.y)
	var tall: float = size.y * layout.ulun_height
	ulun.size = Vector2(tall, tall)
	# He drifts with the rise he stands on.
	ulun.position = Vector2(size.x * layout.ulun_x - tall / 2.0 + drift_of(LAYERS.size() - 1), size.y * layout.ulun_feet - tall)


## How far layer `index` is from the middle now, in pixels: never more than
## its picture has to spare, so no edge shows.
func drift_of(index: int) -> float:
	var picture: TextureRect = layers[LAYERS[index]]
	var reach: float = [config.drift_sky, config.drift_hills, config.drift_village, config.drift_foreground][index]
	reach = minf(reach, maxf(picture.size.x - size.x, 0.0) / 2.0)
	return sin(_time * TAU / config.drift_seconds + index * 0.7) * reach


## The spot on the screen the cone comes from.
func head() -> Vector2:
	var at: Vector2 = layout.ulun_head
	if layout.ulun_mirror:
		at.x = 1.0 - at.x
	return ulun.position + ulun.size * at


static func _picture_rect() -> TextureRect:
	var picture := TextureRect.new()
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	return picture


## Flat shapes in the painting's colors, until the painting is there.
static func _stand_in(layer: String) -> Texture2D:
	var wide := STAND_IN_SIZE.x
	var tall := STAND_IN_SIZE.y
	var image := Image.create_empty(wide, tall, false, Image.FORMAT_RGBA8)
	match layer:
		"sky":
			for y in tall:
				var down := float(y) / (tall * 0.65)
				var color := Color(0.09, 0.15, 0.5).lerp(Color(0.45, 0.38, 0.75), clampf(down * 1.4, 0.0, 1.0))
				color = color.lerp(Color(0.98, 0.66, 0.58), clampf((down - 0.7) / 0.3, 0.0, 1.0))
				image.fill_rect(Rect2i(0, y, wide, 1), color)
		"hills":
			for x in wide:
				var top := int(tall * (0.59 + 0.018 * sin(x * 0.035) + 0.01 * sin(x * 0.011)))
				image.fill_rect(Rect2i(x, top, 1, tall - top), Color(0.22, 0.35, 0.22))
		"village":
			image.fill_rect(Rect2i(0, int(tall * 0.65), wide, tall), Color(0.27, 0.45, 0.17))
			for i in 5:
				var at := Vector2i(int(wide * (0.1 + 0.08 * i)), int(tall * (0.68 + 0.04 * (i % 2))))
				image.fill_rect(Rect2i(at.x, at.y, 26, 12), Color(0.78, 0.62, 0.24))
				image.fill_rect(Rect2i(at.x + 3, at.y + 12, 20, 10), Color(0.7, 0.66, 0.56))
			for i in 7:
				image.fill_rect(Rect2i(int(wide * 0.54), int(tall * (0.74 + 0.018 * i)), int(wide * 0.34), 2), Color(0.38, 0.24, 0.16))
		"foreground":
			for x in wide:
				var top := int(tall * (0.8 + 0.12 * float(x) / wide + 0.008 * sin(x * 0.2)))
				image.fill_rect(Rect2i(x, top, 1, tall - top), Color(0.08, 0.23, 0.07))
	return ImageTexture.create_from_image(image)
