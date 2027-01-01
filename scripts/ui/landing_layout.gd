extends RefCounted
## Where things stand on the title screen, from config/landing.json. Places are
## shares of the screen (0 to 1), except the grey patches: those are shares of
## the village painting, so they stay on the same fields in any window.

const FILE := "res://config/landing.json"
## As many as landing_patches.gdshader takes.
const MOST_PATCHES := 8

## Where Ulun's middle and feet are, and how tall his picture is. `head` is the
## spot in his picture the cone comes from, as shares of the picture.
var ulun_x := 0.25
var ulun_feet := 0.97
var ulun_height := 0.4
var ulun_mirror := false
var ulun_head := Vector2(0.49, 0.24)
## The middle of the column of options.
var options := Vector2(0.74, 0.66)
## Per option, how far from its middle the cone aims.
var targets := {}
## The sick spots of the fields: {"at": Vector2, "size": Vector2, "healed_by"}.
## "healed_by" is a story flag, or "" for one that nothing heals yet.
var patches: Array[Dictionary] = []
## What was wrong with the file, one line each.
var problems: Array[String] = []


static func load_from(path: String = FILE) -> RefCounted:
	var layout: RefCounted = load("res://scripts/ui/landing_layout.gd").new()
	var text := FileAccess.get_file_as_string(path)
	var data: Variant = JSON.parse_string(text) if text != "" else null
	if not data is Dictionary:
		layout.problems.append("%s is missing or is not valid; using the built-in places" % path.get_file())
		return layout
	var ulun: Variant = data.get("ulun", {})
	if ulun is Dictionary:
		layout.ulun_x = layout._share(ulun, "x", layout.ulun_x)
		layout.ulun_feet = layout._share(ulun, "feet", layout.ulun_feet)
		layout.ulun_height = layout._share(ulun, "height", layout.ulun_height)
		layout.ulun_mirror = ulun.get("mirror", false) == true
		layout.ulun_head = layout._point(ulun, "head", layout.ulun_head)
	layout.options = layout._point(data, "options", layout.options)
	var targets: Variant = data.get("targets", {})
	if targets is Dictionary:
		for id: String in targets:
			layout.targets[id] = layout._point(targets, id, Vector2.ZERO)
	var patches: Variant = data.get("patches", [])
	if patches is Array:
		for entry: Variant in patches:
			layout._add_patch(entry)
	else:
		layout.problems.append("%s: \"patches\" is not a list" % FILE.get_file())
	return layout


func _add_patch(entry: Variant) -> void:
	var at := Vector2(-1, -1)
	var size := Vector2.ZERO
	if entry is Dictionary:
		at = _point(entry, "at", at)
		size = _point(entry, "size", size)
	if at.x < 0.0 or size.x <= 0.0 or size.y <= 0.0:
		problems.append("%s: a patch needs \"at\" and \"size\"" % FILE.get_file())
	elif patches.size() >= MOST_PATCHES:
		problems.append("%s: only %d patches are drawn" % [FILE.get_file(), MOST_PATCHES])
	else:
		patches.append({"at": at, "size": size, "healed_by": String(entry.get("healed_by", ""))})


func _share(from: Dictionary, key: String, otherwise: float) -> float:
	var value: Variant = from.get(key, otherwise)
	if value is float or value is int:
		return value
	problems.append("%s: \"%s\" is not a number" % [FILE.get_file(), key])
	return otherwise


func _point(from: Dictionary, key: String, otherwise: Vector2) -> Vector2:
	var value: Variant = from.get(key)
	if value == null:
		return otherwise
	if value is Array and value.size() == 2 and (value[0] is float or value[0] is int) and (value[1] is float or value[1] is int):
		return Vector2(value[0], value[1])
	problems.append("%s: \"%s\" is not a pair of numbers" % [FILE.get_file(), key])
	return otherwise
