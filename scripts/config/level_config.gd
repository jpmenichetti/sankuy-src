class_name LevelConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for building levels. Edit config/level.tres.

## The map to open, without ".txt", from the levels/ folder. Add "@name" to
## land on one of the map's named arrival spots, for example "village@from_ruins".
@export var start_level: String = "farm"
## Seconds the screen takes to fade out, and again to fade in, when Ulun walks
## onto an exit.
@export var map_fade_seconds: float = 0.4
## Wait before trying again when the game could not be saved, in seconds.
@export var save_retry_seconds: float = 5.0

@export_group("The first minute")
## A new game: seconds of black, then the cone opening like an eye, then the
## world around it coming up.
@export var opening_black_seconds: float = 0.6
@export var opening_eye_seconds: float = 1.4
@export var opening_light_seconds: float = 0.8
## The first hints leave once Ulun has turned his look this many degrees and
## walked this many tiles.
@export var hint_look_degrees: float = 120.0
@export var hint_move_tiles: float = 2.0
@export var hint_text_size: int = 30
@export var hint_fade_seconds: float = 0.3

@export_group("Heights")
## Height of walls, in tiles.
@export var wall_height: float = 1.0
## Height of trees, in tiles.
@export var tree_height: float = 1.2
## Height of rocks, in tiles.
@export var rock_height: float = 0.6
## How far the water surface sits below the floor, in tiles.
@export var water_depth: float = 0.3
## How the water slides, in tiles a second (across the map's columns, down its lines).
@export var water_flow: Vector2 = Vector2(0.0, 0.35)
## How bright the light streaks on the water are.
@export var water_streaks: float = 0.22
## Size of a flat stone in the water, in tiles.
@export var stepping_stone_radius: float = 0.46

@export_group("Rubble")
## How high above the floor a falling rubble block starts, in tiles.
@export var rubble_drop_tiles: float = 4.0
## How long a block takes to fall, in seconds.
@export var rubble_fall_seconds: float = 0.35
## The wait between one block starting to fall and the next, in seconds.
@export var rubble_stagger_seconds: float = 0.08
## How long the scene waits for the blocks to land, in seconds.
@export var rubble_settle_seconds: float = 0.9
## How long the dust cloud from a block lasts, in seconds.
@export var dust_seconds: float = 1.0
## The size of one puff of dust and of one stone chip, in tiles, and the dust's color.
@export var dust_size: float = 0.45
@export var chip_size: float = 0.09
@export var dust_color: Color = Color(0.6, 0.55, 0.47, 0.65)

## Puffs in one cloud of dust, and chips in one hop.
@export var dust_count: int = 12
@export var chip_count: int = 10
## When the hidden stairs open: places where dust and chips break out, and clods
## of soil that fall into the pit.
@export var stairs_burst_count: int = 7
@export var stairs_clod_count: int = 16

@export_group("Ash")
## How long a grey plant takes to break up, in seconds.
@export var crumble_seconds: float = 0.9
## Flakes from one plant, their size in tiles and how long each one drifts.
@export var flake_count: int = 24
@export var flake_size: float = 0.16
@export var flake_seconds: float = 1.6
## The mark left on the soil: size in tiles and color (alpha is how dark).
@export var smudge_size: float = 0.42
@export var smudge_color: Color = Color(0.32, 0.3, 0.28, 0.75)

@export_group("Sizes")
## Radius of a tree, in tiles (blocking shape and crown).
@export var tree_radius: float = 0.4
## Width of a rock, in tiles.
@export var rock_size: float = 0.9
## Height of the invisible block under water, in tiles. It must overlap Ulun's body.
@export var water_collider_height: float = 1.0
## Trunk radius at the top and at the bottom, in tiles.
@export var trunk_top_radius: float = 0.15
@export var trunk_bottom_radius: float = 0.2
## Share of the tree's height that is trunk (the rest is crown).
@export var trunk_height_share: float = 0.7

