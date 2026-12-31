class_name MenuConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for the pause menu, the map and the library. Edit config/menu.tres.

@export_group("Look")
## Border width and corner roundness of the panels, in pixels.
@export var panel_border_width: int = 3
@export var panel_corner_radius: int = 18
## Space inside a panel, in pixels.
@export var panel_padding: int = 24
## Space between rows in lists, in pixels.
@export var row_spacing: int = 10
## Width and height the library is laid out for before the window size is known.
@export var reference_width: float = 1280.0
@export var reference_height: float = 720.0
## Width of a portrait as a share of its height.
@export var portrait_aspect: float = 0.8
## How see-through a place is that is only named, not yet visited (1 = solid).
@export var named_place_alpha: float = 0.6

@export_group("Menu")
## Width of the main list's panel, in pixels.
@export var list_width: float = 360.0
## Size of the list's words.
@export var item_size: int = 28
## Size of titles ("Paused", "Map", "Library").
@export var title_size: int = 36
## Size of reading text (library paragraphs, map labels).
@export var text_size: int = 22
## A name's drawn icon, as a multiple of the text size beside it.
@export var name_icon_scale: float = 1.3
## Space kept between a screen and the window's edges, in pixels.
@export var screen_margin: float = 48.0
## Width of the Settings panel and of its names, in pixels.
@export var settings_width: float = 640.0
@export var settings_label_width: float = 180.0

@export_group("Map")
## Size of the mask of the open areas, in pixels along its long side.
@export var fog_mask_size: int = 768
## How soft the fog's edge is (0.01 = hard, 0.5 = very soft).
@export var fog_edge_softness: float = 0.25
## How far the puffs of cloud reach into an open area, as a share of the map's
## width. Keep it under half the streams' line_width in library/valley.json.
@export var cloud_ragged: float = 0.012
## The two layers of the cloud picture: each one's width as a share of the
## map's, and how fast it drifts, in map widths a second.
@export var cloud_size: float = 0.6
@export var cloud_size_second: float = 0.43
@export var cloud_speed: float = 0.004
@export var cloud_speed_second: float = 0.007
## Size of the place icons, in pixels.
@export var place_icon_size: int = 34
## Size of the marker showing where Ulun is, in pixels.
@export var marker_size: int = 44

@export_group("Library")
## Share of the screen's width taken by the list of names.
@export var list_share: float = 0.26
## Height of the portrait, as a share of the screen's height.
@export var portrait_share: float = 0.5

@export_group("Colors")
@export var dim_color: Color = Color(0.02, 0.02, 0.04, 0.72)
@export var panel_color: Color = Color(0.07, 0.06, 0.09, 0.94)
@export var border_color: Color = Color(0.85, 0.72, 0.4, 1.0)
@export var text_color: Color = Color(0.96, 0.94, 0.88, 1.0)
@export var highlight_color: Color = Color(1.0, 0.85, 0.45, 1.0)
@export var fog_color: Color = Color(0.62, 0.6, 0.56, 1.0)
@export var place_label_color: Color = Color(0.12, 0.09, 0.05, 1.0)
@export var place_outline_color: Color = Color(1.0, 1.0, 1.0, 0.8)
## Shown in place of the map picture when it is missing.
@export var map_fallback_color: Color = Color(0.78, 0.72, 0.58, 1.0)
## Shown in place of a portrait when there is none.
@export var plain_portrait_color: Color = Color(0.2, 0.18, 0.24, 1.0)
## A choice that can't be made, such as Continue with no save.
@export var disabled_color: Color = Color(0.45, 0.43, 0.42, 1.0)

@export_group("Title screen")
@export var title_background: Color = Color(0.05, 0.07, 0.06, 1.0)
## Size of the game's name, in pixels.
@export var game_name_size: int = 64
## How far down the screen the name and the list sit, as shares of its height.
@export var game_name_height: float = 0.22
@export var title_list_height: float = 0.62


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "panel_border_width", 0, 20)
	_clamp_field(report, "panel_corner_radius", 0, 60)
	_clamp_field(report, "panel_padding", 0, 100)
	_clamp_field(report, "row_spacing", 0, 60)
	_clamp_field(report, "reference_width", 320.0, 7680.0)
	_clamp_field(report, "reference_height", 240.0, 4320.0)
	_clamp_field(report, "portrait_aspect", 0.3, 2.0)
	_clamp_field(report, "named_place_alpha", 0.1, 1.0)
	_clamp_field(report, "list_width", 160.0, 1200.0)
	_clamp_field(report, "item_size", 10, 72)
	_clamp_field(report, "title_size", 10, 96)
	_clamp_field(report, "text_size", 10, 64)
	_clamp_field(report, "name_icon_scale", 0.5, 3.0)
	_clamp_field(report, "screen_margin", 0.0, 300.0)
	_clamp_field(report, "settings_width", 320.0, 1600.0)
	_clamp_field(report, "settings_label_width", 60.0, 500.0)
	_clamp_field(report, "fog_mask_size", 16, 1024)
	_clamp_field(report, "fog_edge_softness", 0.01, 0.5)
	_clamp_field(report, "cloud_ragged", 0.001, 0.05)
	_clamp_field(report, "cloud_size", 0.05, 4.0)
	_clamp_field(report, "cloud_size_second", 0.05, 4.0)
	_clamp_field(report, "cloud_speed", 0.0, 0.5)
	_clamp_field(report, "cloud_speed_second", 0.0, 0.5)
	_clamp_field(report, "place_icon_size", 8, 128)
	_clamp_field(report, "marker_size", 8, 128)
	_clamp_field(report, "list_share", 0.1, 0.6)
	_clamp_field(report, "portrait_share", 0.2, 0.9)
	_clamp_field(report, "game_name_size", 16, 160)
	_clamp_field(report, "game_name_height", 0.05, 0.5)
	_clamp_field(report, "title_list_height", 0.4, 0.85)
	return report
