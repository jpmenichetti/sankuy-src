---
title: M1 Project Setup - Plan
type: feat
date: 2026-12-21
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# M1 Project Setup - Plan

## Goal Capsule

- **Objective:** Juan Pablo can double-click a Mac app that opens a test room with a placeholder farmer. Claude Code can run, check and export the game from the Terminal. Images dropped in `assets/incoming/` come out clean and game-ready.
- **Means:** A Godot 4.8 project at the repo root, driven by one Terminal command wrapper (KTD8), with an asset import tool written in GDScript and run headless by Godot (KTD3).
- **Authority:** `docs/spec.md` (v0.4) governs product behavior. This plan's Requirements win over its units. KTDs win on mechanism.
- **Execution profile:** One PR. Units land as separate commits in the order below.
- **Stop conditions:** Stop and ask Juan Pablo before installing any third-party Godot add-on or MCP server (U7). Also stop and ask before changing `docs/spec.md`. Never modify or delete a file in `assets/incoming/`.
- **Who finishes:** `ce-work` builds and verifies U1–U7. Juan Pablo opens the exported .app once and confirms the test room appears.

---

## Product Contract

### Summary

Set up the Sankuy Godot project in this repo so every later milestone has somewhere to land. The plan covers the folder layout, CLAUDE.md, a movable placeholder farmer in a test room, a working Mac export, the image import tool, the three shared style blocks with a farmer request file, and a built-in screenshot option. Real movement feel, the camera, the vision cone, levels and dialog stay in M2 and later.

### Problem Frame

The repo holds only docs: the spec, the story bible and the approved intro dialog. Juan Pablo is not a programmer. The project only works if Claude Code can build, check and ship the game on its own, and each milestone ends with an app he can open. Art comes from an outside image tool in sizes and backgrounds that vary. Ulun's approved art is already in `assets/incoming/`: front, back and side views at 1254×1254 and a walk sheet at 2172×724, all with transparent backgrounds. None of them matches the square magenta images the spec expects. Without a reliable import step, every art drop would need hand fixes.

### Requirements

**Project and workflow**
- R1. The Godot project lives at the repo root with the folder layout from spec section 7.
- R2. `CLAUDE.md` carries the rules from spec section 8, plus the project's Terminal commands.
- R3. One Terminal command each to run the game, check it, run the tests and export it. The check fails when Godot reports any script or parse error.

**Test room**
- R4. A test room shows a placeholder farmer (a colored capsule) that moves with WASD or the left stick and stops at walls. Its speed lives in `config/`.
- R5. The input actions from spec section 2 exist for both gamepad and keyboard + mouse, so M2 builds on them.

**Mac export**
- R6. Exporting produces `build/Sankuy.app`, and double-clicking it opens the test room.

**Asset import**
- R7. An image on a flat magenta background comes out trimmed, transparent and on the standard canvas for its kind: characters 1024 px tall with feet at the bottom, plus textures and UI.
- R8. An image that already has transparency is accepted without a magenta key.
- R9. A walk sheet is cut into its frames, which are aligned by the feet and the head so they don't jitter. The cells don't have to be square.
- R10. Per-asset fixes listed in the request file are applied, for example mirroring a back view. The request status is updated.
- R11. Files in `assets/incoming/` are never changed, moved or deleted.

**Asset requests**
- R12. `assets/requests/` holds the shared style blocks `_style.md`, `_style_texture.md` and `_style_ui.md`, and a `farmer.md` request for Ulun's approved art.

**Bonus**
- R13. Claude Code can save a screenshot of the running game from the Terminal.

### Success Criteria

- Double-clicking the exported .app opens the test room.
- From the Terminal, Claude Code runs, checks and exports the game with no manual steps in the Godot editor.
- A generated test image on a magenta background comes out trimmed, transparent and the right size.
- Ulun's real art comes out game-ready: front, mirrored back and side on the character canvas, and the walk sheet as 4 aligned frames with no visible jitter when they are played in sequence.
- (Bonus) A screenshot of the running test room is saved to disk from a Terminal command.

### Key Decisions

- **The farmer's look art is processed in M1 but not shown in the game.** The capsule stays the placeholder in M1, and M2 wires in the sprites. Governs R4, R10.

### Scope Boundaries