@export_group("Leaves")
## Size of a broad tree's crown, in tiles: its outer clumps reach up to about
## 1.4 times this from the trunk.
@export var broad_crown_radius: float = 0.85
## How uneven each clump's surface is (share of its size).
@export var leaf_bump: float = 0.22
## Loose leaves poking out of each clump, and their size in tiles.
@export var leaf_count: int = 60
@export var leaf_size: float = 0.09
## How many different crown shapes each kind of tree (and the bushes) has.
@export var tree_crown_variants: int = 6

@export_group("Farm")
## Height of one crop plant, in tiles (each differs a little).
@export var crop_plant_size: float = 0.55
## Plants on each crop tile: the fewest and the most.
@export var crop_plants_min: int = 2
@export var crop_plants_max: int = 3
## How many tiles from the grey rows a green plant starts turning yellowish.
@export var crop_fade_tiles: float = 4.0
## The color a failing plant is tinted toward, just before it turns grey.
@export var crop_yellow_color: Color = Color(0.95, 0.85, 0.45)
## Radius and height of the raised soil ridges, in tiles.
@export var ridge_radius: float = 0.11
@export var ridge_height: float = 0.08
## How far the plants sway (tiles) and how fast.
@export var crop_sway: float = 0.03
@export var crop_sway_speed: float = 1.4
## How close Ulun must be (tiles) for plants to lean away, and how far they lean.
@export var crop_push_radius: float = 0.7
@export var crop_push_strength: float = 0.25
## How close Ulun must come (tiles) to crumble a grey plant.
@export var crop_touch_radius: float = 0.35
## Height of a fence, in tiles.
@export var fence_height: float = 0.55
## Height of the well's stone ring, in tiles.
@export var well_height: float = 0.6
## Size of the well's roof, compared with a house roof.
@export var well_roof_scale: float = 0.5
## Radius of the well, in tiles.
@export var well_radius: float = 0.42

@export_group("Physics layers")
## Layer number of things that block walking.
@export var solid_layer: int = 1
## Layer number of things that block sight.
@export var blocks_sight_layer: int = 2
## Layer number enemies sit on.
@export var enemies_layer: int = 3

@export_group("Textures")
## How many times a grass or stone image repeats per tile (0.25 = one image
## covers four tiles). Used once the real images are in assets/textures/.
@export var texture_tiling: float = 0.25

@export_group("Stand-in colors")
## Used until the real grass and stone images arrive.
@export var floor_color: Color = Color(0.56, 0.68, 0.4)
@export var wall_color: Color = Color(0.62, 0.6, 0.56)
@export var trunk_color: Color = Color(0.42, 0.3, 0.2)
@export var crown_color: Color = Color(0.25, 0.5, 0.25)
@export var rock_color: Color = Color(0.5, 0.5, 0.52)
@export var water_color: Color = Color(0.25, 0.45, 0.7)
## The water's color where the poison has turned it all grey.
@export var water_grey_color: Color = Color(0.47, 0.47, 0.45)
## The shrine's door in the grey wood.
@export var shrine_door_height: float = 2.4
## The stone serpent's face that is the shrine's door.
@export var serpent_color: Color = Color(0.5, 0.58, 0.5)
## How worn its stone is (0: just carved, 1: as worn as it gets), and how much
## moss grows on it.
@export var serpent_age: float = 0.8
@export var serpent_moss: float = 0.5
@export var serpent_moss_color: Color = Color(0.3, 0.36, 0.2)
## The shrine behind its door: how high its lowest step is, how many steps lie
## on top of it, and how much higher and further back each one is, in tiles.
@export var shrine_body_height: float = 2.9
@export var shrine_steps: int = 2
@export var shrine_step_height: float = 0.9
@export var shrine_step_inset: float = 1.6
@export var stepping_stone_color: Color = Color(0.86, 0.84, 0.78)
@export var soil_color: Color = Color(0.4, 0.28, 0.18)
## The sandy path drawn on exit tiles, so you can see where a map ends.
@export var path_color: Color = Color(0.85, 0.74, 0.5)
@export var crop_green_color: Color = Color(0.3, 0.62, 0.25)
@export var crop_grey_color: Color = Color(0.58, 0.56, 0.52)
@export var fence_color: Color = Color(0.5, 0.36, 0.22)
@export var well_color: Color = Color(0.55, 0.54, 0.52)
@export var well_water_color: Color = Color(0.12, 0.2, 0.3)

