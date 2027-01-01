extends Control
## A speech bubble over whoever is talking: the speaker's icon and name,
## the line typed out letter by letter with name icons inside it, and the
## options of a choice. It only shows what the dialog runner tells it to and
## says when a line has finished typing, a click asked to go on, or an option
## was picked.
##
## An icon is the image assets/ui/icon_<name>.png when one exists, and the
## emoji from dialog/terms.json otherwise. Text from the files is escaped
## before markup is added, so a "[" in a line can't break the box.

const Terms := preload("res://scripts/dialog/terms.gd")
const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")
const ICON_DIR := "res://assets/ui/"
const SETTLE_FRAMES := 3
const PLACE_FRAMES := 2

## The typed line is complete (typed out, or finished early).
signal line_finished
## The player clicked the box: go on, or finish the line.
signal advance_requested
## A choice option was picked, by position in the list.
signal choice_picked(index: int)

var config: Resource

var _panel: PanelContainer
var _speaker_row: HBoxContainer
var _icon_image: TextureRect
var _icon_emoji: Label
var _speaker_name: Label
var _text: RichTextLabel
var _options_box: VBoxContainer
var _tick: AudioStreamPlayer
var _hint: Label
var _pointer: Polygon2D
## Where the bubble's pointer aims, in screen pixels (set by the game every
## frame from the speaker's head). Unset, the bubble sits at the bottom.
var _anchor := Vector2.INF
## The part of the screen the bubble must not cover (set by the game every
## frame while the spirit shows). Empty: only the anchor counts.
var _clear_area := Rect2()
## A larger area to stay off too, when there is room.
var _wider_area := Rect2()
## Which side of the clear area the bubble is on. It is picked while a new line
## settles into its size (a few frames) and then kept, so the bubble does not
## jump while the camera moves a little.
var _below := false
var _settling := 0
## Frames left before a bubble that just opened is drawn: until then it has
## neither its size nor its place over the speaker.
var _unplaced := 0

var _typed := 0.0
var _total := 0
var _finished := true
var _last_tick := 0
var _options: Array[Label] = []
var _highlight := 0


func _ready() -> void:
	if config == null:
		config = ConfigStore.dialog
	_build()
	config.changed.connect(_apply_config)
	_apply_config()


func _process(delta: float) -> void:
	if visible:
		advance(delta)
		_place()
		_unplaced = maxi(_unplaced - 1, 0)
		modulate.a = 0.0 if _unplaced > 0 else 1.0


## Shows one line: `speaker` is a term from terms.json (or {} for none) and
## `pieces` the line cut by Terms.split().
func show_line(speaker: Dictionary, pieces: Array[Dictionary]) -> void:
	show_box()
	_clear_options()
	_set_speaker(speaker)
	_text.visible = true
	_text.text = markup(pieces, config.icon_size)
	_text.visible_characters = 0
	_total = _text.get_total_character_count()
	_typed = 0.0
	_last_tick = 0
	_finished = false
	if config.characters_per_second <= 0.0 or _total == 0:
		finish()


## Types the line forward by `delta` seconds.
func advance(delta: float) -> void:
	if _finished:
		return
	_typed += delta * config.characters_per_second
	_text.visible_characters = mini(int(_typed), _total)
	var ticks: int = int(_typed / config.tick_every_characters)
	if ticks > _last_tick:
		_last_tick = ticks
		_play_tick()
	if int(_typed) >= _total:
		finish()


## Shows the whole line at once and says it is finished.
func finish() -> void:
	_text.visible_characters = -1
	if not _finished:
		_finished = true
		line_finished.emit()


func is_finished() -> bool:
	return _finished


## Aims the bubble's pointer at a screen point (the top of a speaker's head).
func point_at(screen_point: Vector2) -> void:
	# A speaker off screen is heard from that edge.
	var margin: Vector2 = Vector2.ONE * config.box_margin
	_anchor = screen_point.clamp(margin, (get_viewport_rect().size - margin).max(margin))


## Keeps the bubble off this part of the screen: above it, or below when it
## does not fit above. An empty area puts the bubble right over the anchor.
## `wider` is kept clear instead when the bubble fits above or below it.
func keep_clear(area: Rect2, wider := Rect2()) -> void:
	_clear_area = area
	_wider_area = wider


## Says how to continue: the keys for the keyboard and mouse, or the gamepad's.
func set_hint(gamepad: bool) -> void:
	_hint.text = "Cross (A): next   Options (Start): skip scene" if gamepad else "E or click: next   Esc: skip scene"


func show_box() -> void:
	if not visible:
		_unplaced = PLACE_FRAMES
		modulate.a = 0.0
	visible = true
	_settling = SETTLE_FRAMES
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP


func hide_box() -> void:
	visible = false
	_anchor = Vector2.INF
	_clear_area = Rect2()
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clear_options()


## The speaker's name as shown, or "" for no speaker.
func speaker_text() -> String:
	return _speaker_name.text


## The screen area of the icon beside the speaker's name.
func speaker_icon_area() -> Rect2:
	var icon: Control = _icon_image if _icon_image.visible else _icon_emoji
	return Rect2(icon.global_position, icon.size)


