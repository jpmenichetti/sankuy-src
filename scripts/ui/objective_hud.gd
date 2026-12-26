extends Control
## The permanent objective line in the top right corner (away from the hearts)
## and the red marker that shows where to go. The marker floats over the
## target; when the target is off screen it sits at the screen's edge
## nearest the target, still pointing down. Both hide while a scene plays or the menu is open.

var _label: Label
var _markers: Array[Node2D] = []
var _time := 0.0
var _text := ""

const TEXTURE_PATH := "res://assets/ui/objective_marker.png"


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label = Label.new()
	_label.name = "Line"
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.7))
	_label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	_label.add_theme_constant_override("outline_size", 8)
	_label.anchor_left = 1.0
	_label.anchor_right = 1.0
	add_child(_label)
	apply_config(ConfigStore.objective)


func apply_config(config: Resource) -> void:
	_label.add_theme_font_size_override("font_size", config.text_size)
	_label.custom_minimum_size.x = config.text_width
	_label.size.x = config.text_width
	_label.offset_left = -config.text_width - config.text_margin
	_label.offset_right = -config.text_margin
	_label.offset_top = config.text_top


## Sets the line's text (names already turned into "icon Name").
func set_text(text: String) -> void:
	_text = text
	_label.text = text
	_label.visible = text != ""


func shown_text() -> String:
	return _text


## Puts the marker at `screen_point`. When the point is outside `view` it
## moves to the nearest edge (it never turns).
func _make_marker() -> Node2D:
	var config: Resource = ConfigStore.objective
	if ResourceLoader.exists(TEXTURE_PATH):
		var sprite := Sprite2D.new()
		sprite.texture = load(TEXTURE_PATH)
		sprite.name = "Marker"
		# Scale the picture to the marker size, with its tip at the origin.
		var texture_size: Vector2 = sprite.texture.get_size()
		var factor: float = config.marker_size / maxf(texture_size.x, 1.0)
		sprite.scale = Vector2.ONE * factor
		sprite.offset = Vector2(0.0, -texture_size.y / 2.0)
		return sprite
	var arrow := Polygon2D.new()
	arrow.name = "Marker"
	var size: float = config.marker_size
	# A downward arrow whose tip is at the origin.
	arrow.polygon = PackedVector2Array([Vector2(0, 0), Vector2(-size * 0.5, -size * 0.7), Vector2(-size * 0.2, -size * 0.7), Vector2(-size * 0.2, -size), Vector2(size * 0.2, -size), Vector2(size * 0.2, -size * 0.7), Vector2(size * 0.5, -size * 0.7)])
	arrow.color = config.marker_color
	return arrow


## Shows one marker at each of `points` (screen positions). A point outside
## `view` gets its marker at the screen's edge nearest the point.
func show_markers(points: Array[Vector2], view: Rect2) -> void:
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