@export_group("Ruins")
## Floor and wall colors of dark interiors, used until ruin_floor.png arrives (walls use the stone image).
@export var ruin_floor_color: Color = Color(0.46, 0.45, 0.42)
@export var ruin_wall_color: Color = Color(0.5, 0.48, 0.45)
## The tint of a large serpent carved into a wall.
@export var wall_carving_tint: Color = Color(1.7, 1.62, 1.45)
## A worn wall block is at least this share of the full wall height (1 = no wear).
@export var ruin_block_min_share: float = 0.65
## Chance a wall tile has a broken corner, a pile of rubble at its foot, a serpent panel, hanging roots, vines.
@export var ruin_missing_corner_chance: float = 0.3
@export var ruin_rubble_chance: float = 0.6
@export var ruin_panel_chance: float = 0.1
@export var ruin_root_chance: float = 0.15
@export var ruin_vine_chance: float = 0.18
## Chance a floor tile beside a wall has a fallen column.
@export var ruin_column_chance: float = 0.05
## How much lighter or darker each block of stone may be (0.08 = 8%).
@export var ruin_tint_range: float = 0.08
@export var ruin_vine_grey: Color = Color(0.5, 0.48, 0.4)
@export var ruin_vine_green: Color = Color(0.25, 0.5, 0.2)
@export var ruin_root_color: Color = Color(0.35, 0.24, 0.15)

@export_group("Stairs")
## The hidden stairs: how deep the hole is, how many steps, and how long the
## ground takes to crack, the steps to rise and the slabs to fall, in seconds.
@export var hole_depth: float = 0.9
@export var hole_steps: int = 6
@export var stairs_break_seconds: float = 0.9
@export var slab_fall_seconds: float = 0.5
@export var steps_rise_seconds: float = 0.7
## How deep the caved-in hole in the field is, and the pause of cracking in the
## ruins ceiling before the first slab falls, in seconds.
@export var collapsed_depth: float = 0.35
@export var ceiling_crack_seconds: float = 0.8
## Colors of the pit, its worn steps and the faint light in the doorway.
@export var hole_wall_color: Color = Color(0.3, 0.27, 0.24)
@export var hole_step_color: Color = Color(0.5, 0.47, 0.43)
@export var hole_light_color: Color = Color(1.0, 0.8, 0.45)
@export var soil_edge_color: Color = Color(0.3, 0.22, 0.15)
## The grey, dry ground inside the ring of stones.
@export var grey_ground_color: Color = Color(0.6, 0.58, 0.53)
@export var grey_ground_strength: float = 0.9
## How clearly dead grass and dust show on the grey ground; 0 is flat.
@export var grey_ground_texture: float = 1.5

@export_group("Trees")
## How far a tree stands from the middle of its tile (tiles), how much its
## height, width and green vary (0.25 = up to a quarter either way), and how far
## it leans (degrees).
@export var tree_offset_max: float = 0.18
@export var tree_height_variation: float = 0.22
@export var tree_width_variation: float = 0.18
@export var tree_green_variation: float = 0.12
@export var tree_lean_degrees: float = 6.0
## Tall (Y) and young (y) trees are this many times the usual height.
@export var tall_tree_scale: float = 1.6
@export var young_tree_scale: float = 0.6
## An old dry (Q) tree: how many times as thick and as tall as a usual one.
@export var thick_tree_scale: float = 2.2
@export var thick_tree_height_scale: float = 1.7
## The dry (X) tree's grey, and how much crowns sway (tiles) and how fast.
@export var dry_tree_color: Color = Color(0.45, 0.42, 0.38)
@export var tree_sway: float = 0.03
@export var tree_sway_speed: float = 1.2