- Not in M1: real movement feel, look direction, the isometric camera follow, the vision cone, the text-grid level loader, dialog, enemies.
- Not built, considered: notarization or a Developer ID signature. The ad-hoc signature is enough to open on this Mac (KTD5). Revisit if the app has to be shared with other people.
- Not built, considered: Git LFS for art. The originals are a few MB today. Revisit if `assets/incoming/` grows past a few hundred MB.
- Not built, considered: continuous integration. All checks run locally through the command wrapper, and nobody else builds this repo.

#### Deferred to Follow-Up Work

- A Godot SpriteFrames resource and walk playback speed (8–10 fps) in `config/` move to M2, where the farmer sprite is first shown.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **The repo root is the Godot project.** Spec section 7 shows the layout under `game101/`, and this repo is that folder under its real name. `docs/` already sits where the spec expects it.
- KTD2. **Forward+ renderer, with ETC2/ASTC texture import enabled.** Forward+ runs on Metal on Apple Silicon and supports the fog, cel shading and screen-space effects later milestones need. Godot's macOS export builds a Universal 2 app, which needs ETC2/ASTC textures for arm64. Without that setting the export refuses to run.
- KTD3. **The import tool is GDScript run headless by Godot.** Godot's image API already covers load, pixel access, cropping, resizing, flipping and PNG save, so nothing extra needs installing. (session-settled: user-approved — chosen over a Python + Pillow script: avoids adding an image library to the Mac's Python 3.9.)
- KTD4. **Claude Code installs the export templates from the Terminal.** The command downloads the official 4.8-stable templates package and unpacks it into `~/Library/Application Support/Godot/export_templates/4.8.stable/`. It refuses to run if the installed Godot version is not 4.8.stable. (session-settled: user-approved — chosen over a manual install from the editor menu: keeps setup scriptable.)
- KTD5. **The app gets an ad-hoc signature and no notarization.** The export preset uses the built-in ad-hoc codesign, with notarization off. (session-settled: user-approved — chosen over an Apple Developer signature: no developer account, and the app only runs on this Mac.)
- KTD6. **Screenshots come from a built-in hook, and a community tool is optional.** A small autoload reads a `--screenshot=<path>` user argument, waits a few frames, saves the viewport and quits. This needs a windowed run, because headless Godot has no renderer. Trying a community Godot MCP server is a time-boxed extra that needs Juan Pablo's go-ahead. (session-settled: user-approved — chosen over relying on a community tool first: no third-party dependency for a core check.)
- KTD7. **Tests use a small headless runner with no add-on.** `tests/run_tests.gd` finds the `tests/test_*.gd` files, runs each `test_*` method and exits non-zero on any failure. M1's tests are mostly pure image and parsing logic, which doesn't justify a test framework add-on. Switch to GUT if later milestones need scene-level fixtures or mocks.
- KTD8. **`tools/dev.sh` is the single Terminal contract.** Its subcommands are `check`, `test`, `run`, `export`, `import`, `screenshot` and `install-templates`. Every subcommand that runs scripts first runs `--headless --import`, so a fresh clone has its global class cache. `check` scans Godot's output for `SCRIPT ERROR`, `Parse Error` and `ERROR:` lines and fails on any match, because headless Godot exits 0 even after script errors.
- KTD9. **Walk sheets are split into equal-width columns, not square cells.** The frame count comes from the request file (default 4). For the current file, 2172 / 4 = 543 px columns, 724 px tall. Each frame is trimmed by alpha. One scale is computed from the tallest frame and used for the whole sheet, so the character keeps one size across frames. Each frame is placed with its lowest opaque row on the canvas baseline. It is centered horizontally on the middle of its topmost opaque band, which is the head (band height in config). If opaque pixels touch a column's left or right edge, the figure crosses a cell boundary, and the tool stops with an error naming the sheet instead of producing a clipped frame.
- KTD10. **Background removal uses existing transparency first, then the magenta key.** An image counts as already transparent when a meaningful share of its border pixels is transparent (threshold in config). Otherwise pixels within a color distance of #FF00FF are keyed out. Pixels in a softer band are made partly transparent and have their magenta tint removed, so edges don't keep a pink fringe. The tolerances live in `config/import.tres`. AI tools rarely produce exact #FF00FF, and a hard key would leave visible halos.
- KTD11. **Godot never imports `assets/incoming/`.** A `.gdignore` file in that folder stops Godot from writing `.import` sidecars next to the originals (R11). The originals are committed to git. `build/` and `.godot/` are ignored.
- KTD12. **Tunable values are typed Godot resources in `config/`.** Each config is a `.tres` file backed by a small script class that names and documents its fields. M1 creates `config/player.tres` (move speed), `config/import.tres` (canvas sizes, key tolerances, head band, frame defaults) and `config/debug.tres` (screenshot wait). This matches the `config/vision.tres` pattern the spec sets for M2 and lets values be edited in the Godot inspector or as text.
- KTD13. **Request files gain two machine-read lines.** `Kind:` (character, texture or ui) picks the output folder and canvas. An `Import:` list holds per-file fixes such as `mirror` and `frames=4`. The import tool reads only `Kind:`, `Status:`, the `Files to save` list and `Import:`. The prompts stay free text. Import sets `Status: received` once every listed file has been processed. Claude Code sets `done` by hand when the art is wired into the game.

