extends SceneTree
## Times the longest frame at each moment where a map changes while it is being
## played. Run it with tools/dev.sh hitch. It needs a window: headless draws
## nothing, so the first drawing of new things would not be counted.

const GAME := "res://scenes/game.tscn"
const SETTLE_FRAMES := 90
const WATCH_FRAMES := 60
const VISITED := ["visited:farm", "visited:village", "visited:ruins", "visited:river", "visited:wood"]
## name, map, flags before, the flag that changes the map, and the cell
## (0-based column, row) Ulun watches it from.
const CASES := [
	["stairs open on the farm", "farm", ["seen:farm_nay_intro"], "stairs_open", Vector2i(30, 21)],
	["shrine door opens in the wood", "wood", ["has_sword", "ruins_collapsed", "seen:village_kalnal_after", "seen:wood_first_deer", "seen:shrine_arrival"], "door:wood:eyes", Vector2i(47, 11)],
	["east road opens in the village", "village", ["has_sword", "ruins_collapsed"], "seen:village_kalnal_after", Vector2i(33, 11)],
	["the ruins collapse", "ruins", ["has_sword"], "ruins_collapsed", Vector2i(6, 6)],
]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DisplayServer.window_set_size(root.get_node("ConfigStore").debug.screenshot_size)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for case in CASES:
		var game: Node = load(GAME).instantiate()
		game.level_name = case[1]
		for flag in VISITED + case[2]:
			game.story.set_flag(flag)
		root.add_child(game)
		await _longest(SETTLE_FRAMES)
		game.ulun.teleport(Vector3(case[4].x + 0.5, 0.0, case[4].y + 0.5))
		game.camera.snap()
		await _longest(SETTLE_FRAMES)
		var usual: float = await _longest(WATCH_FRAMES)
		var start := Time.get_ticks_usec()
		game.story.set_flag(case[3])
		var call_ms := (Time.get_ticks_usec() - start) / 1000.0
		var changed: float = await _longest(WATCH_FRAMES)
		# The call above runs between two frames, so it adds to the first one.
		print("HITCH %-32s change %6.1f ms   longest frame after %6.1f ms   usual longest %5.1f ms" % [case[0], call_ms, maxf(changed, call_ms), usual])
		game.queue_free()
		await _longest(10)
	quit(0)


## The longest of the next `count` frames, in milliseconds.
func _longest(count: int) -> float:
	var longest := 0.0
	var last := Time.get_ticks_usec()
	for i in count:
		await process_frame
		var now := Time.get_ticks_usec()
		longest = maxf(longest, (now - last) / 1000.0)
		last = now
	return longest
