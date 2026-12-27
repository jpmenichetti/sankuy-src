---
title: M5b First Dungeon Fixes - Plan
type: fix
date: 2026-12-27
artifact_contract: ce-unified-plan/v1
product_contract_source: legacy-requirements
origin: docs/m5b-first-dungeon-fixes.md
execution: code
---

# M5b First Dungeon Fixes - Plan

## Goal Capsule

- **Objective:** A player can go through the first chapter without freezes or getting lost, can tell what the game is showing and why, and sees Ulun take the scale and fight with the sword in his hand.
- **Means:** The 17 points of the origin document, in three rounds with a playtest after each. Lasting changes are story flags (KTD2).
- **Authority:** `docs/m5b-first-dungeon-fixes.md` wins over older plans and `docs/story-draft.md`. Its dialog is approved word for word. This plan's Requirements win over its units, and KTDs win on mechanism.
- **Execution profile:** Three PRs, one per round. `ce-work` builds one round, exports the .app, lists what to test and stops.
- **Stop conditions:**
  - Never write or change a dialog line. If a scene cannot work with the approved lines, stop and ask.
  - Never change or delete a file in `assets/incoming/`.
  - Do not start a round before Juan Pablo approves the previous one.
  - In round 3, stop after the side-view test (U15). U16 waits for approval.
  - Never block on a missing image. Use the stand-in named in the unit.
- **Who finishes:** `ce-work` builds, verifies and exports. Juan Pablo makes the images, approves the sword test and playtests each round.

---

## Product Contract

### Summary

M5b fixes what the M5 playtest found: a freeze, unclear moments, resting and door problems (round 1), staging and art (round 2), and a sword drawn in Ulun's hand (round 3). It covers all 17 points and adds nothing. Where a new image is missing, the game uses a stand-in.

### Problem Frame

The first chapter can be finished, but the playtest showed places where it freezes, talks about things off screen, hides what to do next, or changes a picture in one frame. The story's key moment, Ulun taking the scale, never happens on screen.

### Requirements

Each R number is the point number in the origin document, which holds the full behavior and the "Done when" checks.

**Round 1: fixes and dialog**

- R1. The stairs, the shrine door and every other exit that changes during play open with no visible pause. The worst frame is written down before and after.
- R2. Everything Ulun mentions at the entrance of ☀️ Nilpaumpa is inside the cone. He mentions the sun once, when he first sees it, and only before he has the sword.
- R3. `ruins_statues_after` plays about halfway along the hidden corridor, with silent walking before and after.
- R4. A new goal, "Follow {Kalnal}", with its marker, leads the player from the village to the river.
- R5. Resting places are usable from every reachable side, and the sitting picture never moves sideways.
- R6. A floor button lowers the pillar that hides the door's right eye, once and for good. Pushing the pillar does nothing.
- R7. The mark of the eye on the inscription is found without careful aiming, and Interact also finds it.
- R8. 🪣 Kalnal, 🌸 Ñay and 🌧️ Yalan answer a second talk with one short line.
- R9. The sword sways only a little while Ulun walks.

**Round 2: art and staging**

- R10. The guardian gets up and kneels in heavy steps, and is shorter on its knees.
- R11. The guardian looks equally heavy in all five views.
- R12. The vision reads as coming from the scale and the memory as coming from the sword.
- R13. In the vision the river turns grey across its whole width, downstream of where the streams reach it.
- R14. Ulun takes the scale, the cone widens, they talk, and then the memory plays. The basin stays empty for good.
- R15. Ulun looks asleep in his bed, not flat.
- R16. The turned sword shows no eye, and it is clear why its light goes out.

**Round 3: Ulun with the sword**

- R17. The sword is drawn in Ulun's hand for standing, walking and swinging, at his usual size, and combat does not change.

**All rounds**

- R18. The chapter plays from the farm to the last image with no errors and still runs smoothly.

### Scope Boundaries

