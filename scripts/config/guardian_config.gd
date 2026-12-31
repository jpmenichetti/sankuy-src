class_name GuardianConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for the stone guardian. Edit config/guardian.tres. Tiles,
## seconds and degrees. Points are in pixels of the imported pictures, from
## their top left; redo them when the pictures are redrawn.

@export_group("The fight")
## One number for each strike it has taken so far: 0, 1 and 2.
## How long it takes to notice that the light has left the wall.
@export var reaction_seconds: PackedFloat32Array = PackedFloat32Array([1.4, 1.1, 0.8])
@export var turn_degrees_per_second: PackedFloat32Array = PackedFloat32Array([120, 160, 210])
## From the blade going up to the blow.
@export var warning_seconds: PackedFloat32Array = PackedFloat32Array([1.0, 0.8, 0.65])
@export var walk_speed: PackedFloat32Array = PackedFloat32Array([1.2, 1.5, 1.8])
@export var strikes_to_heal: int = 3
## A strike counts from this far round from where it faces.
@export var behind_degrees: float = 100.0
## It looks at the lit spot once it is this close to facing it.
@export var facing_slack_degrees: float = 3.0
## How long the light must be off it before it turns to the lit spot.
@export var lose_seconds: float = 0.12
## The spot it turns to is where the light lands this long after leaving it.
## From then on the light can move and it stays.
@export var choose_spot_seconds: float = 0.3
## It raises the blade when Ulun is this near, and the blow reaches this far,
## this wide in front of it.
@export var attack_tiles: float = 1.9
@export var blow_tiles: float = 2.3
@export var blow_degrees: float = 150.0
## The least time between two attacks, and after a strike that counted.
@export var attack_rest_seconds: float = 1.1
@export var struck_seconds: float = 1.6
@export var body_radius: float = 0.45
@export var body_height: float = 1.6
## Half the width the cone must touch for it to feel the light.
@export var light_radius: float = 0.15
## How often a foot lands while it walks.
@export var step_seconds: float = 0.55
## The hint comes after this many strikes that glanced off, or this long in the
## fight without one that counted.
## How near Ulun comes before it gets up.
@export var wake_tiles: float = 7.5
## Getting up and going down, one picture at a time; each step lasts this long.
@export var rise_step_seconds: float = 0.6
@export var kneel_step_seconds: float = 0.8
## How long everybody stands still after the last strike.
@export var healed_pause_seconds: float = 1.4
@export var hint_after_glances: int = 3
@export var hint_after_seconds: float = 60.0
## Healed, it walks back to the seal at this speed; after this long it is put there.
@export var home_speed: float = 1.6
@export var home_seconds: float = 6.0

@export_group("Its look in the fight")
## How far it turns past a view's edge before the picture changes.
@export var facing_hysteresis_degrees: float = 8.0
## Its shape while it turns in the dark: pale, because its room is black.
@export var shape_color: Color = Color(0.34, 0.37, 0.4)
@export var shape_opacity: float = 0.75
## Where on its picture the shield leans once it has put it down.
@export var shield_put_down: Vector2 = Vector2(800, 850)
## How far it sinks on its knees while there is no kneeling picture.
@export var kneel_tiles: float = 0.42
## How tall the pictures of it on its knees and halfway up are drawn, as a share
## of the standing height.
@export var kneeling_height: float = 0.85
@export var rising_height: float = 0.93
## How far it trembles before it gets up.
@export var tremble_tiles: float = 0.04
## How fast it trembles.
@export var tremble_speed: float = 55.0
## Each new pose lands squashed by this share and springs back in this long.
@export var settle_squash: float = 0.08
@export var settle_seconds: float = 0.25
## The camera shake at each pose.
@export var step_shake_seconds: float = 0.3
@export var step_shake_tiles: float = 0.08
## The smaller shake of each footfall of its walking pictures.
@export var walk_shake_seconds: float = 0.15
@export var walk_shake_tiles: float = 0.03
## The dust that falls from it as it gets up.
@export var dust_color: Color = Color(0.62, 0.56, 0.48, 0.8)
@export var dust_tiles: float = 0.35
@export var dust_seconds: float = 0.7
@export var dust_puffs: int = 10
## Where the crack is on the back picture, and how big its glow is, in tiles.
@export var crack_spot: Vector2 = Vector2(535, 480)
@export var crack_glow_tiles: float = 1.15
## Half the width and the height that the cone lights with it, arm and blade included.
@export var card_half_width_tiles: float = 1.0
@export var card_height_tiles: float = 2.6
@export var shield_seconds: float = 0.25
@export var crack_color: Color = Color(0.85, 1.0, 0.95)
@export var crack_strength: float = 2.2
@export var flash_seconds: float = 0.12
## How far each step rocks it, in degrees.
@export var walk_rock_degrees: float = 2.5

