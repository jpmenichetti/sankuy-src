extends Node3D
## A smooth, worn wall with writing that only the gold cone shows. It has three
## lines side by side, so one cone never shows them all. The marks are only
## carved shapes, not words. The third line is hacked away, except for one mark:
## an eye.

const SHADER := preload("res://scripts/props/hidden_writing.gdshader")
const STONE_TEXTURE := "res://assets/textures/ruin_floor.png"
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
	var stone := StandardMaterial3D.new()
	stone.albedo_color = level.wall_color.lightened(0.25)
	stone.roughness = 1.0
	var slab := BoxMesh.new()
	slab.size = Vector3(wide, tall + 0.12, 0.3)
	slab.material = stone
	var back := MeshInstance3D.new()
	back.mesh = slab
	back.position = Vector3(wide / 2.0, slab.size.y / 2.0, 0.0)
	add_child(back)
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.set_shader_parameter("size", Vector2(wide, tall))
	if ResourceLoader.exists(STONE_TEXTURE):
		_material.set_shader_parameter("stone", load(STONE_TEXTURE))
	_material.set_shader_parameter("stone_color", level.wall_color.lightened(0.3))
	var quad := QuadMesh.new()
	quad.size = Vector2(wide, tall)
	quad.material = _material
	var face := MeshInstance3D.new()
	face.name = "Writing"
	face.mesh = quad
	face.position = Vector3(wide / 2.0, tall / 2.0, 0.16)
	add_child(face)
	add_to_group(GROUP)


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


func _set_fill(value: float, line: int) -> void:
	fill[line] = value
	_material.set_shader_parameter("fill", Vector3(fill[0], fill[1], fill[2]))
