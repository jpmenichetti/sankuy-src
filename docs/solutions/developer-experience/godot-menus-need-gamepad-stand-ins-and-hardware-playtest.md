---
title: Godot's ui_accept and ui_cancel have no gamepad buttons on this Mac build, so every menu needs stand-ins
date: 2026-12-25
category: developer-experience
module: scripts/ui/pause_menu.gd
problem_type: developer_experience
component: tooling
severity: high
applies_when:
  - Building any new menu or screen that reacts to ui_accept, ui_cancel or the ui_* focus actions
  - Writing a test for gamepad behaviour
  - Writing a test whose code path can call get_tree().quit()
symptoms:
  - "On a PS5 controller Start opens the pause menu but Cross and Circle do nothing, and there is no way back"
  - A headless test run ends with exit 0 and no "Tests:" summary line
root_cause: wrong_api
tags: [godot, gamepad, input-map, ui-accept, ui-cancel, tests, headless, quit]
---

# Godot's ui_accept and ui_cancel have no gamepad buttons on this Mac build, so every menu needs stand-ins

## Context

M4b's pause menu passed all tests and worked on the keyboard. On a PS5 controller, Start opened the menu, but the face buttons did nothing in it, and Circle could not go back. Only a hardware playtest found it.

On Godot 4.8 on this Mac, the built-in input actions are bound like this:

- `ui_up`, `ui_down`, `ui_left`, `ui_right`: keys, the d-pad (joypad buttons 11-14) and the left stick.
- `ui_accept`: Enter, Kp Enter and Space only.
- `ui_cancel`: Escape only.

So a menu built on Godot's focus system moves fine with the pad, but cannot accept or go back. The game's own `interact` action is bound to E and joypad button 0, but a menu never hears it.

The tests missed it because they send synthetic `InputEventAction` events. Those never go through the input map, so they can't show that a real button press maps to nothing.

## Guidance

- Give each menu stand-ins for the missing bindings rather than editing the built-in `ui_*` actions. `PauseMenu.STAND_INS` forwards `interact` to `ui_accept`, and the game's move actions to the matching `ui_*` action, but only when the event doesn't already match the `ui_*` action. It does this by sending a pressed event and then a released event through `Input.parse_input_event`.
- Going back uses its own action, `menu_back`, bound to joypad button 1 (Circle) in `project.godot`, next to `pause`.
- Reuse `PauseMenu.STAND_INS` and `menu_back` for any new screen (inventory, dialog choices, save slots) instead of listening for `ui_accept` or `ui_cancel` alone.
- Test gamepad behaviour with real button events (`InputEventJoypadButton`), not `InputEventAction`. See `test_real_cross_and_circle_presses_steer_the_menu` and `test_circle_is_bound_to_back` in `tests/test_pause_menu.gd`.
- A milestone that adds or changes a menu still needs a hardware playtest with the controller. Tests can't stand in for it.

## A second trap: a test that quits the tree

A test whose code path reaches `get_tree().quit()` ends the whole headless runner. The run exits 0 with no `Tests:` line, so it looks like a clean pass. The pause menu's Quit item did this, through `menu.quit_requested`.

- Connect quit to a method on the game (`Game._quit`) rather than a lambda that quits directly. A test can then disconnect it before choosing "yes", as `test_quit_asks_first_and_no_is_the_default` does.
- This is the same family as [the exit status rule](../workflow-issues/test-run-verdict-is-the-exit-status.md): check that the `Tests:` summary line is present, as well as the exit status.

## Why This Matters

A new menu written from the keyboard side and checked with synthetic events will look finished and still be unusable on a controller. A test that quits the tree makes the whole suite look green while skipping every test after it.

## Related

- `scripts/ui/pause_menu.gd` (`STAND_INS`, `_unhandled_input`), `project.godot` (`menu_back`), `tests/test_pause_menu.gd`.
- Merged in PR #19 (M4b).
