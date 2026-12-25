class_name TextConfig
extends "res://scripts/config/config_base.gd"
## The font all game text uses. Edit config/text.tres. Text sizes live in the
## config of the thing that shows the text (dialog.tres, menu.tres) and are
## written for a 1280 x 720 screen; the game scales them with the window.

## The font file. Macondo is under the SIL Open Font License (assets/fonts/OFL.txt).
@export_file("*.ttf", "*.otf") var font_path: String = "res://assets/fonts/Macondo-Regular.ttf"
## How much thicker the letters are drawn (0 = as designed). The font has one weight.
@export var embolden: float = 0.35
## Size of the map name in the top corner.
@export var label_size: int = 27


func clamp_values() -> Array[String]:
	var report: Array[String] = []
	_clamp_field(report, "embolden", 0.0, 2.0)
	_clamp_field(report, "label_size", 8, 96)
	return report
