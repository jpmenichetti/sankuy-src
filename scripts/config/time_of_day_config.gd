class_name TimeOfDayConfig
extends "res://scripts/config/config_base.gd"
## One time-of-day preset: the light of a map and how the cone's dimming and
## reach follow it. Edit config/time_of_day/<name>.tres; a map picks one by
## name in its companion file (`"time_of_day": "morning"`).

@export_group("Sky and air")
## Color behind everything.
@export var sky_color: Color = Color(0.55, 0.62, 0.7)
@export var ambient_color: Color = Color(0.75, 0.78, 0.85)
@export var ambient_energy: float = 0.5
@export var fog_enabled: bool = false
@export var fog_color: Color = Color(0.8, 0.82, 0.85)
## Thin haze is about 0.01, thick fog 0.1.
@export var fog_density: float = 0.01

@export_group("Sun")
@export var sun_color: Color = Color(1.0, 0.95, 0.85)
## 0 turns the sun off.
@export var sun_energy: float = 1.0
## How high the sun stands, in degrees above the horizon (low = long shadows).
@export var sun_height_degrees: float = 35.0
## Which way the light travels, in degrees around the vertical axis.
@export var sun_direction_degrees: float = 30.0

@export_group("The cone")
## How much the world outside the cone is darkened (replaces vision.tres).
@export var dimming: float = 0.45
## How far the world outside the cone is lifted toward a pale tone (0 = not at
## all). Night and dark rooms keep 0, so dark stays dark.
@export var paleness: float = 0.0
## How strongly a deer moving outside the cone shows as a shape. 0 uses the
## usual strength from vision.tres.
@export var fog_shape_opacity: float = 0.0
## How far the cone reaches, in tiles (replaces vision.tres).
@export var cone_range_tiles: float = 8.0
## Daylight: the ground in the cone's direction is clear to the horizon, and
## only people need to be near to be made out.
@export var far_sight: bool = false

@export_group("Light that travels with Ulun")
## 0 turns it off.
@export var carried_light_energy: float = 0.0
@export var carried_light_color: Color = Color(1.0, 0.95, 0.85)


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "ambient_energy", 0.0, 4.0)
	_clamp_field(report, "fog_density", 0.0, 0.5)
	_clamp_field(report, "sun_energy", 0.0, 8.0)
	_clamp_field(report, "sun_height_degrees", 5.0, 90.0)
	_clamp_field(report, "sun_direction_degrees", -360.0, 360.0)
	_clamp_field(report, "dimming", 0.0, 1.0)
	_clamp_field(report, "paleness", 0.0, 1.0)
	_clamp_field(report, "cone_range_tiles", 1.0, 30.0)
	_clamp_field(report, "fog_shape_opacity", 0.0, 1.0)
	_clamp_field(report, "carried_light_energy", 0.0, 8.0)
	return report
