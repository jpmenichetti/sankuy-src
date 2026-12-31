extends Control
## The goal in the top right corner (away from the hearts), under its heading
## with a small copy of the arrow, and the red marker that shows where to go.
## A new goal slides in, lights up for a moment and makes the marker pulse. The marker floats over the
## target; when the target is off screen it sits at the screen's edge
## nearest the target, still pointing down. Both hide while a scene plays or the menu is open.

var _label: RichTextLabel
var _heading_row: HBoxContainer
var _heading: Label
## Seconds since the goal last changed.
var _since_change := 100.0
var _markers: Array[Node2D] = []
var _time := 0.0
var _text := ""

const TEXTURE_PATH := "res://assets/ui/objective_marker.png"


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label = RichTextLabel.new()
	_label.bbcode_enabled = true
	_label.fit_content = true
	_label.scroll_active = false
	_label.name = "Line"
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_color_override("default_color", Color(1.0, 0.93, 0.7))
	_label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	_label.add_theme_constant_override("outline_size", 8)
	_label.anchor_left = 1.0
	_label.anchor_right = 1.0
	add_child(_label)
	_heading_row = HBoxContainer.new()
	_heading_row.name = "Heading"
	_heading_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_heading_row.alignment = BoxContainer.ALIGNMENT_END
	_heading_row.anchor_left = 1.0
	_heading_row.anchor_right = 1.0
	_heading_row.visible = false
	add_child(_heading_row)
	_heading_row.add_child(_heading_arrow())
	_heading = Label.new()
	_heading.name = "Words"
	_heading.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	_heading.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	_heading.add_theme_constant_override("outline_size", 6)
	_heading_row.add_child(_heading)
	apply_config(ConfigStore.objective)


## A small still copy of the marker, to stand beside the heading.
func _heading_arrow() -> Control:
	var holder := Control.new()
	holder.name = "Arrow"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var marker := _make_marker()
	holder.add_child(marker)
	return holder


func apply_config(config: Resource) -> void:
	_label.add_theme_font_size_override("normal_font_size", config.text_size)
	_label.custom_minimum_size.x = config.text_width
	_label.size.x = config.text_width
	_label.offset_left = -config.text_width - config.text_margin
	_label.offset_right = -config.text_margin
	_label.offset_top = config.text_top + config.heading_size * 1.5
	_heading.add_theme_font_size_override("font_size", config.heading_size)
	_heading_row.offset_left = -config.text_width - config.text_margin
	_heading_row.offset_right = -config.text_margin
	_heading_row.offset_top = config.text_top
	var holder: Control = _heading_row.get_node("Arrow")
	var share: float = config.heading_size / maxf(config.marker_size, 1.0)
	holder.custom_minimum_size = Vector2(config.heading_size * 1.2, config.heading_size * 1.4)
	var marker: Node2D = holder.get_child(0)
	marker.position = Vector2(config.heading_size * 0.6, config.heading_size * 1.2)
	marker.scale = _marker_scale(marker) * share


## Sets the line's text, as BBCode (names already carry their icons).
func set_text(text: String) -> void:
	if text != _text and text != "":
		_since_change = 0.0
		_animate()
	_text = text
	_label.text = text
	_label.visible = text != ""
	_heading_row.visible = text != "" and _heading.text != ""


## Sets the words above the goal; none hides them.
func set_heading(words: String) -> void:
	_heading.text = words
	_heading_row.visible = words != "" and _text != ""


## How far into its arrival the goal is: its place to the side and its light.
func _animate() -> void:
	var config: Resource = ConfigStore.objective
	var slide := 1.0 - ease(clampf(_since_change / config.slide_seconds, 0.0, 1.0), 0.4)
	var shift: float = slide * config.slide_pixels
	_label.offset_left = -config.text_width - config.text_margin + shift
	_label.offset_right = -config.text_margin + shift
	var glow := 1.0 - clampf(_since_change / config.highlight_seconds, 0.0, 1.0)
	_label.modulate = Color.WHITE.lerp(config.highlight_color, glow)


