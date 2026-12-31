extends Node
## The first sight of a new game: the screen is black, the cone opens like an
## eye, then the world around it comes up.

var vision: Node
## The black picture over the game, whose alpha this drives.
var fade: ColorRect
var config: Resource
var time := 0.0


func _ready() -> void:
	if config == null:
		config = ConfigStore.level
	_show()


## Seconds the whole opening takes.
static func seconds(level_config: Resource) -> float:
	return level_config.opening_black_seconds + level_config.opening_eye_seconds + level_config.opening_light_seconds


func _process(delta: float) -> void:
	time += delta
	if time >= seconds(config):
		finish()
	else:
		_show()


## Ends it now, with everything as it is in play.
func finish() -> void:
	fade.color.a = 0.0
	vision.openness = 1.0
	vision.blackout = 0.0
	set_process(false)
	queue_free()


func _show() -> void:
	var eye: float = clampf((time - config.opening_black_seconds) / maxf(config.opening_eye_seconds, 0.001), 0.0, 1.0)
	var light: float = clampf((time - config.opening_black_seconds - config.opening_eye_seconds) / maxf(config.opening_light_seconds, 0.001), 0.0, 1.0)
	fade.color.a = 1.0 if time < config.opening_black_seconds else 0.0
	vision.openness = smoothstep(0.0, 1.0, eye)
	vision.blackout = 1.0 - light