### High-Level Technical Design

The import pipeline for one request file:

```mermaid
flowchart TB
  A[Read assets/requests/name.md: Kind, Files, Import fixes] --> B{Each listed file in assets/incoming/?}
  B -->|missing| M[Report missing file, keep Status unchanged]
  B -->|present| C[Load a copy into memory]
  C --> D{Border already transparent?}
  D -->|yes| F[Use existing alpha]
  D -->|no| E[Key magenta with soft edge and despill]
  E --> F
  F --> G{Walk sheet with frames=N?}
  G -->|no| H[Trim to alpha bounds]
  G -->|yes| S[Split into N equal columns, error if figure touches column edge, trim each]
  H --> I[Apply fixes such as mirror]
  S --> I
  I --> J[Scale and place on canvas for Kind: feet on baseline, head centered for sheets]
  J --> K[Save to assets/characters, textures or ui]
  K --> L{All listed files processed?}
  L -->|yes| N[Set Status: received]
  L -->|no| M
```

The Terminal contract (KTD8):

| Command | What it does | Needs a window |
|---|---|---|
| `tools/dev.sh check` | Imports the project headless, loads every script, fails on any error line | no |
| `tools/dev.sh test` | Runs `tests/run_tests.gd` headless, fails on any failed test | no |
| `tools/dev.sh run` | Opens the game window on the test room | yes |
| `tools/dev.sh import [name]` | Runs the import tool for one request file or for all of them | no |
| `tools/dev.sh export` | Imports, then exports the macOS preset to `build/Sankuy.app` | no |
| `tools/dev.sh screenshot <path>` | Runs the game windowed, saves a PNG, quits | yes |
| `tools/dev.sh install-templates` | Downloads and installs the 4.8-stable export templates | no |

### Output Structure

```text
CLAUDE.md
project.godot
export_presets.cfg
.gitignore
assets/
  requests/   _style.md, _style_texture.md, _style_ui.md, farmer.md
  incoming/   .gdignore, farmer_front/back/side.png, farmer_walk_side.png (originals, never touched)
  characters/ textures/ ui/ audio/
config/       player.tres, import.tres, debug.tres
scripts/
  config/     player_config.gd, import_config.gd, debug_config.gd
  autoload/   screenshot.gd
  farmer_placeholder.gd
scenes/       test_room.tscn, farmer_placeholder.tscn
tools/
  dev.sh
  import_assets.gd
  import/     background.gd, sheet.gd, canvas.gd, request_file.gd
tests/
  run_tests.gd
  test_*.gd
  fixtures/   (generated at test time, not committed)
dialog/ levels/ systems/vision/   (empty, kept with .gitkeep)
build/        (ignored)
```

### Implementation Constraints

- Godot is at `/Applications/Godot.app/Contents/MacOS/Godot`, version 4.8.stable.official. `tools/dev.sh` takes the binary path from a `GODOT` environment variable and defaults to that path.
- Every number the tools or the game depend on lives in `config/` (spec section 8).
- After every unit, `tools/dev.sh check` and `tools/dev.sh test` pass before the commit.

---

## Implementation Units

### U1. Project skeleton and repo hygiene

