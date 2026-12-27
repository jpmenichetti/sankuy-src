extends PanelContainer
## The prompt that floats over the villager Ulun can talk to, or the thing he can
## use, with a word for what Interact does ("Talk", "Open"): a rounded
## gold-edged bubble with the button as a round badge ("E" for keyboard and
## mouse, "A" for the gamepad), a little pointer and a gentle bob.

const GOLD := Color(1.0, 0.85, 0.45)

var _badge: Label
var _word: Label
var _pointer: Polygon2D
var _time := 0.0
var _anchor := Vector2.ZERO
var _size_px := 22


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.06, 0.09, 0.9)
	style.border_color = GOLD
	style.set_border_width_all(3)
	style.set_corner_radius_all(20)
	style.content_margin_left = 8
	style.content_margin_right = 18
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	var badge_panel := PanelContainer.new()
	badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var badge_style := StyleBoxFlat.new()
	badge_style.bg_color = GOLD
	badge_style.set_corner_radius_all(100)
	badge_style.content_margin_left = 11
	badge_style.content_margin_right = 11
	badge_style.content_margin_top = 2
	badge_style.content_margin_bottom = 2
	badge_panel.add_theme_stylebox_override("panel", badge_style)
	row.add_child(badge_panel)
	_badge = Label.new()
	_badge.add_theme_color_override("font_color", Color(0.1, 0.07, 0.03))
	badge_panel.add_child(_badge)
	_word = Label.new()
	_word.text = "Talk"
	_word.add_theme_color_override("font_color", Color(0.98, 0.95, 0.88))
	row.add_child(_word)
	_pointer = Polygon2D.new()
	_pointer.color = GOLD
	add_child(_pointer)
	_pointer.top_level = true
	_apply_size()


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	reset_size()
	var bob := sin(_time * 4.0) * 3.0
	global_position = _anchor + Vector2(-size.x / 2.0, -size.y - 14.0 + bob)
	var tip := _anchor + Vector2(0, bob)
	var base_y := global_position.y + size.y - 2.0
	_pointer.polygon = PackedVector2Array([Vector2(tip.x - 9, base_y), Vector2(tip.x + 9, base_y), Vector2(tip.x, tip.y - 3.0)])
	_pointer.visible = true


## Shows the prompt with its pointer at `screen_point`. `gamepad` picks the
## button letter and `word` says what the button does.
func show_at(screen_point: Vector2, gamepad: bool, font_size: int, word := "Talk") -> void:
	_word.text = word
	_anchor = screen_point
	_badge.text = "A" if gamepad else "E"
	if font_size != _size_px:
		_size_px = font_size
		_apply_size()
	visible = true


func hide_prompt() -> void:
	visible = false
	if _pointer:
		_pointer.visible = false


func shown_word() -> String:
	return _word.text


func button_letter() -> String:
	return _badge.text


func _apply_size() -> void:
	_badge.add_theme_font_size_override("font_size", _size_px)
	_word.add_theme_font_size_override("font_size", _size_px)
