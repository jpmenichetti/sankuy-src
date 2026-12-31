extends SceneTree
## Turns the chosen icon art into the Mac icon shape, as written in
## assets/requests/app_icon.md. The original is only read.
##
## godot --headless --path . --script res://tools/make_icon.gd

const SOURCE := "res://assets/incoming/app_icon.png"
const TARGET := "res://assets/ui/app_icon.png"
const CANVAS := 1024
const ART := 824
const RADIUS := 185.0


func _init() -> void:
	# assets/incoming/ is not imported, so the file is read straight from disk.
	var art := Image.load_from_file(ProjectSettings.globalize_path(SOURCE))
	if art == null:
		push_error("Cannot read %s" % SOURCE)
		quit(1)
		return
	art.convert(Image.FORMAT_RGBA8)
	art.resize(ART, ART, Image.INTERPOLATE_LANCZOS)
	_round_corners(art)
	var canvas := Image.create_empty(CANVAS, CANVAS, false, Image.FORMAT_RGBA8)
	var margin := (CANVAS - ART) / 2
	canvas.blit_rect(art, Rect2i(0, 0, ART, ART), Vector2i(margin, margin))
	var error := canvas.save_png(ProjectSettings.globalize_path(TARGET))
	if error != OK:
		push_error("Cannot write %s" % TARGET)
	quit(0 if error == OK else 1)


func _round_corners(art: Image) -> void:
	var low := Vector2(RADIUS, RADIUS)
	var high := Vector2(ART, ART) - low
	for y in ART:
		for x in ART:
			var at := Vector2(x + 0.5, y + 0.5)
			var distance := at.distance_to(at.clamp(low, high))
			if distance <= RADIUS - 0.5:
				continue
			var color := art.get_pixel(x, y)
			color.a *= clampf(RADIUS + 0.5 - distance, 0.0, 1.0)
			art.set_pixel(x, y, color)
