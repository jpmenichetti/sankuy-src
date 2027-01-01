extends Control
## The comic on screen: frames fade in on a dark page, drift, and turn into the
## game at the end. What comes when is the timeline's; this draws it, sounds it
## and listens for the button. Values are in config/comic_intro.json.

const Timeline := preload("res://scripts/story/comic_timeline.gd")
const Ambience := preload("res://scripts/audio/ambience.gd")
const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")
const FRAME := preload("res://scripts/ui/comic_frame.gdshader")
const DRIP := preload("res://scripts/ui/comic_drip.gdshader")
const WINDOW := preload("res://scripts/ui/comic_window.gdshader")
const ASH := preload("res://scripts/ui/comic_ash.gdshader")
const PICTURES := "res://assets/illustrations/%s.png"
## The longest step taken at once, so a slow frame doesn't jump the story.
const LONGEST_STEP := 0.1

## The game should open its eye now, behind the comic.
signal morning
## The comic has left the screen.
signal finished

## Set before adding it to the tree to show something else.
var timeline: RefCounted
## Seconds the last frame takes to fill the screen.
var grow_seconds := 2.8

var _back := ColorRect.new()
var _page := Control.new()
var _ash := ColorRect.new()
var _flakes := Control.new()
var _window := ColorRect.new()
var _copy := BackBufferCopy.new()
var _hint := Label.new()
## One {"frame", "node"} per frame up on this page, but the last one.
var _frames: Array[Dictionary] = []
var _window_frame := {}
var _grown := -1.0
var _done := false
var _quiet := false
## Whether this page's drop has hit the water.
var _landed := false
var _ambience: Node
var _blank: Texture2D


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if timeline == null:
		timeline = Timeline.load_from()
	for line: String in timeline.problems:
		MessageOverlay.add_persistent(line)
	# The game as it is, taken before anything of the comic is drawn over it.
	_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	_copy.visible = false
	add_child(_copy)
	_back.color = Color(str(timeline.data.get("background", "#0b0a10")))
	_back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_back)
	add_child(_page)
	_ash.size = _page_size()
	_ash.material = _material(ASH)
	_page.add_child(_ash)
	_flakes.size = _page_size()
	_flakes.draw.connect(_draw_flakes)
	_page.add_child(_flakes)
	_window.material = _material(WINDOW)
	_window.visible = false
	add_child(_window)
	_hint.text = str(timeline.data.get("hint", "Hold to skip"))
	_hint.add_theme_font_size_override("font_size", int(timeline.number("hint_size", 26)))
	_hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_hint.add_theme_constant_override("outline_size", 8)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE, 12)
	_hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_hint.visible = false
	add_child(_hint)
	_ambience = Ambience.new()
	add_child(_ambience)
	var grey := Image.create(1, 1, false, Image.FORMAT_RGB8)
	grey.fill(Color(0.35, 0.33, 0.4))
	_blank = ImageTexture.create_from_image(grey)
	timeline.page_started.connect(_on_page)
	timeline.frame_shown.connect(_on_frame)
	timeline.morning_started.connect(_on_morning)
	timeline.skipped.connect(_on_skipped)
	timeline.start()
	_show()


func _process(delta: float) -> void:
	advance(minf(delta, LONGEST_STEP))


## Moves the comic on by `delta` seconds.
func advance(delta: float) -> void:
	if _done:
		return
	timeline.advance(delta)
	if _done:
		return
	_ambience.listen(Vector2.ZERO, delta)
	if _grown >= 0.0:
		_grown += delta
		if _grown >= grow_seconds:
			_finish()
			return
	_show()


## Runs ahead in silence, for a picture of a moment.
func fast_forward(seconds: float) -> void:
	_quiet = true
	var left := seconds
	while left > 0.0 and not _done:
		advance(minf(left, 0.05))
		left -= 0.05
	_quiet = false


## The music piece of the page up, or "".
func music_piece() -> String:
	return "" if _done or timeline.is_over() else str(timeline.current_page().get("music", ""))


## How far the grey has taken a frame of this page, 0 to 1, by its id.
func drained(id: String) -> float:
	for entry in _frames:
		var frame: Dictionary = entry["frame"]
		if frame.get("id", "") == id and frame.has("drain"):
			var from: float = frame["drain"]["start"]
			return clampf((timeline.drain - from) / maxf(float(frame["drain"]["end"]) - from, 0.001), 0.0, 1.0)
	return 0.0


