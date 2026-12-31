extends Control
## The first time someone speaks, their icon pops up over their head, a little
## larger, and moves into the bubble beside their name.

signal done

## Returns the screen point above the speaker.
var from := Callable()
## Returns the screen area of the bubble's icon.
var to := Callable()
var config: Resource
var time := 0.0

var _icon: Control


## `path` is the icon's picture, or "" to show `emoji`.
func setup(path: String, emoji: String) -> void:
	if config == null:
		config = ConfigStore.dialog
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if path != "":
		var picture := TextureRect.new()
		picture.texture = load(path)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_icon = picture
	else:
		var label := Label.new()
		label.text = emoji
		label.add_theme_font_size_override("font_size", config.speaker_icon_size)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_icon = label
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_icon)
	_place()


func _process(delta: float) -> void:
	advance(delta)


func advance(delta: float) -> void:
	time += delta
	if time >= config.icon_pop_seconds:
		finish()
	else:
		_place()


func finish() -> void:
	if is_queued_for_deletion():
		return
	done.emit()
	queue_free()


## The first half grows over the head; the second travels into the bubble.
func _place() -> void:
	var share: float = clampf(time / maxf(config.icon_pop_seconds, 0.001), 0.0, 1.0)
	var target: Rect2 = to.call()
	var big: float = target.size.y * config.icon_pop_scale
	var side := big * ease(clampf(share / 0.25, 0.0, 1.0), 0.4)
	var travel: float = smoothstep(0.5, 1.0, share)
	var head: Vector2 = from.call() - Vector2(0.0, big * 0.6)
	var centre: Vector2 = head.lerp(target.get_center(), travel)
	side = lerpf(side, target.size.y, travel)
	_icon.size = Vector2.ONE * side
	_icon.position = centre - _icon.size / 2.0
