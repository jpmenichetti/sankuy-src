extends Control
## The dialog box along the bottom of the screen: the speaker's icon and name,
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


## Shows one line: `speaker` is a term from terms.json (or {} for none) and
## `pieces` the line cut by Terms.split().
func show_line(speaker: Dictionary, pieces: Array[Dictionary]) -> void:
	show_box()
	_clear_options()
	_set_speaker(speaker)
	_text.visible = true
	_text.text = _markup(pieces)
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


func show_box() -> void:
	visible = true
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP


func hide_box() -> void:
	visible = false
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clear_options()


## The speaker's name as shown, or "" for no speaker.
func speaker_text() -> String:
	return _speaker_name.text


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
func _markup(pieces: Array[Dictionary]) -> String:
	var out := ""
	for piece in pieces:
		if piece["kind"] == "text":
			out += _escape(piece["text"])
		else:
			var path := icon_path(piece["id"])
			if path != "":
				var size: int = config.icon_size
				out += "[img=%dx%d]%s[/img] " % [size, size, path]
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
		label.text = _markup(pieces)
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
	_panel.anchor_left = 0.0
	_panel.anchor_right = 1.0
	_panel.anchor_top = 1.0
	_panel.anchor_bottom = 1.0
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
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
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_text)
	_options_box = VBoxContainer.new()
	_options_box.name = "Options"
	_options_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_options_box)
	_tick = AudioStreamPlayer.new()
	_tick.name = "Tick"
	add_child(_tick)


func _apply_config() -> void:
	var margin: float = config.box_margin
	_panel.offset_left = margin
	_panel.offset_right = -margin
	_panel.offset_bottom = -margin
	_panel.offset_top = -margin - config.box_height
	var style := StyleBoxFlat.new()
	style.bg_color = config.box_color
	style.border_color = config.border_color
	style.set_border_width_all(3)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(18)
	_panel.add_theme_stylebox_override("panel", style)
	_text.add_theme_font_size_override("normal_font_size", config.text_size)
	_text.add_theme_color_override("default_color", config.text_color)
	_speaker_name.add_theme_font_size_override("font_size", config.speaker_size)
	_speaker_name.add_theme_color_override("font_color", config.speaker_color)
	_icon_emoji.add_theme_font_size_override("font_size", config.speaker_size)
	_icon_image.custom_minimum_size = Vector2.ONE * config.icon_size
	_speaker_row.add_theme_constant_override("separation", 10)


func _on_panel_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and option_count() == 0:
		advance_requested.emit()


func _play_tick() -> void:
	_tick.stream = Sounds.stream("text_tick")
	_tick.volume_db = ConfigStore.sound.master_volume_db + config.tick_volume_db
	_tick.play()
