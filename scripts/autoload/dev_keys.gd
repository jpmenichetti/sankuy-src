extends Node
## Test-only keys for playtests, on only while dev_tools_enabled is true in
## config/debug.tres:
##   F5 (debug_reload)            reloads the config and dialog files while the game runs
##   G or Back (debug_toggle_gold) previews the gold cone

## Emitted when the gold preview is switched on or off.
signal gold_preview_changed(on: bool)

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