@export_group("Houses")
## The village houses: wall, base and roof heights and the roof's overhang, in tiles.
@export var house_wall_height: float = 1.5
@export var house_base_height: float = 0.35
@export var house_roof_height: float = 1.2
@export var house_roof_overhang: float = 0.3
@export var house_plaster_color: Color = Color(0.86, 0.8, 0.68)
@export var house_stone_color: Color = Color(0.5, 0.48, 0.44)
@export var house_beam_color: Color = Color(0.32, 0.22, 0.14)
@export var house_thatch_color: Color = Color(0.72, 0.6, 0.34)
@export var house_window_color: Color = Color(0.16, 0.15, 0.18)
## Ñay's house: a lower roof, how much of its length the ridge takes (0 is a
## point), ochre walls and how far the plaster picture whitens them (0 to 1),
## the window with the lamp lit, and the baskets by the door (pale, so they
## stand out against the stone base).
@export var nay_house_roof_height: float = 0.95
@export var nay_house_ridge_share: float = 0.45
@export var nay_house_plaster_color: Color = Color(0.8, 0.58, 0.28)
@export var nay_house_plaster_whiten: float = 0.3
@export var nay_house_window_lit_color: Color = Color(1.0, 0.8, 0.32)
@export var nay_house_basket_color: Color = Color(0.86, 0.68, 0.4)

## The well's stains, and the colors of the village's small details.
@export var well_stain_color: Color = Color(0.55, 0.55, 0.52)
@export var trail_color: Color = Color(0.5, 0.4, 0.28)
@export var bush_color: Color = Color(0.25, 0.4, 0.2)
@export var tall_grass_color: Color = Color(0.42, 0.55, 0.28)
@export var stump_color: Color = Color(0.4, 0.28, 0.17)
@export var firewood_color: Color = Color(0.5, 0.35, 0.2)
## How tall the low details are (they block walking, not sight).
@export var detail_height: float = 0.45

@export_group("Fading")
## Roofs and crowns between the camera and Ulun: how see-through they get (0 to 1)
## and how long they take, in seconds.
@export var fade_transparency: float = 0.55
@export var fade_seconds: float = 0.25
## Whether house roofs fade at all. Off, a roof always stays solid, even when
## it hides Ulun. (Tree crowns and the well roof still fade.)
@export var house_roofs_fade: bool = false

@export_group("Rocks")
## How far a rock leans, at most, in degrees, and how much its size and color vary.
@export var rock_lean_degrees: float = 12.0
@export var rock_size_variation: float = 0.2
@export var rock_tint_range: float = 0.08
## How tall a standing stone is drawn, as a multiple of its block's height.
@export var stone_height_min: float = 1.2
@export var stone_height_max: float = 1.5
## How wide a standing stone is drawn, as a share of rock_size.
@export var stone_width_min: float = 0.76
@export var stone_width_max: float = 0.9
## The old stones of the field's ring: taller, with moss at the foot.
@export var ring_rock_height: float = 1.1
@export var moss_color: Color = Color(0.3, 0.5, 0.22)