- **Goal:** An empty but valid Godot project with the spec's folder layout, git ignores and CLAUDE.md.
- **Requirements:** R1, R2, R5, R11
- **Dependencies:** none
- **Files:** `project.godot`, `.gitignore`, `CLAUDE.md`, `assets/incoming/.gdignore`, `.gitkeep` files in empty folders (`assets/characters/`, `assets/textures/`, `assets/ui/`, `assets/audio/`, `dialog/`, `levels/`, `systems/vision/`, `config/`), plus the existing untracked `docs/` and `sankuy-src.code-workspace`
- **Approach:**
  1. Create `project.godot` with the name "Sankuy: The Eye of the Serpent", the Forward+ renderer, ETC2/ASTC import on (KTD2) and a 1280×720 window.
  2. Define the input actions from spec section 2. These are `move_left`, `move_right`, `move_up` and `move_down` (WASD and left stick), `look_*` (right stick), `attack` (right trigger, gamepad X, left click), `interact` (A, E) and `pause` (Start, Esc). Mouse look is a cursor position, so it gets no action.
  3. Add `.gitignore` for `.godot/`, `build/`, `.DS_Store`, `.mcp/` and `tests/fixtures/`. Add `.gdignore` in `assets/incoming/` (KTD11).
  4. Write `CLAUDE.md` with spec section 8 copied as is, then a short "Project commands" section pointing to `tools/dev.sh` and the Godot path. The commands section is finished in U2.
- **Test expectation:** none, this is scaffolding. A headless import completing with no errors is the proof.
- **Verification:** A headless `--import` finishes with no error lines. No `.import` file appears in `assets/incoming/`.

### U2. Terminal command wrapper and test runner

- **Goal:** One script that runs, checks, tests and imports. A test runner that fails loudly.
- **Requirements:** R3
- **Dependencies:** U1
- **Files:** `tools/dev.sh`, `tests/run_tests.gd`, `tests/test_runner_selfcheck.gd`, `CLAUDE.md` (commands section)
- **Approach:**
  - Write `dev.sh` with the subcommands in the KTD8 table. In U2, `export` and `install-templates` print "not set up yet". U4 fills them in, and `screenshot` is filled in by U7.
  - `check` imports the project and then loads every `.gd` file under `scripts/`, `tools/` and `systems/` headless, so parse errors surface even in scripts no scene uses. It treats any `SCRIPT ERROR`, `Parse Error` or `ERROR:` line as a failure and prints the offending lines.
  - `run_tests.gd` extends SceneTree. It finds the `tests/test_*.gd` files, calls each `test_*` method, gathers assertion failures, prints a pass/fail summary and quits with code 1 on any failure (KTD7).
- **Patterns to follow:** Godot's `--headless --script` entry point for SceneTree scripts.
- **Test scenarios:**
  - The runner self-check passes when every assertion holds, and the summary shows the passed count.
  - A test file with one failing assertion, created in `tests/fixtures/` at test time, makes the runner exit with code 1 and name the failing test.
  - `check` on a clean project exits 0.
  - `check` exits non-zero and prints the error line when a temporary `.gd` file with a syntax error sits under `scripts/`. The test removes the file afterwards.
- **Verification:** `tools/dev.sh check` and `tools/dev.sh test` both exit 0 on the clean project and non-zero on the broken fixtures.

### U3. Test room and placeholder farmer

- **Goal:** A room you can walk around in with a capsule farmer, using keyboard or gamepad.
- **Requirements:** R4, R5
- **Dependencies:** U1, U2
- **Files:** `scenes/test_room.tscn`, `scenes/farmer_placeholder.tscn`, `scripts/farmer_placeholder.gd`, `scripts/config/player_config.gd`, `config/player.tres`, `tests/test_farmer_placeholder.gd`
- **Approach:**
  - The test room has a ground plane, four boundary walls, a few box obstacles, a directional light and a fixed orthographic camera at an isometric angle. The camera doesn't follow the farmer; that is M2.
  - The farmer is a CharacterBody3D with a green capsule mesh and a collision capsule. It reads the move actions, maps them to the ground plane relative to the camera, and moves at `move_speed` from `config/player.tres` (KTD12).
  - Set `test_room.tscn` as the main scene. Show a small label in a corner ("Sankuy M1 test room") so the app clearly opened the right scene.
