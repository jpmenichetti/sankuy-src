extends ColorRect
## A painted picture over the whole screen that moves a little: the valley seen
## from above, or a memory. It fades in, stays, and fades out; a skipped scene
## takes it away at once. The dialog scene waits for `finished`.

const VISION := preload("res://scripts/ui/vision_picture.gdshader")
const MEMORY := preload("res://scripts/ui/memory_picture.gdshader")
const PICTURE_DIR := "res://assets/illustrations/"
## For each kind: its shader, its picture, and what stands in while it is missing.
const KINDS := {
	"vision": [VISION, "vision_valley", "valley_map"],
	"memory": [MEMORY, "memory_children", ""],
}
const MOST_POINTS := 16
const STREAM_POINTS := 32

signal finished

## Asked every frame: true while the player skips the scene.
var skipped: Callable = func() -> bool: return false
## Tests point it at an empty folder.
var picture_dir := PICTURE_DIR
var time := 0.0

var _config: Resource


func _ready() -> void:
	name = "FullPicture"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	modulate.a = 0.0
	if material == null:
		_end()


## Before it is added to the tree. False when there is no such picture.
func setup(kind: String, config: Resource) -> bool:
	if not KINDS.has(kind):
		return false
	_config = config
	var look := ShaderMaterial.new()
	look.shader = KINDS[kind][0]
	var picture := _load(KINDS[kind][1])
	if picture == null and KINDS[kind][2] != "":
		picture = _load(KINDS[kind][2])
	if picture != null:
		look.set_shader_parameter("picture", picture)
		look.set_shader_parameter("picture_shape", picture.get_width() / float(picture.get_height()))
	if kind == "vision":
		_set_vision(look)
	else:
		look.set_shader_parameter("has_picture", picture != null)
		look.set_shader_parameter("faces", _padded(config.memory_faces))
		look.set_shader_parameter("face_count", mini(config.memory_faces.size(), MOST_POINTS))
		look.set_shader_parameter("face_blur", config.memory_blur)
		look.set_shader_parameter("drift", config.memory_drift)
		look.set_shader_parameter("light", config.memory_light)
	material = look
	return true


func total_seconds() -> float:
	return _config.fade_in_seconds + _config.hold_seconds + _config.fade_out_seconds


func _process(delta: float) -> void:
	time += delta
	if skipped.call() or time >= total_seconds():
		_end()
		return
	var into: float = time / maxf(_config.fade_in_seconds, 0.001)
	var out: float = (total_seconds() - time) / maxf(_config.fade_out_seconds, 0.001)
	modulate.a = smoothstep(0.0, 1.0, minf(into, out))
	material.set_shader_parameter("seconds", time)
	material.set_shader_parameter("screen_size", size)


func _end() -> void:
	set_process(false)
	visible = false
	finished.emit()
	queue_free()


func _set_vision(look: ShaderMaterial) -> void:
	var tall: float = look.get_shader_parameter("picture_shape") if look.get_shader_parameter("picture_shape") != null else 1.0
	var ridge := PackedVector2Array()
	for point: Vector2 in _config.vision_ridge:
		ridge.append(point * Vector2(tall, 1.0))
	look.set_shader_parameter("ridge_count", mini(ridge.size(), MOST_POINTS))
	ridge.resize(MOST_POINTS)
	look.set_shader_parameter("ridge", ridge)
	var all := PackedVector2Array()
	var counts := PackedInt32Array()
	for line: PackedVector2Array in [_config.stream_from_marsh, _config.stream_from_forest, _config.stream_from_mountain]:
		counts.append(STREAM_POINTS if line.size() > 1 else 0)
		all.append_array(_smooth(line))
	look.set_shader_parameter("streams", all)
	look.set_shader_parameter("stream_counts", counts)
	for field in ["breath_seconds", "breath_size", "ridge_width", "stream_color", "stream_width", "stream_seconds"]:
		look.set_shader_parameter(field, _config.get(field))


## The same line without corners, as STREAM_POINTS points.
static func _smooth(line: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	out.resize(STREAM_POINTS)
	if line.size() < 2:
		return out
	var last := line.size() - 1
	for i in STREAM_POINTS:
		var along := i / float(STREAM_POINTS - 1) * last
		var from := mini(int(along), last - 1)
		out[i] = line[from].cubic_interpolate(line[from + 1], line[maxi(from - 1, 0)], line[mini(from + 2, last)], along - from)
	return out


static func _padded(faces: PackedVector3Array) -> PackedVector3Array:
	var out := faces.duplicate()
	out.resize(MOST_POINTS)
	return out


func _load(picture: String) -> Texture2D:
	var path := picture_dir.path_join(picture + ".png")
	return load(path) if ResourceLoader.exists(path) else null
