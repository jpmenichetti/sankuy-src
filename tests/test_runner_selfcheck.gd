extends "res://tests/test_case.gd"
## Proves the test runner and `dev.sh check` fail loudly, by planting a
## failing test and a broken script and running each tool in a subprocess.

const FIXTURE_DIR := "res://tests/fixtures/runner_failing"
const BROKEN_SCRIPT := "res://scripts/zz_planted_broken_script.gd"


func test_runner_passes_clean_tests() -> void:
	_write(FIXTURE_DIR.path_join("test_fixture_passing.gd"),
		"extends \"res://tests/test_case.gd\"\nfunc test_ok() -> void:\n\tassert_eq(1 + 1, 2)\n")
	var result := _run_runner()
	_remove(FIXTURE_DIR.path_join("test_fixture_passing.gd"))
	assert_eq(result.code, 0, "runner exit code on passing tests")
	assert_true(result.output.contains("Tests: 1 passed, 0 failed"), "summary shows the passed count")


func test_runner_fails_on_failing_assertion() -> void:
	_write(FIXTURE_DIR.path_join("test_fixture_failing.gd"),
		"extends \"res://tests/test_case.gd\"\nfunc test_breaks() -> void:\n\tassert_eq(1 + 1, 3)\n")
	var result := _run_runner()
	_remove(FIXTURE_DIR.path_join("test_fixture_failing.gd"))
	assert_eq(result.code, 1, "runner exit code on a failing test")
	assert_true(result.output.contains("test_fixture_failing.gd::test_breaks"), "failure names the test")


func test_dev_sh_test_ignores_errors_inside_expected_markers_only() -> void:
	_write(FIXTURE_DIR.path_join("test_fixture_expected.gd"),
		"extends \"res://tests/test_case.gd\"\nfunc test_expected() -> void:\n\texpect_engine_errors(func(): push_error(\"planted expected\"))\n")
	var inside := _run_dev_test()
	_remove(FIXTURE_DIR.path_join("test_fixture_expected.gd"))
	assert_eq(inside.code, 0, "an error inside the markers passes the gate")
	_write(FIXTURE_DIR.path_join("test_fixture_unexpected.gd"),
		"extends \"res://tests/test_case.gd\"\nfunc test_unexpected() -> void:\n\tpush_error(\"planted unexpected\")\n")
	var outside := _run_dev_test()
	_remove(FIXTURE_DIR.path_join("test_fixture_unexpected.gd"))
	assert_true(outside.code != 0, "the same error outside the markers fails the gate")
	assert_true(outside.output.contains("planted unexpected"), "the failure shows the error")


func test_check_catches_parse_error() -> void:
	_write(BROKEN_SCRIPT, "extends Node\nfunc broken(:\n")
	var result := _run_check()
	_remove(BROKEN_SCRIPT)
	assert_true(result.code != 0, "check exits non-zero with a broken script")
	assert_true(result.output.contains("zz_planted_broken_script.gd"), "check output names the broken file")


func test_check_fails_on_error_lines_even_when_godot_exits_0() -> void:
	# Headless Godot can print errors and still exit 0; check must catch the
	# printed error. A stand-in Godot that only prints an error proves it.
	var stub := ProjectSettings.globalize_path("user://fake_godot.sh")
	_write("user://fake_godot.sh", "#!/bin/sh\necho 'ERROR: planted error from fake Godot'\nexit 0\n")
	OS.execute("chmod", ["+x", stub])
	var output: Array = []
	var code := OS.execute("env", ["GODOT=" + stub, "bash", ProjectSettings.globalize_path("res://tools/dev.sh"), "check"], output, true)
	DirAccess.remove_absolute(stub)
	assert_true(code != 0, "check exits non-zero when Godot prints an error and exits 0")
	assert_true("\n".join(output).contains("planted error from fake Godot"), "check output shows the error")


func _run_runner() -> Dictionary:
	var output: Array = []
	var args := ["--headless", "--path", ProjectSettings.globalize_path("res://"),
		"--script", "res://tests/run_tests.gd", "--", "--dir=" + FIXTURE_DIR]
	var code := OS.execute(OS.get_executable_path(), args, output, true)
	return {"code": code, "output": "\n".join(output)}


func _run_dev_test() -> Dictionary:
	var output: Array = []
	var code := OS.execute("bash", [ProjectSettings.globalize_path("res://tools/dev.sh"), "test", "--dir=" + FIXTURE_DIR], output, true)
	return {"code": code, "output": "\n".join(output)}


func _run_check() -> Dictionary:
	var output: Array = []
	var code := OS.execute("bash", [ProjectSettings.globalize_path("res://tools/dev.sh"), "check"], output, true)
	return {"code": code, "output": "\n".join(output)}


func _write(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _remove(path: String) -> void:
	# Godot writes a .uid file next to each script it sees; remove that too.
	for leftover in [path, path + ".uid"]:
		var absolute := ProjectSettings.globalize_path(leftover)
		if FileAccess.file_exists(absolute):
			DirAccess.remove_absolute(absolute)
