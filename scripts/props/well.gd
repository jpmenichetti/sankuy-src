extends RefCounted
## The village well: a round stone ring with grey stains at the waterline, two
## posts holding a small thatched roof, a rope and a bucket. Only the ring is
## solid (the builder's cylinder collider); the roof fades like any roof.

const Fade := preload("res://scripts/props/fadeable.gd")
const Thatch := preload("res://scripts/props/thatch_roof.gd")
const Wall := preload("res://scripts/props/ancient_wall.gd")
const WOOD_TEXTURE := "res://assets/textures/wood.png"


static func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	return m


## Builds the well's pieces as children of `body` (centred on the well, with its
## feet at y = -height / 2). `stone` is the ring's material.
static func decorate(body: Node3D, at: Vector3, level: Resource, stone: Material) -> void:
	var h: float = level.well_height
	var r: float = level.well_radius
	# The dark water and grey stains where the water has dried to ash.
	var water := CylinderMesh.new()
	water.top_radius = r * 0.72
	water.bottom_radius = r * 0.72
	water.height = 0.02
	water.material = _material(level.well_water_color)
	var water_node := MeshInstance3D.new()
	water_node.mesh = water
	water_node.position.y = h / 2.0 + 0.011
	body.add_child(water_node)
	var stain := CylinderMesh.new()
	stain.top_radius = r * 0.82
	stain.bottom_radius = r * 0.82
	stain.height = 0.025
	stain.material = _material(level.well_stain_color)
	var stain_node := MeshInstance3D.new()
	stain_node.name = "Stain"
	stain_node.mesh = stain
	stain_node.position.y = h / 2.0 + 0.006
	body.add_child(stain_node)
	var wood := Thatch.textured_material(level.house_beam_color, WOOD_TEXTURE, 0.5, 1.5)
	var top := h / 2.0
	var post_height := 0.85
	var posts: Array[MeshInstance3D] = []
	for side in [-1.0, 1.0]:
		var post := BoxMesh.new()
		post.size = Vector3(0.07, post_height, 0.07)
		var node := MeshInstance3D.new()
		node.name = "Post"
		node.mesh = post
		node.material_override = wood
		node.position = Vector3(side * (r - 0.03), top + post_height / 2.0, 0)
		body.add_child(node)
		posts.append(node)
	# Roof: a small gable over the two posts, a rope and a bucket.
	var roof := Node3D.new()
	roof.name = "Roof"
	roof.position = Vector3(0, top + post_height, 0)
	# The houses' roof at half size, with plank triangles.
	var small := Node3D.new()
	small.scale = Vector3.ONE * level.well_roof_scale
	roof.add_child(small)
	var span: float = (r * 2.0 + 0.4) / level.well_roof_scale
	Thatch.build(small, Vector2(span, span), 0.3, 0.3 / level.well_roof_scale, level, Wall.rng_for(Vector2i(floori(at.x), floori(at.z)), 95))
	# A short slanted support from each post to the roof.
	for side in [-1.0, 1.0]:
		for lean in [-1.0, 1.0]:
			var support := MeshInstance3D.new()
			support.name = "Support"
			var stick := BoxMesh.new()
			stick.size = Vector3(0.045, 0.28, 0.045)
			support.mesh = stick
			support.material_override = wood
			support.position = Vector3(side * (r - 0.03), top + post_height - 0.12, lean * 0.1)
			support.rotation.x = lean * PI / 4.0
			body.add_child(support)
	body.add_child(roof)
	var rope := CylinderMesh.new()
	rope.top_radius = 0.01
	rope.bottom_radius = 0.01
	rope.height = 0.5
	var rope_node := MeshInstance3D.new()
	rope_node.name = "Rope"
	rope_node.mesh = rope
	rope_node.material_override = _material(Color(0.6, 0.5, 0.32))
	rope_node.position = Vector3(0, top + post_height - 0.25, 0)
	body.add_child(rope_node)
	var bucket := CylinderMesh.new()
	bucket.top_radius = 0.07
	bucket.bottom_radius = 0.055
	bucket.height = 0.12
	var bucket_node := MeshInstance3D.new()
	bucket_node.name = "Bucket"
	bucket_node.mesh = bucket
	bucket_node.material_override = wood
	bucket_node.position = Vector3(0, top + post_height - 0.56, 0)
	body.add_child(bucket_node)
	Fade.register(roof, AABB(at + Vector3(-r - 0.2, top + post_height, -r - 0.2), Vector3(r * 2.0 + 0.4, 0.5, r * 2.0 + 0.4)))
