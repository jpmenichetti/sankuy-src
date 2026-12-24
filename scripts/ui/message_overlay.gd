extends CanvasLayer
## Short messages pinned to the top-left of the screen. Persistent messages
## (level errors and warnings) stay until the game restarts and sit above
## transient ones (reload reports, the gold toggle), which fade after the time
## set in config/debug.tres.

## Space kept free above the messages for the corner label, in pixels.
const TOP_OFFSET := 44.0

var _persistent: Array[String] = []
var _transient: Array[Dictionary] = []
var _panel: PanelContainer
var _box: VBoxContainer


func _ready() -> void:
	layer = 100
	_panel = PanelContainer.new()
	_panel.position = Vector2(12, TOP_OFFSET)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box = VBoxContainer.new()
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_box)
	add_child(_panel)
	_refresh()


func _process(delta: float) -> void:
	if _transient.is_empty():
		return
	var seconds: float = ConfigStore.debug.message_seconds
	for entry in _transient:
		entry["age"] += delta
	var before := _transient.size()
	_transient = _transient.filter(func(e: Dictionary) -> bool: return e["age"] < seconds)
	if _transient.size() != before:
		_refresh()


## A message that stays until the game restarts.
func add_persistent(text: String) -> void:
	if text in _persistent:
		return
	_persistent.append(text)
	_refresh()


## A message that fades after a few seconds.
func add_transient(text: String) -> void:
	_transient.append({"text": text, "age": 0.0})
	_refresh()


## Every line currently shown, persistent ones first.
func lines() -> Array[String]:
	var out: Array[String] = []
	out.append_array(_persistent)
	for entry in _transient:
		out.append(entry["text"])
	return out


func clear_all() -> void:
	_persistent.clear()
	_transient.clear()
	_refresh()


func _refresh() -> void:
	if _box == null:
		return
	for child in _box.get_children():
		_box.remove_child(child)
		child.queue_free()
	var shown := lines()
	_panel.visible = not shown.is_empty()
	var style := StyleBoxFlat.new()
	style.bg_color = ConfigStore.debug.overlay_backing_color
	style.set_content_margin_all(8)
	_panel.add_theme_stylebox_override("panel", style)
	for text in shown:
		var label := Label.new()
		label.text = text
		label.add_theme_font_size_override("font_size", ConfigStore.debug.overlay_font_size)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_box.add_child(label)