- **Test scenarios:**
  - With a speed of 4 in the loaded config, one simulated second of `move_right` moves the farmer about 4 units along the camera's right axis on open floor.
  - With no move input, the farmer's position doesn't change over a second of physics frames.
  - Diagonal input (right + up) doesn't move the farmer faster than straight input.
  - Moving toward a wall for two seconds leaves the farmer short of the wall's surface.
  - Changing `move_speed` in a config resource loaded for the test changes the distance covered, with no code change.
- **Verification:** `tools/dev.sh run` opens the room, and WASD and a connected gamepad's left stick both move the capsule.

### U4. Mac export

- **Goal:** `tools/dev.sh export` produces an app that opens the test room on double-click.
- **Requirements:** R3, R6
- **Dependencies:** U3
- **Files:** `export_presets.cfg`, `tools/dev.sh` (`export`, `install-templates`)
- **Approach:**
  - `install-templates` reads `Godot --version`. It refuses to run if the version is not `4.8.stable`. It downloads the official `Godot_v4.8-stable_export_templates.tpz` into a temp folder, unpacks it into `~/Library/Application Support/Godot/export_templates/4.8.stable/` and checks that `macos.zip` is present (KTD4).
  - The export preset is named "macOS". Its bundle identifier is `com.sankuy.game`, the app name is "Sankuy", the output is `build/Sankuy.app`, codesign is built-in ad-hoc and notarization is off (KTD5).
  - `export` imports the project, runs `--headless --export-release "macOS" build/Sankuy.app`, fails if the bundle is missing, and then verifies the signature with `codesign --verify`.
- **Execution note:** This is mostly packaging. Smoke checks are the proof, not unit tests.
- **Test expectation:** none, this is packaging config. The verification below is the proof.
- **Verification:**
  - `build/Sankuy.app` exists and passes `codesign --verify`.
  - Opening it from the Terminal shows the test room window.
  - Juan Pablo double-clicks it in Finder and sees the test room. He approves it in Privacy & Security if macOS asks, though a locally built app usually isn't quarantined.

### U5. Asset import tool

- **Goal:** Images in `assets/incoming/` become clean, game-ready copies, driven by their request file.
- **Requirements:** R7, R8, R9, R10, R11
- **Dependencies:** U2
- **Files:** `tools/import_assets.gd`, `tools/import/background.gd`, `tools/import/sheet.gd`, `tools/import/canvas.gd`, `tools/import/request_file.gd`, `scripts/config/import_config.gd`, `config/import.tres`, `tools/dev.sh` (`import`), `tests/test_import_background.gd`, `tests/test_import_sheet.gd`, `tests/test_import_request_file.gd`, `tests/test_import_end_to_end.gd`
- **Approach:**
  - The pipeline follows the High-Level Technical Design diagram. Background handling follows KTD10, sheet handling KTD9 and the request-file format KTD13.
  - Canvas sizes come from `config/import.tres`. Characters are 1024×1024 with feet on the bottom edge. Single character views are scaled so the figure fills the canvas height minus a top margin. Textures and UI icons are square, at sizes set in config.
  - Output names follow spec section 4: `assets/characters/<name>_<view>.png`, the sheet frames as `<name>_walk_side_0.png` to `_3.png`, `assets/textures/<name>.png` and `assets/ui/<name>.png`.
  - The tool only reads from `assets/incoming/` and writes outputs and the request file (R11). Re-running it overwrites earlier outputs, which makes it safe to repeat after a config change.
  - It ends with a short report: files processed, files missing, files that failed and why. It exits non-zero if any file failed.
