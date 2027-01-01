extends Control
## A few soft grey flakes that drift down the screen. A flake that leaves one
## edge comes back at the other.

var config: Resource

## Each: {"at": Vector2 as shares of the screen, "width", "fall", "phase"}.
var flakes: Array[Dictionary] = []
var _time := 0.0
var _texture: Texture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.7), Color(1, 1, 1, 0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	_texture = texture
	for i in config.ash_count:
		flakes.append({
			"at": Vector2(randf(), randf()),
			"width": randf_range(config.ash_size_min, config.ash_size_max),
			"fall": randf_range(config.ash_fall_min, config.ash_fall_max),
			"phase": randf() * TAU,
		})


func _process(delta: float) -> void:
	step(delta)


## Moves every flake on by `delta` seconds.
func step(delta: float) -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	_time += delta
	for flake in flakes:
		var at: Vector2 = flake["at"] + Vector2(config.ash_drift / size.x, flake["fall"] / size.y) * delta
		flake["at"] = Vector2(fposmod(at.x, 1.0), fposmod(at.y, 1.0))
	queue_redraw()


func _draw() -> void:
	for flake in flakes:
		var at: Vector2 = flake["at"] * size + Vector2(sin(_time * config.ash_sway_speed + flake["phase"]) * config.ash_sway, 0.0)
		var wide := Vector2.ONE * float(flake["width"])
		draw_texture_rect(_texture, Rect2(at - wide / 2.0, wide), false, config.ash_color)
