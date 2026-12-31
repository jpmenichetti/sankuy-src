---
title: M6a, saving and title screen - Plan
type: feat
date: 2026-12-31
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# M6a, saving and title screen - Plan

## Goal Capsule

- **Objective:** A player can quit at any point, open the game later and carry on where they were, with their progress intact.
- **Means:** The story flags the game already keeps are written to one versioned save file at quiet moments, and a new title scene loads it (KTD1 to KTD4).
- **Authority:** `docs/spec.md` section 9 (M6a) wins over this plan, then `CLAUDE.md`.
- **Stop conditions:** Stop and ask if something needs new dialog text, new images or a change to how the story plays.
- **Delivery:** One pull request's worth of work on branch `feat/m6a-save-title`, one commit per unit. No push or pull request unless Juan Pablo asks.
- **Finish:** Tests and checks pass, the .app and the Windows .exe are exported, and Juan Pablo gets a test list.

---

## Product Contract

### Summary

Add one automatic save, a plain title screen (Continue, New game, Quit), a return to that screen after the last image, and the sword icon on the app.

### Problem Frame

The story lives only in memory. Closing the game loses progress, hearts, opened chests, the map's fog and the library, so a player has to finish the chapter in one sitting.

### Requirements

**Saving**

- R1. The game saves by itself at each map change, on resting, after an opened chest and after each story step that changes something.
- R2. The save keeps the map, the story progress, hearts, opened chests, the map's fog and the library.
- R3. The save holds a version number, so later chapters can read saves from this one.
- R4. A missing or damaged save never stops the game: Continue is dimmed and the damaged file is kept aside, not erased.
- R5. A session that used a test key (F6 to F9) stops saving, so it never replaces the player's own save.

**Title screen**

- R6. The game opens on a title screen with Continue, New game and Quit. Without a save, Continue is dimmed.
- R7. New game asks before replacing a save.
- R8. Continue puts Ulun at his last resting place or map entrance, whichever is more recent. A fight he had not finished starts again.
- R9. Quit closes the game, on the title screen and in the pause menu.
- R10. After the last image the game goes to the title screen. Continue then returns to the evening in Sankan before the last scene, and the last scene does not save.

**App icon**

- R11. The app shows the sword icon in Finder and in the Dock.

It all works in the exported Mac app, not only in the project.

### Key Decisions

