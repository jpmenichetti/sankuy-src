extends RefCounted
## The two pictures of one person: its own sprite, drawn sharp where the cone
## sees it, and a soft copy (a child of it, so it bobs and turns with it) drawn
## over the dimming for the rest.

const SHARP := preload("res://systems/vision/person_sharp.gdshader")
const SOFT := preload("res://systems/vision/person_soft.gdshader")
## Drawn after the dimming (0) and before fog shapes, arcs and the spirit.
const SOFT_PRIORITY := 5
## The soft copy is made this many times its own blurred height, so its
## outline upscales smoothly.
const UPSCALE := 4

static var _copies := {}

var sprite: SpriteBase3D
var sharp := ShaderMaterial.new()
var soft := ShaderMaterial.new()
var soft_sprite := Sprite3D.new()


func _init(of: SpriteBase3D) -> void:
	sprite = of
	sharp.shader = SHARP
	soft.shader = SOFT
	soft.render_priority = SOFT_PRIORITY
	# A recolored villager keeps its palette in both pictures.
	var recolor := sprite.material_override as ShaderMaterial
	if recolor != null:
		for material in [sharp, soft]:
			material.set_shader_parameter("recolor", true)
			for parameter in ["palette_green", "palette_blue", "tolerance"]:
				material.set_shader_parameter(parameter, recolor.get_shader_parameter(parameter))
	sprite.material_override = sharp
	soft_sprite.name = "Soft"
	soft_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	soft_sprite.shaded = false
	soft_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	soft_sprite.material_override = soft
	sprite.add_child(soft_sprite)


## Follows the sprite's picture of this frame and sets `values` on both.
func update(values: Dictionary, pixels: int) -> void:
	var texture: Texture2D
	if sprite is Sprite3D:
		texture = sprite.texture
	elif sprite is AnimatedSprite3D and sprite.sprite_frames:
		texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if texture == null:
		return
	sharp.set_shader_parameter("texture_albedo", texture)
	sharp.set_shader_parameter("texture_keys", texture)
	var copy := soft_copy(texture, pixels)
	var grow := float(texture.get_height()) / float(copy.get_height())
	soft_sprite.texture = copy
	soft_sprite.pixel_size = sprite.pixel_size * grow
	soft_sprite.offset = sprite.offset / grow
	soft_sprite.flip_h = sprite.flip_h
	soft_sprite.modulate = sprite.modulate
	soft.set_shader_parameter("texture_albedo", copy)
	for key in values:
		sharp.set_shader_parameter(key, values[key])
		soft.set_shader_parameter(key, values[key])


## A picture blurred by shrinking it to `pixels` rows, made once.
static func soft_copy(texture: Texture2D, pixels: int) -> Texture2D:
	var key := [texture, pixels]
	if _copies.has(key):
		return _copies[key]
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	image.fix_alpha_edges()
	var rows := mini(pixels, image.get_height())
	var columns := maxi(roundi(float(image.get_width()) * rows / image.get_height()), 1)
	image.resize(columns, rows, Image.INTERPOLATE_TRILINEAR)
	image.resize(columns * UPSCALE, rows * UPSCALE, Image.INTERPOLATE_CUBIC)
	var copy := ImageTexture.create_from_image(image)
	_copies[key] = copy
	return copy