@export_group("Size")
@export var height_tiles: float = 2.1
## The width and height of the pictures the points were marked on.
@export var picture_pixels: float = 1024.0

@export_group("The sword arm")
## Per view: the middle of the shoulder on the body (x, y), and 1 when the arm
## goes behind the body there, 0 when it goes in front.
@export var front_shoulder: Vector3 = Vector3(248, 372, 0)
@export var front_side_shoulder: Vector3 = Vector3(341, 366, 0)
@export var side_shoulder: Vector3 = Vector3(447, 371, 0)
@export var back_side_shoulder: Vector3 = Vector3(684, 359, 0)
@export var back_shoulder: Vector3 = Vector3(702, 365, 0)
## Where the shoulder ball is on the arm's own picture.
@export var arm_pivot: Vector2 = Vector2(512, 112)
## The arm's picture is as tall as the body's; this brings it to its real size.
@export var arm_scale: float = 0.78
## Half the width and height of the body's shoulder stone, which stays in front
## of the arm and hides the ball. 0 leaves the ball in view.
@export var shoulder_stone: Vector2 = Vector2(90, 98)

@export_group("The swing")
## Angles of the arm: 0 hangs straight down, 90 points away from the body, 180
## straight up, and below 0 it crosses in front of the body.
@export var rest_degrees: float = 27.0
## The empty hand it holds out once it is healed.
@export var held_out_degrees: float = 70.0
@export var raised_degrees: float = 165.0
@export var down_degrees: float = -24.0
## The share of the warning spent lifting the blade; then it is held up.
@export_range(0.05, 1.0) var lift_share: float = 0.55
## How much the blade shakes while it is held up.
@export var tremble_degrees: float = 1.6
@export var swing_seconds: float = 0.2
## How long the blade stays down, and how long it takes to come back.
@export var down_seconds: float = 0.4
@export var return_seconds: float = 0.6
## How far the body leans back as the blade goes up, and into the swing.
@export var lean_back_degrees: float = 4.0
@export var lean_in_degrees: float = 7.0

@export_group("The shield")
@export var shield_size: float = 0.46
## The forearm and hand that carry it, cut out of the front picture along this
## line, and the elbow they bend at.
@export var forearm: PackedVector2Array = PackedVector2Array([Vector2(668, 546), Vector2(700, 535), Vector2(733, 514), Vector2(777, 506), Vector2(797, 480), Vector2(808, 470), Vector2(890, 470), Vector2(890, 825), Vector2(720, 825), Vector2(690, 802), Vector2(656, 760), Vector2(650, 600), Vector2(650, 556)])
@export var elbow: Vector2 = Vector2(760, 520)
## The middle of the shield from the elbow, while the arm hangs.
@export var shield_on_arm: Vector2 = Vector2(15, 125)
## How far the elbow bends to bring the shield in front of the body.
@export var shield_raised_degrees: float = 100.0


## The shoulder of a view: (x, y, behind).
func shoulder(view: String) -> Vector3:
	return get(view + "_shoulder")


## One of the lists with a number per strike taken.
func at_stage(field: String, strikes: int) -> float:
	var list: PackedFloat32Array = get(field)
	return list[clampi(strikes, 0, list.size() - 1)]


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	for field in ["reaction_seconds", "turn_degrees_per_second", "warning_seconds", "walk_speed"]:
		if get(field).is_empty():
			set(field, PackedFloat32Array([1.0]))
			report.append("%s needs at least one number" % field)
	_clamp_field(report, "strikes_to_heal", 1, 20)
	_clamp_field(report, "behind_degrees", 0.0, 180.0)
	_clamp_field(report, "height_tiles", 0.2, 10.0)
	_clamp_field(report, "picture_pixels", 1.0, 16384.0)
	_clamp_field(report, "arm_scale", 0.05, 4.0)
	_clamp_field(report, "shield_size", 0.0, 2.0)
	_clamp_field(report, "lift_share", 0.05, 1.0)
	_clamp_field(report, "kneeling_height", 0.3, 1.0)
	_clamp_field(report, "rising_height", 0.3, 1.0)
	for field in ["rise_step_seconds", "kneel_step_seconds", "dust_seconds", "swing_seconds", "down_seconds", "return_seconds"]:
		_clamp_field(report, field, 0.01, 10.0)
	return report