## Where the page sits on a screen of `screen` size: as large as fits, centered.
static func page_rect(screen: Vector2, page_size: Vector2) -> Rect2:
	var shown := page_size * minf(screen.x / page_size.x, screen.y / page_size.y)
	return Rect2((screen - shown) * 0.5, shown)


func _input(event: InputEvent) -> void:
	if _done:
		return
	var mouse := event is InputEventMouseButton
	if not (mouse or event is InputEventKey or event is InputEventJoypadButton):
		return
	# Nothing behind the comic hears a key or a button, Pause among them.
	get_viewport().set_input_as_handled()
	var ours: bool = event.button_index == MOUSE_BUTTON_LEFT if mouse else event.is_action("interact")
	if not ours or event.is_echo():
		return
	if event.is_pressed():
		_hint.visible = true
		timeline.press()
	else:
		timeline.release()


func _notification(what: int) -> void:
	# The release would never arrive.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		timeline.release()


func _on_page(page: Dictionary) -> void:
	for entry in _frames:
		entry["node"].queue_free()
	_frames.clear()
	_landed = false
	var loops: Array[String] = []
	if str(page.get("ambience", "")) != "":
		loops.append(str(page["ambience"]))
	_ambience.play(loops)


func _on_frame(frame: Dictionary) -> void:
	var drip: bool = frame.get("kind", "") == "drip"
	# The drip's own sound waits for its drop to land.
	if not drip and frame.get("sound", "") != "":
		_play(str(frame["sound"]))
	var rect := _rect(frame)
	if frame.get("kind", "") == "morning":
		_window_frame = frame
		_copy.visible = true
		_window.visible = true
		return
	var node := ColorRect.new()
	node.position = rect.position
	node.size = rect.size
	var material := _material(DRIP if drip else FRAME)
	material.set_shader_parameter("size", rect.size)
	if drip:
		material.set_shader_parameter("fall", timeline.number("drip_fall_seconds", 0.9))
		material.set_shader_parameter("period", timeline.number("drip_period_seconds", 4.0))
	else:
		var path := PICTURES % str(frame.get("picture", ""))
		var picture: Texture2D = load(path) if ResourceLoader.exists(path) else _blank
		var shape := (rect.size.x / rect.size.y) / (float(picture.get_width()) / picture.get_height())
		material.set_shader_parameter("picture", picture)
		material.set_shader_parameter("cover", Vector2(minf(shape, 1.0), minf(1.0 / shape, 1.0)))
		material.set_shader_parameter("origin", rect.position)
		material.set_shader_parameter("seed", float(_frames.size()) + timeline.page * 7.0 + 1.0)
		if frame.has("lamp"):
			var lamp: Array = frame["lamp"]["rect"]
			material.set_shader_parameter("lamp", Vector4(lamp[0], lamp[1], lamp[2], lamp[3]))
	node.material = material
	_page.add_child(node)
	# The flakes fall in front of every frame.
	_page.move_child(_flakes, -1)
	_frames.append({"frame": frame, "node": node})


func _on_morning(_frame: Dictionary) -> void:
	_grown = 0.0
	_hint.visible = false
	morning.emit()


func _on_skipped() -> void:
	morning.emit()
	_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()
	queue_free()