- Sounds added here are placeholders. `cue_vision`, `cue_memory` and final audio are M6.
- Saving stays in M6, so "for good" means for as long as the game is running.
- Pushing blocks is removed, because the button replaces its only use. `docs/dialog-marsh.md` draws one in a later shrine; the code can come back from git then.
- The fourth shrine's covered eye is not built. Round 3 only records where the eye is, so it can be drawn over later.
- Combat timing, range and arc do not change.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **Measure the freeze, then pick the fix.** Today `_refresh_exits` in `scripts/game.gd` frees and rebuilds the whole level for any exit change. The cause is not measured. First choice of fix: build the changed level while the screen is black at map load, keep it outside the tree, and swap it in when the flag is set. This covers all four live changes: farm stairs, wood door, village east exit, ruins collapse. If the swap alone still hitches, replace only the tiles and props that differ.
- KTD2. **Lasting changes are story flags.** New flags record the lowered pillar and the taken scale. `_restore_props` reads them after every rebuild, and `config/chapter_parts.json` adds them for F8 and F9.
- KTD3. **The scale sequence resumes from flags.** Walking to the basin, the scale's flight, `shrine_scale_taken` and the memory are each started by which flags are set. Skipping a scene cannot leave a different result.
- KTD4. **The Kalnal marker follows the live villager.** An objective target can ask to follow a villager: it marks their current position on this map, else falls back to the exit toward the target map.
- KTD5. **Resting places are picked by distance to their edge.** They leave the villager pick (angle and middle-point distance). A faced villager or chest wins over a resting place.
- KTD6. **The entrance trigger turns Ulun toward the carving.** A trigger may name a cell to look at while its scene plays.
- KTD7. **The river is marked once.** A tool makes a water mask from `assets/illustrations/vision_valley.png`, and `config/pictures.tres` holds the river's centerline for downstream order. The shader greys masked pixels past each point of contact.
- KTD8. **Guardian sizes are per picture.** Each whole pose has a height share and each view a width number. They replace `diagonal_width` and `side_width`, which only apply to missing pictures that now all exist.
- KTD9. **Drawn-sword pictures are used per view.** A view with armed pictures shows them; any other view keeps the separate sword. This makes the side-view test need no special mode.
- KTD10. **Armed pictures are placed by the body.** An import line names the matching current picture. Standing and walking frames line up by the head, and swing frames by the feet so that the lean survives. The canvas may be wider than 1024; it is never shrunk to fit the sword.
- KTD11. **The turned sword keeps today's cone source.** The gold narrows to a thin glow behind the sword and goes out, then the pale cone opens from where the sword stands.

### High-Level Technical Design

The scale sequence (R14, KTD3):

```mermaid
flowchart TB
  A[shrine_scale: clean, vision, talk] --> B[Ulun walks to the basin]
  B --> C[Scale floats to his hand, flag set, cone widens]
  C --> D[shrine_scale_taken]
  D --> E[Sword's eye flares, shrine_first_memory]
  E --> F[Outside at dusk]
```

Which sword picture shows (R17, KTD9):

```mermaid
flowchart TB
  A{Holding the sword, not resting?} -->|no| B[Current pictures]
  A -->|yes| C{Armed pictures for this view?}
  C -->|yes| D[Armed standing, walk or swing]
  C -->|no| E[Current pictures plus separate sword]
```

### Assumptions and risks

- The button cell the origin suggests (line 13, column 49 of `wood`) is assumed off the path with both eyes in the cone. A test confirms it, and the cell moves if it fails.
- The freeze may come from first-time drawing of new materials, which a prebuilt level does not cover. The measurement in U2 decides.
- The image tool may change the sword's size between frames. That is what the round 3 test is for; if it fails, U14 and U15 are reverted and R9's small sway stays.
- New surfaces (carving, button, wall glow) must pass `docs/solutions/developer-experience/new-surfaces-need-texture-variety-and-irregular-edges.md` with a close screenshot.
- New shaders and cutouts follow `docs/solutions/developer-experience/custom-shaders-on-sprites-and-cutouts-need-hand-made-texture-billboard-and-alpha.md`.

