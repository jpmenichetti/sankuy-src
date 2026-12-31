extends Control
## The icon and name above each named person Ulun is looking at from close by.
## The game says who qualifies; this fades the labels in and out.

const TalkPrompt := preload("res://scripts/ui/talk_prompt.gd")

var config: Resource

var _labels := {}


func _ready() -> void:
	if config == null:
		config = ConfigStore.npc
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## `wanted` maps a person's instance ID to {"point": Vector2, "who": Dictionary}
## (a term: id, name, icon). `dropped` IDs lose their label at once.
func update(wanted: Dictionary, delta: float, dropped: Array = []) -> void:
	for key in wanted:
		if not _labels.has(key):
			var label := TalkPrompt.new()
			label.pointed = false
			add_child(label)
			label.modulate.a = 0.0
			_labels[key] = label
	var step: float = 1.0 if config.label_fade_seconds <= 0.0 else delta / config.label_fade_seconds
	for key in _labels.keys():
		var label: Control = _labels[key]
		if key in dropped:
			label.modulate.a = 0.0
		elif wanted.has(key):
			label.show_name(wanted[key]["point"], config.prompt_size, wanted[key]["who"])
			label.modulate.a = move_toward(label.modulate.a, 1.0, step)
		else:
			label.modulate.a = move_toward(label.modulate.a, 0.0, step)
		if not wanted.has(key) and label.modulate.a <= 0.0:
			_labels.erase(key)
			label.queue_free()


func clear() -> void:
	for label: Control in _labels.values():
		label.queue_free()
	_labels.clear()


## The names on screen, faded ones included.
func shown_names() -> Array[String]:
	var out: Array[String] = []
	for label: Control in _labels.values():
		if label.modulate.a > 0.0:
			out.append(label.shown_name())
	return out


## The screen areas the labels cover, for the red marker to stay above.
func areas() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for label: Control in _labels.values():
		if label.modulate.a > 0.0:
			out.append(label.area())
	return out
