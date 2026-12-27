extends HBoxContainer
## Ulun's hearts as a row of icons in the corner. Uses assets/ui/heart_full.png
## and heart_empty.png when they exist, and plain shapes otherwise.

const FULL_PATH := "res://assets/ui/heart_full.png"
const EMPTY_PATH := "res://assets/ui/heart_empty.png"
const ICON_SIZE := Vector2(32, 32)
const FULL_COLOR := Color(0.85, 0.15, 0.2)
const EMPTY_COLOR := Color(0.3, 0.26, 0.24)

var _full: Texture2D
var _empty: Texture2D
var _shown := -1
## Icons that just filled and still pop: index -> seconds left.
var _pops := {}


func _ready() -> void:
	if ResourceLoader.exists(FULL_PATH):
		_full = load(FULL_PATH)
	if ResourceLoader.exists(EMPTY_PATH):
		_empty = load(EMPTY_PATH)


## Shows `hearts` full icons followed by empty ones up to `max_hearts`.
func show_hearts(hearts: int, max_hearts: int) -> void:
	if _shown >= 0:
		for i in range(_shown, hearts):
			_pops[i] = ConfigStore.chest.pop_seconds
	_shown = hearts
	for child in get_children():
		remove_child(child)
		child.queue_free()
	for i in max_hearts:
		var full := i < hearts
		var icon: Control
		var texture := _full if full else _empty
		if texture:
			var rect := TextureRect.new()
			rect.texture = texture
			rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon = rect
		else:
			var shape := ColorRect.new()
			shape.color = FULL_COLOR if full else EMPTY_COLOR
			icon = shape
		icon.custom_minimum_size = ICON_SIZE
		icon.set_meta("full", full)
		add_child(icon)


func _process(delta: float) -> void:
	for i in _pops.keys():
		_pops[i] -= delta
		var left: float = maxf(_pops[i], 0.0)
		if i < get_child_count():
			var icon: Control = get_child(i)
			icon.pivot_offset = icon.size / 2.0
			icon.scale = Vector2.ONE * (1.0 + ConfigStore.chest.pop_size * left / maxf(ConfigStore.chest.pop_seconds, 0.001))
		if left <= 0.0:
			_pops.erase(i)


## The middle of the place where one more heart would go, on screen.
func next_spot() -> Vector2:
	var step := ICON_SIZE.x + get_theme_constant("separation")
	return global_position + Vector2(step * get_child_count() + ICON_SIZE.x / 2.0, ICON_SIZE.y / 2.0)


func full_count() -> int:
	return get_children().filter(func(c: Node) -> bool: return c.get_meta("full")).size()


func empty_count() -> int:
	return get_children().filter(func(c: Node) -> bool: return not c.get_meta("full")).size()
