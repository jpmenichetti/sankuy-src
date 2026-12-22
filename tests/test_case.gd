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


func fail(message: String) -> void:
	failures.append(message)


func _prefix(message: String) -> String:
	return message + ": " if message != "" else ""
