---
title: M7 The Comic Intro - Plan
type: feat
date: 2027-01-01
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# M7 The Comic Intro - Plan

## Goal Capsule

- **Objective:** a player who chooses New game sees, without words, the grey arrive in the valley and meets the people it threatens, and then finds themselves on the farm.
- **Means:** a data-driven comic played over the already loaded farm (KTD1, KTD2).
- **Authority:** `docs/m7-opening.md` for design and dialog, then this plan. Where the M7 file and `docs/m5e-sight.md` disagree about the hints, M5e wins.
- **Stop conditions:** anything that would need new art, new dialog lines, or a change to `assets/incoming/`.
- **Execution profile:** one pull request, one playtest.
- **Finishing:** code review, then Juan Pablo playtests. `/ce-compound` follows the playtest.

## Product Contract

### Summary

New game closes the title to black, plays "The night the grey came" (three pages, 12 frames, about 55 seconds, no words), and the last frame grows into the farm where Ulun's morning scene starts.

### Problem Frame

New game goes from black straight to the farm, so a new player has not seen the grey arrive or met anyone it threatens.

### Requirements

- R1. New game plays the comic after the title closes to black. Continue does not.
- R2. Pages, frames, layouts and timing follow section 2 of `docs/m7-opening.md`: frames fade in one at a time and stay, a full page holds and fades, pictures drift slowly, frame edges are uneven and hand-inked, pages are 16:9 and centered.
- R3. Interact (A / E) or left click brings the next frame early. Holding about 1 second skips to Ulun's first scene. A hint appears after the first press.
- R4. The pause menu cannot be opened during the comic.
- R5. Frame 4 (the drip) and frame 12 (the morning) are made by the game.
- R6. On page 3, Ñay's lamp goes out in frame 9, and after frame 11 the grey leaks across the gaps and drains frames 10 and then 9, with ash drifting.
- R7. Frame 12 starts black, the cone opens inside it onto the real farm, and it grows to fill the screen with no jump or pause.
- R8. Each page has its sounds and its music piece. Music never loops and fades in about half a second when the player moves on early. The morning has birds only, and `sankan` starts when the player takes control.
- R9. The first save happens when Ulun's first scene ends. Quitting during the comic leaves an earlier save as it was.
- R10. Timings, frame order and layouts live in a data file.

### Scope Boundaries

- Already built in M5e and unchanged: `farm_ulun_morning`, Ñay's call, the walk, the two hints (look, then move) and the shorter `farm_nay_intro`.
- Test shortcuts (`--map`, `--story`, F8 and the like) go straight to the game. `--new-game` presses New game, so it plays the comic.
- Not built: a "watch the intro again" menu entry. Nobody asked; New game replays it.
- The ending comic (M11) is not built. The player made here takes its pages from a file so M11 can reuse it.

## Planning Contract

### Key Technical Decisions

- KTD1. **The game scene owns the comic.** The title only sets a flag on the game it builds. The farm loads first, behind the comic, and the opening (black, eye, light) starts as frame 12 begins, playing inside the window while it grows. This gives R7 with no second load.
- KTD2. **Timeline and drawing are separate.** A pure timeline object reads `config/comic_intro.json` and holds page, frame and time; a Control draws it. Headless tests drive the timeline, and screenshots check the drawing.
- KTD3. **Frame 12 is a window that shows the whole screen scaled down.** The comic is its own canvas layer above the HUD. A back-buffer copy taken before it draws holds the game, including `$Hud/Fade`, which is the opening's black; every other HUD element is hidden until the comic ends. Frame 12 samples the copy at one uniform scale that covers its rectangle, cropping around the screen's center, and reaches identity as the rectangle reaches the full window.
- KTD4. **Missing recordings fall back to built-in sounds** (`dusk_loop`, `drip`, `leaf_ash`, `morning_birds`), through the existing `placeholder_sounds.gd` and `tools/sounds.py` path.
- KTD5. **Pictures go through the import tool** using `assets/requests/intro_comic.md`. Each frame covers its rectangle with a crop.

### High-Level Technical Design

```mermaid
stateDiagram-v2
  [*] --> Page: New game, farm loaded and held
  Page --> Page: next frame (time or press)
  Page --> Fade: page full and held
  Fade --> Page: next page
  Page --> Morning: frame 12 begins
  Page --> Skipped: hold 1 s
  Fade --> Skipped: hold 1 s
  Morning --> [*]: window fills the screen
  Skipped --> [*]: black, opening plays
```

The opening starts on entering "Morning" or "Skipped", followed by the walk and `farm_ulun_morning`.

## Implementation Units

### U1. Comic data and timeline

