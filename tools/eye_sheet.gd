extends SceneTree
## Draws, close up, the spot marked as the sword's eye in each picture of Ulun
## holding it (config/sword_eyes.tres): a cyan cross that should sit on the eye
## stone. Run it with tools/dev.sh eye-sheet <path.png>.

const SwordEyesConfig := preload("res://scripts/config/sword_eyes_config.gd")
const CROP := 240
const COLUMNS := 3
const ARM := 30


func _initialize() -> void:
	var eyes := (load("res://config/sword_eyes.tres") as SwordEyesConfig).eyes
	var names := eyes.keys()
	var sheet := Image.create_empty(CROP * COLUMNS, CROP * ceili(names.size() / float(COLUMNS)), false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.25, 0.3, 0.35))
	for i in names.size():
		var path := "res://assets/characters/%s.png" % names[i]
		var picture := Image.load_from_file(ProjectSettings.globalize_path(path))
		if picture == null:
			push_error("no picture for the mark '%s'" % names[i])
			continue
		picture.convert(Image.FORMAT_RGBA8)
		var mark := Vector2i(eyes[names[i]])
		var corner := Vector2i(i % COLUMNS, i / COLUMNS) * CROP
		var middle := corner + Vector2i(CROP, CROP) / 2
		sheet.blend_rect(picture, Rect2i(mark - Vector2i(CROP, CROP) / 2, Vector2i(CROP, CROP)), corner)
		sheet.fill_rect(Rect2i(middle - Vector2i(ARM, 1), Vector2i(ARM * 2, 3)), Color.CYAN)
		sheet.fill_rect(Rect2i(middle - Vector2i(1, ARM), Vector2i(3, ARM * 2)), Color.CYAN)
	var target: String = OS.get_cmdline_user_args()[0]
	quit(0 if sheet.save_png(target) == OK else 1)
