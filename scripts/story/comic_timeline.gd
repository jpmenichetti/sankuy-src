extends RefCounted
## What a comic shows and when, from a data file: which page, how many of its
## frames are up, and what happens next. Draws nothing and plays nothing; it
## says what happened through its signals. Step it with `advance`.

## A page began, before its first frame.
signal page_started(page: Dictionary)
## A frame came up.
signal frame_shown(frame: Dictionary)
## The grey began to spread across the page.
signal drain_started(page: Dictionary)
## The frame that becomes the game came up. The timeline is over.
signal morning_started(frame: Dictionary)
## It was skipped, or there was nothing to show. The timeline is over.
signal skipped

enum Phase { FRAMES, DRAIN, HOLD, FADE, MORNING, SKIPPED }

const FILE := "res://config/comic_intro.json"

## The whole file, for the values only the drawing needs.
var data := {}
var pages: Array = []
## What was wrong with the file, one line each. With any, nothing is shown.
var problems: Array[String] = []

var phase := Phase.FRAMES
var page := -1
## How many of the page's frames are up.
var shown := 0
## Seconds since the comic began.
var time := 0.0
## Seconds since each frame of this page came up.
var ages: Array[float] = []
## How far the grey has spread on this page, 0 to 1.
var drain := 0.0

## Seconds in the current phase, or since the last frame.
var _waited := 0.0
## Seconds the button has been down, or -1 while it is up.
var _held := -1.0


static func load_from(path: String = FILE) -> RefCounted:
	var timeline: RefCounted = load("res://scripts/story/comic_timeline.gd").new()
	var text := FileAccess.get_file_as_string(path)
	var json := JSON.new()
	if text == "" or json.parse(text) != OK or not json.data is Dictionary:
		timeline.problems.append("%s is missing or is not valid; the comic is left out" % path.get_file())
		return timeline
	timeline.data = json.data
	var listed: Variant = json.data.get("pages", [])
	if listed is Array:
		for entry: Variant in listed:
			if not _is_page(entry):
				timeline.problems.append("%s: a page has no list of frames with a \"rect\" of four numbers; the comic is left out" % path.get_file())
				return timeline
		timeline.pages = listed
	if timeline.pages.is_empty():
		timeline.problems.append("%s has no pages; the comic is left out" % path.get_file())
	return timeline


static func _is_page(entry: Variant) -> bool:
	if not entry is Dictionary or not entry.get("frames") is Array or entry["frames"].is_empty():
		return false
	for frame: Variant in entry["frames"]:
		if not frame is Dictionary or not frame.get("rect") is Array or frame["rect"].size() != 4:
			return false
	return true


func number(key: String, fallback: float) -> float:
	return float(data.get(key, fallback))


func current_page() -> Dictionary:
	return pages[page] if page >= 0 and page < pages.size() else {}


## True once the morning has come or it was skipped.
func is_over() -> bool:
	return phase == Phase.MORNING or phase == Phase.SKIPPED


## How much of the page is left while it fades out, 1 to 0.
func page_alpha() -> float:
	if phase != Phase.FADE:
		return 1.0
	return clampf(1.0 - _waited / maxf(number("page_fade_seconds", 0.6), 0.001), 0.0, 1.0)


func start() -> void:
	if pages.is_empty():
		_skip()
		return
	_start_page(0)


func advance(delta: float) -> void:
	if is_over() or page < 0:
		return
	time += delta
	for i in ages.size():
		ages[i] += delta
	if _held >= 0.0:
		_held += delta
		if _held >= number("skip_hold_seconds", 1.0):
			_skip()
			return
	_waited += delta
	match phase:
		Phase.FRAMES:
			if _waited >= float(_last_frame().get("seconds", number("frame_seconds", 4.0))):
				_next()
		Phase.DRAIN:
			var seconds := maxf(float(current_page().get("drain_seconds", 4.0)), 0.001)
			drain = clampf(_waited / seconds, 0.0, 1.0)
			if drain >= 1.0:
				_show_frame()
		Phase.HOLD:
			if _waited >= number("page_hold_seconds", 1.5):
				_enter(Phase.FADE)
		Phase.FADE:
			if _waited >= number("page_fade_seconds", 0.6):
				_start_page(page + 1)


## The button went down: the next thing comes early. Keeping it down skips.
func press() -> void:
	if is_over() or page < 0:
		return
	_held = 0.0
	match phase:
		Phase.FRAMES:
			_next()
		Phase.HOLD, Phase.FADE:
			_start_page(page + 1)
		# The spreading grey is the point of the page: a press waits for it.


func release() -> void:
	_held = -1.0


func _next() -> void:
	var frames: Array = current_page()["frames"]
	if _last_frame().get("drains", false) and drain < 1.0:
		_enter(Phase.DRAIN)
		drain_started.emit(current_page())
	elif shown < frames.size():
		_show_frame()
	elif page + 1 < pages.size():
		_enter(Phase.HOLD)
	else:
		# A last page that ends on a painting: nothing is left to grow.
		_skip()


func _start_page(index: int) -> void:
	page = index
	shown = 0
	drain = 0.0
	ages.clear()
	page_started.emit(current_page())
	_show_frame()


func _show_frame() -> void:
	var frame: Dictionary = current_page()["frames"][shown]
	shown += 1
	ages.append(0.0)
	_enter(Phase.FRAMES)
	frame_shown.emit(frame)
	if frame.get("kind", "") == "morning":
		phase = Phase.MORNING
		_held = -1.0
		morning_started.emit(frame)


func _last_frame() -> Dictionary:
	return current_page()["frames"][shown - 1]


func _enter(next_phase: Phase) -> void:
	phase = next_phase
	_waited = 0.0


func _skip() -> void:
	phase = Phase.SKIPPED
	_held = -1.0
	skipped.emit()
