extends ColorRect
## The black that takes the title screen away: a wedge from Ulun's head that
## closes like an eye, or a plain fade. Step it until it says it is done.

const SHADER := preload("res://scripts/ui/closing_eye.gdshader")

## Seconds it takes.
var seconds := 0.8
## False for a plain fade.
var wedge := true
## Where the wedge comes from, and which way it points (radians).
var apex := Vector2.ZERO
var angle := 0.0
var _passed := 0.0


func _ready() -> void:
	# Nothing under it can be clicked.
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shader := ShaderMaterial.new()
	shader.shader = SHADER
	material = shader
	step(0.0)


## How closed it is, 0 to 1.
func amount() -> float:
	return 1.0 if seconds <= 0.0 else clampf(_passed / seconds, 0.0, 1.0)


## Closes by `delta` seconds more. True once it is all black.
func step(delta: float) -> bool:
	_passed += delta
	var shader: ShaderMaterial = material
	shader.set_shader_parameter("amount", smoothstep(0.0, 1.0, amount()))
	shader.set_shader_parameter("wedge", wedge)
	shader.set_shader_parameter("apex", apex)
	shader.set_shader_parameter("direction", angle)
	shader.set_shader_parameter("area", size)
	return amount() >= 1.0


func finish() -> void:
	step(maxf(seconds - _passed, 0.0))
