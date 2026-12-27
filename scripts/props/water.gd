extends RefCounted
## The look of water: one slowly moving material per map, the earth sides of
## its banks, and the flat stones that lead across. Only the look; the level
## builder adds what blocks walking.

const SHADER := preload("res://scripts/props/water.gdshader")
const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
const Wall := preload("res://scripts/props/ancient_wall.gd")
## Tiles that lie in the water.
const WET := ["~", "o"]


## The water material for a map. `tile` gives the character drawn at a cell.
static func material(size: Vector2i, tile: Callable, level: Resource) -> ShaderMaterial:
	var banks := Image.create_empty(size.x, size.y, false, Image.FORMAT_L8)
	for y in size.y:
		for x in size.x:
			banks.set_pixel(x, y, Color.BLACK if tile.call(Vector2i(x, y)) in WET else Color.WHITE)
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("water_color", level.water_color)
	m.set_shader_parameter("grey_color", level.water_grey_color)
	m.set_shader_parameter("flow", level.water_flow)
	m.set_shader_parameter("streaks", level.water_streaks)
	m.set_shader_parameter("banks", ImageTexture.create_from_image(banks))
	m.set_shader_parameter("map_size", Vector2(size))
	return m


## Makes all the water under `root` this grey (0 clear, 1 all grey).
static func set_grey(root: Node, amount: float) -> void:
	for node in root.find_children("Water*", "MeshInstance3D", true, false):
		var m := (node.mesh as PrimitiveMesh).material as ShaderMaterial
		if m != null and m.shader == SHADER:
			m.set_shader_parameter("grey", amount)


## The earth sides between the ground and the water, as one mesh. Null when
## the map has no water.
static func bank_sides(size: Vector2i, tile: Callable, level: Resource) -> MeshInstance3D:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var any := false
	for y in size.y:
		for x in size.x:
			if not tile.call(Vector2i(x, y)) in WET:
				continue
			for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var beside: Vector2i = Vector2i(x, y) + step
				if beside.x < 0 or beside.y < 0 or beside.x >= size.x or beside.y >= size.y or tile.call(beside) in WET:
					continue
				any = true
				_add_side(tool, Vector2(x + 0.5, y + 0.5) + Vector2(step) * 0.5, Vector2(step), level.water_depth)
	if not any:
		return null
	var material := StandardMaterial3D.new()
	material.albedo_color = level.soil_color
	material.roughness = 1.0
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var node := MeshInstance3D.new()
	node.name = "BankSides"
	node.mesh = tool.commit()
	node.material_override = material
	return node


static func _add_side(tool: SurfaceTool, middle: Vector2, toward_bank: Vector2, depth: float) -> void:
	var along := Vector2(-toward_bank.y, toward_bank.x) * 0.5
	var a := Vector3(middle.x - along.x, 0.0, middle.y - along.y)
	var b := Vector3(middle.x + along.x, 0.0, middle.y + along.y)
	var down := Vector3.DOWN * depth
	tool.set_normal(Vector3(-toward_bank.x, 0.0, -toward_bank.y))
	for corner in [a, b, b + down, a, b + down, a + down]:
		tool.add_vertex(corner)


## A flat, uneven stone to step on, its top level with the ground. Centred on
## the tile's middle, the same one every time for the same cell.
static func stepping_stone(cell: Vector2i, level: Resource) -> Node3D:
	var rng := Wall.rng_for(cell, 71)
	var node := MeshInstance3D.new()
	node.name = "SteppingStone"
	var disc := CylinderMesh.new()
	disc.top_radius = level.stepping_stone_radius
	disc.bottom_radius = level.stepping_stone_radius * 0.85
	disc.height = level.water_depth + 0.1
	disc.radial_segments = 9
	disc.rings = 1
	var tint := rng.randf_range(0.92, 1.08)
	var material := StandardMaterial3D.new()
	var color: Color = level.stepping_stone_color
	material.albedo_color = Color(color.r * tint, color.g * tint, color.b * tint)
	material.roughness = 1.0
	if ResourceLoader.exists(STONE_TEXTURE):
		material.albedo_texture = load(STONE_TEXTURE)
		material.uv1_triplanar = true
		material.uv1_world_triplanar = true
		material.uv1_scale = Vector3.ONE * level.texture_tiling
	disc.material = material
	node.mesh = disc
	node.position.y = -disc.height / 2.0
	node.rotation.y = rng.randf() * TAU
	node.scale = Vector3(rng.randf_range(0.92, 1.0), 1.0, rng.randf_range(0.92, 1.0))
	return node
