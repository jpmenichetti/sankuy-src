extends Node
## Test-only keys for playtests, on only while dev_tools_enabled is true in
## config/debug.tres:
##   F3 (debug_far_sight)         switches daylight's sight to the horizon off and on
##   F4 (debug_blur)              tries the next blur strength outside the cone
##   F5 (debug_reload)            reloads the config and dialog files while the game runs
##   F6 (debug_next_map)          jumps to the next map in dev_maps
##   F7 (debug_toggle_sword)      gives or takes away the sword
##   F8 (debug_next_part)         jumps to the next part of the chapter
##   F9 (debug_shrine)            starts inside the shrine
##   G or Back (debug_toggle_gold) previews the gold cone

## Emitted when the gold preview is switched on or off.
signal gold_preview_changed(on: bool)
## F6 was pressed: the game opens the next map in dev_maps.
signal next_map_requested
## F7 was pressed: the game gives or takes the sword.
signal sword_toggled
## F8 was pressed: the game opens the next part of the chapter.
signal next_part_requested
## F9 was pressed: the game opens the shrine.
signal shrine_requested
## F3 was pressed: the game switches far sight.
signal far_sight_requested
## F4 was pressed: the game tries the next blur strength.
signal blur_requested

var gold_preview := false
## Where configs come from and where messages go. Tests swap these.
var store: Node
var messages: Node
## The dialog store; reloaded together with the configs.
var dialog: Node


func _ready() -> void:
	store = ConfigStore
	messages = MessageOverlay
	dialog = Dialog


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_reload"):
		reload_configs()
	elif event.is_action_pressed("debug_toggle_gold"):
		toggle_gold()
	elif event.is_action_pressed("debug_next_map"):
		next_map()
	elif event.is_action_pressed("debug_toggle_sword"):
		toggle_sword()
	elif event.is_action_pressed("debug_next_part"):
		next_part()
	elif event.is_action_pressed("debug_shrine"):
		start_in_shrine()
	elif event.is_action_pressed("debug_blur"):
		next_blur()
	elif event.is_action_pressed("debug_far_sight"):
		toggle_far_sight()


## Reloads the configs and the dialog files and shows the report. Does
## nothing with dev tools off.
func reload_configs() -> bool:
	if not store.debug.dev_tools_enabled:
		return false
	var report: Dictionary = store.reload_all()
	for line in store.describe(report):
		messages.add_transient(line)
	if dialog:
		var problems: Array[String] = dialog.reload()
		messages.add_transient("Dialog reloaded from %s (%d scenes)" % [dialog.dir, dialog.scenes.size()])
		for line in problems:
			messages.add_transient(line)
	return true


## Switches the cone preview between pale and gold. Does nothing with dev
## tools off.
func toggle_gold() -> bool:
	if not store.debug.dev_tools_enabled:
		return false
	gold_preview = not gold_preview
	gold_preview_changed.emit(gold_preview)
	messages.add_transient("Cone preview: %s" % ("gold" if gold_preview else "pale"))
	return true


## Asks the game for the next map. Does nothing with dev tools off.
func next_map() -> bool:
	if not store.debug.dev_tools_enabled:
		return false
	next_map_requested.emit()
	return true


## Asks the game for the next part of the chapter. Does nothing with dev tools off.
func next_part() -> bool:
	if not store.debug.dev_tools_enabled:
		return false
	next_part_requested.emit()
	return true


## Asks the game to start inside the shrine. Does nothing with dev tools off.
func start_in_shrine() -> bool:
	if not store.debug.dev_tools_enabled:
		return false
	shrine_requested.emit()
	return true


## Asks the game to switch far sight. Does nothing with dev tools off.
func toggle_far_sight() -> bool:
	if not store.debug.dev_tools_enabled:
		return false
	far_sight_requested.emit()
	return true


## Asks the game for the next blur strength. Does nothing with dev tools off.
func next_blur() -> bool:
	if not store.debug.dev_tools_enabled:
		return false
	blur_requested.emit()
	return true


## Asks the game to give or take the sword. Does nothing with dev tools off.
func toggle_sword() -> bool:
	if not store.debug.dev_tools_enabled:
		return false
	sword_toggled.emit()
	return true
