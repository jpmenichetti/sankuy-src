---
title: M6d Title Screen Round 2, the Valley Before Sunrise - Plan
type: feat
date: 2026-12-31
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# M6d Title Screen Round 2, the Valley Before Sunrise - Plan

## Goal Capsule

- **Objective:** The title screen shows 🌱 Ulun looking over 🏡 Sankan before sunrise, and what he looks at follows the selected option.
- **Means:** A layered 2D painting with a full-screen "sight" shader over it (KTD1, KTD2).
- **Authority:** `docs/m6d-title-screen.md` section 2 is the reference. This plan adds how to build it.
- **Execution profile:** One pull request. Build with placeholder layers; never wait for art.
- **Stop conditions:** Stop if a requirement needs a change to the pause menu or to `assets/incoming/`.
- **Finish:** Juan Pablo generates the five images, playtests, and shows the screen to someone new. Only then is the round done.

---

## Product Contract

### Summary

Round 2 replaces the dark background with a painted valley in layers, moves the options to a column on the right, adds a cone of sight from Ulun that turns to the selected option, and plays the `landing` music.

### Problem Frame

After round 1 the title screen is still words on a dark background. Nothing on it shows Ulun, the valley, or the game's main idea: you see where you look.

### Requirements

**Picture**

- R1. Four layers (sky, hills, village and fields, grassy rise) form the valley before sunrise, and drift very slightly at different speeds.
- R2. Ulun stands on the rise at the lower left, seen from behind, never with the sword.
- R3. On wider or narrower windows the picture is cropped, never stretched, and Ulun, the title and the options stay inside.
- R4. A layer with no image yet shows as a flat stand-in in the same colors.
- R5. The ash from round 1 drifts in front of the fields.

**Layout**

- R6. The title sits in the upper part, and the options sit in one column at the right: Continue, New game, Settings, Quit.
- R7. Every word can be read inside and outside the cone.

**Cone**

- R8. A cone reaches from Ulun's head past the selected option and turns in about 0.3 s when the selection changes.
- R9. Inside the cone the valley is sharp, in full color, tinted pale before the sword and warm gold after it.
- R10. Outside it the valley is softly blurred and paler, never grey: healthy grass still looks green.
- R11. The cone has soft edges, with no beam, hard line or glow around Ulun.
- R12. Before any input the cone moves about 2 degrees by itself, like a slow glance.
- R13. In Settings and in "Start over?" the cone rests where it was.

**Music**

- R14. `landing` plays on the screen, starting and repeating without a gap or a click.
- R15. The pipe joins after `has_sword` and the slow drum after `shrine_scale`.

**Unchanged**

- R16. Saving, the confirm question, the fade-in, Continue's place name, and gamepad, keyboard and mouse work as in round 1. The pause menu does not change.

### Success Criteria

Someone who does not know the game says the cone shows what the farmer is looking at, not that he carries a lamp.

### Scope Boundaries

**Deferred to round 3**

- The eye in the title, the grey patches, the breathing hills and the closing eye.

**Not built**

