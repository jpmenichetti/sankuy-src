extends Node
## Lets the Terminal take a screenshot of the running game:
##   Godot --path . -- --screenshot=/absolute/path.png
## waits a few frames, saves the window's image to that path and quits.
## Without the argument it does nothing. Needs a window (not --headless).

const DebugConfig := preload("res://scripts/config/debug_config.gd")
const ARGUMENT := "--screenshot="


func _ready() -> void:
	var target := parse_target(OS.get_cmdline_user_args())
	if target.has("error"):
		push_error(target.error)
		return
	if target.has("path"):
		_take(target.path)


## Returns {} when no screenshot was asked for, {"path": String} when one
## was, or {"error": String} when the argument is malformed.
static func parse_target(args: PackedStringArray) -> Dictionary:
	for arg in args:
		if arg.begins_with(ARGUMENT):
			var path := arg.trim_prefix(ARGUMENT).strip_edges()
			if path == "":
				return {"error": "%s needs a file path, e.g. %s/tmp/shot.png" % [ARGUMENT, ARGUMENT]}
			return {"path": path}
	return {}


func _take(path: String) -> void:
	var config := load("res://config/debug.tres") as DebugConfig
	for i in config.screenshot_wait_frames:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var err := image.save_png(path)
	if err != OK:
		push_error("Could not save screenshot to %s (error %d)" % [path, err])
	else:
		print("Saved screenshot to ", path)
	get_tree().quit(0 if err == OK else 1)
