extends RefCounted
## Base for test files. Each `test_*` method is one test; the assert helpers
## record failures instead of stopping, so one run reports every problem.

var failures: Array[String] = []
## Set by the runner before each test. Tests that need the scene tree use it.
var tree: SceneTree


func assert_true(condition: bool, message: String = "expected true") -> void:
	if not condition:
		failures.append(message)


func assert_false(condition: bool, message: String = "expected false") -> void:
	if condition:
		failures.append(message)


func assert_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	if actual != expected:
		failures.append("%sexpected %s, got %s" % [_prefix(message), str(expected), str(actual)])


func assert_almost(actual: float, expected: float, tolerance: float, message: String = "") -> void:
	if absf(actual - expected) > tolerance:
		failures.append("%sexpected %s ± %s, got %s" % [_prefix(message), expected, tolerance, actual])


## Runs `action` and tells `tools/dev.sh test` to ignore Godot's own ERROR
## lines logged meanwhile. Use it only where a test deliberately makes the
## engine log an error, such as loading a malformed file. The markers go to
## stderr, the same stream as the errors, so their order is kept.
func expect_engine_errors(action: Callable) -> Variant:
	printerr("EXPECTED_ENGINE_ERRORS_BEGIN")
	var result = action.call()
	printerr("EXPECTED_ENGINE_ERRORS_END")
	return result


func fail(message: String) -> void:
	failures.append(message)


func _prefix(message: String) -> String:
	return message + ": " if message != "" else ""
