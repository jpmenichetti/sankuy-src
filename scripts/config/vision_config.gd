class_name VisionConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for the field of view. Edit config/vision.tres.
## Distances are in tiles (one tile is one world unit).

@export_group("Cone")
## Width of the cone, in degrees.
@export var cone_angle_degrees: float = 90.0
## How much wider the cone gets with every scale Ulun carries, in degrees.
@export var cone_degrees_per_scale: float = 20.0
## How long the cone takes to widen after a scale is healed.
@export var cone_widen_seconds: float = 2.0
## How far the cone reaches, in tiles.
@export var cone_range_tiles: float = 8.0
## The area right around Ulun that is always clear, in tiles.
@export var near_radius_tiles: float = 1.0
## Height above the floor where sight rays travel, in tiles.
@export var sight_height: float = 0.5
## Number of rays that scan the cone. More rays follow corners more exactly.
@export var ray_count: int = 181

@export_group("Sun carvings")
## How long the gold cone must rest on a carving to open it, in seconds.
@export var carving_rest_seconds: float = 0.5
## How long a sealed wall takes to sink into the floor, in seconds.
@export var door_open_seconds: float = 1.2
## The carving's color and brightness once it glows.
@export var carving_glow_color: Color = Color(1.0, 0.78, 0.3)
@export var carving_glow_strength: float = 2.5
## Solids (anything higher than this above the floor) are lit or dimmed one
## tile at a time, so a face never splits at the cone's edge. `face_nudge`
## is how far a side face's point is pushed into the solid to find its tile.
@export var solid_height: float = 0.08
@export var face_nudge: float = 0.3
## On: a solid is lit a whole tile at a time. Off: the cone cuts across it.
@export var snap_solids: bool = false
## Width of the medallion picture, in tiles.
@export var carving_size_tiles: float = 0.8
## How long the eye takes to open once the carving is lit, in seconds.
@export var carving_eye_seconds: float = 0.3

@export_group("Look of the dimming")
## How much the world outside the cone is darkened (0 = not at all, 1 = black).
@export var dimming: float = 0.45
## How much color is drained outside the cone (0 = none, 1 = grey).
@export var desaturation: float = 0.6
## Softness of the cone's far edge, in tiles.
@export var edge_softness_tiles: float = 0.3
## Softness of the cone's sides, in degrees.
@export var angle_softness_degrees: float = 4.0
## How far past an obstacle's front face counts as lit on screen, in tiles,
## so the walls Ulun looks at read as seen.
@export var wall_bleed_tiles: float = 0.75

@export_group("Focus")
## How far out of focus the world outside the cone is at each strength, as a
## mip level of the screen (0 = sharp; each step of 1 doubles the blur).
@export var blur_soft_level: float = 1.2
@export var blur_medium_level: float = 2.0
@export var blur_strong_level: float = 3.0
## Which strength the game uses: 0 soft, 1 medium, 2 strong. F4 tries the others.
@export var blur_strength: int = 1
## The share of the blur used right next to Ulun, so no bright halo forms
## around him, and how many tiles past his circle the full blur is reached.
@export var blur_near_share: float = 0.35
@export var blur_near_tiles: float = 3.0
## How far past the cone's edge focus is fully lost, in tiles and degrees.
@export var blur_edge_tiles: float = 1.5
@export var blur_edge_degrees: float = 12.0
## The tone the unseen world pales toward, by each time of day's paleness.
@export var pale_outside_color: Color = Color(0.78, 0.8, 0.84)

@export_group("Light on characters")
## Softness of the cone's sides where they cross a character, in degrees.
@export var card_angle_softness_degrees: float = 12.0
## Softness of the cone's far edge where it crosses a character, in tiles.
@export var card_edge_softness_tiles: float = 0.9
## Curve of that soft edge: 1 is even, higher stays dim longer.
@export var card_edge_curve: float = 1.4
## How many characters can be partly lit at once; the nearest ones win.
@export var card_limit: int = 32
## Seconds a deer takes to fade in or out of sight.
@export var reveal_fade_seconds: float = 0.2

