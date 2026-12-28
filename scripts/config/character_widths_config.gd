class_name CharacterWidthsConfig
extends "res://scripts/config/config_base.gd"
## How much narrower each character's front picture is drawn, in percent. The
## front pictures were drawn wider than the diagonals, so without this people
## seem to grow when they turn to the front. Heights don't change. Edit
## config/character_widths.tres. Keep the numbers small, or faces look
## squeezed; a picture that needs more is better drawn again.

const IDS := ["ulun", "nay", "yalan", "kalnal", "villager_adult", "villager_child", "kalunuyki_spirit"]
## Ulun's back was drawn as wide as his front.
const NARROW_BACK := ["ulun"]

@export_range(0.0, 15.0) var ulun: float = 0.0
@export_range(0.0, 15.0) var nay: float = 0.0
@export_range(0.0, 15.0) var yalan: float = 0.0
@export_range(0.0, 15.0) var kalnal: float = 0.0
@export_range(0.0, 15.0) var villager_adult: float = 0.0
@export_range(0.0, 15.0) var villager_child: float = 0.0
@export_range(0.0, 15.0) var kalunuyki_spirit: float = 0.0


## The sideways scale of the picture `view` ("front", "walk_back", ...) of the
## character whose pictures start with `id`. 1.0 for one with no number.
func scale_for(id: String, view: String) -> float:
	var shown := view.trim_prefix("walk_").trim_prefix("swing_")
	if not id in IDS or not (shown == "front" or shown == "back" and id in NARROW_BACK):
		return 1.0
	return 1.0 - get(id) / 100.0


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	for id in IDS:
		_clamp_field(report, id, 0.0, 15.0)
	return report
