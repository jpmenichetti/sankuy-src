extends RefCounted
## Things that make a dark interior look ancient: serpent panels, hanging
## roots and vines on the walls, fallen columns on the floor. All are pictures
## only (no collision), seeded by the cell. A picture from assets/ui/ is used
## when it exists, else a flat stand-in.

const Wall := preload("res://scripts/props/ancient_wall.gd")


static func _flat(color: Color, picture_path: String, tint := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	if ResourceLoader.exists(picture_path):
		# A tinted picture keeps the color (vines go from grey to green).
		m.albedo_color = color if tint else Color.WHITE
		m.albedo_texture = load(picture_path)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	return m


## Decorations on the face of wall tile `cell` that looks toward `toward`
## (a floor neighbour). `green` (0 to 1) is how green the vines are.
static func dress_face(root: Node3D, cell: Vector2i, toward: Vector2i, height: float, config: Resource, green: float) -> void:
	var rng := Wall.rng_for(cell, 3)
	var face := Vector3(toward.x, 0, toward.y)
	var along := Vector3(absf(toward.y), 0, absf(toward.x))
	var spin := atan2(toward.x, toward.y)
	if rng.randf() < config.ruin_panel_chance:
		var panel := MeshInstance3D.new()
		panel.name = "SerpentPanel"
		var mesh := QuadMesh.new()
		mesh.size = Vector2(0.7, 0.5)
		panel.mesh = mesh
		panel.material_override = _flat(config.ruin_wall_color.darkened(0.3), Wall.SERPENT_PICTURE)
		panel.position = face * 0.51 + Vector3(0, 0.42 - height / 2.0, 0)
		panel.rotation.y = spin
		root.add_child(panel)
	if rng.randf() < config.ruin_root_chance:
		if ResourceLoader.exists(Wall.ROOTS_PICTURE):
			# The painted roots: one bunch hanging from the top, drawn whole.
			var side := rng.randf_range(0.45, 0.7)
			root.add_child(_hanging("Root", Wall.ROOTS_PICTURE, Color.WHITE, side, face * 0.53 + along * rng.randf_range(-0.2, 0.2), height, spin, false))
		else:
			for k in rng.randi_range(1, 3):
				var length := rng.randf_range(0.3, 0.7)
				var cylinder := CylinderMesh.new()
				cylinder.top_radius = 0.025
				cylinder.bottom_radius = 0.012
				cylinder.height = length
				var strand := MeshInstance3D.new()
				strand.name = "Root"
				strand.mesh = cylinder
				strand.material_override = _flat(config.ruin_root_color, Wall.ROOTS_PICTURE)
				strand.position = face * 0.53 + along * rng.randf_range(-0.35, 0.35) + Vector3(0, height * 0.85 - length / 2.0 - height / 2.0, 0)
				root.add_child(strand)
	if rng.randf() < config.ruin_vine_chance:
		var tint: Color = config.ruin_vine_grey.lerp(config.ruin_vine_green, clampf(green, 0.0, 1.0))
		if ResourceLoader.exists(Wall.VINES_PICTURE):
			# The painted vines hang whole from the top; grey-brown, greener as the area is revealed.
			var dull := Color(0.85, 0.8, 0.62).lerp(Color.WHITE, clampf(green, 0.0, 1.0))
			root.add_child(_hanging("Vine", Wall.VINES_PICTURE, dull, rng.randf_range(0.6, 0.9), face * 0.52 + along * rng.randf_range(-0.3, 0.3), height, spin, true))
		else:
			var length := rng.randf_range(0.4, 0.85)
			var strip := QuadMesh.new()
			strip.size = Vector2(rng.randf_range(0.1, 0.22), length)
			var vine := MeshInstance3D.new()
			vine.name = "Vine"
			vine.mesh = strip
			vine.material_override = _flat(tint, Wall.VINES_PICTURE, true)
			vine.position = face * 0.52 + along * rng.randf_range(-0.35, 0.35) + Vector3(0, height * 0.85 - length / 2.0 - height / 2.0, 0)
			vine.rotation.y = spin
			root.add_child(vine)


## A square picture of `side` tiles hanging from the top of a wall (its node is
## centred on the wall), tinted by `color` when `tint` is set.
static func _hanging(node_name: String, picture: String, color: Color, side: float, at: Vector3, height: float, spin: float, tint: bool) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	var mesh := QuadMesh.new()
	mesh.size = Vector2.ONE * side
	node.mesh = mesh
	node.material_override = _flat(color, picture, tint)
	node.position = at + Vector3(0, height / 2.0 - side / 2.0, 0)
	node.rotation.y = spin
	return node


## A fallen column lying on floor tile `cell` along the wall at `toward`.
## Returns null when this cell has none.
static func fallen_column(cell: Vector2i, toward: Vector2i, config: Resource, material: Material) -> Node3D:
	var rng := Wall.rng_for(cell, 4)
	if rng.randf() >= config.ruin_column_chance:
		return null
	var length := rng.randf_range(0.7, 0.95)
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.17
	cylinder.bottom_radius = 0.19
	cylinder.height = length
	var node := MeshInstance3D.new()
	node.name = "FallenColumn"
	node.mesh = cylinder
	node.material_override = material
	node.position = Vector3(cell.x + 0.5 + toward.x * 0.25, 0.18, cell.y + 0.5 + toward.y * 0.25)
	# Lying along the wall: the cylinder's upright axis turned flat.
	var jitter := rng.randf_range(-0.2, 0.2)
	node.rotation = Vector3(0, jitter, PI / 2.0) if toward.y != 0 else Vector3(PI / 2.0, jitter, 0)
	return node
