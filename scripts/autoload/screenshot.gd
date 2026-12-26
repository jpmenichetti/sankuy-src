extends Node
## Lets the Terminal take a screenshot of the running game:
##   Godot --path . -- --screenshot=/absolute/path.png
## waits a few frames, saves the window's image to that path and quits.
## Without the argument it does nothing. Needs a window (not --headless).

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


## For screenshots of the menu screens (developer tools only):
##   --menu=main|map|library   opens the pause menu on that screen
##   --story=a,b          sets these story flags first (has_sword, visited:farm, seen:river_kalnal)
## Returns "" when no screen was asked for or the name is unknown.
static func parse_menu(args: PackedStringArray) -> String:
	for arg in args:
		if arg.begins_with("--menu="):
			var name := arg.trim_prefix("--menu=").strip_edges()
			return name if name in ["main", "map", "library"] else ""
	return ""


## For screenshots of a dialog bubble (developer tools only):
##   --play=scene_id[:lines]   plays that scene, with all text shown at once,
##   after reading `lines` lines (0 when left out)
## Returns {"scene": String, "lines": int}, or {} when not asked for.
static func parse_play(args: PackedStringArray) -> Dictionary:
	for arg in args:
		if arg.begins_with("--play="):
			var parts := arg.trim_prefix("--play=").strip_edges().split(":")
			if parts[0] == "":
				return {}
			return {"scene": parts[0], "lines": int(parts[1]) if parts.size() > 1 else 0}
	return {}


## --at=column,row   puts Ulun on that cell (0-based) first. Returns Vector2i(-1, -1) when not asked for.
static func parse_at(args: PackedStringArray) -> Vector2i:
	for arg in args:
		if arg.begins_with("--at="):
			var parts := arg.trim_prefix("--at=").split(",")
			if parts.size() == 2:
				return Vector2i(int(parts[0]), int(parts[1]))
	return Vector2i(-1, -1)


static func parse_story(args: PackedStringArray) -> Array[String]:
	var flags: Array[String] = []
	for arg in args:
		if arg.begins_with("--story="):
			for flag in arg.trim_prefix("--story=").split(",", false):
				flags.append(flag.strip_edges())
	return flags


func _take(path: String) -> void:
	for i in ConfigStore.debug.screenshot_wait_frames:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var err := image.save_png(path)
	if err != OK:
		push_error("Could not save screenshot to %s (error %d)" % [path, err])
	else:
		print("Saved screenshot to ", path)
	get_tree().quit(0 if err == OK else 1)
