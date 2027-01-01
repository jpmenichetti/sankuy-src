extends Control
## A half-open eye in the bowl of one letter of the title: one curved lid, a
## round iris and a round pupil. It blinks now and then and looks where it is
## told. A child of the name's Label; sizes are in config/title.tres.

const SEGMENTS := 24

var config: Resource
## Which letter it sits in.
var letter := "u"
## How open the lid is: 1 as usual, 0 shut.
var openness := 1.0
## Where the pupil has moved, in pixels from the middle of the iris.
var gaze := Vector2.ZERO
## Seconds until the next blink.
var next_blink := 0.0
var _blinking := -1.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wait()
	var name_label: Label = get_parent()
	name_label.resized.connect(place)
	place()


## Puts the eye's middle in the letter's bowl, from the font's measurements.
func place() -> void:
	var name_label: Label = get_parent()
	var font := name_label.get_theme_font("font")
	var font_size := name_label.get_theme_font_size("font_size")
	var at := name_label.text.find(letter)
	var before := _wide(font, name_label.text.substr(0, at), font_size)
	var through := _wide(font, name_label.text.substr(0, at + 1), font_size)
	var start := (name_label.size.x - _wide(font, name_label.text, font_size)) / 2.0
	var baseline := font.get_ascent(font_size)
	position = Vector2(start + before + (through - before) * config.eye_across, baseline - font_size * config.eye_up)
	queue_redraw()


## The eye's width in pixels.
func width() -> float:
	return config.name_size * config.eye_size


## How far the pupil can go from the middle.
func reach() -> float:
	return width() * config.eye_look


## Turns the pupil toward a spot on the screen.
func look_toward(spot: Vector2) -> void:
	gaze = (spot - global_position).limit_length(1.0) * reach()
	queue_redraw()


func step(delta: float) -> void:
	if _blinking < 0.0:
		next_blink -= delta
		if next_blink <= 0.0:
			_blinking = 0.0
		return
	_blinking += delta
	var share := _blinking / maxf(config.blink_seconds, 0.001)
	openness = 1.0 - sin(PI * minf(share, 1.0))
	if share >= 1.0:
		openness = 1.0
		_blinking = -1.0
		_wait()
	queue_redraw()


func _process(delta: float) -> void:
	step(delta)


func _wait() -> void:
	next_blink = randf_range(config.blink_min_seconds, config.blink_max_seconds)


func _draw() -> void:
	var at := Vector2.ZERO
	var color: Color = config.name_color
	var wide := width()
	var line: float = config.name_size * config.eye_line
	var lid := PackedVector2Array()
	for i in SEGMENTS + 1:
		var x := lerpf(-1.0, 1.0, float(i) / SEGMENTS)
		lid.append(at + Vector2(x * wide / 2.0, _lid_at(x, wide)))
	var middle := Vector2(0.0, wide * 0.08)
	if openness > 0.3:
		# Only what the lid leaves uncovered.
		var run := PackedVector2Array()
		for i in SEGMENTS * 2 + 1:
			var point := middle + Vector2.from_angle(TAU * i / (SEGMENTS * 2) - PI / 2.0) * wide * 0.27
			if point.y >= _lid_at(point.x / (wide / 2.0), wide):
				run.append(at + point)
		if run.size() > 1:
			draw_polyline(run, color, line * 0.6, true)
		var pupil := middle + gaze
		if pupil.y >= _lid_at(pupil.x / (wide / 2.0), wide):
			draw_circle(at + pupil, wide * 0.12, color)
	draw_polyline(lid, color, line, true)


## The lid's height at `x` (-1 to 1): arched up when open, down when shut.
func _lid_at(x: float, wide: float) -> float:
	return lerpf(wide * 0.22, -wide * 0.2, openness) * maxf(1.0 - x * x, 0.0)


static func _wide(font: Font, text: String, font_size: int) -> float:
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
