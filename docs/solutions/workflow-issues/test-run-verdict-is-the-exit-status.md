---
title: The test run's verdict is its exit status, not the "Tests passed" line
date: 2026-12-24
category: workflow-issues
module: tools/dev.sh test and tests/run_tests.gd
problem_type: workflow_issue
component: testing_framework
severity: high
applies_when:
  - Running tools/dev.sh test and reporting whether the tests pass
  - Filtering test output through grep, tail or a pipe
  - Writing a scene test that waits for a node to be freed
symptoms:
  - "The summary says \"Tests: 160 passed, 0 failed\" but the run ends with \"dev.sh: tests failed\""
  - A test that hit a script error is counted as passed
root_cause: missing_tooling
tags: [testing, godot, exit-status, headless, script-error, weakref]
---

# The test run's verdict is its exit status, not the "Tests passed" line

## Context

During M3 several test runs were reported as passing because their output was filtered with `grep -E "FAIL|Tests:"`. The summary line read `Tests: N passed, 0 failed`, but the run had failed. The pipe hid both the exit status and the `dev.sh: tests failed` line (lowercase "failed" doesn't match `FAIL`). The cause was found only when a run was saved to a log and its exit code printed.

Two parts of the tooling give different answers:

- `tests/run_tests.gd` counts a test as passed when its `failures` array is empty (`if instance.failures.is_empty():`). A script error inside a test stops that test function early, so no assert fails and the runner counts it as passed.
- `tools/dev.sh` scans the whole Godot log for `SCRIPT ERROR`, `Parse Error` and `ERROR:` lines (outside the `expect_engine_errors` markers) and exits 1 with `dev.sh: test reported errors:` when it finds one. This is the real verdict, because headless Godot exits 0 even after script errors.

## Guidance

- Judge a run by the exit status of `tools/dev.sh test`, never by the summary line. Save the output and print the code:
  `tools/dev.sh test > /tmp/test.log 2>&1; echo "exit $?"; grep -E "^FAIL|Tests:" /tmp/test.log`
  Exit 0 means pass. Anything else means read the `dev.sh: test reported errors:` block at the end of the log.
- Never pipe `tools/dev.sh test` straight into `grep` or `tail` when reporting a result: the pipe's status is the filter's, not the test run's.
- In a scene test that waits for a node to be freed, never capture the node in the wait callback. Once it's freed, calling the lambda logs `Lambda capture at index 0 was freed`, which fails the run without failing any test. Hold a `WeakRef` instead:

```gdscript
var gone: WeakRef = weakref(deer)
deer = null
await _seconds_until(func() -> bool: return gone.get_ref() == null, 1.5)
assert_true(gone.get_ref() == null, "it left the room")
```

## Why This Matters

A broken test can look green. In M3 the freed-capture error came from a test added in one unit and may have gone unnoticed through several later units, because the filtered output only ever showed a summary line saying 0 failed. Earlier runs weren't saved, so it's not known how many of them ended in the error. The same false pass happens whenever a test calls something that doesn't exist yet, or assigns a config field before it's added. In a test-first red step that's the expected failure, but it's only visible in the error block and the exit status.

## When to Apply

- Every time a test run's result is reported, after every unit of work.
- When a run's summary says 0 failed but anything else in the output looks off.

## Examples

What looked like a pass (exit status hidden by the pipe):

```
$ tools/dev.sh test 2>&1 | grep -E "FAIL|Tests:"
Tests: 160 passed, 0 failed
```

What the run actually ended with:

```
dev.sh: test reported errors:
ERROR: Lambda capture at index 0 was freed. Passed "null" instead.
dev.sh: tests failed
```

**Prevention (recommended, not yet done):** make the runner own one verdict. `tests/run_tests.gd` could count a test as failed when an unexpected engine error is logged while it runs, and print a final `FAILED` line. The summary would then never contradict the exit status. Until then, the exit status is the only reliable signal.

## Related

- `tools/dev.sh` (`run_godot_checked`, `ERROR_PATTERN`) and `tests/test_case.gd` (`expect_engine_errors`).
- Fix commit for the freed capture: 757cdd7, "test(enemies): don't touch a freed deer while waiting for it to leave".
