---
title: M6c Finish - Plan
type: feat
date: 2027-01-01
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# M6c Finish - Plan

## Goal Capsule

- **Objective:** someone who has never played Sankuy can be handed the Mac app or the Windows file and finish the first chapter without help.
- **Authority:** `docs/spec.md` section 9 (M6c), then this plan.
- **Execution profile:** one pull request on `feat/m6c-finish`. It is merged only after Juan Pablo's playtest.
- **Stop conditions:** stop if a change would alter dialog, story or anything in `assets/incoming/`.

## Product Contract

### Summary

Add a page that shows the controls, take the test tools out of the exported game, confirm that no art is missing, and build the Mac and Windows versions with a playtest checklist.

### Problem Frame

The chapter plays from start to end, but the exported app still shows "Sankuy M6b" and a list of test keys in its top-left corner, and those keys work. A new player has no place to look up the controls.

### Requirements

- R1. Settings has a Controls page that shows the controls for gamepad and for keyboard and mouse. It is reachable from the title screen and the pause menu, works with either device, and changes nothing.
- R2. The page names PlayStation buttons first and Xbox ones in brackets, and the dialog box's hint uses the same names.
- R3. In an exported game, on Mac or Windows, the test keys do nothing and the top-left corner shows only the place name.
- R4. Run from the project (`tools/dev.sh run`), the test keys and their list work as before.
- R5. No placeholder art remains in the first chapter, apart from the list under Accepted stand-ins.
- R6. The final Mac app and Windows file are built.
- R7. Juan Pablo gets a playtest checklist that covers a new player, the time from title to ending, and whether they recognize the children laughing.

### Scope Boundaries

- Controls cannot be remapped.
- Fixes from the playtest are a follow-up round, because they are not known yet.
- Detecting the gamepad's brand is not built. The page shows both sets of names; build detection if a tester is confused by them.
- The round badge over people and chests keeps its letter "A". It has room for one character.

#### Accepted stand-ins

- The text tick and Ulun's hurt sound are built in code (`docs/music.md`, section 5).
- 🌸 Ñay, 🌧️ Yalan and 🪣 Kalnal have no picture from straight behind, so they show their side picture.
- Names from later chapters keep their emoji. None appears in the first chapter.
- The resting stones, houses, trees and well are built in code by design.

## Planning Contract

### Key Technical Decisions

- KTD1. **The controls page lives inside `scripts/ui/settings_screen.gd`.** Both menus already open that screen, so one page serves both. The screen gets a `step_back()` that closes the page and returns true; `pause_menu.gd` and `title_screen.gd` call it before closing Settings.
- KTD2. **`ConfigStore` turns `dev_tools_enabled` off in a release build.** `config/debug.tres` stays true, so playtests from the project are unchanged. Every test key and screenshot setup argument already reads that one flag. The release check is a property on the store so a test can set it.
- KTD3. **A test checks the art, not a hand-made list.** It reads the dialog, objectives, library, map and level files and fails when a name or person has no picture.

### Risks

- An exported app ignores `--story`, `--map` and the other screenshot setup arguments once KTD2 lands. A plain `tools/dev.sh screenshot x.png --app` still works.
- The Windows file is unsigned and cannot be run on this Mac. It is checked only by building it.

## Implementation Units

### U1. Controls page

- **Goal:** the page and the matching dialog hint.
- **Requirements:** R1, R2.
- **Dependencies:** none.
- **Files:** `scripts/ui/settings_screen.gd`, `scripts/ui/pause_menu.gd`, `scripts/ui/title_screen.gd`, `scripts/ui/dialog_box.gd`, `tests/test_settings.gd`.
- **Approach:** a Controls button between the sliders and Back opens a table of three columns (action, gamepad, keyboard and mouse) with its own Back (KTD1). Rows: move, look, swing the sword, talk/open/rest, menu, go back, next line, skip a scene. The bindings are those in `project.godot` and the skip in `scripts/game.gd`.
- **Patterns to follow:** `MenuList.STAND_INS` and `menu_back`, per `docs/solutions/developer-experience/godot-menus-need-gamepad-stand-ins-and-hardware-playtest.md`.
- **Test scenarios:**
  - Choosing Controls shows the page with focus on its Back; Back returns to the sliders with focus on Controls.
  - From the pause menu, a real Circle press on the page returns to Settings, and a second returns to the pause list.
  - From the title screen, Esc on the page returns to Settings, not to the title list.
  - Up and down walk Music, Sounds, Controls and Back, round and round.
  - The dialog hint names "Cross (A)" and "Options (Start)" with a gamepad.
- **Verification:** screenshot of the page fits in 1280x720.

### U2. No test tools in the exported game

- **Goal:** the released game looks and behaves like a game.
- **Requirements:** R3, R4.
- **Dependencies:** none.
- **Files:** `scripts/autoload/config_store.gd`, `scripts/game.gd`, `tests/test_config_store.gd`, `tests/test_game_scene.gd`.
- **Approach:** apply KTD2 after configs load and reload. The corner label becomes the place name alone, with the key list added only while dev tools are on.
- **Test scenarios:**
  - A store marked as a release build reports dev tools off after loading and after reloading.
  - A store run from the project keeps them on.
  - The corner label is the place name with dev tools off, and includes the key list with them on; it never contains "M6".
- **Verification:** the tests above pass. A release app ignores the arguments that would start a game for a screenshot, so the in-game corner of the exported app is a playtest checklist item.

### U3. Art check

- **Goal:** prove R5 and keep it true.
- **Requirements:** R5.
- **Dependencies:** none.
- **Files:** `tests/test_chapter_art.gd`.
- **Approach:** KTD3. Also assert that the built-in sounds still without a recording are exactly the two accepted ones.
- **Test scenarios:**
  - Every `{Name}` tag in `dialog/` and `library/`, and every place on the map, has `assets/ui/icon_<name>.png`.
  - Every library entry's picture exists.
  - Every named person placed in a level has a front and a side picture.
  - Only `text_tick` and `ulun_hurt` have no file in `assets/audio/`.
- **Verification:** the test passes, or names the missing file; anything it finds goes to Juan Pablo as an asset request.

### U4. Final builds and playtest checklist

- **Goal:** something to hand to a new player.
- **Requirements:** R6, R7.
- **Dependencies:** U1, U2, U3.
- **Files:** `docs/m6c-playtest.md`, `docs/spec.md`.
- **Approach:** write the checklist in plain language for a non-programmer, including how to open the app on another computer (Mac and Windows warn about unsigned apps). Note in the spec's M6c section that it is built and waiting for the playtest. Export both versions; do not export while the game is open.
- **Test expectation:** none -- documents and builds.
- **Verification:** `build/Sankuy.app` passes its signature check and `build/windows/Sankuy.exe` exists.

## Verification Contract

| Gate | Command | Done signal |
|---|---|---|
| After each unit | `tools/dev.sh check` | `check: OK` |
| While working | `tools/dev.sh test settings config_store game_scene pause_menu title_screen dialog_box chapter_art` | exit status 0 |
| Once, at the end | `tools/dev.sh test` | exit status 0, per `docs/solutions/workflow-issues/test-run-verdict-is-the-exit-status.md` |
| Builds | `tools/dev.sh export` and `tools/dev.sh export-windows` | both succeed |

## Definition of Done

- R1 to R7 hold and every gate passes.
- No abandoned experimental code is left in the diff.
- The pull request is open and not merged.
- Juan Pablo has the checklist and a plain summary of what changed.
