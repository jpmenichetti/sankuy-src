extends RefCounted
## A character drawn as an upright picture, as the dimming sees it. Nodes that
## should be lit in part join GROUP and answer card() with
##   {"feet": Vector3, "half_width": float, "height": float}
## (plus "lit": true to be always lit, "drawn": false while not on screen, or
## "sprite": the node drawn, so its light follows it between physics ticks),
## or {} when they have no picture.

const GROUP := "light_cards"
## A picture tilted to face the camera (Ulun asleep), which the upright test of
## a card would miss. Nodes join this group and answer billboard_card() with
## {"center": Vector3, "half": Vector2, "picture": Texture2D}, or {} while it is
## not drawn. It is
## always lit, and there is room for one.
const BILLBOARD_GROUP := "lit_billboards"

static var _used := {}


## The card of a picture standing with the bottom of its canvas on the sprite's
## origin, sized to the drawn figure.
static func from_sprite(sprite: SpriteBase3D) -> Dictionary:
	var texture: Texture2D
	if sprite is Sprite3D:
		texture = sprite.texture
	elif sprite is AnimatedSprite3D and sprite.sprite_frames:
		texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if texture == null:
		return {}
	var used := used_rect(texture)
	var width := float(texture.get_width())
	var half := maxf(absf(used.position.x - width / 2.0), absf(used.end.x - width / 2.0))
	var scale := sprite.global_basis.get_scale()
	return {
		"feet": sprite.global_position,
		"sprite": sprite,
		"half_width": half * sprite.pixel_size * scale.x,
		"height": (texture.get_height() - used.position.y) * sprite.pixel_size * scale.y,
	}


## The camera's forward direction (the game's usual one when there is no camera,
## as in tests).
static func view_direction(viewport: Viewport) -> Vector3:
	var camera := viewport.get_camera_3d() if viewport else null
	if camera == null:
		return Vector3(-1, -1, -1).normalized()
	return -camera.global_basis.z


## The screen's right, on the ground.
static func screen_right(viewport: Viewport) -> Vector2:
	var camera := viewport.get_camera_3d() if viewport else null
	if camera == null:
		return Vector2(1, -1).normalized()
	return Vector2(camera.global_basis.x.x, camera.global_basis.x.z).normalized()


## The part of a picture that is drawn on, in pixels, measured once.
static func used_rect(texture: Texture2D) -> Rect2:
	if not _used.has(texture):
		var image := texture.get_image()
		if image.is_compressed():
			image.decompress()
		_used[texture] = Rect2(image.get_used_rect())
	return _used[texture]
