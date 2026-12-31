extends ColorRect
## A painted picture over the whole screen that moves a little: the valley seen
## from above, or a memory. Each comes and goes in its own phases
## (config/pictures.tres); a skipped scene takes it away at once. The dialog
## scene waits for `finished`.

const VISION := preload("res://scripts/ui/vision_picture.gdshader")
const MEMORY := preload("res://scripts/ui/memory_picture.gdshader")
const PICTURE_DIR := "res://assets/illustrations/"
## For each kind: its shader, its picture, and what stands in while it is missing.
const KINDS := {
	"vision": [VISION, "vision_valley", "valley_map"],
	"memory": [MEMORY, "memory_children", ""],
}
const PHASES := {
	"vision": ["grow", "look", "open", "hold", "close", "sink"],
	"memory": ["flare", "laughter", "focus", "hold", "pale", "fade"],
}
const RIVER_MASK := "vision_river_mask"
## The serpent's eye the vision opens through; without it, plain green light.
const EYE := "vision_eye"
const MOST_POINTS := 16
const RIVER_POINTS := 32
const STREAM_POINTS := 32

signal finished
## A new phase has begun.
signal phase_started(phase: String)

## Asked every frame: true while the player skips the scene.
var skipped: Callable = func() -> bool: return false
## Tests point it at an empty folder.
var picture_dir := PICTURE_DIR
var time := 0.0
## Where on the screen it grows from, in shares of its size.
var origin := Vector2(0.5, 0.5)

var _config: Resource
var _kind := ""
var _phase := ""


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
	_kind = kind
	var look := ShaderMaterial.new()
	look.shader = KINDS[kind][0]
	var picture := _load(KINDS[kind][1])
	if picture == null and KINDS[kind][2] != "":
		picture = _load(KINDS[kind][2])
	if picture != null:
		look.set_shader_parameter("picture", picture)
		look.set_shader_parameter("picture_shape", picture.get_width() / float(picture.get_height()))
	if kind == "vision":
		var shape := picture.get_width() / float(picture.get_height()) if picture != null else 1.0
		look.set_shader_parameter("green", config.scale_color)
		_set_vision(look, shape)
		_set_river(look, shape)
		_set_eye(look)
	else:
		look.set_shader_parameter("has_picture", picture != null)
		look.set_shader_parameter("faces", _padded(config.memory_faces))
		look.set_shader_parameter("face_count", mini(config.memory_faces.size(), MOST_POINTS))
		look.set_shader_parameter("face_blur", config.memory_blur)
		look.set_shader_parameter("drift", config.memory_drift)
		look.set_shader_parameter("light", config.memory_light)
		look.set_shader_parameter("gold", config.memory_gold)
	material = look
	return true


func total_seconds() -> float:
	var sum := 0.0
	for phase: String in PHASES[_kind]:
		sum += _seconds(phase)
	return sum


## The phase it is in, or "" before its first frame.
func phase() -> String:
	return _phase


func _process(delta: float) -> void:
	time += delta
	if skipped.call() or time >= total_seconds():
		_end()
		return
	var left := time
	for name_of: String in PHASES[_kind]:
		var lasts := _seconds(name_of)
		var began := name_of != _phase
		if left < lasts:
			if began:
				_phase = name_of
				phase_started.emit(name_of)
			_show(name_of, left / lasts)
			break
		left -= lasts
	material.set_shader_parameter("screen_size", size)
	material.set_shader_parameter("origin", origin)


