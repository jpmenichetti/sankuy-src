extends Node3D
## A wall of dressed stone with writing that only the gold cone shows. It has
## three lines side by side, so one cone never shows them all. The marks are only
## carved pictures, not words. The third line is hacked away, except for one mark:
## an eye.

const SHADER := preload("res://scripts/props/hidden_writing.gdshader")
const Wall := preload("res://scripts/props/ancient_wall.gd")
const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
const LINES := 3
## The same number as in the shader.
const SAMPLES := 48
const GROUP := "hidden_writing"

var wide := 1.0
## How much gold light is on each strip of the wall now, 0 to 1.
var lit := PackedFloat32Array()
## How far each line is filled with light, 0 to 1.
var fill := PackedFloat32Array([0.0, 0.0, 0.0])

var _material: ShaderMaterial
var _config: Resource


func setup(low: Vector2i, high: Vector2i, config: Resource, level: Resource) -> void:
	name = "HiddenWriting"
	_config = config
	wide = float(high.x - low.x + 1)
	lit.resize(SAMPLES)
	position = Vector3(low.x, 0.0, high.y + 1.0)
	var tall: float = config.writing_height_tiles
	_add_blocks(tall, level)
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.set_shader_parameter("size", Vector2(wide, tall))
	if ResourceLoader.exists(STONE_TEXTURE):
		_material.set_shader_parameter("stone", load(STONE_TEXTURE))
	_material.set_shader_parameter("stone_color", level.wall_color.lightened(config.writing_wall_lighter))
	_material.set_shader_parameter("stone_tiling", level.texture_tiling)
	var quad := QuadMesh.new()
	quad.size = Vector2(wide, tall)
	quad.material = _material
	var face := MeshInstance3D.new()
	face.name = "Writing"
	face.mesh = quad
	face.position = Vector3(wide / 2.0, tall / 2.0, 0.16)
	add_child(face)
	add_to_group(GROUP)


## The blocks behind the writing, worn to different heights at the top.
func _add_blocks(tall: float, level: Resource) -> void:
	var stone := StandardMaterial3D.new()
	stone.albedo_color = level.wall_color
	stone.roughness = 1.0
	if ResourceLoader.exists(STONE_TEXTURE):
		stone.albedo_texture = load(STONE_TEXTURE)
		stone.uv1_triplanar = true
		stone.uv1_world_triplanar = true
		stone.uv1_scale = Vector3.ONE * level.texture_tiling
	var rng := Wall.rng_for(Vector2i(int(position.x), int(position.z)), 7)
	var tones := Wall.tinted(stone, level.ruin_tint_range)
	var x := 0.0
	while x < wide:
		var share := minf(rng.randf_range(0.5, 1.1), wide - x)
		var block := BoxMesh.new()
		block.size = Vector3(share, tall + rng.randf_range(0.02, 0.24), rng.randf_range(0.3, 0.42))
		block.material = tones[rng.randi_range(0, tones.size() - 1)]
		var node := MeshInstance3D.new()
		node.mesh = block
		node.position = Vector3(x + share / 2.0, block.size.y / 2.0, 0.15 - block.size.z / 2.0)
		add_child(node)
		x += share


## The spot on the floor just in front of strip `i`.
func sample_point(i: int) -> Vector2:
	return Vector2(position.x + (i + 0.5) / SAMPLES * wide, position.z + 0.3)


## The spot on the floor in front of the middle of a line (0 to 2).
func line_point(line: int) -> Vector2:
	return Vector2(position.x + (line + 0.5) / LINES * wide, position.z + 0.3)


## `is_lit` says for a spot on the floor whether gold light reaches it.
func show_light(is_lit: Callable, delta: float) -> void:
	var step: float = delta / _config.writing_fade_seconds
	for i in SAMPLES:
		lit[i] = move_toward(lit[i], 1.0 if is_lit.call(sample_point(i)) else 0.0, step)
	_material.set_shader_parameter("lit", lit)


## The share of the wall that shows now.
func shown_share() -> float:
	var sum := 0.0
	for value in lit:
		sum += value
	return sum / SAMPLES


## Fills a line with light over `seconds` (0: at once). The third is only its eye.
func fill_line(line: int, seconds: float) -> void:
	if line < 0 or line >= LINES:
		return
	if seconds <= 0.0 or not is_inside_tree():
		_set_fill(1.0, line)
		return
	create_tween().tween_method(_set_fill.bind(line), fill[line], 1.0, seconds)


## The eye on the third line glows by the share of the way to being found (0 to
## 1). It starts bright enough to be noticed at once.
func warm_mark(share: float) -> void:
	var value: float = 0.0 if share <= 0.0 else lerpf(_config.scratched_first_glow, 1.0, minf(share, 1.0))
	if value != fill[LINES - 1]:
		_set_fill(value, LINES - 1)


func _set_fill(value: float, line: int) -> void:
	fill[line] = value
	_material.set_shader_parameter("fill", Vector3(fill[0], fill[1], fill[2]))
