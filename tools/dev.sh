#!/usr/bin/env bash
# One entry point for building, checking and shipping Sankuy from the Terminal.
# Usage: tools/dev.sh <command> [args]
#   check               import the project and load every script; fail on any Godot error
#   test                run the automated tests headless
#   run                 open the game window
#   import [name]       process images in assets/incoming/ for one request (or all requests)
#   sounds              put the recordings in ../audio/ into assets/audio/
#   export              build build/Sankuy.app
#   export-windows      build build/windows/Sankuy.exe (64-bit Windows, one file)
#   screenshot <path> [--app]  run the game (or the exported app) windowed, save a PNG, quit
#   widths <path>       draw every character before and after the narrowing, save a PNG
#   arm-sheet <path>    draw the guardian's sword arm in every pose, save a PNG
#   eye-sheet <path>    mark the drawn sword's eye on each picture, save a PNG
#   hitch               time the longest frame where a map changes during play
#   install-templates   download and install the Godot export templates

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
LOG_DIR="$ROOT/.godot/dev-logs"
APP_PATH="$ROOT/build/Sankuy.app"
EXE_PATH="$ROOT/build/windows/Sankuy.exe"

# The only Godot version this project's export preset and templates target.
TEMPLATES_VERSION="4.8.stable"
TEMPLATES_URL="https://github.com/godotengine/godot-builds/releases/download/4.8-stable/Godot_v4.8-stable_export_templates.tpz"
TEMPLATES_DIR="$HOME/Library/Application Support/Godot/export_templates/$TEMPLATES_VERSION"


# Godot can print errors and still exit 0, so every step's output is scanned.
ERROR_PATTERN='SCRIPT ERROR|Parse Error|^[[:space:]]*ERROR:'

die() { echo "dev.sh: $*" >&2; exit 1; }

require_godot() {
	[ -x "$GODOT" ] || die "Godot not found at $GODOT (set GODOT to override)"
}

strip_colors() { sed -E $'s/\x1B\\[[0-9;]*[A-Za-z]//g'; }

# Removes the lines a test marked as expected engine errors (see
# expect_engine_errors in tests/test_case.gd), so only real errors remain.
drop_expected_errors() {
	awk '/EXPECTED_ENGINE_ERRORS_BEGIN/ { skip = 1; next }
	     /EXPECTED_ENGINE_ERRORS_END/ { skip = 0; next }
	     !skip { print }' "$1"
}