## Sets the look `share` of the way through a phase.
func _show(at: String, share: float) -> void:
	var eased := smoothstep(0.0, 1.0, share)
	var look := {}
	if _kind == "vision":
		look["grow"] = eased if at == "grow" else 1.0 - eased if at == "sink" else 1.0
		look["open"] = eased if at == "open" else 1.0 - eased if at == "close" else 1.0 if at == "hold" else 0.0
		look["tight"] = 0.0 if at == "grow" else eased if at == "look" else 1.0
		look["seconds"] = maxf(time - _seconds("grow") - _seconds("look") - _seconds("open") * 0.5, 0.0)
		look["clock"] = time
		modulate.a = 1.0
	else:
		look["cover"] = eased if at == "flare" else 1.0
		look["veil"] = 1.0 if at in ["flare", "laughter"] else 1.0 - smoothstep(0.0, 0.6, share) if at == "focus" else 0.0
		look["focus"] = 0.0 if at in ["flare", "laughter"] else eased if at == "focus" else 1.0
		look["pale"] = eased if at == "pale" else 1.0 if at == "fade" else 0.0
		look["seconds"] = time
		modulate.a = 1.0 - eased if at == "fade" else 1.0
	for field: String in look:
		material.set_shader_parameter(field, look[field])


func _seconds(at: String) -> float:
	return maxf(_config.get("%s_%s_seconds" % [_kind, at]), 0.001)


func _end() -> void:
	set_process(false)
	visible = false
	finished.emit()
	queue_free()


## The river's line in picture heights, where each stream joins it and when, and
## how fast the grey runs: {"line", "joins", "arrivals", "speed"}.
static func river(config: Resource, shape: float) -> Dictionary:
	var line := PackedVector2Array()
	for point: Vector2 in config.river_line:
		line.append(point * Vector2(shape, 1.0))
	var joins := PackedFloat32Array()
	var arrivals := PackedFloat32Array()
	var streams: Array = [config.stream_from_marsh, config.stream_from_forest, config.stream_from_mountain]
	var length := 0.0
	for i in line.size() - 1:
		length += line[i].distance_to(line[i + 1])
	for s in streams.size():
		var join := INF
		if streams[s].size() > 1:
			var end: Vector2 = streams[s][-1] * Vector2(shape, 1.0)
			var least := INF
			var before := 0.0
			for i in line.size() - 1:
				var near := Geometry2D.get_closest_point_to_segment(end, line[i], line[i + 1])
				if end.distance_to(near) < least:
					least = end.distance_to(near)
					join = before + line[i].distance_to(near)
				before += line[i].distance_to(line[i + 1])
		joins.append(join)
		arrivals.append(s * config.stream_stagger_seconds + config.stream_seconds)
	return {"line": line, "joins": joins, "arrivals": arrivals, "speed": length / config.river_seconds}


func _set_eye(look: ShaderMaterial) -> void:
	var eye := _load(EYE)
	look.set_shader_parameter("has_eye", eye != null)
	if eye == null:
		return
	look.set_shader_parameter("eye", eye)
	look.set_shader_parameter("eye_shape", eye.get_width() / float(eye.get_height()))
	for field in ["eye_pupil", "eye_tighten", "eye_light"]:
		look.set_shader_parameter(field, _config.get(field))


## Without the mask of its water the river stays as painted.
func _set_river(look: ShaderMaterial, shape: float) -> void:
	var mask := _load(RIVER_MASK)
	if mask == null or _config.river_line.size() < 2:
		return
	var found := river(_config, shape)
	var line: PackedVector2Array = found["line"]
	look.set_shader_parameter("river_mask", mask)
	look.set_shader_parameter("river_count", mini(line.size(), RIVER_POINTS))
	line.resize(RIVER_POINTS)
	look.set_shader_parameter("river", line)
	look.set_shader_parameter("river_joins", found["joins"])
	look.set_shader_parameter("river_arrivals", found["arrivals"])
	look.set_shader_parameter("river_speed", found["speed"])
	look.set_shader_parameter("river_turn_seconds", _config.river_turn_seconds)


func _set_vision(look: ShaderMaterial, tall: float) -> void:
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
	for field in ["breath_seconds", "breath_size", "ridge_width", "stream_color", "stream_width", "stream_seconds", "stream_stagger_seconds"]:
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
