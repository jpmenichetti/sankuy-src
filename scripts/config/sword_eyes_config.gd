class_name SwordEyesConfig
extends "res://scripts/config/config_base.gd"
## Where the sword's eye is in each picture of Ulun holding it, for the glow.
## Edit config/sword_eyes.tres, redo it when those pictures are redrawn, and
## check it with `tools/dev.sh eye-sheet`.

## Picture name (without .png) to (x, y) in that picture's pixels, from its top
## left. Left-facing views mirror these.
@export var eyes: Dictionary = {}


## The eye of a picture, or null when it isn't marked.
func eye(picture: String) -> Variant:
	return eyes.get(picture)