- **Goal:** the comic's order and timing, with no drawing.
- **Requirements:** R2, R3, R10.
- **Files:** `config/comic_intro.json`, `scripts/story/comic_timeline.gd`, `tests/test_comic_timeline.gd`.
- **Approach:** follow `scripts/ui/landing_layout.gd` for reading JSON listing its problems. A missing or broken file is reported and the comic finishes at once, so no layout is repeated in code. The grey draining page 3 is its own step after frame 11: a press on frame 11 starts it, presses during it do nothing, and holding still skips. The timeline reports what happened on each step (frame shown, page changed, morning, finished).
- **Test scenarios:**
  - Left alone, frames appear in order 1 to 12, one page at a time, and the whole run lasts between 45 and 65 seconds.
  - A press shows the next frame at once; a press on a full page turns it.
  - Holding for the skip time ends the comic; releasing earlier does not.
  - A missing or broken file yields a reported problem and a comic that ends at once.
  - Pressing again and again on page 3 still runs the whole drain before the morning.
  - Every frame of a page lies inside the page and no two overlap.
- **Verification:** the tests pass headless.

### U2. Drawing the pages

- **Goal:** the comic as seen.
- **Requirements:** R2, R5, R6, R3 (hint), R7 (window).
- **Dependencies:** U1.
- **Files:** `scripts/ui/comic.gd`, `scripts/ui/comic_frame.gdshader`, `scripts/ui/comic_drip.gdshader`, `scripts/ui/comic_window.gdshader`, `assets/illustrations/intro_*.png` (imported), `assets/requests/intro_comic.md`, `tests/test_comic.gd`.
- **Approach:** one node per frame with one shader for crop, drift, inked edge, drain front and lamp; positions and the lamp rectangle come from the data file. Gap ash is drawn behind the frames.
- **Test scenarios:**
  - Every picture named in the data file exists.
  - At 4:3 and 21:9 window sizes the page stays 16:9 and centered.
  - Frames 9 and 10 are not drained before frame 11 shows, and are fully drained before the morning, 10 starting first.
- **Verification:** screenshots of each page match the M7 file.

### U3. Handover from the title to the farm

- **Goal:** New game plays it and lands on the farm.
- **Requirements:** R1, R4, R7, R9.
- **Dependencies:** U2.
- **Files:** `scripts/ui/title_screen.gd`, `scripts/game.gd`, `scripts/autoload/screenshot.gd`, `tests/test_comic_flow.gd`, `tests/test_title_screen.gd`.
- **Approach:** while the comic runs, the world is held, Ulun takes no input, and saving, the objective, the look and move lessons and the pause menu are off; the comic's own skip hint still shows. Until it is gone, including while frame 12 grows, Pause does nothing at all, neither skipping the walk nor a scene. `--comic=SECONDS` opens the game with the comic moved ahead that far, for screenshots.
- **Test scenarios:**
  - New game gives a game with the comic; Continue gives one without.
  - During the comic: Pause does not open the menu, Ulun does not move, and no save file is written.
  - Pause during frame 12 does not start `farm_ulun_morning`.
  - With an earlier save, quitting during the comic leaves that file unchanged.
  - When the comic ends (by time or skip), the opening plays, `farm_ulun_morning` starts after the walk, and the first save follows that scene.
- **Verification:** the flow tests pass and a windowed run shows no jump at the handover.

### U4. Sound and music

- **Goal:** the comic is heard as section 2 describes.
- **Requirements:** R8.
- **Dependencies:** U3.
- **Files:** `scripts/audio/placeholder_sounds.gd`, `scripts/audio/music.gd`, `scripts/config/sound_config.gd`, `config/sound.tres`, `tools/sounds.py`, `tests/test_placeholder_sounds.gd`, `tests/test_music.gd`, `tests/test_comic_flow.gd`.
- **Approach:** page sounds reuse `Ambience`; one-shots play on the Sounds bus. Repeating sounds start quiet, per `docs/solutions/developer-experience/constantly-repeating-sounds-sit-far-below-one-shot-sounds.md`.
- **Test scenarios:**
  - Each new sound name yields a stream, and the two loops loop.
  - A comic piece does not loop; `sankan` still does.
  - Each page asks for its piece; the morning asks for none; the piece returns once Ulun has control.
- **Verification:** the tests pass.

### U5. Documents and build

- **Goal:** Juan Pablo can playtest it.
- **Requirements:** all.
- **Dependencies:** U1 to U4.
- **Files:** `docs/m7-opening.md`, `docs/m7-playtest.md`, `docs/spec.md`.
- **Approach:** mark M7 built; write the checklist in plain language, following `docs/m6c-playtest.md`. Export the app only if no game is running.
- **Test expectation:** none -- documents and packaging.
- **Verification:** the full suite passes once and the Mac app is exported.

## Verification Contract

- `tools/dev.sh check` after every change.
- `tools/dev.sh test <name>...` while working; the whole suite once at the end.
- `tools/dev.sh screenshot` with `--comic=` for each page and the handover.
- `tools/dev.sh export`, and `tools/dev.sh export-windows`.

## Definition of Done

- R1 to R10 hold and the section 4 checks of `docs/m7-opening.md` that can be checked without a person pass.
- The whole suite passes, the ten originals in `assets/incoming/` are committed unchanged, and no abandoned code is left.
- The playtest checklist lists what only a person can judge: whether the story reads without words, the volumes, and the controller.

## Risks

- A headless run cannot see shaders or the screen copy. The screenshots are the proof for KTD3 and R6.
- The screen copy can differ between renderers; the Windows file cannot be run on this Mac, so the playtest list asks for a PC check.