- **Execution note:** Build the pure image functions test-first against generated fixtures. Then run the real `farmer_walk_side.png` as the final integration check.
- **Test scenarios:**
  - A generated 600×600 image, a solid shape on #FF00FF with antialiased edges, comes out with fully transparent corners and no pixel with a strong magenta tint along the edge. It is trimmed and placed on the character canvas.
  - The same shape on a slightly off magenta (#F804F6) is keyed out just as cleanly.
  - An image that is already transparent keeps its alpha as it is, and a magenta-colored detail inside the figure is not removed.
  - A character image comes out 1024×1024 with its lowest opaque row on the bottom edge.
  - A generated 4-frame sheet in a 3:1 image, with each figure at a different height and horizontal offset in its column, comes out as 4 frames on the same canvas. All feet are on the same row, and the head centers line up within 1 px.
  - In that sheet, the tallest frame sets the scale, so a frame drawn 5% shorter stays about 5% shorter after import.
  - A sheet whose figure crosses a column boundary stops with an error naming the file, and no frames are written.
  - `frames=3` in the request file splits a sheet into 3 frames.
  - `mirror` on `farmer_back.png` produces an output that is the horizontal flip of the unmirrored output.
  - A request listing 4 files with only 1 present processes that one, reports the 3 missing names and leaves `Status: requested` unchanged.
  - A request with every listed file present ends with `Status: received`, and the prompt text in the file is unchanged byte for byte.
  - After any run, the files in a fixture incoming folder have the same checksums as before.
- **Verification:** `tools/dev.sh test` passes on the generated fixtures. The real-art check comes in U6, once `farmer.md` exists.

### U6. Shared style blocks and the farmer request

- **Goal:** The prompt templates every future asset request starts from, and a request file for Ulun's approved art.
- **Requirements:** R12, R10
- **Dependencies:** U5
- **Files:** `assets/requests/_style.md`, `assets/requests/_style_texture.md`, `assets/requests/_style_ui.md`, `assets/requests/farmer.md`, `tests/test_import_request_file.gd` (adds a case that parses the real `farmer.md`), `tests/test_import_end_to_end.gd` (adds the real-art case)
- **Approach:**
  - `_style.md` holds the approved character block from spec section 4, word for word.
  - `_style_texture.md` and `_style_ui.md` are new drafts in the same voice. The texture block asks for square, seamless, flat top-down textures with no baked lighting or perspective. The UI block asks for simple centered icons on a plain magenta background, readable at small size. Neither names an existing game.
  - `farmer.md` follows the spec's example request and adds `Kind: character` and an `Import:` list (KTD13). That list gives `farmer_back.png: mirror` (spec's approved-art notes) and `farmer_walk_side.png: frames=4`. The subject and expression lines come from the story bible's Ulun entry. `Used in: M2 (player character)`. Its status is `Status: received`, because all four files were delivered on 2026-12-21. Claude Code sets `done` in M2, once the sprites are wired in (KTD13).
- **Test scenarios:**
  - Parsing the real `farmer.md` gives kind `character`, four file names, a `mirror` fix on the back view and `frames=4` on the walk sheet.
  - End to end on Ulun's real art, the tool writes `farmer_front.png`, `farmer_back.png` (mirrored) and `farmer_side.png` to `assets/characters/`, along with 4 walk frames. It reports nothing missing, the status stays `received`, and all four originals keep the checksums recorded under Sources.
- **Verification:**
  - `tools/dev.sh import farmer` writes the three views and `farmer_walk_side_0.png` to `_3.png`. On the processed back view, the sickle hangs on Ulun's left hip, the same side as on the front view. Viewed in sequence (for example in a quick contact sheet saved to the scratchpad), the frames show no jitter.
  - The two new style blocks are listed in the milestone summary for Juan Pablo to review before the first texture or UI request uses them.

### U7. Screenshot hook (bonus)

- **Goal:** Claude Code can see the running game.
- **Requirements:** R13
- **Dependencies:** U3
- **Files:** `scripts/autoload/screenshot.gd`, `scripts/config/debug_config.gd`, `config/debug.tres`, `project.godot` (autoload entry), `tools/dev.sh` (`screenshot`), `tests/test_screenshot_args.gd`
- **Approach:**
  - The autoload does nothing unless a `--screenshot=<path>` user argument is present (KTD6). When it is, it waits a configured number of frames, saves the root viewport's image as a PNG to that path and quits. The wait count lives in `config/debug.tres` (KTD12).
  - `dev.sh screenshot <path>` runs the game windowed with that argument and fails if no PNG appears.
  - Afterwards, if Juan Pablo agrees, try one community Godot MCP server (Godot MCP Runtime is the best-documented candidate), with a one-hour limit. Keep it only if it works with Godot 4.8 and adds something the hook can't, such as input injection. Record the result in `docs/solutions/` either way.
