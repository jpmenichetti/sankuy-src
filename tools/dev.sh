#!/usr/bin/env bash
# One entry point for building, checking and shipping Sankuy from the Terminal.
# Usage: tools/dev.sh <command> [args]
#   check               import the project and load every script; fail on any Godot error
#   test                run the automated tests headless
#   run                 open the game window
#   import [name]       process images in assets/incoming/ for one request (or all requests)
#   export              build build/Sankuy.app
#   screenshot <path>   run the game windowed, save a PNG, quit
#   install-templates   download and install the Godot export templates

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
LOG_DIR="$ROOT/.godot/dev-logs"

# Godot can print errors and still exit 0, so every step's output is scanned.
ERROR_PATTERN='SCRIPT ERROR|Parse Error|^[[:space:]]*ERROR:'

die() { echo "dev.sh: $*" >&2; exit 1; }

require_godot() {
	[ -x "$GODOT" ] || die "Godot not found at $GODOT (set GODOT to override)"
}

strip_colors() { sed -E $'s/\x1B\\[[0-9;]*[A-Za-z]//g'; }

# Runs Godot with the given args, saves the log, prints it, and fails on a
# non-zero exit or on any error line.
run_godot_checked() {
	local label="$1"; shift
	mkdir -p "$LOG_DIR"
	local log="$LOG_DIR/$label.log"
	"$GODOT" "$@" 2>&1 | strip_colors > "$log"
	local status=${PIPESTATUS[0]}
	cat "$log"
	if grep -Eq "$ERROR_PATTERN" "$log"; then
		echo
		echo "dev.sh: $label reported errors:" >&2
		grep -E -A1 "$ERROR_PATTERN" "$log" >&2
		return 1
	fi
	if [ "$status" -ne 0 ]; then
		echo "dev.sh: $label exited with status $status" >&2
		return "$status"
	fi
	return 0
}

import_project() {
	require_godot
	run_godot_checked import --headless --path "$ROOT" --import > /dev/null || {
		cat "$LOG_DIR/import.log"
		die "project import failed"
	}
}

cmd_check() {
	import_project
	run_godot_checked check --headless --path "$ROOT" --script res://tools/check_scripts.gd \
		|| die "check failed"
	echo "check: OK"
}

cmd_test() {
	import_project
	run_godot_checked test --headless --path "$ROOT" --script res://tests/run_tests.gd -- "$@" \
		|| die "tests failed"
}

cmd_run() {
	require_godot
	"$GODOT" --path "$ROOT" "$@"
}

not_ready() { die "'$1' is not set up yet"; }

main() {
	local cmd="${1:-}"
	[ $# -gt 0 ] && shift
	case "$cmd" in
		check) cmd_check "$@" ;;
		test) cmd_test "$@" ;;
		run) cmd_run "$@" ;;
		import) not_ready import ;;
		export) not_ready export ;;
		screenshot) not_ready screenshot ;;
		install-templates) not_ready install-templates ;;
		*) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; [ -n "$cmd" ] && exit 1; exit 0 ;;
	esac
}

main "$@"
