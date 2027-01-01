extends RefCounted
## Where things stand on the title screen, from config/landing.json. Every
## place is a share of the screen (0 to 1).

const FILE := "res://config/landing.json"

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
	return layout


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
