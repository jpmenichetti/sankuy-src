extends Resource
## Shared helpers for the tunable config resources in config/.

## Fixes out-of-range values in place. Returns one line per field it
## changed, so the game can tell the player what was clamped.
func clamp_values() -> Array[String]:
	return []


## Copies every stored value from another config of the same kind onto this
## one, so code that already holds this object sees the new values.
func copy_from(other: Resource) -> void:
	for prop in get_property_list():
		var usage: int = prop["usage"]
		if usage & PROPERTY_USAGE_SCRIPT_VARIABLE and usage & PROPERTY_USAGE_STORAGE:
			set(prop["name"], other.get(prop["name"]))


func _clamp_field(report: Array[String], field: String, low: float, high: float) -> void:
	var value = get(field)
	var fixed
	if typeof(value) == TYPE_INT:
		fixed = clampi(value, int(low), int(high))
	else:
		fixed = clampf(value, low, high)
	if is_nan(float(value)):
		fixed = clampf(low, low, high)
	if fixed != value:
		set(field, fixed)
		report.append("%s: %s is outside %s to %s, using %s" % [field, value, low, high, fixed])
