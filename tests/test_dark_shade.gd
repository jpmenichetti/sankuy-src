extends "res://tests/test_case.gd"
## A flat picture in a dark room is told its brightness as a screen color
## (dark_pictures.gd). A shader works in raw light, so one that multiplies by
## that number as it comes draws the picture far brighter than the wall behind.

## The only uses of `shade` that are right (scripts/props/dark_shade.gdshaderinc).
const CONVERTED := ["raw_light(shade)", "within_reach(shade,"]


func test_no_shader_uses_the_room_brightness_unconverted() -> void:
	var declaration := RegEx.create_from_string("uniform\\s+float\\s+shade\\b[^;]*;")
	var comment := RegEx.create_from_string("//[^\\n]*")
	var word := RegEx.create_from_string("\\bshade\\b")
	var checked := 0
	for path in _shaders("res://"):
		var code := comment.sub(FileAccess.get_file_as_string(path), "", true)
		if declaration.search(code) == null:
			continue
		checked += 1
		code = declaration.sub(code, "", true)
		for use: String in CONVERTED:
			code = code.replace(use, "")
		assert_true(word.search(code) == null, "%s uses `shade` as raw light: write raw_light(shade), from dark_shade.gdshaderinc" % path)
	assert_true(checked > 0, "setup: found the shaders that take a room brightness")


func _shaders(folder: String) -> Array[String]:
	var out: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".gdshader"):
			out.append(folder.path_join(file))
	for child in DirAccess.get_directories_at(folder):
		if not child.begins_with("."):
			out.append_array(_shaders(folder.path_join(child)))
	return out
