extends Control
## The character library: names on the left, and for the chosen one a
## portrait, what the name means and what Ulun has learned so far. Works out
## what to show from the story flags when it is built.
##
## Two focus regions: the list of names, and the text. Up and down move
## within the region you are in; right or accept goes from the list into the
## text, left or back returns to the list.

signal back_requested

const Terms := preload("res://scripts/dialog/terms.gd")
const DialogBox := preload("res://scripts/ui/dialog_box.gd")
const PICTURE_DIR := "res://assets/illustrations/"
const CHARACTER_DIR := "res://assets/characters/"

var _cfg: Resource
var _entries: Array[Dictionary] = []
var _buttons: Array[Button] = []
var _list: VBoxContainer
var _portrait: TextureRect
var _plain_portrait: ColorRect
var _title: Label
var _title_icon: TextureRect
var _meaning: Label
var _text: RichTextLabel
var _empty: Label
var _selected := -1
## For tests: what the screen decided to show.
var shown_names: Array[String] = []
var portrait_kind := "" # "illustration", "character" or "plain"


func setup(cfg: Resource, book: RefCounted, story: RefCounted) -> void:
	_cfg = cfg
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_entries = book.visible_entries(story)
	for entry in _entries:
		shown_names.append(entry["name"])
	var margin: float = cfg.screen_margin
	var root := HBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, int(margin))
	root.add_theme_constant_override("separation", _cfg.panel_padding + 4)
	add_child(root)
	root.add_child(_build_list())
	root.add_child(_build_page())
	if _entries.is_empty():
		_empty.visible = true
	else:
		_select(0)


func focus_first() -> void:
	if not _buttons.is_empty():
		_buttons[maxi(_selected, 0)].grab_focus()
	else:
		_back_button().grab_focus()


## The text region has the focus.
func text_has_focus() -> bool:
	return _text.has_focus()


## The name shown on the page, or "".
func selected_name() -> String:
	return _entries[_selected]["name"] if _selected >= 0 else ""


## The page's paragraphs as plain text, for tests.
func page_text() -> String:
	return _text.get_parsed_text()


func _build_list() -> Control:
	var holder := VBoxContainer.new()
	holder.custom_minimum_size.x = size_hint_width()
	holder.add_theme_constant_override("separation", _cfg.row_spacing)
	var heading := Label.new()
	heading.text = "Library"
	heading.add_theme_font_size_override("font_size", _cfg.title_size)
	heading.add_theme_color_override("font_color", _cfg.highlight_color)
	holder.add_child(heading)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", _cfg.row_spacing)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(_list)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.add_child(scroll)
	for i in _entries.size():
		var button := Button.new()
		var icon := _name_icon(_entries[i]["id"])
		if icon != null:
			button.text = _entries[i]["name"]
			button.icon = icon
			button.expand_icon = false
			button.add_theme_constant_override("icon_max_width", _icon_size(_cfg.item_size))
		else:
			button.text = "%s  %s" % [_entries[i]["icon"], _entries[i]["name"]]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.flat = true
		button.focus_mode = Control.FOCUS_ALL
		button.add_theme_font_size_override("font_size", _cfg.item_size)
		button.add_theme_color_override("font_color", _cfg.text_color)
		button.add_theme_color_override("font_focus_color", _cfg.highlight_color)
		button.add_theme_color_override("font_hover_color", _cfg.highlight_color)
		button.focus_entered.connect(_select.bind(i))
		button.pressed.connect(_enter_text)
		button.gui_input.connect(_on_list_input)
		_list.add_child(button)
		_buttons.append(button)
	var back := Button.new()
	back.name = "Back"
	back.text = "Back"
	back.flat = true
	back.add_theme_font_size_override("font_size", _cfg.item_size)
	back.add_theme_color_override("font_color", _cfg.text_color)
	back.add_theme_color_override("font_focus_color", _cfg.highlight_color)
	back.pressed.connect(back_requested.emit)
	holder.add_child(back)
	return holder


func size_hint_width() -> float:
	return maxf(size.x, _cfg.reference_width) * _cfg.list_share


func _back_button() -> Button:
	return find_child("Back", true, false) as Button