## Hidden while the icon is still on its way from the speaker's head.
func set_speaker_icon_shown(shown: bool) -> void:
	_icon_image.self_modulate.a = 1.0 if shown else 0.0
	_icon_emoji.self_modulate.a = 1.0 if shown else 0.0


## True when the speaker's icon is a picture and not an emoji.
func speaker_icon_is_image() -> bool:
	return _icon_image.visible


## The speaker's emoji icon, or "" when a picture shows instead.
func speaker_icon_emoji() -> String:
	return _icon_emoji.text if _icon_emoji.visible else ""


## The line without markup, as the reader sees it.
func plain_text() -> String:
	return _text.get_parsed_text()


## How many characters of the line are showing now.
func visible_character_count() -> int:
	return _total if _text.visible_characters < 0 else _text.visible_characters


func total_character_count() -> int:
	return _total


## The path of the picture used for a name's icon, or "" when there is none.
static func icon_path(id: String) -> String:
	var path := ICON_DIR + "icon_%s.png" % Terms.slug(id)
	return path if ResourceLoader.exists(path) else ""


func _set_speaker(speaker: Dictionary) -> void:
	_speaker_row.visible = not speaker.is_empty()
	if speaker.is_empty():
		return
	_speaker_name.text = speaker["name"]
	var path := icon_path(speaker["id"])
	_icon_image.visible = path != ""
	_icon_emoji.visible = path == ""
	if path != "":
		_icon_image.texture = load(path)
	else:
		_icon_emoji.text = speaker["icon"]


## BBCode for the pieces: names get their icon (a picture or the emoji) in
## front, and the plain text is escaped.
static func markup(pieces: Array[Dictionary], icon_size: int) -> String:
	var out := ""
	for piece in pieces:
		if piece["kind"] == "text":
			out += _escape(piece["text"])
		else:
			var path := icon_path(piece["id"])
			if path != "":
				out += "[img=%dx%d]%s[/img] " % [icon_size, icon_size, path]
			elif piece["icon"] != "":
				out += piece["icon"] + " "
			out += _escape(piece["name"])
	return out


static func _escape(text: String) -> String:
	return text.replace("[", "[lb]")


# --- choices ---

## Shows the options of a choice, the first one highlighted.
func show_choice(labels: Array[Array]) -> void:
	show_box()
	_set_speaker({})
	_text.visible = false
	_finished = true
	_clear_options()
	for pieces in labels:
		var label := RichTextLabel.new()
		label.bbcode_enabled = true
		label.fit_content = true
		label.scroll_active = false
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.mouse_filter = Control.MOUSE_FILTER_STOP
		label.text = markup(pieces, config.icon_size)
		_options_box.add_child(label)
	_highlight = 0
	_restyle_options()
	for i in _options_box.get_child_count():
		var label: Control = _options_box.get_child(i)
		label.mouse_entered.connect(func() -> void: highlight(i))
		label.gui_input.connect(func(event: InputEvent) -> void: _on_option_input(event, i))


func highlight(index: int) -> void:
	if _options_box.get_child_count() == 0:
		return
	_highlight = clampi(index, 0, _options_box.get_child_count() - 1)
	_restyle_options()


func move_highlight(step: int) -> void:
	var count := _options_box.get_child_count()
	if count > 0:
		highlight(posmod(_highlight + step, count))


func highlighted() -> int:
	return _highlight


func option_count() -> int:
	return _options_box.get_child_count()


## The option texts as shown, without markup.
func option_texts() -> Array[String]:
	var out: Array[String] = []
	for child in _options_box.get_children():
		out.append((child as RichTextLabel).get_parsed_text())
	return out


func _on_option_input(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		choice_picked.emit(index)


func _restyle_options() -> void:
	for i in _options_box.get_child_count():
		var label: RichTextLabel = _options_box.get_child(i)
		var chosen := i == _highlight
		label.add_theme_font_size_override("normal_font_size", config.text_size)
		label.add_theme_color_override("default_color", config.choice_highlight_color if chosen else config.choice_color)
		label.modulate = Color.WHITE if chosen else Color(1, 1, 1, 0.75)
		if label.text.begins_with("> "):
			label.text = label.text.substr(2)
		if chosen:
			label.text = "> " + label.text


func _clear_options() -> void:
	for child in _options_box.get_children():
		_options_box.remove_child(child)
		child.queue_free()


# --- building ---

func _build() -> void:
	_panel = PanelContainer.new()
	_panel.name = "Panel"
	_panel.gui_input.connect(_on_panel_input)
	add_child(_panel)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(column)
	_speaker_row = HBoxContainer.new()
	_speaker_row.name = "Speaker"
	_speaker_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_speaker_row)
	_icon_image = TextureRect.new()
	_icon_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speaker_row.add_child(_icon_image)
	_icon_emoji = Label.new()
	_speaker_row.add_child(_icon_emoji)
	_speaker_name = Label.new()
	_speaker_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speaker_row.add_child(_speaker_name)
	_text = RichTextLabel.new()
	_text.name = "Text"
	_text.bbcode_enabled = true
	_text.scroll_active = false
	_text.fit_content = true
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_text)
	_options_box = VBoxContainer.new()
	_options_box.name = "Options"
	_options_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_options_box)
	_hint = Label.new()
	_hint.name = "Hint"
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint.modulate = Color(1, 1, 1, 0.6)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_hint)
	set_hint(false)
	_pointer = Polygon2D.new()
	_pointer.name = "Pointer"
	_pointer.top_level = true
	add_child(_pointer)
	_tick = AudioStreamPlayer.new()
	_tick.name = "Tick"
	_tick.bus = &"Sounds"
	add_child(_tick)