@export_group("The great seal")
@export var seal_height: float = 2.3
@export var seal_color: Color = Color(0.62, 0.62, 0.58)
## How big the sun carving on it is, in tiles.
@export var seal_carving_tiles: float = 1.0
## The pale light in its crack.
@export var seal_glow_color: Color = Color(0.7, 0.85, 0.8)
@export var seal_glow_strength: float = 0.5
## The crack's line, as a share of its picture's width.
@export var seal_glow_width: float = 0.03


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "wall_height", 0.3, 4.0)
	_clamp_field(report, "tree_height", 0.3, 4.0)
	_clamp_field(report, "rock_height", 0.3, 4.0)
	_clamp_field(report, "water_depth", 0.05, 2.0)
	_clamp_field(report, "water_streaks", 0.0, 1.0)
	_clamp_field(report, "stepping_stone_radius", 0.2, 0.5)
	_clamp_field(report, "rubble_drop_tiles", 0.5, 20.0)
	_clamp_field(report, "rubble_fall_seconds", 0.05, 3.0)
	_clamp_field(report, "rubble_stagger_seconds", 0.0, 1.0)
	_clamp_field(report, "rubble_settle_seconds", 0.1, 5.0)
	_clamp_field(report, "dust_seconds", 0.2, 4.0)
	_clamp_field(report, "well_roof_scale", 0.2, 1.0)
	_clamp_field(report, "dust_size", 0.05, 1.5)
	_clamp_field(report, "chip_size", 0.02, 0.4)
	_clamp_field(report, "crumble_seconds", 0.1, 4.0)
	_clamp_field(report, "dust_count", 1, 64)
	_clamp_field(report, "chip_count", 1, 64)
	_clamp_field(report, "stairs_burst_count", 0, 40)
	_clamp_field(report, "stairs_clod_count", 0, 60)
	_clamp_field(report, "flake_count", 1, 80)
	_clamp_field(report, "flake_size", 0.02, 0.3)
	_clamp_field(report, "flake_seconds", 0.2, 5.0)
	_clamp_field(report, "smudge_size", 0.0, 1.5)
	_clamp_field(report, "tree_radius", 0.1, 0.49)
	_clamp_field(report, "tree_crown_variants", 1, 24)
	_clamp_field(report, "rock_size", 0.2, 1.0)
	_clamp_field(report, "water_collider_height", 0.3, 4.0)
	_clamp_field(report, "trunk_top_radius", 0.02, 0.45)
	_clamp_field(report, "trunk_bottom_radius", 0.02, 0.45)
	_clamp_field(report, "trunk_height_share", 0.2, 0.9)
	_clamp_field(report, "texture_tiling", 0.05, 4.0)
	_clamp_field(report, "map_fade_seconds", 0.0, 5.0)
	_clamp_field(report, "save_retry_seconds", 0.05, 60.0)
	_clamp_field(report, "crop_plant_size", 0.1, 1.2)
	_clamp_field(report, "crop_plants_min", 1, 6)
	_clamp_field(report, "crop_plants_max", 1, 6)
	_clamp_field(report, "crop_fade_tiles", 0.5, 20.0)
	_clamp_field(report, "ridge_radius", 0.03, 0.2)
	_clamp_field(report, "ridge_height", 0.02, 0.3)
	_clamp_field(report, "crop_sway", 0.0, 0.2)
	_clamp_field(report, "crop_sway_speed", 0.1, 6.0)
	_clamp_field(report, "crop_push_radius", 0.2, 2.0)
	_clamp_field(report, "crop_push_strength", 0.0, 0.6)
	_clamp_field(report, "crop_touch_radius", 0.1, 0.8)
	_clamp_field(report, "fence_height", 0.2, 1.5)
	_clamp_field(report, "well_height", 0.2, 1.5)
	_clamp_field(report, "well_radius", 0.2, 0.49)
	_clamp_field(report, "solid_layer", 1, 32)
	_clamp_field(report, "blocks_sight_layer", 1, 32)
	_clamp_field(report, "enemies_layer", 1, 32)
	for key in ["ruin_block_min_share", "ruin_missing_corner_chance", "ruin_rubble_chance", "ruin_panel_chance", "ruin_root_chance", "ruin_vine_chance", "ruin_column_chance"]:
		_clamp_field(report, key, 0.0, 1.0)
	_clamp_field(report, "ruin_block_min_share", 0.2, 1.0)
	_clamp_field(report, "ruin_tint_range", 0.0, 0.4)
	_clamp_field(report, "hole_depth", 0.3, 3.0)
	_clamp_field(report, "house_wall_height", 0.5, 4.0)
	_clamp_field(report, "house_base_height", 0.0, 1.5)
	_clamp_field(report, "house_roof_height", 0.2, 3.0)
	_clamp_field(report, "house_roof_overhang", 0.0, 1.0)
	_clamp_field(report, "nay_house_roof_height", 0.2, 3.0)
	_clamp_field(report, "nay_house_ridge_share", 0.0, 0.8)
	_clamp_field(report, "nay_house_plaster_whiten", 0.0, 1.0)
	_clamp_field(report, "detail_height", 0.1, 1.5)
	_clamp_field(report, "tree_offset_max", 0.0, 0.3)
	_clamp_field(report, "tree_height_variation", 0.0, 0.6)
	_clamp_field(report, "tree_width_variation", 0.0, 0.5)
	_clamp_field(report, "tree_green_variation", 0.0, 0.4)
	_clamp_field(report, "tree_lean_degrees", 0.0, 20.0)
	_clamp_field(report, "tall_tree_scale", 0.5, 3.0)
	_clamp_field(report, "young_tree_scale", 0.2, 1.5)
	_clamp_field(report, "thick_tree_scale", 1.0, 2.4)
	_clamp_field(report, "thick_tree_height_scale", 0.5, 3.0)
	_clamp_field(report, "shrine_door_height", 0.5, 5.0)
	_clamp_field(report, "serpent_age", 0.0, 1.0)
	_clamp_field(report, "serpent_moss", 0.0, 1.0)
	_clamp_field(report, "shrine_body_height", 1.2, 8.0)
	_clamp_field(report, "shrine_steps", 0, 6)
	_clamp_field(report, "shrine_step_height", 0.1, 3.0)
	_clamp_field(report, "shrine_step_inset", 0.1, 4.0)
	_clamp_field(report, "tree_sway", 0.0, 0.2)
	_clamp_field(report, "tree_sway_speed", 0.0, 6.0)
	_clamp_field(report, "fade_transparency", 0.0, 1.0)
	_clamp_field(report, "fade_seconds", 0.01, 3.0)
	_clamp_field(report, "collapsed_depth", 0.1, 2.0)
	_clamp_field(report, "ceiling_crack_seconds", 0.0, 3.0)
	_clamp_field(report, "hole_steps", 2, 20)
	_clamp_field(report, "stairs_break_seconds", 0.0, 5.0)
	_clamp_field(report, "slab_fall_seconds", 0.05, 3.0)
	_clamp_field(report, "steps_rise_seconds", 0.0, 5.0)
	_clamp_field(report, "grey_ground_strength", 0.0, 1.0)
	_clamp_field(report, "grey_ground_texture", 0.0, 5.0)
	_clamp_field(report, "rock_lean_degrees", 0.0, 40.0)
	_clamp_field(report, "rock_size_variation", 0.0, 0.5)
	_clamp_field(report, "rock_tint_range", 0.0, 0.4)
	_clamp_field(report, "stone_height_min", 0.5, 2.5)
	_clamp_field(report, "stone_height_max", 0.5, 2.5)
	_clamp_field(report, "stone_width_min", 0.2, 1.2)
	_clamp_field(report, "stone_width_max", 0.2, 1.2)
	_clamp_field(report, "ring_rock_height", 0.3, 3.0)
	_clamp_field(report, "opening_black_seconds", 0.0, 10.0)
	_clamp_field(report, "opening_eye_seconds", 0.0, 10.0)
	_clamp_field(report, "opening_light_seconds", 0.0, 10.0)
	_clamp_field(report, "hint_look_degrees", 1.0, 1080.0)
	_clamp_field(report, "hint_move_tiles", 0.1, 30.0)
	_clamp_field(report, "hint_text_size", 8, 96)
	_clamp_field(report, "hint_fade_seconds", 0.0, 5.0)
	return report
