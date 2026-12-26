class_name SwordHandsConfig
extends "res://scripts/config/config_base.gd"
## Where Ulun's sword hand is in each of his pictures. Edit
## config/sword_hands.tres, and redo it when the pictures are redrawn.
##
## Each view lists five pictures in order: standing, then the four walking
## frames. One entry is (x, y, behind): the middle of the fist in pixels of the
## source picture (from its top left), and 1 when the sword goes behind his
## body there, 0 when it goes in front. Left-facing views mirror these.

const PICTURES_PER_VIEW := 5

## The width and height, in pixels, of the pictures the points were marked on.
@export var picture_pixels: float = 1024.0
@export var front: PackedVector3Array
@export var back: PackedVector3Array
@export var side: PackedVector3Array
@export var front_side: PackedVector3Array
@export var back_side: PackedVector3Array


## The entry for a view's picture: 0 standing, 1 to 4 walking. A list that is
## short or empty gives a spot at hip height in the middle, in front.
func hand(view: String, picture: int) -> Vector3:
	var list: PackedVector3Array = get(view)
	if picture < 0 or picture >= list.size():
		return Vector3(picture_pixels / 2.0, picture_pixels * 0.66, 0.0)
	return list[picture]


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "picture_pixels", 1.0, 16384.0)
	for view in ["front", "back", "side", "front_side", "back_side"]:
		if get(view).size() != PICTURES_PER_VIEW:
			report.append("%s needs %d entries, one for each picture" % [view, PICTURES_PER_VIEW])
	return report