- A music fade when a game starts from the title screen. The brief asks for none; add one if the playtest hears a click or an abrupt cut.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **The valley is drawn in 2D inside the title screen.** The game camera looks down and cannot show a horizon. Each layer is a texture scaled to cover the window, with enough spare size that drifting never shows an edge.
- KTD2. **One shader pass draws the cone over the valley.** It reads the layers already on screen, keeps them sharp and tinted inside the cone, and blurs and pales them outside. Ulun, the title and the options are drawn after the pass, so they are never blurred. The game's own dimming shader works on 3D depth and cannot be reused.
- KTD3. **Ulun drifts with the grassy rise**, so he never slides on it.
- KTD4. **Each cone target is the middle of its option on screen, plus an adjustment in the data file.** This keeps the aim right on every window size and keeps the targets in data, as the brief asks. The adjustments start at zero and can spread the targets apart if the turn is too small to see.
- KTD5. **Positions live in `config/landing.json`; numbers live in `config/title.tres`.** Positions are shares of the screen, as the brief asks.
- KTD6. **Layer images are imported whole.** The importer trims transparent edges today, which would break alignment. A new `layer` fix in the request file keys out magenta but keeps the full canvas, with a larger size limit than other illustrations.
- KTD7. **The title screen uses the existing music player**, extended to hold a third layer. The save does not change while the screen is up, so the layers are chosen once.
- KTD8. **Start before M6c** (session-settled: user-approved — chosen over building M6c first: round 2 needs only M6b's music player and Settings).
- KTD9. **The drum joins in this round** (session-settled: user-approved — chosen over waiting for round 3's breathing hills: the brief lists all three layers under round 2).

### High-Level Technical Design

Draw order, back to front:

```mermaid
flowchart TB
  A[Sky] --> B[Hills] --> C[Village and fields] --> D[Ash] --> E[Grassy rise]
  E --> F[Sight pass: sharp and tinted inside the cone, soft and pale outside]
  F --> G[Ulun] --> H[Title and options] --> I[Settings screen] --> J[Fade from black]
```

The cone's direction has three states. Before any input it glances around the first selection. After the first input it turns to the selected option. In Settings and "Start over?" it holds still.

### Risks

- **The turn may be too small to notice.** Four options in one column, seen from far left, are only a few degrees apart. The cone's width, the row spacing and the target adjustments (KTD4) can be tuned in the playtest, and the selected option keeps its glow and size.
- **The real images may not line up or may keep magenta edges.** The violet sky is close to magenta. The request file already advises asking for transparency.
- **Words over a bright part of the painting.** The shadow under the words is the fix; its strength is a config value.

---

## Implementation Units

### U1. Import layers whole

- **Goal:** The five images can be imported without losing their alignment.
- **Requirements:** R1, R4
- **Dependencies:** none
- **Files:** `tools/import/canvas.gd`, `tools/import/importer.gd`, `tools/import/request_file.gd`, `scripts/config/import_config.gd`, `config/import.tres`, `assets/requests/landing.md`, `tests/test_import_request_file.gd`, `tests/test_import_end_to_end.gd`
- **Approach:** Add the `layer` fix (KTD6). In the request file, mark the four layers with it and move `landing_full.png` out of the files to import, since the game never uses it.
- **Test scenarios:**
  - A layer image with a magenta upper half keeps its width and height, and that half becomes transparent.
  - A fully painted layer such as the sky keeps every pixel opaque.
  - An image larger than the layer limit is scaled down to it, keeping its shape.
  - The `layer` fix parses, and other illustrations are still trimmed as before.
- **Verification:** `tools/dev.sh import landing` reports the four files as missing until they arrive, with no failure.

### U2. The painted valley and the new layout

- **Goal:** The valley, Ulun and the right-hand column appear, with or without real art.
- **Requirements:** R1–R7, R16
- **Dependencies:** U1
- **Files:** `scripts/ui/landing_picture.gd` (new), `scripts/ui/landing_layout.gd` (new), `config/landing.json` (new), `scripts/ui/title_screen.gd`, `scripts/ui/title_list.gd`, `scripts/ui/drifting_ash.gd`, `scripts/config/title_config.gd`, `config/title.tres`, `tests/test_landing_picture.gd` (new), `tests/test_title_screen.gd`
- **Approach:**
  1. Draw the layers (KTD1), using the imported image when it exists and a flat stand-in otherwise.
  2. Place Ulun from `farmer_back_side.png`, mirrored if he would face away from the valley (KTD3).
  3. Move both option lists to the right column (KTD5).
  4. Crop from the sides on narrower windows and from the top on wider ones, so the rise stays along the bottom.
- **Patterns to follow:** `scripts/ui/save_place.gd` for reading data; `scripts/ui/title_list.gd` for the lists.
- **Test scenarios:**
  - With no images, four stand-in layers and Ulun are on screen.
  - At 1280 × 720, 1280 × 960 and 1720 × 720, every layer covers the whole window at the farthest point of its drift and keeps its shape.
  - At those sizes Ulun, both title lines and all four options are inside the window and do not overlap each other.
  - A save with `has_sword` still shows Ulun without the sword.
  - A malformed or missing `config/landing.json` is reported and the screen still works with defaults.
- **Verification:** Screenshots at a wide and a narrow window show the layout. Add a window-size option to `scripts/autoload/screenshot.gd` if one is needed to take them.

### U3. The cone of sight

- **Goal:** The cone shows what Ulun looks at.
- **Requirements:** R7–R13
- **Dependencies:** U2
- **Files:** `scripts/ui/landing_sight.gd` (new), `scripts/ui/landing_sight.gdshader` (new), `scripts/ui/title_screen.gd`, `config/landing.json`, `scripts/config/title_config.gd`, `config/title.tres`, `tests/test_landing_sight.gd` (new), `tests/test_title_screen.gd`
- **Approach:** One pass per KTD2, aimed per KTD4. Width, edge softness, blur, paleness, saturation, tint colors, turn time and glance are config values.
- **Patterns to follow:** `systems/vision/vision_post.gdshader` for the pale, blurred outside and the soft edge; `config/vision.tres` for the pale and gold colors.
- **Test scenarios:**
  - Selecting each of the four options brings the cone's direction to that option within the turn time.
  - A target adjustment in the data file moves the aim for that option only.
  - Moving from Continue to Quit turns the short way, without jumping.
  - Without `has_sword` the tint is pale; with it, gold.
  - Before any input the direction stays within the glance angle of the selected option; after input it settles.
  - Opening Settings or "Start over?" leaves the direction unchanged, and closing resumes following.
  - Resizing the window moves the apex and the aim with Ulun and the option.
- **Verification:** Screenshots show sharp color inside, pale but green outside, and soft edges, with all words readable.

### U4. The landing music

- **Goal:** The screen has its music, with the layers the save has earned.
- **Requirements:** R14, R15
- **Dependencies:** none
- **Files:** `scripts/audio/music.gd`, `scripts/ui/title_screen.gd`, `tests/test_music.gd`, `tests/test_title_screen.gd`
- **Approach:** Per KTD7. `landing`, `landing_second` and `landing_hills` already exist in `assets/audio/music/`.
- **Patterns to follow:** How `scripts/game.gd` sets up the player; `docs/solutions/developer-experience/first-sound-after-quiet-stalls-and-loop-end-clicks.md`.
- **Test scenarios:**
  - No save: only the first layer is heard.
  - `has_sword`: the first two. `has_sword` and `shrine_scale`: all three, in step and of equal length.
  - All layers loop.
  - The game scene's pieces and their second layers behave as before.
  - Screenshot and test shortcuts that skip straight into the game start no title music.
- **Verification:** In the running game the music starts with the screen, loops cleanly, and obeys the volume in Settings.

### U5. Documents

- **Goal:** The documents match what was built.
- **Requirements:** R1–R16
- **Dependencies:** U1–U4
- **Files:** `docs/m6d-title-screen.md`, `docs/spec.md`, `CLAUDE.md`
- **Approach:** Mark round 2 as built and waiting for the art and the playtest. Record the `layer` fix where the import command is described. Tick no check before Juan Pablo confirms it.
- **Test expectation:** none -- documentation only.
- **Verification:** A reader can tell what is built and what waits on the images.

---

## Verification Contract

| Gate | Command | Passes when |
|---|---|---|
| Scripts load | `tools/dev.sh check` | No Godot error lines |
| While working | `tools/dev.sh test title landing music import` | No failures |
| Whole suite, once | `tools/dev.sh test` | No failures |
| Look | `tools/dev.sh screenshot <path.png> --save=<test save>` | R6–R11 hold, wide and narrow |
| App | `tools/dev.sh export`, then `screenshot <path.png> --app` | The exported screen matches |
| Windows | `tools/dev.sh export-windows` | The .exe builds |

Use `--save=` with a test file, and do not export while a game is running.

---

## Definition of Done

- R1–R16 are met with stand-ins, and every gate passes.
- After the five images arrive and are imported, the four layers line up with no gaps or magenta edges.
- Juan Pablo has playtested, someone new has described the cone, and the round 2 checks are ticked.
- No abandoned attempts or unused settings remain in the changes.