## The marker's size just now, as a share of its usual one: it swells once
## after a change.
func pulse() -> float:
	var config: Resource = ConfigStore.objective
	if _since_change >= config.pulse_seconds:
		return 1.0
	return 1.0 + config.pulse_size * sin(PI * _since_change / config.pulse_seconds)


static func _marker_scale(marker: Node2D) -> Vector2:
	if marker is Sprite2D:
		var config: Resource = ConfigStore.objective
		return Vector2.ONE * config.marker_size / maxf((marker as Sprite2D).texture.get_size().x, 1.0)
	return Vector2.ONE


func shown_text() -> String:
	return _label.get_parsed_text()


## The line with its markup, for tests.
func shown_markup() -> String:
	return _text


## A new marker: the picture, or a drawn arrow until it arrives.
func _make_marker() -> Node2D:
	var config: Resource = ConfigStore.objective
	if ResourceLoader.exists(TEXTURE_PATH):
		var sprite := Sprite2D.new()
		sprite.texture = load(TEXTURE_PATH)
		sprite.name = "Marker"
		# Scale the picture to the marker size, with its tip at the origin.
		sprite.scale = _marker_scale(sprite)
		sprite.offset = Vector2(0.0, -sprite.texture.get_size().y / 2.0)
		return sprite
	var arrow := Polygon2D.new()
	arrow.name = "Marker"
	var size: float = config.marker_size
	# A downward arrow whose tip is at the origin.
	arrow.polygon = PackedVector2Array([Vector2(0, 0), Vector2(-size * 0.5, -size * 0.7), Vector2(-size * 0.2, -size * 0.7), Vector2(-size * 0.2, -size), Vector2(size * 0.2, -size), Vector2(size * 0.2, -size * 0.7), Vector2(size * 0.5, -size * 0.7)])
	arrow.color = config.marker_color
	return arrow


## Shows one marker at each of `points` (screen positions). A point outside
## `view` gets its marker at the screen's edge nearest the point. A marker that
## would cover one of `avoid` (name labels, the talk prompt) sits above it.
func show_markers(points: Array[Vector2], view: Rect2, avoid: Array[Rect2] = []) -> void:
	var config: Resource = ConfigStore.objective
	while _markers.size() < points.size():
		var marker := _make_marker()
		add_child(marker)
		_markers.append(marker)
	var inner := view.grow(-config.edge_margin)
	var bob: float = sin(_time * TAU * config.bob_hz) * config.bob_pixels
	for i in _markers.size():
		var marker: Node2D = _markers[i]
		marker.visible = i < points.size()
		if not marker.visible:
			continue
		var point := points[i]
		var tall: float = config.marker_size
		for area in avoid:
			if point.x + tall / 2.0 > area.position.x and point.x - tall / 2.0 < area.end.x and point.y > area.position.y - config.bob_pixels and point.y - tall < area.end.y:
				point.y = area.position.y - config.bob_pixels
		marker.scale = _marker_scale(marker) * pulse()
		if inner.has_point(point):
			marker.position = point + Vector2(0, bob)
			marker.rotation = 0.0
		else:
			var centre := view.get_center()
			var toward := point - centre
			var fit_x: float = (inner.size.x / 2.0) / maxf(absf(toward.x), 0.001)
			var fit_y: float = (inner.size.y / 2.0) / maxf(absf(toward.y), 0.001)
			marker.position = centre + toward * minf(fit_x, fit_y)
			# Out of view the arrow sits on the edge nearest the target. It always
			# points down, so it never looks like it changed direction.
			marker.rotation = 0.0


func hide_markers() -> void:
	for marker in _markers:
		marker.visible = false


## How many markers are on screen.
func marker_count() -> int:
	return _markers.filter(func(m: Node2D) -> bool: return m.visible).size()


func _process(delta: float) -> void:
	_time += delta
	var config: Resource = ConfigStore.objective
	var arriving := _since_change < maxf(config.slide_seconds, config.highlight_seconds)
	_since_change += delta
	if arriving:
		_animate()