- **Save moments.** Quitting itself does not save (session-settled: user-approved, chosen over saving on quit: a save taken in the middle of a fight or scene is not a place to resume). Governs R1.
- **Where Continue lands.** (session-settled: user-approved, chosen over the exact spot where he quit: it matches what falling already does). Governs R8.
- **Test keys.** (session-settled: user-approved, chosen over keeping a separate test save: testing can never touch the player's game). Governs R5.
- **App icon in this milestone.** (session-settled: user-directed, chosen over leaving it in M6c: Juan Pablo wants to see it now). Governs R11.

### Scope Boundaries

- Music, sound effects and Settings are M6b. The controls page is M6c. The illustrated landing screen and the place name on Continue are M7.
- Considered and not built:
  - Several save slots, or a manual Save button. The spec asks for one automatic save.
  - A "back to title" item in the pause menu. Quit closes the game, and reopening it shows the title. Revisit if playtesting with the test keys makes it tiresome.
  - A backup copy of the last good save. The file is replaced by a rename, so a crash leaves the old one or the new one.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **A save is a small snapshot, and loading it is a normal map load.** Fields: `version`, `map`, `spot` (a tile), `hearts`, `flags`. Story flags already hold the progress, chests, map fog, library and "met" names, and the maps already rebuild themselves from them (the F8 key works this way). The maximum hearts come from the chest flags, so they are not stored.
- KTD2. **Write only at a quiet moment.** Each frame the game compares map, spot and flags with what was last written, and writes if they differ and nothing is going on: no scene, no held world, no map change, no respawn, no walk-in, Ulun alive. A rest also forces a write, because it can change hearts alone. This covers every moment in R1 without a save call in each story script, and never records half a scene.
- KTD3. **The snapshot is trimmed to what can be resumed.** Healed-deer flags of an unfinished herd on the current map are left out, the same rule `restart_room` applies after a fall (R8).
- KTD4. **The ending blocks writes.** While the open map's night scene is ready to play (both of its conditions met), nothing is written. The last save then predates walking into the house, which is what R10 asks. Without this, Continue would replay the last scene at the door.
- KTD5. **The save file is `user://save.json`.** It is written to a temporary file and renamed over the old one. A file that does not parse, has the wrong shape, names a map that does not exist, or has a newer version is renamed to `save.damaged.json` (numbered if taken).
- KTD6. **Fix the save folder's name now.** Set a custom user folder named `Sankuy` in `project.godot`. By default Godot names it after the game's title, so a later retitle would orphan every save.
- KTD7. **Only the title screen turns saving on.** The game scene gets a save store from the title screen. Without one it never writes, so tests, screenshots and the hitch probe cannot touch the real save. A test key drops the store (R5).
- KTD8. **The title screen is its own scene and becomes the main scene.** It builds the game scene, hands it the save and makes it the current scene, so the ending can replace it. Developer screenshot arguments that ask for a map, scene, story or menu skip the title.
- KTD9. **One menu list for both menus.** The pause menu's list building and its gamepad stand-ins move to a shared script, because a new menu without the stand-ins has no working Cross and Circle (`docs/solutions/developer-experience/godot-menus-need-gamepad-stand-ins-and-hardware-playtest.md`).
- KTD10. **The icon is built from a copy of the original** by a small tool script, to the sizes in `assets/requests/app_icon.md`, and set for both the project (the Dock while running) and the export presets (Finder).

### Risks & Dependencies

- **Renaming a map or moving a carving breaks old saves**, because flags name them (`carving:ruins:27,3`). From M6a on, such a change needs a version bump and a conversion step. Record this in `levels/README.md`.
- **A scene that changes flags and relies on never being interrupted** would resume wrongly. The quiet-moment rule and the existing flag-driven steps cover the known ones. The playtest asks for quits at different moments.
- The project run and the exported app share one save, so playing through `tools/dev.sh run` overwrites the app's save too.

---

## Implementation Units

### U1. The save file

- **Goal:** Read, write, check and set aside the save.
- **Requirements:** R2, R3, R4
- **Dependencies:** none
- **Files:** `scripts/save/save_store.gd` (new), `project.godot` (KTD6), `tests/test_save_store.gd` (new)
- **Approach:** KTD1 and KTD5. The store takes its path, so tests use their own files. Reading answers one of: a save, nothing there, or set aside. A single place converts older versions, empty for now.
- **Test scenarios:**
  - A written save reads back with the same map, spot, hearts and flags.
  - No file answers "nothing there" and creates nothing.
  - Broken text, a missing field, a wrong type, an unknown map and a version of 99 are each set aside, and the original bytes are still on disk.
  - A second damaged file does not overwrite the first.
  - Writing over an existing save leaves no temporary file.
- **Verification:** The tests pass and no test writes to `user://save.json`.

### U2. Saving and resuming in the game

- **Goal:** The game writes at the right moments and can start from a save.
- **Requirements:** R1, R2, R5, R8, R10
- **Dependencies:** U1
- **Files:** `scripts/game.gd`, `scripts/combat/health.gd`, `tests/test_save_game.gd` (new)
- **Approach:** KTD2, KTD3, KTD4, KTD7.
  1. The spot is set by a map load (the arrival tile, or the end of the opening's walk) and by a rest (where he sits).
  2. Resuming sets the flags before the game enters the tree, loads the map, moves Ulun to the spot, then applies hearts, at least one and at most the maximum.
  3. A spot that is no longer open floor falls back to the map's start.
  4. The control hints are active again after a resume, so unlearned lessons still show.
  5. F6, F7, F8 and F9 drop the store and show a message that saving is off.
  6. A failed write shows a message on screen.
  7. The fallen slabs in the ruins exist today only while the collapse scene runs. A map opened with the ruins already collapsed places them, landed and solid.
- **Patterns to follow:** `_open_part` in `scripts/game.gd` for starting from flags; `tests/chapter_case.gd` for playing in the real scene.
- **Test scenarios:**
  - A map change writes the new map and arrival tile.
  - Opening a chest writes its flag, and resuming shows it open with one more maximum heart.
  - Resting with lost hearts writes full hearts and the resting tile.
  - Nothing is written while a scene plays, and it is written once the scene ends.
  - With one of three herd deer healed, the save omits that flag, and resuming spawns all three poisoned.
  - A healed herd stays healed after resuming.
  - With the night scene ready, walking into the house writes nothing and the earlier save is unchanged.
  - Resuming restores visited maps, met names and library entries.
  - After F8, no further writes happen.
  - A game without a store never writes.
  - A saved spot inside a wall starts at the map's start.
  - Resuming in the ruins after the collapse has the fallen slabs, and they block walking.
- **Verification:** The new tests and the existing suite pass.

### U3. Title screen and the ending

- **Goal:** The game opens on the title screen and returns to it after the last image.
- **Requirements:** R4, R6, R7, R9, R10
- **Dependencies:** U1, U2
- **Files:** `scripts/ui/title_screen.gd` (new), `scripts/ui/menu_list.gd` (new), `scenes/title.tscn` (new), `scripts/ui/pause_menu.gd`, `scripts/story/home_night.gd`, `scripts/autoload/screenshot.gd`, `scripts/config/menu_config.gd`, `config/menu.tres`, `config/debug.tres` (only if a new developer setting is needed), `project.godot`, `tests/test_title_screen.gd` (new)
- **Approach:** KTD8 and KTD9.
  1. Continue is first and selected when there is a save. Otherwise it is dimmed, cannot be focused, and New game is selected.
  2. New game with a save asks "Start over? Your saved game will be lost." with "Keep my game" (selected) and "Start over" (wording from `docs/m7-opening.md`).
  3. The old save stays on disk until the new game's first write.
  4. After the last image, `start_again` changes to the title scene.
  5. For checking the exported app, developer arguments can point the store at another file and press Continue or New game.
- **Patterns to follow:** `scripts/ui/pause_menu.gd` for focus and stand-ins, `scripts/ui/text_theme.gd` for the font.
- **Test scenarios:**
  - No save: Continue is disabled and New game has the focus.
  - With a save: Continue has the focus and starts on the saved map.
  - New game with a save opens the question; "Keep my game" returns with the save unchanged; "Start over" starts at the farm's opening.
  - New game without a save starts at once.
  - A damaged save shows the title with Continue dimmed.
  - Gamepad interact accepts and menu back leaves the question.
  - The end of the night scene calls the change to the title.
  - The existing pause menu tests still pass after the shared list moves out.
- **Verification:** The tests pass, and a screenshot of the title looks right with and without a save.

### U4. The app icon

- **Goal:** The sword icon in Finder and in the Dock.
- **Requirements:** R11
- **Dependencies:** none
- **Files:** `tools/make_icon.gd` (new), `assets/ui/app_icon.png` (generated), `project.godot`, `export_presets.cfg`, `assets/requests/app_icon.md`
- **Approach:** KTD10. Never change the file in `assets/incoming/`.
- **Test expectation:** none, it is a generated picture and two settings.
- **Verification:** The picture is 1024 by 1024 with transparent rounded corners, and the exported app's icon file shows the sword.

### U5. Documents and builds

- **Goal:** The documents match the game and Juan Pablo has builds to try.
- **Requirements:** all
- **Dependencies:** U1 to U4
- **Files:** `docs/spec.md`, `levels/README.md`, `CLAUDE.md`, `scripts/game.gd` (version label)
- **Approach:** Mark M6a built in the spec, correct "lost on quitting" in section 5b, move the app icon from M6c to M6a, note the test-key rule, and note where the save file is. Export both builds.
- **Test expectation:** none, documents and packaging.
- **Verification:** The exported app saves, quits, and continues from that save.

---

## Verification Contract

| Gate | Command | Applies to |
|---|---|---|
| Scripts load | `tools/dev.sh check` | every unit |
| Tests, judged by exit status | `tools/dev.sh test` | U1 to U3 |
| Title and game look right | `tools/dev.sh screenshot <path.png>` | U3, U5 |
| Mac build | `tools/dev.sh export` | U4, U5 |
| Windows build | `tools/dev.sh export-windows` | U5 |

---

## Definition of Done

- R1 to R11 hold, and the M6a checks in `docs/spec.md` section 9 pass.
- Every gate above passes.
- The exported Mac app continues from a save it wrote itself.
- No abandoned-attempt code is left in the diff.
- Juan Pablo has a plain-language summary and a test list. M6b does not start until the playtest is approved.
