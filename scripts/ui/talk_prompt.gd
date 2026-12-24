extends Label3D
## The small button prompt that floats above the villager Ulun can talk to:
## "E" for keyboard and mouse, "A" for the gamepad.

## Drawn after the dimming quad so it stays bright.
const PRIORITY := 10


func _ready() -> void:
	billboard = BaseMaterial3D.BILLBOARD_ENABLED
	no_depth_test = true
	shaded = false
	render_priority = PRIORITY
	outline_render_priority = PRIORITY - 1
	outline_size = 10
	outline_modulate = Color(0, 0, 0, 0.9)
	modulate = Color(1.0, 0.92, 0.6)
	visible = false


## Shows or hides the prompt. `gamepad` picks the button letter.
func show_for(shown: bool, gamepad: bool) -> void:
	visible = shown
	text = "A" if gamepad else "E"
