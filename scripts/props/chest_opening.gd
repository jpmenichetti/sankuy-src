extends Control
## The opening of a heart chest, from Interact to the refilled hearts: the chest
## rattles, the lid opens with a puff of dust, a heart rises, beats once and
## flies to the hearts row, and the row fills from left to right. All times are
## in config/chest.tres. The heart is drawn on the HUD, so the dimming never
## darkens it. It frees itself when it is over.

const HeartsHud := preload("res://scripts/ui/hearts_hud.gd")

## The lid starts to open: time for dust.
signal lid_opened
## The heart reached the row: from now on Ulun has one more.
signal landed
signal finished
signal sound(sound_name: String)

var config: Resource
var chest: Node3D
var hearts: Control
var health: RefCounted
## Seconds since it started.
var time := 0.0

## The heart on screen: {at, size (pixels), glow (0 to 1)}, or empty.
var _heart := {}
var _missing := 0
var _filled := 0
static var _glow: Texture2D


func setup(chest_node: Node3D, hearts_row: Control, ulun_health: RefCounted, chest_config: Resource) -> void:
	name = "ChestOpening"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	chest = chest_node
	hearts = hearts_row
	health = ulun_health
	config = chest_config
	chest.opened = true


func _ready() -> void:
	sound.emit("chest_open")


## Which of the chest's four pictures shows `at` seconds in.
static func frame_at(at: float, cfg: Resource) -> int:
	if at < cfg.rattle_end:
		return 0
	if at >= cfg.lid_end:
		return 3
	return 1 + int((at - cfg.rattle_end) / (cfg.lid_end - cfg.rattle_end) * 3.0)


func _process(delta: float) -> void:
	advance(delta)


func advance(delta: float) -> void:
	var before := time
	time += delta
	chest.show_frame(frame_at(time, config))
	chest.pose(_shake(), config.lid_bounce * sin(PI * _share(config.rattle_end, config.lid_end)))
	if _passed(before, config.rattle_end):
		lid_opened.emit()
	if _passed(before, config.lid_end):
		sound.emit("heart_chime")
	_place_heart()
	queue_redraw()
	if _passed(before, config.fly_end):
		landed.emit()
		_missing = health.max_hearts - health.hearts
	if time >= config.fly_end:
		_fill()
	if time >= config.finish:
		set_process(false)
		finished.emit()
		queue_free()


## Fills the hearts one after another between landing and the end.
func _fill() -> void:
	var due := ceili(_share(config.fly_end, config.finish) * _missing)
	while _filled < due and health.refill_one():
		_filled += 1
		sound.emit("heart_tick")


func _shake() -> float:
	if time >= config.rattle_end or config.rattle_end <= 0.0:
		return 0.0
	return sin(TAU * config.rattles * time / config.rattle_end) * config.rattle_tiles


func _place_heart() -> void:
	_heart = {}
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	if camera == null or time < config.lid_end or time >= config.fly_end:
		return
	var rise := smoothstep(0.0, 1.0, _share(config.lid_end, config.rise_end))
	var from: Vector3 = chest.global_position + Vector3.UP * (config.height_tiles * 0.4 + config.rise_tiles * rise)
	var at := camera.unproject_position(from)
	var tile := at.distance_to(camera.unproject_position(from + camera.global_basis.x))
	var beat: float = 1.0 + config.beat_size * sin(PI * _share(config.rise_end, config.beat_end))
	var away := _share(config.beat_end, config.fly_end)
	away *= away # it starts slowly and speeds up
	_heart = {
		"at": at.lerp(hearts.next_spot(), away),
		"size": lerpf(tile * config.heart_tiles * beat, HeartsHud.ICON_SIZE.x, away),
		"glow": 1.0 - _share(config.lid_end, config.beat_end),
	}


func _draw() -> void:
	if _heart.is_empty():
		return
	var glow: Color = config.glow_color
	glow.a *= _heart["glow"]
	draw_texture_rect(_glow_picture(), _square(_heart["size"] * config.glow_size), false, glow)
	if ResourceLoader.exists(HeartsHud.FULL_PATH):
		draw_texture_rect(load(HeartsHud.FULL_PATH), _square(_heart["size"]), false)
	else:
		draw_rect(_square(_heart["size"]), HeartsHud.FULL_COLOR)


func _square(side: float) -> Rect2:
	return Rect2(_heart["at"] - Vector2.ONE * side / 2.0 - global_position, Vector2.ONE * side)


## How far `time` is between two moments, 0 to 1.
func _share(from: float, to: float) -> float:
	return clampf((time - from) / maxf(to - from, 0.001), 0.0, 1.0)


func _passed(before: float, moment: float) -> bool:
	return before < moment and time >= moment


static func _glow_picture() -> Texture2D:
	if _glow == null:
		var ramp := Gradient.new()
		ramp.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
		ramp.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.5), Color(1, 1, 1, 0)])
		var picture := GradientTexture2D.new()
		picture.width = 128
		picture.height = 128
		picture.fill = GradientTexture2D.FILL_RADIAL
		picture.fill_from = Vector2(0.5, 0.5)
		picture.fill_to = Vector2(0.5, 0.0)
		picture.gradient = ramp
		_glow = picture
	return _glow
