extends RefCounted
## Roofs and tree crowns that fade when they are between the camera and Ulun.
## A fadeable is a Node3D in the group `fadeable` with the meta `fade_bounds`
## (its box in world space). Fading only changes how see-through the pictures
## are: it never touches collision or sight.

const GROUP := "fadeable"


## True when the ray from `origin` along `direction` passes through `box`.
static func in_the_way(origin: Vector3, direction: Vector3, box: AABB) -> bool:
	return box.intersects_ray(origin, direction) != null


## Marks `node` as fadeable, with its box in world space.
static func register(node: Node3D, box: AABB) -> void:
	node.add_to_group(GROUP)
	node.set_meta("fade_bounds", box)
	node.set_meta("fade_now", 0.0)


## Moves every fadeable toward see-through (when it blocks the line from
## `origin` toward the camera) or solid again, by `delta` seconds of fading.
static func update(nodes: Array, origin: Vector3, toward_camera: Vector3, delta: float, config: Resource) -> void:
	for node in nodes:
		if not (node is Node3D and node.has_meta("fade_bounds")):
			continue
		var blocking := in_the_way(origin, toward_camera, node.get_meta("fade_bounds"))
		var target: float = config.fade_transparency if blocking else 0.0
		var now: float = node.get_meta("fade_now", 0.0)
		var next := move_toward(now, target, delta * config.fade_transparency / maxf(config.fade_seconds, 0.01))
		if is_equal_approx(next, now):
			continue
		node.set_meta("fade_now", next)
		if node.has_meta("fade_material"):
			# A crown with its own shader fades by dithering.
			(node.get_meta("fade_material") as ShaderMaterial).set_shader_parameter("fade", next)
			continue
		var items: Array = node.find_children("*", "GeometryInstance3D", true, false)
		if node is GeometryInstance3D:
			items.append(node)
		for item in items:
			item.transparency = next
