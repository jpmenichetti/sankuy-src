extends SceneTree
## Runs every `test_*` method in `tests/test_*.gd` and exits with code 1 if
## any test fails. Pass `--dir=res://some/folder` after `--` to run the test
## files in another folder instead. Any other argument is a name: only the files
## with one of those names in theirs run, so `-- title save` runs the title and
## save tests.

const DEFAULT_DIR := "res://tests"


func _initialize() -> void:
	# Run on the next frame so tests can use the scene tree and physics.
	_run.call_deferred()


func _run() -> void:
	var dir_path := DEFAULT_DIR
	var names: Array[String] = []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--dir="):
			dir_path = arg.trim_prefix("--dir=")
		elif arg != "--write-blocking": # Read by test_blocking_unchanged.gd, not a name.
			names.append(arg)

	var files := _test_files(dir_path)
	var passed := 0
	var failed: Array[String] = []
	if not names.is_empty():
		# A name that matches no file must not pass as a run of nothing.
		for name in names:
			if not files.any(func(path: String) -> bool: return path.get_file().contains(name)):
				failed.append("no test file has \"%s\" in its name" % name)
		files = files.filter(func(path: String) -> bool:
			return names.any(func(name: String) -> bool: return path.get_file().contains(name)))

	for path in files:
		var script := load(path) as GDScript
		if script == null or not script.can_instantiate():
			failed.append("%s: could not load" % path)
			continue
		for method in script.get_script_method_list():
			var name: String = method["name"]
			if not name.begins_with("test_"):
				continue
			var instance = script.new()
			instance.tree = self
			await instance.call(name)
			if instance.failures.is_empty():
				passed += 1
			else:
				for message in instance.failures:
					failed.append("%s::%s: %s" % [path.get_file(), name, message])

	for line in failed:
		print("FAIL ", line)
	print("Tests: %d passed, %d failed" % [passed, failed.size()])
	# The audio system lets go of a freed music player a few mixes later.
	# Quitting before that logs "resources still in use", which fails the run.
	await create_timer(0.5).timeout
	quit(1 if not failed.is_empty() else 0)


func _test_files(dir_path: String) -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open(dir_path)
	if dir == null:
		push_error("Test folder not found: %s" % dir_path)
		return out
	for name in dir.get_files():
		if name.begins_with("test_") and name.ends_with(".gd"):
			out.append(dir_path.path_join(name))
	out.sort()
	return out
