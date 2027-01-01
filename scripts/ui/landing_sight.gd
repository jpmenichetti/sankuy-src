extends ColorRect
## What Ulun sees on the title screen: one pass over the valley that keeps it
## sharp and tinted inside a cone from his head, and soft and paler outside.
## The cone turns to what it is told to follow. Values are in config/title.tres.

const SHADER := preload("res://scripts/ui/landing_sight.gdshader")

var config: Resource
## Where the cone comes from, and which way it points (radians).
var apex := Vector2.ZERO
var angle := 0.0
## False until the player does something: until then the cone glances about.
var awake := false
var _following := ""
var _goal := 0.0
var _from := 0.0
var _turned := 0.0
var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shader := ShaderMaterial.new()
	shader.shader = SHADER
	material = shader
	_turned = config.turn_seconds
	for pair in [["half_angle", deg_to_rad(config.cone_half_degrees)], ["edge_angle", deg_to_rad(config.cone_edge_degrees)],
			["blur_level", config.blur_level], ["desaturation", config.desaturation], ["paleness", config.paleness],
			["pale_tone", config.pale_tone], ["tint_strength", config.tint_strength], ["lift", config.lift]]:
		shader.set_shader_parameter(pair[0], pair[1])
	set_armed(false)


func set_armed(armed: bool) -> void:
	material.set_shader_parameter("tint", config.cone_gold if armed else config.cone_pale)


## Points at `target`, the spot for the choice called `id`. A change of choice
## turns there over turn_seconds; a choice that only moves is followed at once.
func follow(id: String, target: Vector2) -> void:
	if id != _following:
		if _following != "":
			_from = angle
			_turned = 0.0
			awake = true
		_following = id
	_goal = (target - apex).angle()


## Moves the turn and the glance on, and draws the cone from `from`. A held
## cone (`moving` false) keeps its direction.
func step(delta: float, from: Vector2, moving: bool) -> void:
	apex = from
	if moving and _following != "":
		_turned = minf(_turned + delta, config.turn_seconds)
		_time += delta
		var share := 1.0 if config.turn_seconds <= 0.0 else smoothstep(0.0, 1.0, _turned / config.turn_seconds)
		angle = _goal if share >= 1.0 else lerp_angle(_from, _goal, share)
		if not awake:
			angle = _goal + deg_to_rad(config.glance_degrees) * sin(_time * TAU / config.glance_seconds)
	var shader: ShaderMaterial = material
	shader.set_shader_parameter("apex", apex)
	shader.set_shader_parameter("direction", angle)
	shader.set_shader_parameter("area", size)
