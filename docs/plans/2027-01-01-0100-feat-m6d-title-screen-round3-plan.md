---
title: M6d Title Screen, Round 3 - Plan
type: feat
date: 2027-01-01
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# M6d Title Screen, Round 3 - Plan

## Goal Capsule

- **Objective:** the title screen shows how far the story has gone, and leaving it feels like an eye closing.
- **Authority:** `docs/m6d-title-screen.md` section 3 and "Done when", then this plan.
- **Execution profile:** one pull request on `feat/m6d-title-screen-round3`. Stop after the code review; Juan Pablo playtests before any push or merge.
- **Stop conditions:** a change to the pause menu, a change to `assets/incoming/`, or a need for a new image or word.

## Product Contract

### Summary

Round 3 adds an eye in the "u" of Sankuy, grey patches on the fields that heal with the story, slowly breathing hills after the first scale, and a closing eye when the player leaves. It also fixes the round 2 drum layer, which never plays.

### Problem Frame

The screen looks the same as the story moves on, apart from the cone's color and the music, and choosing an option cuts away abruptly. Round 2 also checks for a flag `shrine_scale` that the game never saves. The game saves `took:siltikalun:scale` (`scripts/story/first_scale.gd`).

### Requirements

- R1. With a save that holds the first scale, the title music has its drum layer.
- R2. The bowl of the "u" holds a half-open eye with one curved lid, a round iris and a round pupil, in the title's color and line thickness.
- R3. The eye blinks every 8 to 20 seconds and looks toward the selected option.
- R4. A setting turns the eye off.
- R5. Without the first scale, several grey patches with uneven edges lie on the fields. With it, one of them is green again, with no message.
- R6. Patches are listed in a data file, each with the story flag that heals it.
- R7. With the first scale the hills rise and sink by about 1.5% over about 8 seconds. Without it they never move vertically. Nothing suggests they are a serpent.
- R8. Quit and New game (including "Start over") narrow the cone like a closing eye until the screen is black (0.8 s), then act.
- R9. Continue fades to black faster (0.4 s), then starts.
- R10. A second press during the closing skips it.
- R11. The music fades out while the screen closes.

### Scope Boundaries

- The eye in the title (R2 to R4, U4) was built and then removed at the playtest.
- No new images, no later shrines, no opening comic (M7).
- The pause menu does not change.
- Considered and not built: a fade into the game after the black. The spec ends at black; add it if the cut into the game bothers the playtest.

## Planning Contract

### Key Technical Decisions

- KTD1. The screen reads the scale flag from `FirstScale.TAKEN`, so the name has one owner. Tests use the same constant.
- KTD2. Patches are a shader on the village layer only. It drains color inside soft, noise-edged ellipses and keeps the layer's transparency, so sky, hills and Ulun are untouched.
- KTD3. Patch places are shares of the village painting, not of the window, so they stay on the same fields when a window crops the picture.
- KTD4. Breathing stretches the hills layer upward from its bottom edge. The bottom never moves, so no gap can open.
- KTD5. The closing is one black overlay above everything, with a wedge from Ulun's head along the cone's direction that narrows from a full circle to nothing.
- KTD6. While closing, the screen is already "leaving", so it takes no other choice. A zero duration acts at once, which existing tests use.
- KTD7. The eye is a `Control` inside the name's label, placed from font measurements plus offsets in `config/title.tres`.

### Risks

- The eye can make "Sankuy" hard to read (R4 is the way out).
- A patch can land on a house or the sky edge of the painting. Places are tuned from screenshots.

## Implementation Units

### U1. The drum layer

- **Goal:** R1.
- **Files:** `scripts/ui/title_screen.gd`, `tests/test_title_screen.gd`
- **Approach:** KTD1.
- **Test scenarios:**
  - A save with `FirstScale.TAKEN` gives three layers.
  - A save with only `has_sword` gives two.

### U2. Grey patches

- **Goal:** R5, R6.
- **Files:** `config/landing.json`, `scripts/ui/landing_layout.gd`, `scripts/ui/landing_picture.gd`, `scripts/ui/landing_patches.gdshader`, `scripts/config/title_config.gd`, `config/title.tres`, `tests/test_landing_picture.gd`
- **Approach:** KTD2, KTD3. At most eight patches. A bad entry is reported like other layout problems and skipped.
- **Test scenarios:**
  - No flags: every listed patch is drawn.
  - With the scale flag: exactly one fewer.
  - A patch with no flag never heals.
  - A bad entry is reported and the others stay.

### U3. Breathing hills

- **Goal:** R7.
- **Dependencies:** U1
- **Files:** `scripts/ui/landing_picture.gd`, `scripts/ui/title_screen.gd`, `scripts/config/title_config.gd`, `config/title.tres`, `tests/test_landing_picture.gd`
- **Approach:** KTD4.
- **Test scenarios:**
  - Not breathing: the hills keep their height through a whole cycle.
  - Breathing: the height varies by 1.5% and the bottom edge stays at the window's bottom.

### U4. The eye in the title

- **Goal:** R2, R3, R4.
- **Files:** `scripts/ui/title_eye.gd`, `scripts/ui/title_screen.gd`, `scripts/config/title_config.gd`, `config/title.tres`, `tests/test_title_eye.gd`
- **Approach:** KTD7.
- **Test scenarios:**
  - The eye sits within the "u" of the name.
  - It blinks within the configured range and opens again.
  - The pupil moves toward a target and stays inside the iris.
  - Turned off in config, there is no eye.

### U5. The eye that closes

- **Goal:** R8 to R11.
- **Files:** `scripts/ui/closing_eye.gd`, `scripts/ui/closing_eye.gdshader`, `scripts/ui/title_screen.gd`, `scripts/audio/music.gd`, `scripts/config/title_config.gd`, `config/title.tres`, `tests/test_title_screen.gd`
- **Approach:** KTD5, KTD6.
- **Test scenarios:**
  - Quit does nothing until the closing ends, then quits once.
  - New game and "Start over" start the game after closing.
  - Continue uses the shorter time.
  - A press during the closing finishes it at once.
  - Another choice during the closing is ignored.
  - The music gets quieter while closing.

## Verification Contract

| Gate | Command |
|---|---|
| No errors | `tools/dev.sh check` |
| Title screen tests | `tools/dev.sh test title landing config` |
| Looks right | `tools/dev.sh screenshot` with and without the scale, wide and narrow |
| Full suite, once | `tools/dev.sh test` |
| App | `tools/dev.sh export`, only with no game running |

## Definition of Done

- R1 to R11 hold, checked by tests or screenshots.
- The app is exported, and "Done when" for round 3 is listed for the playtest.
- No abandoned experiments remain in the diff.
