---
title: M4c First Scenes Rework - Plan
type: feat
date: 2026-12-25
artifact_contract: ce-unified-plan/v1
product_contract_source: legacy-requirements
origin: docs/m4c-first-scenes.md
execution: code
---

# M4c First Scenes Rework - Plan

## Goal Capsule

- **Objective:** A new player can walk from the first line of the game to the village well and back to the sword's secret way out without asking where to go. The farm, 🏡 Sankan and ☀️ Nilpaumpa look like lived-in and ancient places instead of grey boxes, all text is easy to read on any screen, and the game still runs smoothly.
- **Means:** Three rounds, each its own PR, each ending in an exported .app and a playtest by Juan Pablo (KTD1). New 3D pieces are built in code from simple shapes, with placeholders until the art arrives (KTD5). Story guidance, hidden areas, village crowds and objectives are data files read at run time (KTD2, KTD3, KTD7).
- **Authority:** `docs/m4c-first-scenes.md` is the reference and wins over older docs on the first scenes. Its section 2 dialog is approved word for word. This plan's Requirements win over its units; KTDs win on mechanism.
- **Execution profile:** Three PRs, one per round (see Implementation Units). `ce-work` builds one round, exports the .app, lists what to test and stops. The next round starts only after Juan Pablo approves.
- **Stop conditions:**
  - Never write dialog that is not in section 2 of the reference. If a scene reorder (R9) cannot work with the approved lines only, stop and ask.
  - Never change or delete a file in `assets/incoming/`; the 23 new images arrive there. Process copies only.
  - Never add roots or words to the Ulmanuyla dictionary.
  - Do not start round 2 or 3 before Juan Pablo has playtested and approved the previous one.
  - If a screenshot of the new stairs (U10) does not read as stairs from the fixed camera, stop and fix the design before building the rest of round 2.
- **Who finishes:** `ce-work` builds, verifies, exports. Juan Pablo generates the images, playtests each round with gamepad and with keyboard and mouse.

---

## Product Contract

### Summary

M4c turns Juan Pablo's 13 playtest notes from M4 into three rounds. Round 1 fixes the story flow and text: an objective line with a red marker, a village that must be visited before the tremor, a secret corridor hidden until it opens, a real sun carving, one tremor per sword choice, no statues in the corridor and the Macondo font at a larger, screen-scaled size. Round 2 makes ☀️ Nilpaumpa and the old stones look ancient and fixes the lighting blotches. Round 3 builds the village, the trees and the crops.

### Problem Frame

M4's first scenes worked as a story but not as a place. Players could not tell where to go, could skip the village and still trigger the tremor, and the dialog text was too small on a full-screen Mac display because sizes were fixed pixels. The ruins, rocks, stairs, houses, trees and crops were repeated cubes and flat pictures, so the world did not support the mood of a valley losing its sight.

### Requirements

R-IDs 1–13 match the reference's item numbers.

**Round 1 — story flow and text**
- R1. A permanent line of text names the next goal, and a permanent animated red marker shows where. Both sit away from the hearts and hide during dialog and in the menu. The marker is never dimmed by the cone, points from the screen edge when the target is out of view, and marks the exit that leads there when the target is on another map. Steps are in a data file driven by story flags, with the table in reference item 1.
- R2. The tremor in the field needs all three talks: 🌸 Ñay first, then 🌧️ Yalan and 🪣 Kalnal in either order.
- R7. Until the sun carving is lit, solid stone covers the secret corridor and its exit, and the secret wall looks like its neighbors. On opening, the camera moves to the wall for about 2 seconds and returns, the wall shakes, drops dust and slides down. The corridor then appears in three sections as Ulun reaches them (passage, narrow part, climb to the well), and seen sections stay visible but dimmed. Any map can declare such a hidden area in its companion file.
- R8. A round stone medallion with the sword's wavy rays and eye replaces the plain disc. Unlit it is grey with the eye closed. With the gold cone on it for the existing 0.5 s, the rays fill with gold from the center, then the eye opens and glows. The pale cone does nothing. It is the only sun in the ruins.
- R9. "Take it" gives sword, 👁️ Kalunuyki wakes, tremor and collapse. "Leave it" gives tremor and collapse, then the sword, then 👁️ Kalunuyki wakes, with no second tremor.
- R10. The secret corridor has no statues and is narrower and rougher than the hall. `ruins_statues_after` plays in the main hall once the carving is open, just before Ulun enters the secret door, and he turns back to look at the statues before going in.
- R11. All game text uses Macondo (OFL license file included), about 50% larger than in M4, and text and interface scale with the screen. This covers dialog, names, choices, prompts, hints, the objective, map names and the pause menu, map and library. Names and highlights use color and size, and the letters are thickened slightly. Emoji fall back to the system font. Bubbles stay on screen at about three lines. Font and size are in `config/`.

**Round 2 — ☀️ Nilpaumpa and the old stones**
- R3. The ruins look ancient: worn uneven walls with cracks, missing corners and rubble; cracked slab, dirt and moss floor; fallen columns; faded serpent carvings (no suns); a worn altar with steps; roots from above; grey dry vines in the hall that turn green along the corridor toward the well.
- R6. The hidden stairs are a real hole of about 3 × 2 tiles with broken stone edges, torn soil, hanging roots and worn steps down to a doorway with faint light. Opening plays: shake, cracks spreading, soil and slabs falling with dust, then the steps appear. Ulun walks a few steps down as the screen fades. The ground inside the ring of stones is grey and dry and fades into the field.
- R12. The collapsed stairs are a caved-in hole in the field with jagged edges, broken slabs, earth, snapped roots, one or two tipped or cracked old stones, a little dust and no light. Ulun cannot cross it but sees over it. In the ruins the ceiling cracks and slabs of different sizes fall one after another until they block the stairs. With the sword, walking up to the hole in the field plays `field_collapsed` once.
- R5a. Rocks are varied, worn shapes. The ring of old stones looks ancient and placed on purpose.
- R14. Anything solid that Ulun can see is evenly lit, with no dark blotches from the cone's edge on rocks and walls.

