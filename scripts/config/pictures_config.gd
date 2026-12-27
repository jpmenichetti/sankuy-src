class_name PicturesConfig
extends "res://scripts/config/config_base.gd"
## The first scale: how it clears, and the two pictures that fill the screen
## after it. Edit config/pictures.tres.

@export_group("Both pictures")
@export var fade_in_seconds: float = 1.6
## How long a picture stays between its fades.
@export var hold_seconds: float = 7.0
@export var fade_out_seconds: float = 1.6

@export_group("The vision of the valley")
## The line of the hills that breathe, in shares of the picture's width and height.
@export var vision_ridge: PackedVector2Array = PackedVector2Array([Vector2(0.6464, 0.3845), Vector2(0.5714, 0.3376), Vector2(0.4643, 0.3173), Vector2(0.3571, 0.3236), Vector2(0.2643, 0.3617), Vector2(0.1786, 0.4315), Vector2(0.1071, 0.5330), Vector2(0.0750, 0.6409), Vector2(0.1286, 0.7297), Vector2(0.2286, 0.7805), Vector2(0.3429, 0.7931), Vector2(0.4643, 0.7766), Vector2(0.5714, 0.7297), Vector2(0.6464, 0.6561)])
## How far from that line the hills move, in shares of the height.
@export var ridge_width: float = 0.085
@export var breath_seconds: float = 5.5
@export var breath_size: float = 0.055
## The threads of grey water, from where each begins.
@export var stream_from_marsh: PackedVector2Array = PackedVector2Array([Vector2(0.8857, 0.2386), Vector2(0.8286, 0.3020), Vector2(0.7643, 0.3274), Vector2(0.7143, 0.3680), Vector2(0.7036, 0.4251), Vector2(0.7036, 0.4949), Vector2(0.6821, 0.5584), Vector2(0.7036, 0.6282), Vector2(0.6786, 0.7234), Vector2(0.6429, 0.8249), Vector2(0.5929, 0.9391), Vector2(0.5714, 1.0000)])
@export var stream_from_forest: PackedVector2Array = PackedVector2Array([Vector2(0.5821, 0.2094), Vector2(0.6071, 0.2602), Vector2(0.6286, 0.2982), Vector2(0.6607, 0.3325), Vector2(0.6821, 0.3807), Vector2(0.7057, 0.4378)])
@export var stream_from_mountain: PackedVector2Array = PackedVector2Array([Vector2(0.1486, 0.1904), Vector2(0.1586, 0.2411), Vector2(0.2214, 0.2538), Vector2(0.3214, 0.2487), Vector2(0.4286, 0.2538), Vector2(0.5286, 0.2690), Vector2(0.6071, 0.3071), Vector2(0.6607, 0.3744), Vector2(0.7071, 0.4695)])
@export var stream_color: Color = Color(0.55, 0.55, 0.53)
@export var stream_width: float = 0.0075
## How long a thread takes to run all the way down.
@export var stream_seconds: float = 4.0

@export_group("The memory")
## Each face: across, down, and its radius as a share of the height.
@export var memory_faces: PackedVector3Array = PackedVector3Array([Vector3(0.2121, 0.1840, 0.0914), Vector3(0.4214, 0.2284, 0.0838), Vector3(0.5986, 0.1967, 0.0838), Vector3(0.7257, 0.2310, 0.0812), Vector3(0.8729, 0.1967, 0.0838), Vector3(0.1443, 0.3896, 0.0914), Vector3(0.3250, 0.3896, 0.0914), Vector3(0.5179, 0.3325, 0.0914), Vector3(0.6550, 0.3490, 0.0863), Vector3(0.8000, 0.4061, 0.0914)])
@export var memory_blur: float = 0.075
@export var memory_drift: float = 0.004
## The light the edges fade into.
@export var memory_light: Color = Color(1, 0.95, 0.83)

@export_group("The scale in its basin")
## How long the gold cone must rest on it.
@export var look_rest_seconds: float = 3.0
## After this long Ulun turns to it by himself.
@export var look_limit_seconds: float = 20.0
## Seconds between two sounds of what he looks for; the scale is silent.
@export var look_sound_seconds: float = 60.0
## How long the water takes to clear.
@export var clear_seconds: float = 2.5
## A moment to see it shine before the vision.
@export var shine_seconds: float = 2.0
## How tall the scale is.
@export var scale_tiles: float = 1.3
## Its light once it is clean.
@export var scale_color: Color = Color(0.35, 0.95, 0.6)
@export var scale_light_energy: float = 1.4
@export var scale_light_tiles: float = 7.0
## From the wider cone to the memory.
@export var before_memory_seconds: float = 2.5


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "fade_in_seconds", 0.0, 600.0)
	_clamp_field(report, "hold_seconds", 0.0, 600.0)
	_clamp_field(report, "fade_out_seconds", 0.0, 600.0)
	_clamp_field(report, "ridge_width", 0.0, 20.0)
	_clamp_field(report, "breath_seconds", 0.05, 600.0)
	_clamp_field(report, "breath_size", 0.0, 20.0)
	_clamp_field(report, "stream_width", 0.0, 20.0)
	_clamp_field(report, "stream_seconds", 0.05, 600.0)
	_clamp_field(report, "memory_blur", 0.0, 20.0)
	_clamp_field(report, "memory_drift", 0.0, 20.0)
	_clamp_field(report, "look_rest_seconds", 0.0, 600.0)
	_clamp_field(report, "look_limit_seconds", 0.05, 600.0)
	_clamp_field(report, "look_sound_seconds", 0.05, 600.0)
	_clamp_field(report, "clear_seconds", 0.0, 600.0)
	_clamp_field(report, "shine_seconds", 0.0, 600.0)
	_clamp_field(report, "scale_tiles", 0.0, 20.0)
	_clamp_field(report, "scale_light_energy", 0.0, 20.0)
	_clamp_field(report, "scale_light_tiles", 0.0, 20.0)
	_clamp_field(report, "before_memory_seconds", 0.0, 600.0)
	return report