---

## Implementation Units

### PR1: Round 1, fixes and dialog

Waits on: nothing.

### U1. Approved dialog and short second talks

- **Goal:** Put round 1's lines in `dialog/` and make second talks short.
- **Requirements:** R2, R3, R4, R8.
- **Dependencies:** none.
- **Files:** `dialog/ruins.txt`, `dialog/village.txt`, `dialog/river.txt`, `levels/village.json`, `levels/farm.json`, `levels/river.json`, `tests/test_dialog_matches_approved.gd`, `tests/test_shrine_flow.gd`.
- **Approach:** Change the lines in `ruins_entrance`, `ruins_statues_after` and `village_kalnal_after`. Add `ruins_sun_seen` and the three `_again` scenes. Each villager lists the `_again` scene first, gated on having seen the long one.
- **Execution note:** Do this first; the approved-dialog test fails until it is done.
- **Test scenarios:**
  - The new scenes are in the required list and match the approved text.
  - After `river_kalnal_return`, talking to Kalnal plays `river_kalnal_again` and runs no bucket event.
  - Ñay and Yalan give the long scene once after the first scale, then the short one.
- **Verification:** The dialog tests pass.

### U2. No freeze when an exit changes

- **Goal:** Measure, then remove, the pause.
- **Requirements:** R1.
- **Dependencies:** none.
- **Files:** `scripts/game.gd`, `scripts/level/level_builder.gd`, `scripts/level/map_loader.gd`, `tools/hitch_probe.gd` (new), `tools/dev.sh`, `docs/m5b-measurements.md` (new), `tests/test_map_change.gd`.
- **Approach:**
  1. Add a windowed probe that reaches each of the four changes and prints the longest frame. Record the numbers before changing anything.
  2. Apply KTD1 and measure again.
  3. A detached build must not leave anything behind in shared state, such as `grid.occupied`.
- **Test scenarios:**
  - Setting `stairs_open` on the farm gives the same level as loading the farm with the flag already set.
  - The same for the wood door, the village east exit and the ruins collapse.
  - Setting a flag that changes no exit keeps the same level node.
  - Leaving a map frees its unused prepared level.
- **Verification:** The after numbers show no frame a player would see as a pause, and the shake runs through. Both sets of numbers are written down.

### U3. Entrance carving, the sun line and the later statue scene

- **Goal:** The entrance only talks about what is on screen.
- **Requirements:** R2, R3.
- **Dependencies:** U1.
- **Files:** `levels/ruins.json`, `levels/README.md`, `scripts/level/map_companion.gd`, `scripts/level/level_builder.gd`, `scripts/props/ruin_dressing.gd`, `scripts/game.gd`, `tests/test_map_companion.gd`, `tests/test_game_scene.gd`.
- **Approach:**
  - One large carving from `assets/ui/serpent_carving.png` on the north wall by the entrance (line 4, near columns 10 to 12), cut into the stone. Keep that wall bare of random props, as drawing walls are.
  - The entrance trigger looks at it (KTD6).
  - A carving may name a scene for the first time the cone finds it, like a chest's `seen_scene`, with an `unless` of `has_sword`.
  - Move the `ruins_statues_after` trigger to about columns 16 to 17 of the corridor on lines 11 and 12.
- **Test scenarios:**
  - On arrival the carving is within range and inside the cone while `ruins_entrance` plays, with gamepad and mouse.
  - The cone on the sun carving without the sword plays `ruins_sun_seen` once; with the sword it never plays.
  - `ruins_statues_after` does not start beside the secret door and does start in mid-corridor.
- **Verification:** A close screenshot of the carving passes the surface checklist.

### U4. Follow Kalnal