# Runs Godot with the given args, saves the log, prints it, and fails on a
# non-zero exit or on any error line outside expected-error markers.
run_godot_checked() {
	local label="$1"; shift
	mkdir -p "$LOG_DIR"
	local log="$LOG_DIR/$label.log"
	"$GODOT" "$@" 2>&1 | strip_colors > "$log"
	local status=${PIPESTATUS[0]}
	cat "$log"
	local real_errors
	real_errors="$(drop_expected_errors "$log" | grep -E -A1 "$ERROR_PATTERN")"
	if [ -n "$real_errors" ]; then
		echo
		echo "dev.sh: $label reported errors:" >&2
		echo "$real_errors" >&2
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

cmd_import() {
	import_project
	run_godot_checked import-assets --headless --path "$ROOT" --script res://tools/import_assets.gd -- "$@" \
		|| die "asset import failed"
	# Let Godot pick up the new images.
	import_project
}

# Trims and evens the recorded sound effects and copies them into the game.
cmd_sounds() {
	python3 "$ROOT/tools/sounds.py" "$@" || die "sounds failed"
	import_project
}

# Saves a PNG of the running game. Add --app to shoot the exported app instead
# of the project.
cmd_screenshot() {
	local target="${1:-}"
	[ -n "$target" ] || die "usage: tools/dev.sh screenshot <path.png> [--app] [--menu=main|map|library|settings] [--story=flag,flag] [--play=scene[:lines]] [--map=name[@arrival]] [--at=column,row] [--look=x,z] [--size=1280x960]"
	shift
	local use_app=0
	local extra=()
	for arg in "$@"; do
		if [ "$arg" = "--app" ]; then use_app=1; else extra+=("$arg"); fi
	done
	case "$target" in /*) ;; *) target="$PWD/$target" ;; esac
	mkdir -p "$(dirname "$target")"
	rm -f "$target"
	if [ "$use_app" = 1 ]; then
		[ -d "$APP_PATH" ] || die "no exported app; run: tools/dev.sh export"
		"$APP_PATH"/Contents/MacOS/* -- "--screenshot=$target" ${extra[@]+"${extra[@]}"}
	else
		require_godot
		"$GODOT" --path "$ROOT" -- "--screenshot=$target" ${extra[@]+"${extra[@]}"}
	fi
	[ -f "$target" ] || die "no screenshot was saved to $target"
	echo "Screenshot: $target"
}

# Saves the width sheet: every front picture before and after the narrowing in
# config/character_widths.tres, next to its diagonal. Needs a window.
cmd_widths() {
	local target="${1:-}"
	[ -n "$target" ] || die "usage: tools/dev.sh widths <path.png>"
	case "$target" in /*) ;; *) target="$PWD/$target" ;; esac
	mkdir -p "$(dirname "$target")"
	import_project
	run_godot_checked widths --path "$ROOT" --script res://tools/width_sheet.gd -- "$target" \
		|| die "width sheet failed"
	echo "Width sheet: $target"
}

# Saves the guardian with its sword arm in every pose. Needs a window.
cmd_arm_sheet() {
	local target="${1:-}"
	[ -n "$target" ] || die "usage: tools/dev.sh arm-sheet <path.png>"
	case "$target" in /*) ;; *) target="$PWD/$target" ;; esac
	mkdir -p "$(dirname "$target")"
	import_project
	run_godot_checked arm-sheet --path "$ROOT" --script res://tools/arm_sheet.gd -- "$target" \
		|| die "arm sheet failed"
	echo "Arm sheet: $target"
}

cmd_eye_sheet() {
	local target="${1:-}"
	[ -n "$target" ] || die "usage: tools/dev.sh eye-sheet <path.png>"
	case "$target" in /*) ;; *) target="$PWD/$target" ;; esac
	mkdir -p "$(dirname "$target")"
	import_project
	run_godot_checked eye-sheet --headless --path "$ROOT" --script res://tools/eye_sheet.gd -- "$target" \
		|| die "eye sheet failed"
	echo "Eye sheet: $target"
}

# Prints how long the frame is each time a map changes under Ulun. Needs a window.
cmd_hitch() {
	import_project
	run_godot_checked hitch --path "$ROOT" --script res://tools/hitch_probe.gd \
		|| die "hitch probe failed"
}

cmd_run() {
	require_godot
	"$GODOT" --path "$ROOT" "$@"
}

godot_version() { "$GODOT" --version 2>/dev/null | head -1; }

cmd_install_templates() {
	require_godot
	local version
	version="$(godot_version)"
	case "$version" in
		"$TEMPLATES_VERSION".*) ;;
		*) die "Godot is '$version'; this project's templates are for $TEMPLATES_VERSION" ;;
	esac
	if [ -f "$TEMPLATES_DIR/macos.zip" ]; then
		echo "Export templates already installed in $TEMPLATES_DIR"
		return 0
	fi
	local tmp
	tmp="$(mktemp -d)"
	echo "Downloading $TEMPLATES_URL"
	curl -fL --retry 3 -o "$tmp/templates.tpz" "$TEMPLATES_URL" || { rm -rf "$tmp"; die "download failed"; }
	unzip -q "$tmp/templates.tpz" -d "$tmp/unpacked" || { rm -rf "$tmp"; die "could not unpack templates"; }
	[ -f "$tmp/unpacked/templates/macos.zip" ] || { rm -rf "$tmp"; die "templates package has no macos.zip"; }
	mkdir -p "$TEMPLATES_DIR"
	cp -R "$tmp/unpacked/templates/." "$TEMPLATES_DIR/"
	rm -rf "$tmp"
	echo "Installed export templates in $TEMPLATES_DIR"
}

cmd_export() {
	# Replacing the app while it runs crashes it: it can no longer read its files.
	! pgrep -f "${APP_PATH##*/}/Contents/MacOS/" >/dev/null || die "Sankuy is open; quit it first, then export"
	[ -f "$TEMPLATES_DIR/macos.zip" ] || die "export templates missing; run: tools/dev.sh install-templates"
	import_project
	mkdir -p "$ROOT/build"
	rm -rf "$APP_PATH"
	run_godot_checked export --headless --path "$ROOT" --export-release "macOS" "$APP_PATH" \
		|| die "export failed"
	[ -d "$APP_PATH" ] || die "export finished but $APP_PATH is missing"
	codesign --verify --verbose=1 "$APP_PATH" || die "the app's signature does not verify"
	echo "Exported $APP_PATH"
}

# The .exe holds the whole game. It is not signed, so Windows warns on first launch.
cmd_export_windows() {
	[ -f "$TEMPLATES_DIR/windows_release_x86_64.exe" ] || die "Windows export template missing in $TEMPLATES_DIR"
	import_project
	mkdir -p "$(dirname "$EXE_PATH")"
	rm -f "$EXE_PATH"
	run_godot_checked export-windows --headless --path "$ROOT" --export-release "Windows" "$EXE_PATH" \
		|| die "Windows export failed"
	[ -f "$EXE_PATH" ] || die "export finished but $EXE_PATH is missing"
	echo "Exported $EXE_PATH"
}

main() {
	local cmd="${1:-}"
	[ $# -gt 0 ] && shift
	case "$cmd" in
		check) cmd_check "$@" ;;
		test) cmd_test "$@" ;;
		sounds) cmd_sounds "$@" ;;
		run) cmd_run "$@" ;;
		import) cmd_import "$@" ;;
		export) cmd_export "$@" ;;
		export-windows) cmd_export_windows "$@" ;;
		screenshot) cmd_screenshot "$@" ;;
		widths) cmd_widths "$@" ;;
		arm-sheet) cmd_arm_sheet "$@" ;;
		eye-sheet) cmd_eye_sheet "$@" ;;
		hitch) cmd_hitch "$@" ;;
		install-templates) cmd_install_templates "$@" ;;
		*) sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'; [ -n "$cmd" ] && exit 1; exit 0 ;;
	esac
}

main "$@"