func _apply_config() -> void:
	_panel.custom_minimum_size.x = config.bubble_width
	var style := StyleBoxFlat.new()
	style.bg_color = config.box_color
	style.border_color = config.border_color
	style.set_border_width_all(3)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(16)
	_panel.add_theme_stylebox_override("panel", style)
	_pointer.color = config.border_color
	_text.add_theme_font_size_override("normal_font_size", config.text_size)
	_text.add_theme_color_override("default_color", config.text_color)
	_speaker_name.add_theme_font_size_override("font_size", config.speaker_size)
	_speaker_name.add_theme_color_override("font_color", config.speaker_color)
	_icon_emoji.add_theme_font_size_override("font_size", roundi(config.speaker_icon_size * 0.85))
	_hint.add_theme_font_size_override("font_size", config.hint_size)
	_icon_image.custom_minimum_size = Vector2.ONE * config.speaker_icon_size
	_speaker_row.add_theme_constant_override("separation", 10)


## Puts the bubble above the anchor (or at the bottom with no anchor), kept on
## screen, with its pointer aimed at the anchor.
func _place() -> void:
	_panel.reset_size()
	var screen := get_viewport_rect().size
	var margin: float = config.box_margin
	var panel_size := _panel.size
	var pointer_h: float = config.pointer_height
	if _anchor == Vector2.INF:
		_panel.position = Vector2((screen.x - panel_size.x) / 2.0, screen.y - panel_size.y - margin)
		_pointer.visible = false
		return
	var left := clampf(_anchor.x - panel_size.x / 2.0, margin, maxf(margin, screen.x - panel_size.x - margin))
	if _clear_area.has_area():
		var area := _clear_area
		if _wider_area.has_area() and _fits(_wider_area, panel_size, screen):
			area = _wider_area
		_place_clear(area, left, panel_size, screen)
		return
	var top := maxf(margin, _anchor.y - config.bubble_gap - pointer_h - panel_size.y)
	_panel.position = Vector2(left, top)
	_draw_pointer(left, top + panel_size.y - 2.0, top + panel_size.y + pointer_h)


## True when the bubble and its pointer fit above or below `area`.
func _fits(area: Rect2, panel_size: Vector2, screen: Vector2) -> bool:
	var taken: float = config.bubble_gap + config.pointer_height + panel_size.y
	return taken <= area.position.y or taken <= screen.y - config.box_margin - area.end.y


## Above the clear area when the bubble fits there, else below it with the
## pointer turned up. If it fits nowhere, on the side with more room. Once
## picked, a side is kept for the line unless the bubble no longer fits there.
func _place_clear(area: Rect2, left: float, panel_size: Vector2, screen: Vector2) -> void:
	var margin: float = config.box_margin
	var pointer_h: float = config.pointer_height
	var taken: float = config.bubble_gap + pointer_h + panel_size.y
	var room_above := area.position.y - margin
	var room_below := screen.y - margin - area.end.y
	var below := taken > room_above and (taken <= room_below or room_below > room_above)
	# Above, it may use up the screen margin before it has to move.
	var still_fits := taken <= room_below if _below else taken <= room_above + margin
	if _settling > 0 or not still_fits:
		_below = below
	_settling = maxi(_settling - 1, 0)
	if not _below:
		var top := maxf(0.0, area.position.y - taken)
		_panel.position = Vector2(left, top)
		# The tip goes on to the speaker when the bubble is higher up, off the wider area.
		_draw_pointer(left, top + panel_size.y - 2.0, maxf(top + panel_size.y + pointer_h, _clear_area.position.y - config.bubble_gap))
	else:
		var top := minf(screen.y - margin - panel_size.y, area.end.y + config.bubble_gap + pointer_h)
		_panel.position = Vector2(left, top)
		_draw_pointer(left, top + 2.0, minf(top - pointer_h, _clear_area.end.y + config.bubble_gap))


## A triangle from the bubble's edge to a tip under (or over) the anchor.
func _draw_pointer(left: float, base_y: float, tip_y: float) -> void:
	var x := clampf(_anchor.x, left + 24.0, left + _panel.size.x - 24.0)
	_pointer.polygon = PackedVector2Array([Vector2(x - 12.0, base_y), Vector2(x + 12.0, base_y), Vector2(x, tip_y)])
	_pointer.visible = true


func _on_panel_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and option_count() == 0:
		advance_requested.emit()


func _play_tick() -> void:
	_tick.stream = Sounds.stream("text_tick")
	_tick.volume_db = ConfigStore.sound.master_volume_db + config.tick_volume_db
	_tick.play()