- **Goal:** The goal and its marker lead to the river.
- **Requirements:** R4.
- **Dependencies:** U1.
- **Files:** `dialog/objectives.json`, `scripts/story/objective_router.gd`, `scripts/game.gd`, `tests/test_objective_router.gd`.
- **Approach:** Add the step after `take_the_sword_to_siltikalun`, with `unless` `seen:river_kalnal`, so that the older goal returns afterwards. Apply KTD4.
- **Test scenarios:**
  - After `village_kalnal_after`, the text is "Follow 🪣 Kalnal".
  - The marker moves with Kalnal while he walks off, then sits on the east exit.
  - At the river it marks him, also while he walks in.
  - After `river_kalnal` the "Take" goal returns.
- **Verification:** Playtest: the river is found without being told.

### U5. Resting places and the sword's sway

- **Goal:** Easy resting with no slide, and a calmer sword.
- **Requirements:** R5, R9.
- **Dependencies:** none.
- **Files:** `scripts/props/resting_place.gd`, `scripts/player/rest.gd`, `scripts/game.gd`, `config/rest.tres`, `scripts/config/rest_config.gd`, `config/sword_look.tres`, `tests/test_rest.gd`, `tests/test_held_sword.gd`.
- **Approach:**
  - Apply KTD5 with a reach in `config/rest.tres`.
  - Order: step to the seat standing, sit, close, fill, open, stand on the spot, step back.
  - Lower `walk_roll_per_tile` from 100 to about 12.
- **Test scenarios:**
  - The prompt shows from each reachable side of the stone, bench and bed, facing toward or away.
  - With a faced villager or chest also in reach, that one is the target.
  - While the sitting picture shows, Ulun's position does not change.
  - A rest cut short by a map change leaves him standing and the cone open.
  - `first_rest` still holds the cone closed until it ends.
- **Verification:** The side view sword moves a few degrees, not 38.

### U6. Floor button and lowering pillar

- **Goal:** The door's hidden eye is uncovered by stepping on a button.
- **Requirements:** R6.
- **Dependencies:** U2.
- **Files:** `levels/wood.txt`, `levels/wood.json`, `levels/README.md`, `scripts/props/fallen_pillar.gd` (new), `scripts/props/floor_button.gd` (new), `scripts/props/push_block.gd` (delete), `scripts/story/door_puzzle.gd`, `scripts/level/level_grid.gd`, `scripts/level/level_builder.gd`, `scripts/level/map_companion.gd`, `scripts/config/puzzle_config.gd`, `config/puzzle.tres`, `config/chapter_parts.json`, `tests/test_push_block.gd` (delete), `tests/test_fallen_pillar.gd` (new), `tests/test_shrine_flow.gd`, `tests/test_map_companion.gd`.
- **Approach:**
  - Use the reserved `S` tile and link it to the pillar in the companion file.
  - Stepping on it sinks the button, shows the pillar with a camera cue, plays the scrape and slides it down.
  - Lowered means no collision, no sight blocking and a free cell for deer.
  - The button has a worn carved ring and a ragged soil edge, clearly unlike the resting stone nearby.
  - The door rule and `shrine_door_hint` stay.
- **Test scenarios:**
  - Walking into the pillar for two seconds moves nothing.
  - Stepping on the button lowers it once; stepping again does nothing.
  - From the button cell, one look direction lights both eyes and the door opens.
  - It stays lowered after falling, after leaving and returning, and after jumping with F8 past it.
  - A lowered pillar blocks neither walking nor sight.
- **Verification:** A dimmed screenshot shows the button clearly.

### U7. The mark of the eye