- **Test scenarios:**
  - With no user arguments, the autoload stays idle and doesn't quit the game.
  - With `--screenshot=/tmp/x.png` in the user arguments, it parses the target path.
  - A malformed argument (`--screenshot=` with no path) is reported as an error and the game keeps running.
- **Verification:** `tools/dev.sh screenshot` saves a PNG of the test room. Claude Code opens it and sees the capsule and walls.

---

## Verification Contract

| Gate | Command | Passes when |
|---|---|---|
| Script health | `tools/dev.sh check` | exit 0, no error lines in Godot output |
| Automated tests | `tools/dev.sh test` | exit 0, every `test_*` passes |
| Import on real art | `tools/dev.sh import farmer` | 3 views and 4 walk frames written, back view mirrored, original checksums unchanged |
| Mac build | `tools/dev.sh export` | `build/Sankuy.app` exists and passes `codesign --verify` |
| Visual check (bonus) | `tools/dev.sh screenshot <scratch path>` | PNG shows the test room |
| Human check | Juan Pablo double-clicks `build/Sankuy.app` | the test room opens |

`check` and `test` run after every unit. `export` runs after U4 and again at the end of the milestone.

---

## Definition of Done

- Every Requirement R1–R12 is met, and R13 too unless the bonus is explicitly dropped.
- Every gate in the Verification Contract passes on a clean clone after `tools/dev.sh install-templates`.
- `assets/incoming/` holds the same original images with the same checksums as at the start of the work, plus the `.gdignore` added in U1.
- `CLAUDE.md` lists the final `tools/dev.sh` commands.
- No leftover experimental code, temporary fixtures or abandoned approaches remain in the diff.
- The milestone summary for Juan Pablo, written in plain language, lists what to test: open the app, walk with keyboard and gamepad, and look at the processed farmer views and the 4 walk frames. It also lists the two new style blocks for him to review, and notes that the request-file format gained `Kind:` and `Import:` lines for his master copy of the spec.

---

## Risks and Dependencies

| Risk | Mitigation |
|---|---|
| Headless Godot exits 0 after script errors, so a broken script looks fine | `check` scans the output for error lines (KTD8), and U2 tests prove it catches a planted error |
| Export fails because ETC2/ASTC import is off for the Universal 2 build | Set in `project.godot` in U1 (KTD2) |
| Template version doesn't match the editor (4.8.stable) | `install-templates` checks the version before downloading (KTD4) |
| The template download is about 1 GB and could fail partway | Download to a temp folder, check `macos.zip` exists before declaring success, and re-run safely |
| AI magenta isn't pure, leaving pink fringes | Tolerance band and despill, tuned in `config/import.tres` (KTD10), with an off-magenta test case |
| A walk frame crosses its column boundary and gets clipped | Edge-touch detection stops with a clear error (KTD9) |
| macOS Gatekeeper blocks the app | Ad-hoc signature, and spec step 3 already covers the one-time approval |

---

## Sources and Research

- Godot 4.8 macOS export docs, which cover built-in ad-hoc signing, the notarization switch and the Universal 2 bundle: https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_macos.html
- Godot MCP Runtime, a community MCP server with a `take_screenshot` tool, the candidate for the U7 trial: https://raw.githubusercontent.com/Erodenn/godot-mcp-runtime/main/README.md
- Local environment checked on 2026-12-21: Godot 4.8.stable at `/Applications/Godot.app`, an empty export templates folder, Python 3.9 without Pillow, macOS 26.6 on arm64.
- `assets/incoming/farmer_walk_side.png`: 2172×724, RGBA with a transparent background, 4 figures, so 543 px columns (KTD9, KTD10).
- `farmer_front.png`, `farmer_back.png` and `farmer_side.png`: 1254×1254, RGBA, transparent background.
- Baseline SHA-1 checksums of the originals (2026-12-21) are listed below. The Definition of Done check compares against them.
  - `farmer_back.png`: `b1aae6edf1b1460c50d5cfda3d616f2434c236d9`
  - `farmer_front.png`: `edfca97993ef64e3c7b27fb7d0ba1f1cd361f00d`
  - `farmer_side.png`: `c4caa9d7d16d884869a8a5d6b3c4c765dae58406`
  - `farmer_walk_side.png`: `1e2bf2596a9dfaedbddad72dc056dd8b69af4709`
