extends Control
## The valley map: the picture, drifting clouds over everything the story hasn't
## lifted, the places Ulun knows by name, and a marker where he is. All of it
## is worked out from the story flags when the screen is built.

signal back_requested

const FogLayer := preload("res://scripts/ui/fog_layer.gd")
const DialogBox := preload("res://scripts/ui/dialog_box.gd")
const PICTURE_DIR := "res://assets/illustrations/"
const MARKER_PICTURE := "res://assets/ui/icon_ulun.png"
## Used when the map picture is missing.
const FALLBACK_ASPECT := 1.5

var _cfg: Resource
var _canvas: Control
var _aspect := FALLBACK_ASPECT
var _pins: Array[Dictionary] = []
var _back: Button
## What the screen decided to show, for tests: area ids with fog lifted, and the
## place names drawn.
var lifted: Array[String] = []
var place_names: Array[String] = []
var marker_at := Vector2(-1, -1)
var used_fallback := false


func setup(cfg: Resource, valley: RefCounted, story: RefCounted, terms: RefCounted, current_map: String) -> void:
	_cfg = cfg
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var title := Label.new()
	title.text = "Map"
	title.add_theme_font_size_override("font_size", cfg.title_size)
	title.add_theme_color_override("font_color", cfg.highlight_color)
	title.position = Vector2(cfg.screen_margin, cfg.screen_margin * 0.4)
	add_child(title)
	_canvas = Control.new()
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_canvas)
	_add_picture(valley.picture)
	lifted = valley.lifted_ids(story)
	var fog := FogLayer.new()
	fog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas.add_child(fog)
	fog.show_fog(valley.clear_patches(story), _aspect, cfg)
	for place in valley.places(story):
		_add_place(place, terms)
	var area: Dictionary = valley.area_for_map(current_map)
	if not area.is_empty() and area["marker"] != null:
		_add_marker(area["marker"])
	_back = Button.new()
	_back.text = "Back"
	_back.flat = true
	_back.add_theme_font_size_override("font_size", cfg.item_size)
	_back.add_theme_color_override("font_color", cfg.text_color)
	_back.add_theme_color_override("font_focus_color", cfg.highlight_color)
	_back.pressed.connect(back_requested.emit)
	add_child(_back)
	resized.connect(_layout)
	_layout()


func focus_first() -> void:
	_back.grab_focus()


func _add_picture(picture: String) -> void:
	var path := PICTURE_DIR + picture + ".png"
	var holder: Control
	if picture != "" and ResourceLoader.exists(path):
		var rect := TextureRect.new()
		rect.texture = load(path)
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_SCALE
		var size: Vector2 = rect.texture.get_size()
		_aspect = size.x / size.y
		holder = rect
	else:
		used_fallback = true
		var plain := ColorRect.new()
		plain.color = _cfg.map_fallback_color
		holder = plain
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(holder)


func _add_place(place: Dictionary, terms: RefCounted) -> void:
	var name_text: String = place["label"]
	var icon_id: String = place["icon"]
	var emoji := "📍"
	if place["term"] != "" and terms.terms.has(place["term"]):
		var term: Dictionary = terms.terms[place["term"]]
		name_text = term["name"]
		emoji = term["icon"]
		icon_id = place["term"]
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 6)
	var picture_path: String = DialogBox.icon_path(icon_id) if icon_id != "" else ""
	if picture_path != "":
		var icon := TextureRect.new()
		icon.texture = load(picture_path)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(_cfg.place_icon_size, _cfg.place_icon_size)
		row.add_child(icon)
	else:
		var glyph := Label.new()
		glyph.text = emoji
		glyph.add_theme_font_size_override("font_size", _cfg.place_icon_size)
		row.add_child(glyph)
	var label := Label.new()
	label.text = name_text
	label.add_theme_font_size_override("font_size", _cfg.text_size)
	label.add_theme_color_override("font_color", _cfg.place_label_color)
	label.add_theme_color_override("font_outline_color", _cfg.place_outline_color)
	label.add_theme_constant_override("outline_size", 6)
	row.add_child(label)
	if not place["visited"]:
		row.modulate.a = _cfg.named_place_alpha
	_canvas.add_child(row)
	_pins.append({"node": row, "at": place["at"]})
	place_names.append(name_text)


func _add_marker(at: Vector2) -> void:
	var marker := TextureRect.new()
	marker.texture = load(MARKER_PICTURE) if ResourceLoader.exists(MARKER_PICTURE) else null
	marker.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	marker.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	marker.custom_minimum_size = Vector2(_cfg.marker_size, _cfg.marker_size)
	marker.size = marker.custom_minimum_size
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(marker)
	_pins.append({"node": marker, "at": at})
	marker_at = at


## Fits the picture inside the window with a margin, then puts every pin on it.
func _layout() -> void:
	if _canvas == null:
		return
	var margin: float = _cfg.screen_margin
	var room := size - Vector2(margin * 2.0, margin * 2.0 + _cfg.item_size)
	room = room.max(Vector2.ONE)
	var fitted := Vector2(room.x, room.x / _aspect)
	if fitted.y > room.y:
		fitted = Vector2(room.y * _aspect, room.y)
	_canvas.size = fitted
	_canvas.position = Vector2((size.x - fitted.x) * 0.5, margin * 0.4 + _cfg.title_size + 8.0)
	for pin in _pins:
		var node: Control = pin["node"]
		var own := node.get_combined_minimum_size().max(node.size)
		var spot := Vector2(pin["at"].x * fitted.x, pin["at"].y * fitted.y) - own * 0.5
		node.position = spot.clamp(Vector2.ZERO, (fitted - own).max(Vector2.ZERO))
	_back.position = Vector2(margin, size.y - margin * 0.5 - _cfg.item_size - 12.0)