- **Goal:** Easier to find, with feedback.
- **Requirements:** R7.
- **Dependencies:** none.
- **Files:** `scripts/story/shrine_rooms.gd`, `scripts/props/hidden_writing.gd`, `scripts/props/hidden_writing.gdshader`, `scripts/props/read_spot.gd`, `config/puzzle.tres`, `scripts/config/puzzle_config.gd`, `tests/test_hidden_writing.gd`, `tests/test_shrine_flow.gd`.
- **Approach:** 28 degrees and 0.8 s. Progress drains slowly when the cone leaves, and the mark glows with it. A read spot for the third line works once the first two are read and the light is gold, plays the scratched scene and fills the mark.
- **Test scenarios:**
  - 25 degrees off the line for 0.8 s plays the scene.
  - Looking away halfway and back needs less than 0.8 s more.
  - Interact before the first two lines are read, or with a pale cone, shows no prompt.
  - Interact afterwards plays the scene, and the spot then rereads the line.
  - The door and hall still work when the mark is never found.
- **Verification:** Playtest.

### PR2: Round 2, art and staging

Waits on: PR1, needed before start (Juan Pablo's approval of round 1).

### U8. The guardian rises, kneels and keeps its weight

- **Goal:** Heavy steps and even width.
- **Requirements:** R10, R11.
- **Dependencies:** none.
- **Files:** `scripts/enemies/guardian_visuals.gd`, `scripts/enemies/guardian.gd`, `scripts/story/guardian_fight.gd`, `config/guardian.tres`, `scripts/config/guardian_config.gd`, `tools/make_guardian_healed.gd`, `tools/width_sheet.gd`, `tests/test_guardian.gd`, `tests/test_guardian_visuals.gd`.
- **Approach:**
  - Rise, about 1.8 s: tremble and dust, then `guardian_rise.png`, then standing, each with a pause, a stone sound and a small shake.
  - Kneel is the reverse, slower, in healed colors, with the hand opening last.
  - Pictures swap with a squash and settle, never a slide or a cross-fade.
  - It cannot attack until it stands, also on a later wake without the scene.
  - Kneeling starts at 85% height. Apply KTD8 and draw the five views side by side.
  - Until `guardian_rise.png` arrives, run the same timing with the two existing pictures.
- **Test scenarios:**
  - `[guardian rise]` finishes only after it stands; skipping finishes at once, standing.
  - No attack starts during the rise.
  - Falling or leaving puts it on its knees at once.
  - Its kneeling height is lower than its standing height.
  - After the last strike it ends kneeling, healed, hand out.
- **Verification:** The five-view sheet shows equal weight.

### U9. Vision and memory transitions

- **Goal:** Two clearly different pictures.
- **Requirements:** R12.
- **Dependencies:** none.
- **Files:** `scripts/ui/full_picture.gd`, `scripts/ui/vision_picture.gdshader`, `scripts/ui/memory_picture.gdshader`, `scripts/story/first_scale.gd`, `scripts/audio/placeholder_sounds.gd`, `config/pictures.tres`, `scripts/config/pictures_config.gd`, `tests/test_full_picture.gd`.
- **Approach:**
  - Vision: green light grows from the scale, a slit opens onto the sharp valley, and it closes back into the scale.
  - Memory: gold flares from the sword's eye, laughter plays over the gold, the picture comes into focus except the faces, and it ends in pale light.
  - Each has its own phase times in `config/pictures.tres`.
- **Test scenarios:**
  - Each kind passes through its phases in order and emits `finished` once.
  - Skipping in every phase ends it at once.
  - A missing picture still ends the scene.
  - The laughter starts before the memory picture shows.
- **Verification:** Screenshots of each phase.

### U10. The river turns grey

- **Goal:** Grey spreads from where the streams arrive.
- **Requirements:** R13.
- **Dependencies:** U9.
- **Files:** `tools/make_river_mask.gd` (new), `assets/illustrations/vision_river_mask.png` (new), `scripts/ui/vision_picture.gdshader`, `scripts/ui/full_picture.gd`, `config/pictures.tres`, `tests/test_full_picture.gd`.
- **Approach:** KTD7. Extend the stream lines in `config/pictures.tres` if they stop short of the water, so that grey visibly touches the river before it spreads.
- **Test scenarios:**
  - A centerline point above the first contact stays blue at every time.
  - A point downstream is grey by the end and blue before the grey arrives.
  - A pixel on the bank is never changed.
  - Without the mask file the vision plays as it does today.
- **Verification:** A screenshot shows the full width grey and the banks unchanged.

### U11. Ulun takes the scale

- **Goal:** The scale goes from basin to hand on screen.
- **Requirements:** R14.
- **Dependencies:** U9.
- **Files:** `scripts/story/first_scale.gd`, `scripts/props/scale_basin.gd`, `scripts/game.gd`, `dialog/shrine.txt`, `levels/siltikalun.json`, `systems/vision/vision_system.gd`, `config/pictures.tres`, `config/vision.tres`, `config/chapter_parts.json`, `tests/test_first_scale.gd`, `tests/test_shrine_flow.gd`, `tests/test_chapter_parts.gd`, `tests/test_dialog_matches_approved.gd`.
- **Approach:**
  - Follow the design above with `scale_bright.png`, moved in code like a chest's heart.
  - `SCALE_FLAGS` changes to the taken flag. The map, library and water keep using `seen:shrine_scale`.
  - A taken scale leaves clear water, no green light and no picture.
- **Test scenarios:**
  - The cone is still narrow after `shrine_scale` and wide after the scale lands.
  - The order is walk, scale, widen, `shrine_scale_taken`, memory, outside.
  - Skipping any or all scenes ends with the scale taken, the cone wide and the basin empty.
  - Returning to the chamber shows an empty basin.
  - "The way home" from F8 gives the wide cone and empty basin.
- **Verification:** The widening is noticeable in a windowed run.

### U12. Asleep in bed and the back of the sword

- **Goal:** Two new pictures in the last image.
- **Requirements:** R15, R16.
- **Dependencies:** none.
- **Files:** `scripts/props/resting_place.gd`, `scripts/props/leaning_sword.gd`, `scripts/player/held_sword.gd`, `scripts/story/home_night.gd`, `config/rest.tres`, `config/home.tres`, `scripts/config/home_config.gd`, `tests/test_house.gd`, `tests/test_held_sword.gd`.
- **Approach:**
  - `farmer_sleep.png` stands on the bed facing the camera and replaces the head and hump. Match `blanket_color` to it. Ordinary rest still sits.
  - `nilpauyki_back.png` swaps in when the sword is edge-on, without mirroring.
  - Apply KTD11.
  - Stand-ins: today's sleeper and mirrored front until the images arrive.
- **Test scenarios:**
  - Lying down shows the sleeper, getting up hides it.
  - Past the middle of the turn the sword shows the back picture and no eye glow.
  - Skipping the scene ends with the back showing and a pale cone.
  - With each picture missing, the stand-in shows without errors.
- **Verification:** Close screenshots of the bed and the turned sword.

### PR3: Round 3, Ulun with the sword

Waits on: PR2, needed before start (Juan Pablo's approval of round 2 and the three side images).

### U13. Import pictures by Ulun's body

- **Goal:** A sword never moves or shrinks him.
- **Requirements:** R17.
- **Dependencies:** none.
- **Files:** `tools/import/importer.gd`, `tools/import/canvas.gd`, `tools/import/sheet.gd`, `tools/import/request_file.gd`, `assets/requests/farmer_sword_side.md`, `assets/requests/farmer_sword.md`, `tests/test_import_request_file.gd`, `tests/test_import_sheet.gd`.
- **Approach:** KTD10, as new import fixes in the request files. Warn when a frame's head width differs from the reference, which shows a sword above the hair or a changed size.
- **Execution note:** Add a test that current requests import unchanged before changing the importer.
- **Test scenarios:**
  - A figure with a long side shape gets the same height and head position as the reference.
  - A wide swing frame widens the canvas and is not scaled down.
  - A leaning swing frame keeps its feet in place.
  - Walk frames do not jitter.
  - Existing request files produce the same output as before.
- **Verification:** Armed and unarmed side pictures overlay exactly at the head and feet.

### U14. Drawn sword in the game, side view test

- **Goal:** The three side images, standing, walking and swinging.
- **Requirements:** R17.
- **Dependencies:** U13.
- **Files:** `scripts/player/ulun.gd`, `scripts/player/held_sword.gd`, `config/sword_look.tres`, `scripts/config/sword_look_config.gd`, `config/character_widths.tres`, `tests/test_ulun.gd`, `tests/test_sword.gd`.
- **Approach:**
  - KTD9. The four swing frames share today's swing time, with the gold trail; the code lean and squash are off for armed pictures.
  - Armed pictures use the same width number as their unarmed view.
  - The separate sword is hidden in armed views.
- **Test scenarios:**
  - With the sword, the side view shows armed pictures and no separate sword.
  - Other views keep the separate sword.
  - Without the sword, and in the house once it leans, the current pictures show.
  - The hit lands on the press with the same range and arc.
  - The swing shows frames 1 to 4 in order.
- **Verification:** A screenshot shows the armed side pictures in the game. The side test goes on in U15.

### U15. Eye glow on the drawn sword

- **Goal:** The eye still glows when Kalunuyki speaks.
- **Requirements:** R17.
- **Dependencies:** U14.
- **Files:** `config/sword_eyes.tres` (new), `scripts/config/sword_eyes_config.gd` (new), `scripts/autoload/config_store.gd`, `scripts/player/ulun.gd`, `scripts/player/held_sword.gd`, `tools/eye_sheet.gd` (new), `tools/dev.sh`, `tests/test_held_sword.gd`.
- **Approach:** Mark the eye per view and picture, mirrored for left views. Back views get only a soft edge glow. A sheet draws the marks over the pictures to check them.
- **Test scenarios:**
  - The glow sits on the mark for standing, walking and swing frames.
  - A left view mirrors it.
  - A back view shows the weaker edge glow.
- **Verification:** The eye sheet shows each mark on its stone. Export and stop for approval of the side test.

### U16. The other four views

- **Goal:** All five views armed.
- **Requirements:** R17, R18.
- **Dependencies:** U14, U15, and Juan Pablo's approval of the side test.
- **Files:** `assets/requests/farmer_sword.md`, `assets/characters/farmer_sword_*.png` (new), `config/sword_eyes.tres`, `tests/test_chapter_flow.gd`.
- **Approach:** Adjust the prompts with what the test taught, import, mark the eyes. If the test failed, revert U13 to U15 and keep the separate sword.
- **Test scenarios:**
  - Every view has 1 standing, 4 walking and 4 swing pictures.
  - Each view's armed figure matches its unarmed height and head position.
- **Verification:** Playtest of all views.

---

## Verification Contract

| Gate | How | Applies to |
|---|---|---|
| No script errors | `tools/dev.sh check` | every change |
| Tests | `tools/dev.sh test`, judged by exit status (`docs/solutions/workflow-issues/test-run-verdict-is-the-exit-status.md`) | every unit |
| Looks right | `tools/dev.sh screenshot <path.png>` close up | U3, U6, U7, U8, U9, U10, U12, U14 to U16 |
| Freeze numbers | the probe from U2, windowed | U2, and again at the end of each round |
| App | `tools/dev.sh export` | end of each round |
| Playtest | Juan Pablo, gamepad first, then keyboard and mouse | end of each round |

## Definition of Done

- The "Done when" boxes of the round in the origin document, section 3, are all met.
- Every gate above passes, and F8 through the chapter shows no errors.
- `levels/README.md` describes any new companion field, and the corner label says M5b.
- New numbers are in `config/`.
- Abandoned attempts are removed from the diff.
- Each round ends with an exported .app, a list of what to test and a plain-language summary.
