class_name GuardianConfig
extends "res://scripts/config/config_base.gd"
## Tunable values for the stone guardian. Edit config/guardian.tres. Tiles,
## seconds and degrees. Points are in pixels of the imported pictures, from
## their top left; redo them when the pictures are redrawn.

@export_group("Size")
@export var height_tiles: float = 2.1
## The width and height of the pictures the points were marked on.
@export var picture_pixels: float = 1024.0

@export_group("The sword arm")
## Per view: the middle of the shoulder on the body (x, y), and 1 when the arm
## goes behind the body there, 0 when it goes in front.
@export var front_shoulder: Vector3 = Vector3(248, 372, 0)
@export var front_side_shoulder: Vector3 = Vector3(248, 372, 0)
@export var side_shoulder: Vector3 = Vector3(512, 372, 0)
@export var back_side_shoulder: Vector3 = Vector3(776, 372, 0)
@export var back_shoulder: Vector3 = Vector3(776, 372, 0)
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


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "height_tiles", 0.2, 10.0)
	_clamp_field(report, "picture_pixels", 1.0, 16384.0)
	_clamp_field(report, "arm_scale", 0.05, 4.0)
	_clamp_field(report, "shield_size", 0.0, 2.0)
	_clamp_field(report, "lift_share", 0.05, 1.0)
	for field in ["swing_seconds", "down_seconds", "return_seconds"]:
		_clamp_field(report, field, 0.01, 10.0)
	return report
