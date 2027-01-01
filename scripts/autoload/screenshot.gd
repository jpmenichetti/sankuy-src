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
##   --menu=main|map|library|settings   opens the pause menu on that screen
##   --story=a,b          sets these story flags first (has_sword, visited:farm, seen:river_kalnal)
## Returns "" when no screen was asked for or the name is unknown.
static func parse_menu(args: PackedStringArray) -> String:
	for arg in args:
		if arg.begins_with("--menu="):
			var name := arg.trim_prefix("--menu=").strip_edges()
			return name if name in ["main", "map", "library", "settings"] else ""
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


## --map=name[@arrival]   starts on that level (developer tools only). Returns ""
## when not asked for or the name is not a plain level name.
static func parse_map(args: PackedStringArray) -> String:
	for arg in args:
		if arg.begins_with("--map="):
			var name := arg.trim_prefix("--map=").strip_edges()
			return name if name.replace("@", "_").is_valid_identifier() else ""
	return ""


## --look=x,z   turns Ulun to look that way on the ground (x to the east, z to
## the south). Returns Vector2.ZERO when not asked for or not two numbers.
static func parse_look(args: PackedStringArray) -> Vector2:
	for arg in args:
		if arg.begins_with("--look="):
			var parts := arg.trim_prefix("--look=").split(",")
			if parts.size() == 2 and parts[0].is_valid_float() and parts[1].is_valid_float():
				return Vector2(float(parts[0]), float(parts[1])).normalized()
	return Vector2.ZERO


static func parse_story(args: PackedStringArray) -> Array[String]:
	var flags: Array[String] = []
	for arg in args:
		if arg.begins_with("--story="):
			for flag in arg.trim_prefix("--story=").split(",", false):
				flags.append(flag.strip_edges())
	return flags


## --comic=seconds   opens the game with the comic moved that far ahead
## (developer tools only). Returns -1 when not asked for.
static func parse_comic(args: PackedStringArray) -> float:
	for arg in args:
		if arg.begins_with("--comic="):
			var seconds := arg.trim_prefix("--comic=")
			return maxf(seconds.to_float(), 0.0) if seconds.is_valid_float() else -1.0
	return -1.0


## True when an argument asks for a place or a moment in the game itself, so
## the title screen gets out of the way.
static func wants_game(args: PackedStringArray) -> bool:
	return parse_map(args) != "" or parse_menu(args) != "" or not parse_play(args).is_empty() \
		or not parse_story(args).is_empty() or parse_at(args).x >= 0 or parse_look(args) != Vector2.ZERO or parse_comic(args) >= 0.0


## --size=1280x960 takes the picture in a window of that size. Zero when not
## asked for.
static func parse_size(args: PackedStringArray) -> Vector2i:
	for arg in args:
		if arg.begins_with("--size="):
			var parts := arg.trim_prefix("--size=").split("x")
			if parts.size() == 2 and parts[0].is_valid_int() and parts[1].is_valid_int():
				return Vector2i(int(parts[0]), int(parts[1]))
	return Vector2i.ZERO


## For trying the title screen (developer tools only): --save=path uses another
## save file, --continue and --new-game press those. Returns {"save": String,
## "choose": String}, each "" when not asked for.
static func parse_title(args: PackedStringArray) -> Dictionary:
	var out := {"save": "", "choose": ""}
	for arg in args:
		if arg.begins_with("--save="):
			out["save"] = arg.trim_prefix("--save=").strip_edges()
		elif arg == "--continue":
			out["choose"] = "continue"
		elif arg == "--new-game":
			out["choose"] = "new"
	return out


func _take(path: String) -> void:
	# The game starts full screen; a set window size keeps pictures and frame
	# times comparable.
	var wanted := parse_size(OS.get_cmdline_user_args())
	await _set_window_size(wanted if wanted != Vector2i.ZERO else ConfigStore.debug.screenshot_size)
	for i in ConfigStore.debug.screenshot_wait_frames:
		await get_tree().process_frame
	await _print_frame_time()
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var err := image.save_png(path)
	if err != OK:
		push_error("Could not save screenshot to %s (error %d)" % [path, err])
	else:
		print("Saved screenshot to ", path)
	get_tree().quit(0 if err == OK else 1)


## Prints the average time one frame takes, with the screen's refresh wait off,
## so two builds can be compared.
func _print_frame_time() -> void:
	var frames: int = ConfigStore.debug.frame_time_frames
	if frames <= 0:
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await get_tree().process_frame
	var start := Time.get_ticks_usec()
	for i in frames:
		await get_tree().process_frame
	print("Frame time: %.2f ms (average of %d frames)" % [(Time.get_ticks_usec() - start) / 1000.0 / frames, frames])


## The game asks for full screen and macOS takes a moment to get there, and a
## while more to leave. Wait for it to arrive first, then ask for the window
## until it has stayed that way (or a few seconds pass).
func _set_window_size(wanted: Vector2i) -> void:
	await get_tree().create_timer(1.5, true, false, true).timeout
	var until := Time.get_ticks_msec() + 6000
	var steady := 0
	while steady < 10 and Time.get_ticks_msec() < until:
		if get_window().mode == Window.MODE_WINDOWED and get_window().size == wanted:
			steady += 1
		else:
			steady = 0
			get_window().mode = Window.MODE_WINDOWED
			get_window().size = wanted
		await get_tree().create_timer(0.1, true, false, true).timeout
	if get_window().size != wanted:
		push_warning("The screenshot window is %s, not %s" % [get_window().size, wanted])