## Puts everything where it is at this moment.
func _show() -> void:
	var screen := get_viewport_rect().size
	var place := page_rect(screen, _page_size())
	var unit := place.size.x / _page_size().x
	_page.position = place.position
	_page.scale = Vector2(unit, unit)
	var fade := maxf(timeline.number("frame_fade_seconds", 0.6), 0.001)
	var turning: float = timeline.page_alpha()
	var zoom: float = timeline.number("zoom", 1.06)
	for i in _frames.size():
		var frame: Dictionary = _frames[i]["frame"]
		var material: ShaderMaterial = _frames[i]["node"].material
		var age: float = timeline.ages[i]
		material.set_shader_parameter("alpha", clampf(age / fade, 0.0, 1.0) * turning)
		if frame.get("kind", "") == "drip":
			material.set_shader_parameter("t", age)
			if not _landed and age >= timeline.number("drip_fall_seconds", 0.9):
				_landed = true
				_play(str(frame.get("sound", "drip")))
			continue
		var along := clampf(age / maxf(timeline.number("drift_seconds", 14.0), 0.001), 0.0, 1.0)
		var drift: Array = frame.get("drift", [0.0, 0.0])
		material.set_shader_parameter("zoom", lerpf(1.0, zoom, along))
		material.set_shader_parameter("pan", Vector2(drift[0], drift[1]) * along)
		if frame.has("lamp"):
			material.set_shader_parameter("lamp_out", clampf((age - float(frame["lamp"]["after"])) / maxf(timeline.number("lamp_fade_seconds", 0.25), 0.001), 0.0, 1.0))
		if frame.has("drain"):
			var from := Vector2(frame["drain"]["from"][0], frame["drain"]["from"][1])
			material.set_shader_parameter("drain_from", from)
			material.set_shader_parameter("drain_radius", drained(frame["id"]) * _farthest(_rect(frame), from))
	_ash.visible = timeline.drain > 0.0
	_flakes.visible = _ash.visible
	if _ash.visible:
		var ash: ShaderMaterial = _ash.material
		ash.set_shader_parameter("size", _page_size())
		ash.set_shader_parameter("from", _ash_from())
		ash.set_shader_parameter("radius", timeline.drain * _page_size().x)
		ash.set_shader_parameter("alpha", turning)
		_flakes.modulate.a = turning
		_flakes.queue_redraw()
	if _window.visible:
		_show_window(screen, place.position, unit, clampf(timeline.ages.back() / fade, 0.0, 1.0))


func _show_window(screen: Vector2, corner: Vector2, unit: float, alpha: float) -> void:
	var start := _rect(_window_frame)
	start = Rect2(corner + start.position * unit, start.size * unit)
	var grown := smoothstep(0.0, 1.0, clampf(_grown / maxf(grow_seconds, 0.001), 0.0, 1.0))
	var now := Rect2(start.position.lerp(Vector2.ZERO, grown), start.size.lerp(screen, grown))
	_window.position = now.position
	_window.size = now.size
	var material: ShaderMaterial = _window.material
	material.set_shader_parameter("middle", now.get_center() / screen)
	material.set_shader_parameter("share", now.size / screen)
	material.set_shader_parameter("size", now.size)
	material.set_shader_parameter("border", timeline.number("border", 5.0) * unit * (1.0 - grown))
	material.set_shader_parameter("wobble", timeline.number("wobble", 3.0) * unit * (1.0 - grown))
	material.set_shader_parameter("alpha", alpha)


## Grey flakes drifting down the page once the grey is out.
func _draw_flakes() -> void:
	var page := _page_size()
	var from := _ash_from()
	for i in int(timeline.number("ash_pieces", 90)):
		var at := Vector2(fposmod(i * 211.7, page.x), fposmod(i * 97.3 + timeline.time * (timeline.number("ash_fall_speed", 18.0) + i % 7 * timeline.number("ash_fall_spread", 6.0)), page.y))
		at.x += sin(timeline.time * 0.8 + i) * 14.0
		if at.distance_to(from) < timeline.drain * page.x:
			_flakes.draw_circle(at, 1.5 + i % 3, Color(0.72, 0.71, 0.69, 0.75))


## The middle of the frame whose leaf the grey leaks from.
func _ash_from() -> Vector2:
	for frame: Dictionary in timeline.current_page().get("frames", []):
		if frame.get("drains", false):
			return _rect(frame).get_center()
	return _page_size() * 0.5


func _play(sound_name: String) -> void:
	if not _quiet and Sounds.stream(sound_name) != null:
		Sounds.play_once(self, sound_name)


func _page_size() -> Vector2:
	var size_listed: Array = timeline.data.get("page", [1600, 900])
	return Vector2(size_listed[0], size_listed[1])


func _material(shader: Shader) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = shader
	if shader != ASH:
		material.set_shader_parameter("border", timeline.number("border", 5.0))
		material.set_shader_parameter("wobble", timeline.number("wobble", 3.0))
		material.set_shader_parameter("ink", Color(str(timeline.data.get("ink", "#05040a"))))
	return material


static func _rect(frame: Dictionary) -> Rect2:
	var r: Array = frame["rect"]
	return Rect2(r[0], r[1], r[2], r[3])


## How far the grey must spread from `from` to take all of `rect`.
static func _farthest(rect: Rect2, from: Vector2) -> float:
	var most := 0.0
	for corner: Vector2 in [rect.position, rect.end, Vector2(rect.position.x, rect.end.y), Vector2(rect.end.x, rect.position.y)]:
		most = maxf(most, from.distance_to(corner))
	return most + 130.0