@export_group("People")
## How near a person must be to be there at all: all of them up to the first
## distance or the cone's reach, whichever is farther, fading out over the
## difference between the two. With memory on, this only limits whom a talker
## brings into sight; otherwise it is how far the soft picture shows.
@export var people_full_tiles: float = 10.0
@export var people_gone_tiles: float = 12.0
## With far sight, how far the ground is scanned: past the screen's edge.
@export var horizon_tiles: float = 40.0
## With far sight, how near a person must be to be seen sharp.
@export var recognize_tiles: float = 8.0
## The height in pixels a picture is shrunk to for that shape: fewer rows, less
## detail.
@export var people_memory_shape_rows: int = 32
## How long the shape of someone Ulun has lost sight of stays where he saw them.
## 0: nearby people stay visible as blurry shapes outside the cone instead.
@export var people_memory_seconds: float = 3.0
## How solid that shape is when it appears (it then fades).
@export var people_memory_opacity: float = 0.4
## How near a chest or a carving must be for Ulun to remark on it.
@export var notice_range_tiles: float = 8.0
## The blur of a soft picture: its radius as a share of the picture's height.
@export var people_blur_share: float = 0.045
@export var people_soft_opacity: float = 0.9
@export var people_paleness: float = 0.25
## Half the width of a person, for the cone's edge and walls across them.
@export var people_half_width_tiles: float = 0.4

@export_group("Color")
## Tint inside the cone while it is pale.
@export var pale_color: Color = Color(0.85, 0.92, 1.0)
## Tint inside the cone while it is gold.
@export var gold_color: Color = Color(1.0, 0.82, 0.35)
## How strongly the cone color tints the world (0 = not at all, 1 = fully).
@export var tint_strength: float = 0.25
## Seconds the cone takes to change between pale and gold.
@export var color_transition_seconds: float = 1.0

@export_group("Hidden enemies")
## Opacity of the faint shape a hidden enemy shows in the fog (0 = invisible,
## 1 = solid).
@export var fog_shape_opacity: float = 0.25
## When on, only a moving hidden enemy shows a fog shape; a still one is not
## drawn at all.
@export var fog_shapes_only_when_moving: bool = true
## Speed in tiles per second above which a hidden enemy counts as moving.
@export var fog_shape_min_speed: float = 0.3
## Seconds an enemy stays drawn after it leaves the cone, so it doesn't
## flicker at the edge.
@export var reveal_linger_seconds: float = 0.15
## Color a fog shape is tinted toward. It replaces the picture's colors, so
## the shape shows no detail.
@export var fog_shape_color: Color = Color(0.12, 0.12, 0.16)
## How soft a fog shape's outline is (1 = sharp, higher is blurrier).
@export var fog_shape_blur: int = 12

## The most rays the shader can hold. This is a limit of the dimming shader,
## not a tuning value.
const MAX_RAYS := 256
## The most character cards the shader can hold.
const MAX_CARDS := 32

