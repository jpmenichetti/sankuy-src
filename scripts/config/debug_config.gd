class_name DebugConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for developer tools. Edit config/debug.tres.
## This file is always read from inside the game, never from the config
## folder next to the app, so a shipped build can turn the tools off here.

## Frames to wait before taking a screenshot, so the scene has settled and
## shaders have compiled.
@export var screenshot_wait_frames: int = 30
## Window size for screenshots, in pixels.
@export var screenshot_size: Vector2i = Vector2i(1600, 900)
## Frames timed before a screenshot, to print the average frame time (0 to skip).
@export var frame_time_frames: int = 120
## Test-only keys (F5 reloads configs and dialog, F6 jumps to the next map, F7
## gives or takes the sword, F8 jumps to the next part of the chapter, F9
## starts inside the shrine, G or the Back button previews the gold cone)
## work only while this is on.
@export var dev_tools_enabled: bool = true
## The name in config/chapter_parts.json of the part F9 opens.
@export var shrine_part: String = "Inside the shrine"
## The maps F6 jumps between, in order, each at its first arrival spot.
@export var dev_maps: PackedStringArray = PackedStringArray(["farm", "village", "ruins", "river", "wood", "test_clearing"])
## Draws the sight rays as lines, to see where they stop.
@export var show_vision_fan: bool = false
## Draws each deer's hearing range as a circle and its state above it.
@export var show_enemy_debug: bool = false
## How long messages stay on screen, in seconds.
@export var message_seconds: float = 3.0
## Size of the text in on-screen messages.
@export var overlay_font_size: int = 16
## Color behind on-screen messages.
@export var overlay_backing_color: Color = Color(0.05, 0.05, 0.08, 0.75)


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "screenshot_wait_frames", 1, 600)
	_clamp_field(report, "frame_time_frames", 0, 600)
	_clamp_field(report, "message_seconds", 0.5, 30.0)
	_clamp_field(report, "overlay_font_size", 8, 48)
	return report
