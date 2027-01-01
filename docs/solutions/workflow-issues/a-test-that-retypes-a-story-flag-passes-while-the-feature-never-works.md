---
title: A test that retypes a story flag's name passes while the feature never works
date: 2027-01-01
category: workflow-issues
module: story flags and the tests of what depends on them
problem_type: workflow_issue
component: testing_framework
severity: high
applies_when:
  - Making something depend on how far the story has gone
  - Writing a test that sets up a save or a set of story flags
  - "Naming a story flag in a config file, such as \"healed_by\" in config/landing.json"
symptoms:
  - "The tests pass, but the feature never happens in a real game"
root_cause: logic_error
tags: [testing, story-flags, save-file, title-screen, false-pass]
---

# A test that retypes a story flag's name passes while the feature never works

## Context

M6d round 2 added a drum to the title screen's music once the first scale is home. The code asked the save for the flag `"shrine_scale"`, and the test built a save holding that same string. Both agreed, every test passed, and the round was playtested, approved and merged (PR #52). The drum could never play: `"shrine_scale"` is the name of a dialog scene, and the game never saves it bare. Seeing the scene saves `seen:shrine_scale`, and carrying the scale saves `FirstScale.TAKEN`.

A story flag is a bare string. `has()` in `scripts/story/story_flags.gd` answers false for a name nobody sets, with no error. So a wrong name looks exactly like "not yet".

## Guidance

- In code and tests, take a flag from whatever sets it: the constant (`FirstScale.TAKEN`) or the function that builds it (`game.healed_flag(id)`). Never retype the string. A test that retypes it only proves that the test and the code share a spelling.
- A config file has to spell the flag out. Cover it with a test that compares the config's names with the constants, as `test_every_patch_waits_for_a_flag_the_game_saves` in `tests/test_landing_picture.gd` does. A new flag used by the title screen's patches goes in that test's list, taken from its constant.
- When fixing a wrong flag name, change the test first and see it fail.

## Why This Matters

The failure is silent, and a playtest misses it too unless the tester knows the change should have happened and plays far enough to reach it.

## When to Apply

- Anything shown, played or unlocked by a story flag.

## Examples

Before, in the test and in `scripts/ui/title_screen.gd` alike:

```gdscript
if "shrine_scale" in _save.get("flags", []):
```

After:

```gdscript
const FirstScale := preload("res://scripts/story/first_scale.gd")

if FirstScale.TAKEN in _save.get("flags", []):
```

The fix is on `feat/m6d-title-screen-round3`, pending merge.