@export_group("Flat pictures in dark rooms")
## How bright a picture is far from the light Ulun carries (0 to 1), how bright
## one in the cone is at least, and how long going from dark to bright takes.
@export var dark_picture_dim: float = 0.06
@export var dark_picture_seen: float = 0.8
@export var dark_picture_light_seconds: float = 0.25
## Half the width of a picture, for telling whether the cone touches it.
@export var dark_picture_half_width_tiles: float = 0.45
## How much gold the eye of an opened sun plate keeps in the dark (0 to 1).
@export var dark_picture_eye_glow: float = 0.35


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "cone_angle_degrees", 10.0, 360.0)
	_clamp_field(report, "cone_degrees_per_scale", 0.0, 60.0)
	_clamp_field(report, "cone_widen_seconds", 0.01, 20.0)
	_clamp_field(report, "cone_range_tiles", 1.0, 40.0)
	_clamp_field(report, "near_radius_tiles", 0.0, 4.0)
	_clamp_field(report, "sight_height", 0.1, 1.5)
	_clamp_field(report, "ray_count", 3, MAX_RAYS)
	_clamp_field(report, "dimming", 0.0, 1.0)
	_clamp_field(report, "carving_rest_seconds", 0.05, 10.0)
	_clamp_field(report, "door_open_seconds", 0.0, 10.0)
	_clamp_field(report, "carving_glow_strength", 0.0, 10.0)
	_clamp_field(report, "solid_height", 0.0, 1.0)
	_clamp_field(report, "face_nudge", 0.01, 0.45)
	_clamp_field(report, "carving_size_tiles", 0.2, 1.0)
	_clamp_field(report, "carving_eye_seconds", 0.0, 3.0)
	_clamp_field(report, "desaturation", 0.0, 1.0)
	_clamp_field(report, "edge_softness_tiles", 0.0, 3.0)
	_clamp_field(report, "angle_softness_degrees", 0.0, 30.0)
	_clamp_field(report, "wall_bleed_tiles", 0.0, 3.0)
	_clamp_field(report, "card_angle_softness_degrees", 0.0, 45.0)
	_clamp_field(report, "card_edge_softness_tiles", 0.0, 3.0)
	_clamp_field(report, "card_edge_curve", 0.2, 5.0)
	_clamp_field(report, "card_limit", 0, MAX_CARDS)
	_clamp_field(report, "reveal_fade_seconds", 0.0, 2.0)
	_clamp_field(report, "tint_strength", 0.0, 1.0)
	_clamp_field(report, "people_full_tiles", 0.0, 60.0)
	_clamp_field(report, "people_gone_tiles", 0.0, 60.0)
	_clamp_field(report, "people_blur_share", 0.0, 0.1)
	_clamp_field(report, "notice_range_tiles", 1.0, 40.0)
	_clamp_field(report, "people_memory_seconds", 0.0, 20.0)
	_clamp_field(report, "people_memory_opacity", 0.0, 1.0)
	_clamp_field(report, "horizon_tiles", 10.0, 80.0)
	_clamp_field(report, "recognize_tiles", 1.0, 40.0)
	_clamp_field(report, "people_soft_opacity", 0.0, 1.0)
	_clamp_field(report, "people_paleness", 0.0, 1.0)
	_clamp_field(report, "people_half_width_tiles", 0.05, 2.0)
	_clamp_field(report, "blur_soft_level", 0.0, 5.0)
	_clamp_field(report, "blur_medium_level", 0.0, 5.0)
	_clamp_field(report, "blur_strong_level", 0.0, 5.0)
	_clamp_field(report, "blur_strength", 0, 2)
	_clamp_field(report, "blur_near_share", 0.0, 1.0)
	_clamp_field(report, "blur_near_tiles", 0.0, 10.0)
	_clamp_field(report, "blur_edge_tiles", 0.0, 6.0)
	_clamp_field(report, "blur_edge_degrees", 0.0, 45.0)
	_clamp_field(report, "color_transition_seconds", 0.0, 10.0)
	_clamp_field(report, "fog_shape_opacity", 0.0, 1.0)
	_clamp_field(report, "fog_shape_min_speed", 0.0, 5.0)
	_clamp_field(report, "reveal_linger_seconds", 0.0, 2.0)
	_clamp_field(report, "dark_picture_dim", 0.0, 1.0)
	_clamp_field(report, "dark_picture_seen", 0.0, 1.0)
	_clamp_field(report, "dark_picture_light_seconds", 0.01, 5.0)
	_clamp_field(report, "dark_picture_half_width_tiles", 0.0, 2.0)
	_clamp_field(report, "dark_picture_eye_glow", 0.0, 1.0)
	_clamp_field(report, "fog_shape_blur", 1, 64)
	return report