func _build_page() -> Control:
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", _cfg.row_spacing)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", _cfg.panel_padding)
	top.custom_minimum_size.y = maxf(size.y, _cfg.reference_height) * _cfg.portrait_share
	page.add_child(top)
	var frame := Control.new()
	frame.custom_minimum_size.x = top.custom_minimum_size.y * _cfg.portrait_aspect
	top.add_child(frame)
	_portrait = TextureRect.new()
	_portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	frame.add_child(_portrait)
	_plain_portrait = ColorRect.new()
	_plain_portrait.color = _cfg.plain_portrait_color
	_plain_portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.add_child(_plain_portrait)
	var names := VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_child(names)
	var title_row := HBoxContainer.new()
	names.add_child(title_row)
	_title_icon = TextureRect.new()
	_title_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_title_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_title_icon.custom_minimum_size = Vector2.ONE * _icon_size(_cfg.title_size + 8)
	title_row.add_child(_title_icon)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", _cfg.title_size + 8)
	_title.add_theme_color_override("font_color", _cfg.highlight_color)
	title_row.add_child(_title)
	_meaning = Label.new()
	_meaning.add_theme_font_size_override("font_size", _cfg.text_size)
	_meaning.add_theme_color_override("font_color", _cfg.text_color)
	names.add_child(_meaning)
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.fit_content = false
	_text.scroll_active = true
	_text.focus_mode = Control.FOCUS_ALL
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.add_theme_font_size_override("normal_font_size", _cfg.text_size)
	_text.add_theme_font_size_override("bold_font_size", _cfg.text_size)
	_text.add_theme_color_override("default_color", _cfg.text_color)
	_text.gui_input.connect(_on_text_input)
	page.add_child(_text)
	_empty = Label.new()
	_empty.text = "Nothing in the library yet."
	_empty.visible = false
	page.add_child(_empty)
	return page


func _select(index: int) -> void:
	if index == _selected or index < 0 or index >= _entries.size():
		return
	_selected = index
	var entry: Dictionary = _entries[index]
	_title_icon.texture = _name_icon(entry["id"])
	_title_icon.visible = _title_icon.texture != null
	_title.text = entry["name"] if _title_icon.visible else "%s %s" % [entry["icon"], entry["name"]]
	_meaning.text = "“%s”" % entry["meaning"] if entry["meaning"] != "" else ""
	_set_portrait(entry)
	_text.clear()
	var first := true
	for paragraph in entry["paragraphs"]:
		if not first:
			_text.newline()
			_text.newline()
		first = false
		for piece in paragraph:
			if piece["kind"] == "name":
				_text.push_bold()
				_text.push_color(_cfg.highlight_color)
				var icon := _name_icon(piece["id"])
				if icon != null:
					var size := _icon_size(_cfg.text_size)
					_text.add_image(icon, size, size)
					_text.add_text(" " + piece["name"])
				else:
					_text.add_text("%s %s" % [piece["icon"], piece["name"]])
				_text.pop()
				_text.pop()
			else:
				_text.add_text(piece["text"])
	_text.scroll_to_line(0)


## The drawn icon of a name, or null while only its emoji exists.
func _name_icon(id: String) -> Texture2D:
	var path: String = DialogBox.icon_path(id)
	return load(path) if path != "" else null


func _icon_size(font_size: int) -> int:
	return roundi(font_size * _cfg.name_icon_scale)


func _set_portrait(entry: Dictionary) -> void:
	var path: String = PICTURE_DIR + entry["picture"] + ".png"
	var fallback: String = CHARACTER_DIR + Terms.slug(entry["id"]) + "_front.png"
	_portrait.texture = null
	if entry["picture"] != "" and ResourceLoader.exists(path):
		_portrait.texture = load(path)
		portrait_kind = "illustration"
	elif ResourceLoader.exists(fallback):
		_portrait.texture = load(fallback)
		portrait_kind = "character"
	else:
		portrait_kind = "plain"
	_plain_portrait.visible = portrait_kind == "plain"


func _enter_text() -> void:
	_text.grab_focus()


func _on_list_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_right"):
		_enter_text()
		accept_event()


func _on_text_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause") or event.is_action_pressed("menu_back"):
		_buttons[_selected].grab_focus()
		_text.accept_event()
