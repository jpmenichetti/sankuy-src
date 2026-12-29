extends RefCounted
## One rule for every flat picture in a dark room: a picture takes no light by
## itself, so it is told how bright to be. Almost black far from the light Ulun
## carries, clear when the cone touches it, with a short fade. Outside dark
## rooms it is left as drawn. The numbers are in config/vision.tres.
##
## A picture joins the group and has `ground_position()`, `show_light(amount)`
## and `brightness()`; `light_points()` when its middle is not what is looked at.

const GROUP := "dark_pictures"
## Set on a picture once it has had its first value, which it takes at once.
const LIT := "dark_lit"


static func light(game: Node, delta: float) -> void:
	var config: Resource = ConfigStore.vision
	var lamp: OmniLight3D = game.carried_light
	var camera := game.get_viewport().get_camera_3d()
	var right := Vector2(camera.global_basis.x.x, camera.global_basis.x.z).normalized() if camera else Vector2.RIGHT
	for picture in game.get_tree().get_nodes_in_group(GROUP):
		if not game.is_ancestor_of(picture):
			continue
		var amount := 1.0
		if lamp.visible:
			var away: float = picture.ground_position().distance_to(game.ulun.ground_position())
			amount = lerpf(config.dark_picture_dim, 1.0, 1.0 - smoothstep(0.0, lamp.omni_range, away))
			if _is_seen(game, picture, right):
				amount = maxf(amount, config.dark_picture_seen)
			if picture.has_meta(LIT):
				amount = move_toward(picture.brightness(), amount, delta / config.dark_picture_light_seconds)
			picture.set_meta(LIT, true)
		picture.show_light(amount)


## The cone touches its middle, a side of it, or the edge that faces Ulun (its
## own body may hide the rest).
static func _is_seen(game: Node, picture: Node, right: Vector2) -> bool:
	var half: float = ConfigStore.vision.dark_picture_half_width_tiles
	var points: Array = picture.light_points() if picture.has_method("light_points") else [picture.ground_position()]
	return points.any(func(point: Vector2) -> bool:
		var near: Vector2 = point.move_toward(game.ulun.ground_position(), half)
		return [point, point - right * half, point + right * half, near].any(game.vision.visibility.is_point_visible))