**Round 3 — 🏡 Sankan and the farm**
- R4. A living village: three house variations with stone base, plaster walls, beams, door, windows and a sloped thatched roof (Ulun's farmhouse matches, doors stay closed); a proper well; dirt trails joining the farm exit, the houses, the well and 🌧️ Yalan; firewood, baskets, small gardens and fences; eight unnamed villagers (five adults, three children) from two designs recolored in code, about five walking trails and three staying near a spot, pausing and stopping for Ulun, with no two of the same design starting side by side. Roofs fade when Ulun is behind them.
- R5b. Four tree kinds (broad, tall, young, dry), each varied in height, width, rotation, lean and green, moved off-center to the same spot every time, with collision and sight blocking following the trunk. Map edges are two or three trees deep with curves, clumps and clearings, plus bushes, tall grass and stumps, and an invisible barrier keeps Ulun inside. Crowns fade when Ulun is behind them. Leaves sway slightly.
- R13. Crops stand up from raised, uneven rows of soil as knee-high upright cutouts, two or three per tile with small differences and gaps. Beans are on Ñay's side and squash on Ulun's. Rows shift from green through yellowish to ash grey toward the old stones, and withered plants droop. Healthy plants sway and rustle as Ulun walks through; grey ones crumble into an ash puff. The grey reads as ash under both the pale and the gold cone.

**General**
- R15. The dialog changes in reference section 2 are made in `dialog/` and `docs/dialog-intro.md` together, with the scene notes there and in the story bible (Act 1, step 2) updated.
- R16. The game still runs smoothly after each round.
- R17. New tunable numbers live in `config/`, map details in `levels/`, text in data files, and 3D pieces come from simple shapes in code. Missing art uses placeholders and never blocks.

### Acceptance Examples

- AE1. Covers R1, R2. Given a fresh game, when Ulun has talked to 🌸 Ñay and 🌧️ Yalan but not 🪣 Kalnal and walks into the old stones, then `field_too_early` plays and no tremor starts. After Kalnal's talk, `village_both_done` plays and the same walk starts the tremor.
- AE2. Covers R9. Given "Leave it", the order is tremor, collapse, `ruins_collapse` first line, sword, 👁️ Kalunuyki wakes, and exactly one tremor plays. Given "Take it", the order is sword, 👁️ Kalunuyki wakes, tremor, collapse.
- AE3. Covers R7. Given the carving unlit, a screenshot of the ruins from any camera position shows no corridor and no door. Given it lit, the camera visits the wall for about 2 seconds and the corridor sections show as Ulun reaches them.

### Success Criteria

- Juan Pablo's round-by-round "Done when" lists in the reference (section 3) all pass in his playtest.
- The first-minute path (Ñay, Yalan, Kalnal, field) needs no outside hint.

### Scope Boundaries

- Not built: interiors for houses, M5's river, grey wood and chambers, saving (M6), settings.
- Considered and not built: a per-pixel fix for dimming in every shader (R14 fixes solids only; floors keep the cone's soft edge). Evidence that would change the call: blotches on props in round 2 or 3 screenshots.
- Considered and not built: a dialog editor or generic condition language. Dialog lines get only an optional `when`/`unless`, which is all section 2 needs.

#### Deferred to Follow-Up Work

- M5 steps in the objective file, M5's use of hidden areas for the niche, chest and sealed chamber, and the grey wood built from the dry tree.

### Open Questions

#### Deferred to Implementation

- Whether Macondo covers every glyph the Ulmanuyla names and text use (ñ, ü). If not, stop and ask which fallback to use.
- How the reordered "Leave it" path chains the approved lines without new text (R9). Split `ruins_collapse` into an event-and-line part and Kalunuyki's reply part; if that cannot be done with approved lines only, ask.
- Which fix for R14 works (KTD4), and whether the gold tint on ash grey (R13) needs a shader change or an emissive material (KTD9). Both are decided from screenshots.
- Exact sizes, hole outline, house footprints, trail layout and tree edge layout: drawn by eye in `levels/` and adjusted from screenshots.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **Three PRs, one per round.** The project requires Juan Pablo's playtest and approval before the next milestone step (`CLAUDE.md`), each round changes different files (UI and story, ruins and field, village and trees) and one PR would be too large for one careful review. Governs the PR grouping. Rejected: one PR for M4c.
- KTD2. **Objectives are a data file read with the dialog files.** `dialog/objectives.json` holds steps with `when`/`unless` flags, text with `{Name}` tags and marker targets. The current step is the last one in file order whose flags pass, so M5 appends steps. A pure router (no nodes, like `scripts/story/story_flags.gd`) finds, for a target on another map, the exit on the current map that leads toward it, by walking the maps' `exits` and honoring their `when`/`unless`. Governs R1. Rejected: hard-coded steps in `game.gd`.
- KTD3. **Hidden areas are a companion-file section.** `hidden_areas` in `levels/<map>.json` names cells, a reveal flag (the carving's `carving:<map>:<c>,<r>` flag already exists in `scripts/game.gd`) and ordered sections, each with a trigger rectangle. The builder draws stone cover blocks over the hidden cells and puts each section's floor, walls and props under its own node. Cover is on and sections are off until the flag is set; after the flag a section turns on when Ulun first enters its rectangle. Vision already dims what is out of the cone, which gives "seen but dimmed" for free. `scripts/level/map_companion.gd` validates the section like its other fields. Governs R7, R10. Rejected: a separate map for the corridor (breaks the walk to the well and the camera cue).
- KTD4. **Fix the lighting at the source, in the dimming shader, first in round 2.** The blotches come from `systems/vision/vision_post.gdshader` deciding "visible" from each pixel's ground position, so the vertical face of a block straddles the cone's edge. Direction: for pixels above floor height, decide visibility once per tile from the tile's center and the camera-facing offset, so a whole face is lit or dimmed together. Fallbacks if that looks wrong: derive the surface normal from depth and snap to the face's tile, or tag solids with a per-object visibility value. R14 holds whichever is used. Governs R14.
- KTD5. **Props are small classes in `scripts/props/`, seeded by cell.** Like `scripts/props/altar.gd` and `scripts/level/level_builder.gd`, each prop builds from boxes, cylinders and spheres, takes sizes and colors from `config/level.tres`, and varies by a random generator seeded from its cell so a rebuilt map looks the same (the pattern in `_add_plants`). A prop uses the art texture when it exists and a flat color when it does not (R17). Governs R3, R4, R5a, R5b, R6, R12.
- KTD6. **Fading roofs and crowns use one `fadeable` group.** Each frame the game tests the line from the camera to Ulun against the group's bounds and eases `GeometryInstance3D.transparency` on the ones in the way. One mechanism serves roofs and tree crowns, and it never touches collision or sight. Governs R4, R5b.
- KTD7. **The village crowd and buildings are companion data.** `buildings` (rectangle, variant) turns an existing `#` block into a house, new tile characters cover trails, bushes, tall grass and stumps (documented in `levels/README.md`), and `crowd` lists villagers (design, mode `walk` or `stay`, route or spot). Walkers use `scripts/level/grid_path.gd` and move cell to cell, so two views suffice. A pure placement rule keeps equal designs apart at the start. Governs R4.
- KTD8. **Villagers are recolored by a shader that swaps the two flat key colors.** The importer must keep the green `#4E9A4A` and blue `#3D6FB6` flat. A small canvas-item or sprite shader replaces colors near those two with the villager's palette, with the tolerance in `config/npc.tres`. Governs R4.
- KTD9. **Crops are upright cutouts in a MultiMesh, with soil rows as real geometry.** Plants are crossed or billboarded quads from `crop_*` images, one batch per kind and state, tinted per instance. Sway and the push as Ulun walks through run in the vertex shader from Ulun's position. A touched grey plant hides its instance and fires one shared ash puff. For R13's "grey must read as ash under the gold cone", try an emissive or desaturation-protected material first; the dimming shader's gold tint is the cause (`tint_strength` in `config/vision.tres`). Governs R13.
- KTD10. **Scaling uses Godot's canvas-item stretch with Macondo as the project default font.** `project.godot` gets `canvas_items` stretch with `expand` aspect at the 1280×720 base; a default theme gives every Control the font; emoji come from a system-font fallback; sizes in `config/` are scaled up about 1.5× and read as base-resolution pixels. The existing `reference_width` in `config/menu.tres` must be checked so scaling is not applied twice. Governs R11. Rejected: per-node scaling code.
- KTD11. **Dialog gets two small additions: an optional line condition and an unnamed speaker.** A line may carry `when`/`unless` flags, and a reserved speaker `VILLAGER` shows no name or icon. Both are validated by `scripts/dialog/dialog_parser.gd` with file-and-line errors, and `tests/test_dialog_matches_approved.gd` learns both. Governs R15, R4.

### High-Level Technical Design

```mermaid
flowchart LR
  Flags[Story flags] --> Obj[dialog/objectives.json]
  Obj --> Router[Objective router: step, target, map graph]
  Comp[levels/*.json exits] --> Router
  Router --> Text[Objective text, HUD corner]
  Router --> Marker[3D marker or screen-edge arrow]
  Flags --> Hidden[hidden_areas: cover and sections]
  Carving[Sun carving lit] -->|carving flag| Hidden
  Hidden --> Cue[Camera cue, wall opens, sections appear on entry]
```

The tremor gate and the ruins scene order stay plain data: a trigger's `when` flags (`levels/farm.json`) and the dialog `goto` chains.

### Implementation Constraints

- Follow `CLAUDE.md`: `tools/dev.sh check` after every unit, `tools/dev.sh test` judged by its exit status (`docs/solutions/workflow-issues/test-run-verdict-is-the-exit-status.md`), a `.uid` file committed with each script, names as `{Name}` tags, never edit `assets/incoming/`.
- Menus keep their gamepad stand-ins (`docs/solutions/developer-experience/godot-menus-need-gamepad-stand-ins-and-hardware-playtest.md`). Any new menu-like screen reuses `PauseMenu.STAND_INS` and `menu_back`.
- Scene tests that wait for a freed node hold a `WeakRef`.
- Each round ends with `tools/dev.sh export`, a test list and a plain-language summary for Juan Pablo.

### Asset Requests

The 23 prompts in reference section 4 become request files in `assets/requests/`, each starting from the shared style block (`_style.md`, `_style_texture.md`, `_style_ui.md`). Written with this plan as 12 files, grouped by subject (`objective_marker`, `sun_carving`, `ruin_floor`, `vines`, `roots`, `serpent_carving`, `plaster`, `thatch`, `villager_adult`, `villager_child`, `crop_beans`, `crop_squash`), all with status `requested`. The images are Juan Pablo's to generate.

| Round | Images (reference number) |
|---|---|
| 1 | `objective_marker` (1), `sun_carving_closed` (2), `sun_carving_open` (3) |
| 2 | `ruin_floor` (4), `vines` (5), `roots` (6), `serpent_carving` (7) |
| 3 | `plaster` (8), `thatch` (9), `villager_adult_*` (10–14), `villager_child_*` (15–19), `crop_beans_green`, `crop_beans_grey`, `crop_squash_green`, `crop_squash_grey` (20–23) |

---

## Implementation Units

Unit Index

| Unit | Title | Key files | Depends on |
|---|---|---|---|
| U1 | Dialog text and the two dialog additions | `dialog/`, `docs/dialog-intro.md`, `scripts/dialog/dialog_parser.gd` | none |
| U2 | Tremor gate and one tremor per choice | `levels/farm.json`, `dialog/ruins.txt` | U1 |
| U3 | Font and screen scaling | `project.godot`, `config/*.tres`, `scripts/ui/` | none |
| U4 | Objective text and marker | `dialog/objectives.json`, `scripts/story/objective_router.gd` | U1, U3 |
| U5 | Sun carving medallion | `scripts/props/sun_carving.gd` | none |
| U6 | Hidden areas and the secret corridor | `scripts/level/map_companion.gd`, `levels/ruins.json` | U5 |
| U7 | Lighting fix | `systems/vision/vision_post.gdshader` | none |
| U8 | Ancient ruins | `scripts/level/level_builder.gd`, `scripts/props/` | U6, U7 |
| U9 | Rocks and the ring of old stones | `scripts/props/rock.gd`, `levels/farm.txt` | U7 |
| U10 | Real hidden stairs | `scripts/props/stairs_hole.gd`, `scripts/game.gd` | U9 |
| U11 | Collapsed stairs, both sides | `scripts/props/`, `levels/farm.json` | U8, U10 |
| U12 | Test house and roof fading | `scripts/props/house.gd`, `scripts/game.gd` | U7 |
| U13 | The village: houses, well, trails, props | `levels/village.txt`, `levels/village.json` | U12 |
| U14 | Villagers | `scripts/npc/`, `levels/village.json` | U13 |
| U15 | Trees and map edges | `scripts/props/tree.gd`, `levels/*.txt` | U12 |
| U16 | Crops | `scripts/props/crops.gd`, `levels/farm.txt` | U7 |

### PR 1 — Round 1: story flow and text

Reason it ships first: the reference orders the rounds and requires a playtest after each (KTD1).

#### U1. Dialog text and the two dialog additions

- **Goal:** Every dialog change in reference section 2 exists in `dialog/` and `docs/dialog-intro.md` together, and the dialog format can express the conditional Yalan line and unnamed villager speech.
- **Requirements:** R15, R4, R9
- **Dependencies:** none. This is the first step of M4c (reference).
- **Files:** `docs/dialog-intro.md`, `dialog/farm.txt`, `dialog/village.txt`, `dialog/ruins.txt`, `dialog/terms.json`, `docs/story-bible.md`, `scripts/dialog/dialog_parser.gd`, `scripts/dialog/dialog_runner.gd`, `scripts/ui/dialog_box.gd`, `tests/test_dialog_matches_approved.gd`, `tests/test_dialog_parser.gd`, `tests/test_dialog_runner.gd`, `tests/test_dialog_box.gd`
- **Approach:**
  - Move the section 2 lines into `docs/dialog-intro.md` first, then `dialog/`, so the fidelity test compares equal text. Update scene notes there and in the story bible's Act 1, step 2 (all four steps on Ulun's leaving the field, the village before the tremor, one tremor per choice, no statues in the corridor).
  - Add the new scenes `field_too_early`, `village_both_done`, `field_collapsed` and eight villager scenes (`villager_adult_1`…`villager_child_3`).
  - Add a line condition (KTD11) so the Yalan legend's last line shows only when `seen:village_kalnal_before` is unset. Add the reserved speaker `VILLAGER`; the box shows no name or icon for it.
  - Teach `tests/test_dialog_matches_approved.gd` the new `REQUIRED` scenes and the unnamed speaker.
- **Patterns to follow:** existing scene layout in `dialog/ruins.txt`, tag conversion in `tests/test_dialog_matches_approved.gd`.
- **Test scenarios:**
  - Covers R15. Every new and changed line equals its approved text once tags are written out.
  - A line with `when`/`unless` plays only when its flags pass; a line without them is unchanged.
  - A condition with an unknown format reports a message naming file and line, and the scene still loads.
  - A `VILLAGER` line shows no speaker name and no icon, and a named line still shows both.
  - The Yalan legend ends with the Kalnal line when `seen:village_kalnal_before` is unset, and without it once set.
- **Verification:** `tools/dev.sh test` exits 0 and the matches-approved test names each new scene.

#### U2. Tremor gate and one tremor per choice

- **Goal:** The field tremor needs all three talks, the early walk plays `field_too_early`, and both sword choices have exactly one tremor.
- **Requirements:** R2, R9, AE1, AE2
- **Dependencies:** U1
- **Files:** `levels/farm.json`, `levels/village.json`, `dialog/ruins.txt`, `dialog/village.txt`, `scripts/game.gd`, `tests/test_game_scene.gd`, `tests/test_map_companion.gd`
- **Approach:**
  - Split the `field_tremor` trigger into two triggers over the same cells: one with `when` all three `seen:` flags (`seen:farm_nay_intro`, `seen:village_yalan_legend`, `seen:village_kalnal_before`) that plays the tremor, and one with `unless` the same that plays `field_too_early` and may repeat each time Ulun re-enters.
  - Play `village_both_done` after the second of the two village talks (the scene finishing with the other already seen).
  - Reorder "Leave it" as in R9: remove the early `[shake]`/`[rubble]` pair in `ruins_find_sword_leave`, run the collapse event before the sword, then `ruins_sword_wakes`, and keep Kalunuyki's answer where the reference leaves it. See Open Questions.
- **Execution note:** Cover both paths with a flag-recording test before reordering the scenes.
- **Test scenarios:**
  - Covers AE1. With only Ñay and Yalan seen, stepping into the old stones plays `field_too_early` and does not set `stairs_open`.
  - With all three seen, the same step plays `field_tremor` and sets `stairs_open`.
  - `village_both_done` plays once after the second of Yalan and Kalnal in either order, and never after only one.
  - Covers AE2. Following "Take it" records one `shake` event; "Leave it" also records exactly one.
  - Both choices end with `has_sword` and `ruins_collapsed` set.
- **Verification:** Both paths played in the game end in the same place with one tremor each.

#### U3. Font and screen scaling

- **Goal:** All text uses Macondo at about 1.5× the M4 size and scales with the screen on both the Mac display and a larger monitor.
- **Requirements:** R11, R17
- **Dependencies:** none
- **Files:** `assets/fonts/Macondo-Regular.ttf`, `assets/fonts/OFL.txt`, `project.godot`, `config/dialog.tres`, `config/menu.tres`, `scripts/config/dialog_config.gd`, `scripts/config/menu_config.gd`, `scripts/ui/dialog_box.gd`, `scripts/ui/talk_prompt.gd`, `scripts/ui/pause_menu.gd`, `scripts/ui/library_screen.gd`, `scripts/ui/map_screen.gd`, `scenes/game.tscn`, `tests/test_dialog_box.gd`, `tests/test_pause_menu.gd`
- **Approach:**
  - Add the font and its license (from the Google Fonts repository, OFL; if the download is blocked, ask Juan Pablo for the file). Check glyph coverage for ñ and ü before building on it.
  - Set stretch and the default theme font (KTD10). Make the font, an embolden amount and the size scale config fields, and raise the existing text-size fields about 1.5×.
  - Check the longest bubble (🌧️ Yalan's legend) and the longest library entry at the new size, and fix wrapping so a bubble stays on screen at about three lines.
- **Patterns to follow:** config fields clamped in `scripts/config/menu_config.gd`.
- **Test scenarios:**
  - The default theme font is Macondo, and a Label with no override reports it.
  - Changing the window size in a scene test changes the on-screen size of the dialog text in proportion.
  - A config size of 0 or negative is clamped, like the existing fields.
  - The dialog bubble for Yalan's longest line fits inside the viewport at 1280×720 and at 2560×1440.
  - The existing `tests/test_pause_menu.gd` gamepad tests still pass.
- **Verification:** Screenshots at two window sizes (`tools/dev.sh screenshot`) show readable dialog, menu, map and library.

#### U4. Objective text and marker

- **Goal:** A permanent objective line and a red marker guide the player through every step in the reference's table.
- **Requirements:** R1, AE1
- **Dependencies:** U1, U3
- **Files:** `dialog/objectives.json`, `scripts/story/objective_router.gd`, `scripts/ui/objective_hud.gd`, `scripts/props/objective_marker.gd`, `scripts/game.gd`, `scenes/game.tscn`, `config/objective.tres`, `scripts/config/objective_config.gd`, `scripts/autoload/config_store.gd`, `assets/ui/objective_marker.png`, `assets/requests/objective_marker.md`, `tests/test_objective_router.gd`, `tests/test_objective_hud.gd`
- **Approach:**
  - Write all seven steps of the reference table into the file with their flags and targets (NPC by `id`, exit by name, cell, carving, altar).
  - The router answers: the current step, its list of live targets (a villager disappears from the list once talked to), and for each target the screen target on this map (the target itself, or the exit toward it, KTD2).
  - The HUD line sits in a corner away from the hearts. The marker bobs over the target in 3D (never dimmed: unshaded, drawn after the dimming), and becomes an arrow at the screen edge when out of view. Both hide while the runner is playing or the menu is open. Use the placeholder shape until the image arrives.
- **Patterns to follow:** `scripts/ui/talk_prompt.gd` for the HUD piece, `scripts/ui/hearts_hud.gd` for corner placement, `scripts/story/story_flags.gd` for pure logic.
- **Test scenarios:**
  - At game start the step is "Talk to 🌸 Ñay" with Ñay as the target.
  - After Ñay, the targets are the village exit, and in the village Yalan and Kalnal; talking to one removes only that one.
  - A target on another map resolves to the exit on the current map that leads toward it; an exit hidden by its `when` flag is not chosen.
  - After "Stairs open", the target is the stairs; after `ruins_collapsed`, no target.
  - A step with no target hides the marker but keeps the text.
  - The HUD and marker are hidden during a dialog and while the menu is open.
  - A tag in the text resolves through `dialog/terms.json` with its icon.
- **Verification:** A fresh-start walkthrough with screenshots shows the right text and marker at each of the seven steps.

#### U5. Sun carving medallion

- **Goal:** The carving is a stone medallion that fills with gold and opens its eye when lit by the gold cone, and it is the only sun in the ruins.
- **Requirements:** R8
- **Dependencies:** none
- **Files:** `scripts/props/sun_carving.gd`, `config/vision.tres`, `scripts/config/vision_config.gd`, `assets/ui/sun_carving_closed.png`, `assets/ui/sun_carving_open.png`, `assets/requests/sun_carving.md`, `tests/test_carving_timer.gd`, `tests/test_sun_carving.gd`
- **Approach:**
  - Replace the disc with a quad about 0.8 tiles wide showing the closed image; a small shader fills gold outward from the center over the existing rest time (reusing `ConfigStore.vision.carving_rest_seconds`), then swaps to the open image and lets the eye glow. The game adds the gold; the images are grey.
  - Nothing else in the ruins uses gold or emission; check `scripts/props/altar.gd` and the sword glow for gold on carvings or walls.
  - Use a grey disc placeholder until the images exist.
- **Test scenarios:**
  - With the pale cone resting, the fill stays at 0 and nothing opens.
  - With the gold cone resting, the fill goes from 0 to full over the rest time and then the open-eye state is set.
  - The existing `CarvingTimer` behavior (reset when sight breaks) is unchanged.
  - Missing images fall back to the placeholder without an error.
- **Verification:** Screenshots of unlit, half-filled and open states.

#### U6. Hidden areas and the secret corridor

- **Goal:** The corridor and its exit are invisible until the carving opens, the camera shows the wall opening, and the corridor appears in three sections as Ulun reaches them. The corridor has no statues, and `ruins_statues_after` plays in the hall.
- **Requirements:** R7, R10, AE3
- **Dependencies:** U5
- **Files:** `scripts/level/map_companion.gd`, `scripts/level/level_builder.gd`, `scripts/props/hidden_area.gd`, `scripts/props/sealed_wall.gd`, `scripts/camera/follow_camera.gd`, `scripts/game.gd`, `levels/ruins.txt`, `levels/ruins.json`, `levels/README.md`, `config/level.tres`, `config/camera.tres`, `tests/test_map_companion.gd`, `tests/test_hidden_area.gd`, `tests/test_follow_camera.gd`, `tests/test_game_scene.gd`
- **Approach:**
  - Add `hidden_areas` to the companion file (KTD3) and document it in `levels/README.md`. In `levels/ruins.json` the area covers rows 10–18 and has three sections: the room and passage under the hall, the narrow part (column 5, rows 13–16) and the climb to the well exit.
  - In `levels/ruins.txt` remove the four `G` in the corridor and narrow the room. The corridor's rough look comes with U8.
  - The camera gets a short "look at point" cue: move to the wall, hold about 2 seconds, return (numbers in `config/camera.tres`). The wall shakes, drops dust (reuse `_add_dust`) and then slides down; controls are off during the cue.
  - Move the `ruins_statues_after` trigger into the hall in front of the secret door (still `when has_sword`, plus the carving flag). Ulun turns back toward the statues, then walks in.
- **Patterns to follow:** `_link_carvings` and `exit_overrides` for flag-driven builder state, `scripts/camera/follow_camera.gd` shake for camera effects.
- **Test scenarios:**
  - Covers AE3. With the carving flag unset, no node of the hidden area is visible and the cover blocks exist on the hidden cells.
  - Setting the flag with `has_sword` plays the cue once and then removes the cover; a rebuilt map after the flag keeps the area open without replaying the cue.
  - A section turns on only when Ulun enters its trigger rectangle, and stays on after he leaves.
  - A malformed `hidden_areas` entry (unknown cell, section outside the area, missing flag) reports a message naming file and cell, and the map still opens.
  - The corridor holds no statue node.
  - `ruins_statues_after` plays once in the hall and not again.
  - The camera returns to following Ulun and controls come back after the cue.
- **Verification:** Screenshots before and after lighting the carving show no corridor, then the wall open.

### PR 2 — Round 2: ☀️ Nilpaumpa and the old stones

Waits on: PR 1 (needed before this group can start: Juan Pablo's playtest approval of round 1, per the project instructions; merge order only for the code). Reason it is a separate PR: the same project rule that gates the next round on his playtest (KTD1).

#### U7. Lighting fix

- **Goal:** Solid objects Ulun can see are lit evenly, with no dark blotches from the cone's edge.
- **Requirements:** R14
- **Dependencies:** none
- **Files:** `systems/vision/vision_post.gdshader`, `systems/vision/vision_system.gd`, `config/vision.tres`, `scripts/config/vision_config.gd`, `tests/test_vision_system.gd`
- **Approach:** Build KTD4's first direction and check by screenshot of rocks and walls at the cone's edge from several positions. If a face still splits, switch to the next fallback. Floors and the soft cone edge on the ground stay as they are.
- **Execution note:** Build a tiny test map with rocks and walls at the edge of the cone and screenshot it before and after; this is the proof.
- **Test scenarios:**
  - Two points on one wall face, one inside and one just past the cone's edge, receive the same visibility value.
  - A floor point keeps its soft edge value.
  - The gold and pale cones both pass the same checks.
  - Test expectation for the screenshot itself: visual check only (no pixel assertions).
- **Verification:** Before and after screenshots of rocks and walls at the cone's edge show no blotches, and the pale and gold cone colors still show.

#### U8. Ancient ruins

- **Goal:** The hall and corridor look old and broken, with no grass floor and no plain cubes.
- **Requirements:** R3, R10
- **Dependencies:** U6, U7
- **Files:** `scripts/level/level_builder.gd`, `scripts/props/ancient_wall.gd`, `scripts/props/column.gd`, `scripts/props/altar.gd`, `scripts/props/hanging_roots.gd`, `scripts/props/vines.gd`, `config/level.tres`, `scripts/config/level_config.gd`, `levels/ruins.txt`, `levels/ruins.json`, `assets/textures/ruin_floor.png`, `assets/ui/vines.png`, `assets/ui/roots.png`, `assets/ui/serpent_carving.png`, `assets/requests/ruin_floor.md`, `assets/requests/vines.md`, `assets/requests/roots.md`, `assets/requests/serpent_carving.md`, `tests/test_level_builder.gd`
- **Approach:**
  - For maps with `time_of_day: interior_dark`, the builder swaps the grass floor for the slab texture and builds walls from blocks of uneven height with missing corners and rubble at the base (cell-seeded, KTD5).
  - Add fallen columns and serpent relief panels on walls (no suns), steps around the altar and roots at the ceiling line. Vines are grey in the hall and shift green along the corridor's three sections (U6).
  - Placeholders: flat grey slabs, boxes and strips until the images exist.
  - Colliders stay the simple shapes the existing walls use, so sight and walking do not change.
- **Test scenarios:**
  - The same cell always produces the same wall block heights.
  - A map without `interior_dark` still builds with the grass floor and plain walls.
  - Collision and sight blocking of a worn wall equal the old wall's for the same cell.
  - Missing images build the placeholder with no error.
  - Vines in a hall cell are grey and in a corridor section are green, per the section's setting.
- **Verification:** Screenshots of the hall, the altar and the corridor from the fixed camera.

#### U9. Rocks and the ring of old stones

- **Goal:** No two neighboring rocks are the same cube, and the stones in the field ring look old and placed on purpose.
- **Requirements:** R5a
- **Dependencies:** U7
- **Files:** `scripts/props/rock.gd`, `scripts/level/level_builder.gd`, `config/level.tres`, `scripts/config/level_config.gd`, `levels/farm.txt`, `tests/test_level_builder.gd`
- **Approach:** A rock is a few merged, squashed and rotated shapes with cell-seeded size, lean and tint. The ring's stones get their own taller, weathered variant with moss at the base. The field ring's footprint (the `R` tiles around the `>` in `levels/farm.txt`) stays the same so collision, triggers and U10's hole still line up.
- **Test scenarios:**
  - The same cell always produces the same rock; neighboring cells differ in at least size or rotation.
  - A rock's collider stays inside its tile and still blocks walking and sight.
  - Ring stones use the ring variant and other rocks do not.
- **Verification:** A screenshot of the field and the ring.

#### U10. Real hidden stairs

- **Goal:** The tremor opens a real hole with worn steps, and the ground inside the ring is grey and dry.
- **Requirements:** R6
- **Dependencies:** U9
- **Files:** `scripts/props/stairs_hole.gd`, `scripts/level/level_builder.gd`, `scripts/level/map_companion.gd`, `scripts/game.gd`, `levels/farm.txt`, `levels/farm.json`, `config/level.tres`, `scripts/config/level_config.gd`, `tests/test_stairs_hole.gd`, `tests/test_game_scene.gd`
- **Approach:**
  - Spike first: build the hole (about 3 × 2 tiles) with placeholder shapes and screenshot it from the fixed camera. The steps must read as steps going down to a doorway with faint light. Stop and ask if not (Goal Capsule).
  - Opening sequence on `stairs_open`: shake, cracks spread along the ring floor, soil and slabs drop in with dust, then the steps appear; then Ulun walks a few steps down as the screen fades into the existing map change.
  - Ground inside the ring is a grey, dry floor variant that fades into the field's grass (companion field `grey_ground` with a radius and falloff, numbers in config).
- **Test scenarios:**
  - Before `stairs_open` the hole nodes are hidden and the ground is closed; after the flag they are present.
  - The exit tile into the ruins sits on the doorway of the steps, and entering it loads the ruins map as before.
  - Opening twice (map rebuild after the flag) shows the finished hole with no replay.
  - The grey ground covers the ring and not the field's far side.
- **Verification:** Screenshots of before, the opening and the open hole.

#### U11. Collapsed stairs, both sides

- **Goal:** After the collapse, the field shows a caved-in hole and the ruins show slabs blocking the stairs. With the sword, walking up to the hole plays `field_collapsed` once.
- **Requirements:** R12
- **Dependencies:** U8, U10
- **Files:** `scripts/props/collapsed_hole.gd`, `scripts/props/stairs_blockage.gd`, `scripts/game.gd`, `levels/farm.json`, `levels/ruins.json`, `config/level.tres`, `tests/test_collapse_props.gd`, `tests/test_game_scene.gd`
- **Approach:**
  - Replace the cubes that stand in for the closed exit (`closed_as: "R"`) with the collapsed hole (field) and the blockage (ruins), still blocking walking but not sight in the field.
  - In the ruins, replace `_drop_rubble`'s identical blocks with slabs of different sizes that fall one after another after a ceiling-crack beat, ending in the same blocked cells.
  - Add a trigger at the hole in `levels/farm.json`: `when has_sword`, `field_collapsed`, plays once.
- **Test scenarios:**
  - After `ruins_collapsed`, the field exit tile is blocked for walking and the hole nodes exist.
  - Ulun can see over the hole (its sight layer is clear).
  - Falling slabs stop in the cells listed in `rubble`, in order, and end blocking walking and sight.
  - `field_collapsed` plays once on approach with the sword and never without it.
- **Verification:** Screenshots of both sides after the collapse.

### PR 3 — Round 3: 🏡 Sankan and the farm

Waits on: PR 2 (needed before this group can start: Juan Pablo's playtest approval of round 2). Reason it is a separate PR: the same project rule (KTD1).

#### U12. Test house and roof fading

- **Goal:** One finished house stands in the village, and roofs and crowns fade when Ulun is behind them. Everything else in the round builds on what this shows.
- **Requirements:** R4, R5b
- **Dependencies:** U7
- **Files:** `scripts/props/house.gd`, `scripts/props/fadeable.gd`, `scripts/game.gd`, `scripts/level/level_builder.gd`, `config/level.tres`, `scripts/config/level_config.gd`, `assets/textures/plaster.png`, `assets/textures/thatch.png`, `assets/requests/plaster.md`, `assets/requests/thatch.md`, `tests/test_fadeable.gd`
- **Approach:**
  - Build one house (stone base, plaster, beams, door, windows, sloped thatch) over a `#` block listed in `buildings` (KTD7) and screenshot Ulun behind a tall roof. Tune roof height and fade before U13 repeats it.
  - Implement KTD6: items in group `fadeable` ease their transparency when the camera-to-Ulun line passes through their bounds.
- **Test scenarios:**
  - A roof between the camera and Ulun fades; when he moves out from behind it, it returns.
  - A roof not in the line stays opaque.
  - Fading never changes the collision or sight layers.
  - A house build without textures uses flat colors without error.
- **Verification:** A screenshot sequence of Ulun walking behind the house.

#### U13. The village: houses, well, trails, props

- **Goal:** Sankan has three house variations, a proper well, dirt trails and small details, and Ulun's farmhouse matches.
- **Requirements:** R4
- **Dependencies:** U12
- **Files:** `scripts/props/house.gd`, `scripts/props/well.gd`, `scripts/props/village_props.gd`, `scripts/level/level_builder.gd`, `scripts/level/level_grid.gd`, `scripts/enemies/deer_terrain.gd`, `scripts/level/map_companion.gd`, `levels/village.txt`, `levels/village.json`, `levels/farm.txt`, `levels/farm.json`, `levels/README.md`, `config/level.tres`, `tests/test_level_grid.gd`, `tests/test_map_companion.gd`, `tests/test_level_builder.gd`
- **Approach:**
  - Add the trail tile and the small-detail tiles (KTD7), register them in the grid's tile tables and the deer's terrain, and document them in `levels/README.md`.
  - Draw trails from the farm exit to the houses, the well and 🌧️ Yalan; add firewood, baskets, gardens and fences along them.
  - Replace the village's three `#` blocks and Ulun's farmhouse (the `#` block at the left of `levels/farm.txt`) with variation 1–3 from `buildings`.
  - Rebuild the well from `_add_well`: stone ring, small roof, rope, bucket and grey stains at the waterline.
- **Test scenarios:**
  - A `buildings` entry whose cells are not a `#` block, or whose variant is unknown, reports a message naming file and cell.
  - Trail tiles are walkable and not blocking for deer and Ulun; detail tiles that block walking also say so in the grid.
  - The three variants produce three different meshes for the same footprint size.
  - A map with no `buildings` entry builds as before.
- **Verification:** Screenshots of the village from the farm entry and from the well.

#### U14. Villagers

- **Goal:** Eight unnamed villagers walk the trails or stand at spots, pause and stop for Ulun, and say their one line.
- **Requirements:** R4, R15
- **Dependencies:** U13, U1
- **Files:** `scripts/npc/villager.gd`, `scripts/npc/crowd_placement.gd`, `scripts/npc/villager_recolor.gdshader`, `scripts/game.gd`, `config/npc.tres`, `scripts/config/npc_config.gd`, `levels/village.json`, `scripts/level/map_companion.gd`, `assets/characters/villager_adult_*.png`, `assets/characters/villager_child_*.png`, `assets/requests/villager_adult.md`, `assets/requests/villager_child.md`, `tools/import/importer.gd`, `tests/test_crowd_placement.gd`, `tests/test_villager_walk.gd`, `tests/test_villager_recolor.gd`, `tests/import_fixtures.gd`
- **Approach:**
  - Import the two designs (front, front_side, back_side and the two 4-frame walk sheets each) through the existing character path in `tools/import/importer.gd`, keeping the flat green and blue unaltered (KTD8).
  - The `crowd` section lists eight entries with design, palette, height scale and mode. Five walk a route along the trails and three stay near a spot; walkers use `scripts/level/grid_path.gd`, move cell to cell and use only the two walking views.
  - Walkers pause now and then and stop when Ulun is close or in front. No name, icon or marker; their dialog scene is `villager_<kind>_<n>` (U1).
  - A pure placement rule keeps two entries with the same design from starting side by side.
- **Patterns to follow:** `scripts/npc/villager.gd` view selection and `scripts/enemies/deer_brain.gd` for state logic.
- **Test scenarios:**
  - Eight villagers spawn from the village's `crowd`: five adults and three children.
  - Placement never puts two of the same design adjacent at start, for any seed.
  - A walker follows its route, pauses, and stops while Ulun is within the stop distance; it resumes when he leaves.
  - A walker never enters a blocked cell and never blocks Ulun's path in a one-tile-wide corridor (it yields).
  - Recoloring maps the key green and blue to the palette and leaves other pixels alone, within the tolerance.
  - A missing picture falls back to the capsule stand-in already used.
  - Talking to a `VILLAGER` plays the line with no name and the same line before and after the sword.
- **Verification:** A screenshot sequence and a playtest walk through the village at full crowd.

#### U15. Trees and map edges

- **Goal:** Four tree kinds with natural variation, off-center, with matching collision, and map edges that look like woodland, with an invisible barrier.
- **Requirements:** R5b, R16
- **Dependencies:** U12
- **Files:** `scripts/props/tree.gd`, `scripts/props/undergrowth.gd`, `scripts/level/level_builder.gd`, `scripts/level/level_grid.gd`, `scripts/enemies/deer_terrain.gd`, `scripts/level/map_companion.gd`, `levels/farm.txt`, `levels/village.txt`, `levels/test_clearing.txt`, `levels/README.md`, `config/level.tres`, `scripts/config/level_config.gd`, `tests/test_tree.gd`, `tests/test_level_builder.gd`
- **Approach:**
  - The tile letters stay `T` for the default kind and gain letters for tall, young and dry (documented in `levels/README.md`); every tree is a cell-seeded offset, height, width, rotation, lean and leaf green, and the collider and sight blocker follow the trunk (KTD5).
  - Crowns join `fadeable` (KTD6) and sway slightly in a vertex shader.
  - Redraw the edges of `levels/farm.txt` and `levels/village.txt` two or three trees deep with curves, clumps and clearings; add bushes, tall grass and stumps from the new detail tiles (U13). The invisible barrier is a set of collision bodies along the map bounds.
  - Use MultiMesh batches for crowns and grass (R16).
- **Test scenarios:**
  - The same cell always yields the same offset, height and lean; two neighboring trees differ.
  - A tree's collider center equals its trunk's position, not the tile center.
  - Ulun cannot walk off the map edge between two trees (barrier test).
  - The dry kind uses the grey color and no leaves sway.
  - A map using only `T` still builds.
  - Frame cost: building the farm's edges adds no more than a set number of draw calls (checked in the verification with the engine's monitors).
- **Verification:** Screenshots of the edges, and a walk along every edge of both maps.

#### U16. Crops

- **Goal:** Crops stand up from raised rows, healthy beans and squash differ from the ash-grey ones in both cone colors, and they react to Ulun.
- **Requirements:** R13, R16
- **Dependencies:** U7
- **Files:** `scripts/props/crops.gd`, `scripts/props/crop_plants.gdshader`, `scripts/level/level_builder.gd`, `levels/farm.txt`, `config/level.tres`, `scripts/config/level_config.gd`, `systems/vision/vision_post.gdshader`, `assets/textures/crop_*.png`, `assets/requests/crop_beans.md`, `assets/requests/crop_squash.md`, `tests/test_crops.gd`, `tests/test_level_builder.gd`
- **Approach:**
  - Build raised soil rows (rounded ridges, uneven ends) from the existing soil texture. Plants are knee-high upright cutouts in MultiMeshes, two or three per tile with seeded gaps and differences (KTD9). Beans use the `=`/`%` tiles on Ñay's side and squash on Ulun's; a per-tile tint takes the row from green to yellowish to ash grey toward the old stones.
  - Sway and push-aside run in the shader from Ulun's position; a grey plant Ulun walks into hides and fires an ash puff (reuse the dust particle).
  - Check the ash grey under the pale and gold cones by screenshot, and apply KTD9's fix.
- **Test scenarios:**
  - Each crop tile gets two or three plants; the count and positions are the same on every build.
  - A grey plant touched by Ulun stops being drawn and triggers one puff; a healthy one does not.
  - The tint of a row's plants moves monotonically from green to ash grey as it nears the stones.
  - Beans appear on Ñay's rows and squash on Ulun's.
  - A missing image builds the stand-in without an error.
- **Verification:** Screenshots under the pale and gold cones show grey and green crops easy to tell apart; the final exported .app runs smoothly through the whole first-scenes route.

---

## Verification Contract

- After each unit: `tools/dev.sh check` and `tools/dev.sh test`; read the exit status and confirm the `Tests:` summary line is present.
- After a visual unit: `tools/dev.sh screenshot <path.png>` from the fixed camera, looked at before reporting.
- Image units: `tools/dev.sh import <name>` for each request; `git status` shows nothing changed under `assets/incoming/`.
- End of each round: `tools/dev.sh export`, then the round's test list and plain-language summary for Juan Pablo, and the round's "Done when" list from reference section 3.
- Round 3 also checks frame time on the exported .app at the village and the farm's edges.

## Definition of Done

- Every checkbox in the current round's list in reference section 3 passes, and Juan Pablo has approved it after playtesting.
- Each unit's tests and verification above are met; new numbers are in `config/`, map details in `levels/`, text in data files.
- Request files for the round's images are marked `done` once imported.
- No dead experiment code from approaches that did not work remains in the diff.
- A `docs/solutions/` note is written for any wrong belief a round corrected (`/ce-compound`).

## Risks & Dependencies

- **Lighting (U7) may need two attempts.** Round 2 starts with it; the screenshot test map exposes failure early.
- **Hole readability (U10).** A flat patch was the M4 complaint. The spike and stop condition catch a repeat.
- **Image generation is Juan Pablo's.** Placeholders keep every unit working without the art (R17).
- **Macondo glyphs and the download** (U3) may block; both are listed as questions, not guessed.
- **Frame rate in round 3.** MultiMesh batches and a draw-call check in U15 and U16; the exported .app is measured at the end.
- **Scope of scaling.** Changing stretch mode affects every Control and the 3D view's width on wide monitors; U3's two-size screenshots catch it.
