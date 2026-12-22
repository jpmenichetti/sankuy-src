extends SceneTree
## Loads every GDScript in the project's code folders so that parse errors
## surface even in scripts no scene uses yet. Godot prints the errors; the
## caller (tools/dev.sh check) scans the output for them.

const CODE_DIRS := ["res://scripts", "res://systems", "res://tools", "res://tests"]
const SKIP_DIRS := ["res://tests/fixtures"]


func _initialize() -> void:
	var scripts: Array[String] = []
	for dir in CODE_DIRS:
		_collect(dir, scripts)
	var failed := 0
	for path in scripts:
		var script := load(path) as GDScript
		if script == null or not script.can_instantiate():
			push_error("Script failed to load: %s" % path)
			failed += 1
	print("Checked %d scripts, %d failed." % [scripts.size(), failed])
	quit(1 if failed > 0 else 0)


func _collect(dir_path: String, out: Array[String]) -> void:
	if dir_path in SKIP_DIRS:
		return
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	for name in dir.get_files():
		if name.ends_with(".gd"):
			out.append(dir_path.path_join(name))
	for sub in dir.get_directories():
		_collect(dir_path.path_join(sub), out)
