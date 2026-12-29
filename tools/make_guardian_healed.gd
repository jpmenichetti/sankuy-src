extends SceneTree
## Draws the guardian once it is healed, out of each of its body pictures: the
## same stone, warmer, with the pale light gone out of its cracks. Run it after
## importing a body picture, then tools/dev.sh check:
##   $GODOT --headless --path . --script tools/make_guardian_healed.gd

const FROM := "res://assets/characters/guardian_body_%s.png"
const OUT := "res://assets/characters/guardian_healed_%s.png"
const VIEWS := ["front", "front_side", "side", "back_side", "back"]
const LINE := Color(0.1, 0.075, 0.06)


func _initialize() -> void:
	var failed := false
	for view: String in VIEWS:
		var body := Image.load_from_file(ProjectSettings.globalize_path(FROM % view))
		body.convert(Image.FORMAT_RGBA8)
		failed = _healed(body).save_png(OUT % view) != OK or failed
	# The healed picture on its knees is drawn by hand, with the hand open; before
	# that it kneels with both hands still shut, made from the grey one.
	for pair: Array in [["rise", "healed_rise"], ["kneel", "healed_kneel_shut"]]:
		var pose := Image.load_from_file(ProjectSettings.globalize_path("res://assets/characters/guardian_%s.png" % pair[0]))
		pose.convert(Image.FORMAT_RGBA8)
		failed = _healed(pose).save_png("res://assets/characters/guardian_%s.png" % pair[1]) != OK or failed
	# The walking pictures of whichever views have been drawn.
	for view: String in VIEWS:
		for i in 4:
			var from := "res://assets/characters/guardian_walk_%s_%d.png" % [view, i]
			if not FileAccess.file_exists(from):
				continue
			var frame := Image.load_from_file(ProjectSettings.globalize_path(from))
			frame.convert(Image.FORMAT_RGBA8)
			failed = _healed(frame).save_png("res://assets/characters/guardian_healed_walk_%s_%d.png" % [view, i]) != OK or failed
	quit(1 if failed else 0)


## The pale light has gone out of the cracks.
func _healed(front: Image) -> Image:
	var out := front.duplicate() as Image
	for y in out.get_height():
		for x in out.get_width():
			var c := out.get_pixel(x, y)
			if c.a > 0.0 and c.g >= c.r - 0.01 and c.v > 0.42:
				out.set_pixel(x, y, Color(LINE, c.a))
			else:
				out.set_pixel(x, y, Color(minf(c.r * 1.05, 1.0), c.g * 1.01, c.b * 0.97, c.a))
	return out
