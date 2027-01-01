class_name ImportConfig
extends Resource
## Tunable values for the asset import tool (tools/import_assets.gd).
## Edit config/import.tres.

@export_group("Canvas")
## Characters are placed on a square canvas this many pixels wide and tall,
## with their feet on the bottom edge.
@export var character_canvas_size: int = 1024
## Empty space kept above the tallest character figure, in pixels.
@export var character_top_margin: int = 48
## Empty space kept on each side of a sprite sheet frame that is wider than
## the canvas allows (four-legged animals), in pixels.
@export var character_side_margin: int = 16
## Textures are resized to a square of this size. They are never keyed or trimmed.
@export var texture_size: int = 512
## UI icons are centered on a square of this size.
@export var ui_size: int = 256
## Empty border kept around a UI icon, in pixels.
@export var ui_padding: int = 16
## Illustrations (the valley map, the library pictures) keep their shape and
## are scaled down so their longest side is at most this many pixels.
@export var illustration_max_size: int = 1536
## The same limit for the layers of a full-screen picture.
@export var layer_max_size: int = 2560

@export_group("Background")
## The flat background color the image tool is asked to use.
@export var key_color: Color = Color(1, 0, 1)
## Pixels closer than this to the key color become fully transparent
## (0 = identical, 1 = as far as possible).
@export_range(0.0, 1.0) var key_hard_distance: float = 0.2
## Edge pixels (see key_edge_width) between the hard and soft distance
## become partly transparent. All edge pixels lose their magenta tint, so
## edges keep no pink fringe.
@export_range(0.0, 1.0) var key_soft_distance: float = 0.55
## How many pixels from the removed background count as edge pixels.
## Pixels further inside the figure are never made transparent or recolored.
@export_range(1, 8) var key_edge_width: int = 2
## An image counts as already transparent when at least this share of its
## border pixels is transparent; then the key color is not used at all.
@export_range(0.0, 1.0) var transparent_border_share: float = 0.5
## Alpha below this counts as empty when trimming and is cleared to zero.
@export_range(0.0, 1.0) var alpha_threshold: float = 0.05

@export_group("Sprite sheets")
## Number of frames in a sheet when the request file doesn't say.
@export var default_sheet_frames: int = 4
## A piece between two gaps with less than this share of the biggest figure's
## pixels is a stray speck, not a figure (0.01 = 1%).
@export_range(0.0, 1.0) var speck_share: float = 0.01
## Height of the band at the top of each frame used to find the head, as a
## share of the tallest frame's height. Frames are centered on the head.
@export_range(0.01, 1.0) var head_band_fraction: float = 0.12

@export_group("Placing by the body")
## A figure placed by its body is reported when the top of it is this much
## wider or narrower than the reference's head (0.1 = 10%).
@export_range(0.0, 1.0) var head_width_tolerance: float = 0.12
