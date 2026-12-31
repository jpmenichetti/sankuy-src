class_name PicturesConfig
extends "res://scripts/config/config_base.gd"
## The first scale: how it clears, and the two pictures that fill the screen
## after it. Edit config/pictures.tres.

@export_group("The vision of the valley")
## A serpent's eye grows out of the scale, looks, its pupil opens onto the
## valley, the valley stays, the pupil closes and the eye sinks back.
@export var vision_grow_seconds: float = 1.2
@export var vision_look_seconds: float = 0.8
@export var vision_open_seconds: float = 1.6
@export var vision_hold_seconds: float = 9.0
@export var vision_close_seconds: float = 1.4
@export var vision_sink_seconds: float = 0.9
## The painted pupil's half width and half height, in shares of the eye
## picture's height (assets/illustrations/vision_eye.png).
@export var eye_pupil: Vector2 = Vector2(0.035, 0.376)
## How far the iris draws in before the pupil opens.
@export var eye_tighten: float = 0.06
## The soft light that moves over the eye.
@export var eye_light: float = 0.14
## The line of the hills that breathe, in shares of the picture's width and height.
@export var vision_ridge: PackedVector2Array = PackedVector2Array([Vector2(0.6464, 0.3845), Vector2(0.5714, 0.3376), Vector2(0.4643, 0.3173), Vector2(0.3571, 0.3236), Vector2(0.2643, 0.3617), Vector2(0.1786, 0.4315), Vector2(0.1071, 0.5330), Vector2(0.0750, 0.6409), Vector2(0.1286, 0.7297), Vector2(0.2286, 0.7805), Vector2(0.3429, 0.7931), Vector2(0.4643, 0.7766), Vector2(0.5714, 0.7297), Vector2(0.6464, 0.6561)])
## How far from that line the hills move, in shares of the height.
@export var ridge_width: float = 0.085
@export var breath_seconds: float = 5.5
@export var breath_size: float = 0.055
## The threads of grey water, from where each begins.
@export var stream_from_marsh: PackedVector2Array = PackedVector2Array([Vector2(0.8857, 0.2386), Vector2(0.84, 0.29), Vector2(0.8, 0.32), Vector2(0.7715, 0.3287)])
@export var stream_from_forest: PackedVector2Array = PackedVector2Array([Vector2(0.5821, 0.2094), Vector2(0.6071, 0.2602), Vector2(0.6286, 0.2982), Vector2(0.6607, 0.3325), Vector2(0.6821, 0.3807), Vector2(0.7057, 0.4378)])
@export var stream_from_mountain: PackedVector2Array = PackedVector2Array([Vector2(0.1486, 0.1904), Vector2(0.1586, 0.2411), Vector2(0.2214, 0.2538), Vector2(0.3214, 0.2487), Vector2(0.4286, 0.2538), Vector2(0.5286, 0.2690), Vector2(0.6071, 0.3071), Vector2(0.6607, 0.3744), Vector2(0.7071, 0.4695)])
@export var stream_color: Color = Color(0.55, 0.55, 0.53)
@export var stream_width: float = 0.0075
## How long a thread takes to run all the way down.
@export var stream_seconds: float = 4.0
## Each thread starts this long after the one before it.
@export var stream_stagger_seconds: float = 0.5

## The river's line, from where it starts down to where it leaves the picture.
@export var river_line: PackedVector2Array = PackedVector2Array([Vector2(0.8216, 0.3079), Vector2(0.7682, 0.3299), Vector2(0.7292, 0.3472), Vector2(0.7083, 0.3681), Vector2(0.6999, 0.3935), Vector2(0.7064, 0.4340), Vector2(0.7096, 0.4861), Vector2(0.6999, 0.5324), Vector2(0.6966, 0.5787), Vector2(0.7064, 0.6250), Vector2(0.7194, 0.6597), Vector2(0.7129, 0.7176), Vector2(0.6901, 0.7639), Vector2(0.6673, 0.7986), Vector2(0.6510, 0.8449), Vector2(0.6315, 0.8912), Vector2(0.6055, 0.9375), Vector2(0.5794, 0.9838), Vector2(0.5697, 1.0000)])
## How far from that line its water reaches, in shares of the height.
@export var river_reach: float = 0.09
## How long the grey takes to run down the whole river.
@export var river_seconds: float = 3.5
## How long the water takes to turn grey once the grey reaches it.
@export var river_turn_seconds: float = 0.6

@export_group("The memory")
## Gold flares from the sword's eye, laughter is heard over it, the picture comes
## into focus, stays, is lost in pale light and fades.
@export var memory_flare_seconds: float = 0.8
@export var memory_laughter_seconds: float = 1.8
@export var memory_focus_seconds: float = 2.5
@export var memory_hold_seconds: float = 7.0
@export var memory_pale_seconds: float = 1.8
@export var memory_fade_seconds: float = 0.9
@export var memory_gold: Color = Color(1.0, 0.76, 0.28)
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
## From the last words about the wider cone to the memory.
@export var before_memory_seconds: float = 1.0

@export_group("Taking the scale")
## How near the basin Ulun stands, and the longest he takes to get there.
@export var take_tiles: float = 1.2
## Farther than this from the basin, he does not walk to it.
@export var take_near_tiles: float = 9.0
@export var take_walk_seconds: float = 6.0
## It rises this high, then floats to his hand, this high on him, drawn at this
## share of its size, and is seen there a moment.
@export var take_rise_tiles: float = 1.0
@export var take_rise_seconds: float = 1.2
@export var take_fly_seconds: float = 1.3
@export var take_hand_tiles: float = 0.6
@export var take_hand_size: float = 0.35
@export var take_show_seconds: float = 0.8


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	for field in ["vision_grow_seconds", "vision_look_seconds", "vision_open_seconds", "vision_hold_seconds", "vision_close_seconds", "vision_sink_seconds",
			"memory_flare_seconds", "memory_laughter_seconds", "memory_focus_seconds", "memory_hold_seconds", "memory_pale_seconds", "memory_fade_seconds"]:
		_clamp_field(report, field, 0.0, 600.0)
	_clamp_field(report, "eye_tighten", 0.0, 0.5)
	_clamp_field(report, "eye_light", 0.0, 1.0)
	_clamp_field(report, "river_reach", 0.0, 1.0)
	_clamp_field(report, "river_seconds", 0.05, 600.0)
	_clamp_field(report, "river_turn_seconds", 0.01, 600.0)
	_clamp_field(report, "ridge_width", 0.0, 20.0)
	_clamp_field(report, "breath_seconds", 0.05, 600.0)
	_clamp_field(report, "breath_size", 0.0, 20.0)
	_clamp_field(report, "stream_width", 0.0, 20.0)
	_clamp_field(report, "stream_seconds", 0.05, 600.0)
	_clamp_field(report, "stream_stagger_seconds", 0.0, 60.0)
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
	for field in ["take_tiles", "take_near_tiles", "take_walk_seconds", "take_rise_tiles", "take_rise_seconds", "take_fly_seconds", "take_hand_tiles", "take_hand_size", "take_show_seconds"]:
		_clamp_field(report, field, 0.01, 60.0)
	return report
