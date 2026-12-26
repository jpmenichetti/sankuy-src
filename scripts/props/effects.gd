extends RefCounted
## Short-lived effects: soft dust, small stone chips, thin ash flakes and the
## smudge ash leaves behind. Each one frees itself when it is over.

const GROUP := "effects"
# Soft edges are dithered, never blended: the dimming layer is painted from the
# solid picture, so anything blended would vanish under it.

static var _soft: Texture2D


## A soft cloud of dust at `at` (in `parent`'s space), after `delay` seconds.
static func dust(parent: Node, at: Vector3, delay: float, level: Resource) -> CPUParticles3D:
	var particles := _particles("Dust", at, level.dust_seconds, 12)
	particles.explosiveness = 0.85
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 0.28
	particles.direction = Vector3.UP
	particles.spread = 85.0
	particles.initial_velocity_min = 0.4
	particles.initial_velocity_max = 1.3
	particles.gravity = Vector3(0, -0.3, 0)
	particles.damping_min = 0.6
	particles.damping_max = 1.2
	particles.scale_amount_min = 0.7
	particles.scale_amount_max = 1.3
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * level.dust_size
	var material := _particle_material()
	material.albedo_texture = _soft_dot()
	quad.material = material
	particles.mesh = quad
	particles.color = level.dust_color
	particles.color_ramp = _fading()
	_start(parent, particles, delay)
	return particles


## Small angular chips of `color` that hop out and fall.
static func chips(parent: Node, at: Vector3, delay: float, level: Resource, color: Color) -> CPUParticles3D:
	var particles := _particles("Chips", at, level.dust_seconds * 0.8, 10)
	particles.explosiveness = 0.95
	particles.direction = Vector3.UP
	particles.spread = 65.0
	particles.initial_velocity_min = 1.0
	particles.initial_velocity_max = 2.4
	particles.gravity = Vector3(0, -7.0, 0)
	particles.angle_min = -180.0
	particles.angle_max = 180.0
	particles.scale_amount_min = 0.5
	particles.scale_amount_max = 1.4
	var material := _particle_material()
	particles.mesh = _shard([Vector2(-0.5, -0.3), Vector2(0.15, -0.5), Vector2(0.5, 0.1), Vector2(-0.1, 0.45)], level.chip_size, material)
	particles.color = color
	_start(parent, particles, delay)
	return particles


## A grey plant of `size` standing at `at` breaking up: thin flakes come off it
## from the top down over `level.crumble_seconds`, then drift, turn and fade.
static func flakes(parent: Node, at: Vector3, size: float, level: Resource) -> CPUParticles3D:
	var particles := _particles("Flakes", at + Vector3(0, size * 0.85, 0), level.flake_seconds, level.flake_count)
	particles.explosiveness = 0.35
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	particles.emission_box_extents = Vector3(size * 0.3, size * 0.12, size * 0.2)
	particles.direction = Vector3(1, 0.3, 0)
	particles.spread = 180.0
	particles.initial_velocity_min = 0.15
	particles.initial_velocity_max = 0.55
	particles.gravity = Vector3(0.2, -0.25, 0.1)
	particles.angle_min = -180.0
	particles.angle_max = 180.0
	particles.angular_velocity_min = -160.0
	particles.angular_velocity_max = 160.0
	particles.scale_amount_min = 0.5
	particles.scale_amount_max = 1.3
	var material := _particle_material()
	particles.mesh = _shard([Vector2(-0.5, -0.1), Vector2(-0.1, -0.35), Vector2(0.45, -0.15), Vector2(0.3, 0.2), Vector2(-0.2, 0.3)], level.flake_size, material)
	particles.color = level.crop_grey_color.lightened(0.35)
	particles.color_ramp = _fading()
	_start(parent, particles, 0.0)
	var tween := particles.create_tween()
	tween.tween_property(particles, "position:y", at.y + size * 0.15, level.crumble_seconds)
	return particles


## The flat mark of ash left on the soil. It stays.
static func smudge(at: Vector3, level: Resource) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * level.smudge_size
	var material := StandardMaterial3D.new()
	material.albedo_texture = _soft_dot()
	material.albedo_color = level.smudge_color
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_HASH
	material.roughness = 1.0
	plane.material = material
	var node := MeshInstance3D.new()
	node.name = "Smudge"
	node.mesh = plane
	node.position = Vector3(at.x, 0.012, at.z)
	# Turned and squashed by where it lies, so no two look alike.
	node.rotation.y = fposmod(at.x * 7.3 + at.z * 3.1, TAU)
	node.scale = Vector3(1.0, 1.0, 0.7)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


static func _particles(node_name: String, at: Vector3, seconds: float, amount: int) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.name = node_name
	particles.position = at
	particles.emitting = false
	particles.one_shot = true
	particles.local_coords = false
	particles.amount = maxi(amount, 1)
	particles.lifetime = seconds
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	particles.add_to_group(GROUP)
	return particles


## Adds `particles` and, after `delay`, sets them off; they free themselves when
## over. The waiting belongs to the node, so it ends with the map.
static func _start(parent: Node, particles: CPUParticles3D, delay: float) -> void:
	parent.add_child(particles, true)
	var tween := particles.create_tween()
	tween.tween_interval(maxf(delay, 0.001))
	tween.tween_callback(func() -> void: particles.emitting = true)
	tween.tween_interval(particles.lifetime * 2.0 + 0.3)
	tween.tween_callback(particles.queue_free)


static func _particle_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.billboard_keep_scale = true
	material.particles_anim_h_frames = 1
	material.particles_anim_v_frames = 1
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_HASH
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.roughness = 1.0
	return material


## A flat irregular piece with the corners `outline`, `size` tiles across.
static func _shard(outline: Array, size: float, material: Material) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(1, outline.size() - 1):
		for corner: Vector2 in [outline[0], outline[i], outline[i + 1]]:
			tool.set_normal(Vector3.BACK)
			tool.set_color(Color.WHITE)
			tool.add_vertex(Vector3(corner.x, corner.y, 0.0) * size)
	var mesh := tool.commit()
	mesh.surface_set_material(0, material)
	return mesh


static func _fading() -> Gradient:
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	ramp.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.8), Color(1, 1, 1, 0)])
	return ramp


## A round spot, solid in the middle and clear at the rim.
static func _soft_dot() -> Texture2D:
	if _soft == null:
		var picture := GradientTexture2D.new()
		picture.width = 64
		picture.height = 64
		picture.fill = GradientTexture2D.FILL_RADIAL
		picture.fill_from = Vector2(0.5, 0.5)
		picture.fill_to = Vector2(0.5, 0.0)
		var ramp := Gradient.new()
		ramp.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		ramp.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.7), Color(1, 1, 1, 0)])
		picture.gradient = ramp
		_soft = picture
	return _soft
