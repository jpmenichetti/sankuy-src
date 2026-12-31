---
title: "Saving a file in Godot: writing a temp file and renaming it is not enough on Windows"
date: 2026-12-31
category: developer-experience
module: scripts/save/save_store.gd
problem_type: best_practice
component: tooling
severity: high
applies_when:
  - Writing any file the player would mind losing, such as a save or remembered settings
  - Changing how SaveStore reads, writes or sets aside a save
  - Creating a second SaveStore for a file that another one has already read
retire_when: "Godot's Windows DirAccess.rename replaces an existing file in one step; check drivers/windows/dir_access_windows.cpp for the version in use."
tags: [godot, windows, save, data-loss, rename]
---

# Saving a file in Godot: writing a temp file and renaming it is not enough on Windows

## Context

The M6a save wrote `save.json.tmp` and renamed it over `save.json`, on the belief that a crash would leave either the old save or the new one. All tests passed on the Mac. The code review showed the belief is wrong for the Windows build: in Godot 4.8, `DirAccess.rename` on Windows removes the existing destination first and only then moves the new file in (read in the engine source; not run on a Windows machine). A crash in between leaves no `save.json` at all.

## Guidance

- A reader of a replace-by-rename file must also look at the second file when the main one is missing, and use it only if it parses and passes validation. See `_recover()` in `scripts/save/save_store.gd`.
- A guard that lives on an object protects only that object. `SaveStore` refuses to write when it could not move a damaged save aside, but the title screen read with one instance and gave the game a new one, so New game could overwrite the file. Read and write through the same instance.
- Mark data as saved only after the write reports success, and retry later.

## Why This Matters

The Mac run and the tests cannot show the first problem, because the gap exists only in the Windows engine code. The settings file planned for M6b (volumes, kept apart from the save) is the next file this applies to.

## When to Apply

Before adding another file the game writes, and before changing `SaveStore`.

## Related

- Tests: `test_a_save_left_in_the_second_file_is_recovered` and `test_a_half_written_second_file_is_no_save` in `tests/test_save_store.gd`; `test_new_game_never_writes_over_a_damaged_save_that_stayed` in `tests/test_title_screen.gd`.
