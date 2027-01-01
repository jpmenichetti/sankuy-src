---
title: M7b Ñay's House - Plan
type: feat
date: 2027-01-01
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
origin: docs/m7b-nay-house.md
---

# M7b Ñay's House - Plan

## Goal Capsule

- **Objective:** a player who has watched the comic finds 🌸 Ñay's house on the farm and knows it from frame 9.
- **Authority:** `docs/m7b-nay-house.md`, as amended by the Key Decisions below, then this plan.
- **Execution profile:** one pull request on `feat/m7b-nay-house`. It is merged only after Juan Pablo's playtest.
- **Stop conditions:** stop if a change would alter dialog, the comic, anything in `assets/incoming/`, or how another house looks.

## Product Contract

### Summary

Add 🌸 Ñay's house at the far end of their bean rows: long, low and ochre, with firewood, two baskets and one front window that is dark in the morning and lit at dusk.

### Problem Frame

Frame 9 of the comic shows 🌸 Ñay's house behind their bean rows. The comic opens onto the farm, where 🌸 Ñay has no house.

### Requirements

- R1. The house stands on lines 2 to 5, columns 41 to 46 of `levels/farm.txt`. It blocks walking and sight, its door stays closed, and it has no interior or scene.
- R2. It matches frame 9: a long straw roof sloping on all four sides with no chimney and no gable over the door, warm plain ochre walls, firewood and two baskets against the right wall.
- R3. One window left of the door can be seen. It is dark until `seen:shrine_first_memory` and lit afterwards, and nobody comments on it.
- R4. The houses in 🏡 Sankan and 🌱 Ulun's farmhouse look as before.
- R5. The bean rows on lines 7 and 9 keep their green ends.
- R6. The first scene, the walk to 🌸 Ñay, the red marker, `farm_nay_intro`, `farm_nay_call` and the tremor work as before.
- R7. A save made before this change still opens on the farm, and 🌱 Ulun never appears inside the house.

### Key Decisions

- The tree on line 6, column 41 is removed as well as the one on line 4, column 45. (session-settled: user-directed — chosen over keeping it: it stands in front of the window, and the note's "line 6 stays free" was not so.) Governs R3.
- The house gets its own fourth shape. (session-settled: user-approved — chosen over the existing third shape: that one has a pointed roof and a gable over the door.) Governs R2, R4.
- The house stays at the end of the rows, off screen in the first view. (session-settled: user-approved — chosen over moving it closer, which takes more beans.) Governs R1.

## Planning Contract

### Key Technical Decisions

- KTD1. The new shape is `variant` 4 in `scripts/props/house.gd`, so every difference is keyed on one number and variants 1 to 3 draw as they did.
- KTD2. `Thatch.build_hip` takes a ridge length and an optional gable. Length 0 with a gable is today's roof.
- KTD3. The lit window is an unshaded opaque material, not a light or a see-through one. A see-through material is painted over by the dimming (`docs/solutions/developer-experience/custom-shaders-on-sprites-and-cutouts-need-hand-made-texture-billboard-and-alpha.md`).
- KTD4. A building entry takes `lit_when`, a list of flags. `game.gd` applies it in `_dress_level`, so a rebuilt level keeps it. It is read when the map opens, like the green rows.
- KTD5. Roof height, ridge length, wall color, how much the plaster picture whitens that color, and the lit window color are new `nay_house_*` fields in `config/level.tres`. The usual plaster material whitens 70% of the way, which would wash the ochre out.
- KTD6. Variant 4 has no windows on the right wall, so the one lamp window reads alone, as in frame 9.

### Risks

- The house is about 12 tiles right of 🌸 Ñay on screen. At a window narrower than 16:9 it may sit at the edge or just past it. Check with a screenshot at 16:10.
- The baskets stick out into a walkable tile without blocking, as the firewood already does.

## Implementation Units

### U1. The fourth house shape

- **Goal:** `house.gd` can draw 🌸 Ñay's house, dark or lit.
- **Requirements:** R2, R3, R4.
- **Dependencies:** none.
- **Files:** `scripts/props/house.gd`, `scripts/props/thatch_roof.gd`, `scripts/config/level_config.gd`, `config/level.tres`, `tests/test_level_builder.gd`.
- **Approach:** per KTD1, KTD2, KTD5 and KTD6. The window sits midway between the left corner and the door frame. Every face of the baskets carries a picture or drawn detail (`docs/solutions/developer-experience/new-surfaces-need-texture-variety-and-irregular-edges.md`).
- **Test scenarios:**
  - Variant 4 on a 6 by 4 block has exactly one front window, left of the door and not overlapping its frame.
  - It has no right-wall window, no chimney and no gable, and its roof has a ridge.
  - It has a woodpile and two baskets on the right wall, and only the walls block.
  - Lit and dark give the window different materials, and the lit one is unshaded.
  - Variants 1 to 3 keep their window counts, and variant 3 keeps its gable.
- **Verification:** the existing house tests pass unchanged.

### U2. Put it on the farm

- **Goal:** the house stands on the farm and its window follows the story.
- **Requirements:** R1, R3, R5, R6, R7.
- **Dependencies:** U1.
- **Files:** `levels/farm.txt`, `levels/farm.json`, `levels/README.md`, `scripts/level/map_companion.gd`, `scripts/game.gd`, `tests/blocking.json`, `tests/test_house.gd`, `docs/m7b-nay-house.md`.
- **Approach:**
  1. Make the block `#`, and the tree on line 6, column 41 floor.
  2. Add the building after 🌱 Ulun's, with `variant` 4 and `lit_when`.
  3. Read `lit_when` and accept variant 4 in the companion; apply it per KTD4.
  4. Save the blocking list again.
  5. Correct the note's line about line 6.
- **Test scenarios:**
  - The farm loads with no messages and has two buildings.
  - The window is dark before `seen:shrine_first_memory` and lit with it, in a running game.
  - A save whose spot is inside the block opens on the farm at the start cell.
  - The green ends of lines 7 and 9 are still `=`.
  - `lit_when` that is not a list of flags gives a message naming the building.
- **Verification:** the only differences in `tests/blocking.json` are on the farm: the new box and the two trees.

### U3. Look at it, then hand it over

- **Goal:** the house is right on screen and Juan Pablo can playtest it.
- **Requirements:** R2, R3, R6.
- **Dependencies:** U2.
- **Files:** `docs/m7b-playtest.md`, `config/level.tres`.
- **Approach:** take screenshots beside the house and from beside 🌸 Ñay, morning and dusk, and compare with frame 9. Tune the `config` numbers until it reads. Then the full suite, the Mac and Windows exports, and the checklist in plain language. Don't export while the game is running.
- **Test scenarios:** Test expectation: none -- visual check and packaging.
- **Verification:** the window is visible in both lights, and the roof reads as long and low.

## Verification Contract

| Gate | Command | When |
|---|---|---|
| Scripts load | `tools/dev.sh check` | after every change |
| Changed tests | `tools/dev.sh test level_builder house blocking_unchanged` | each unit |
| Whole suite | `tools/dev.sh test`, judged by its exit status | once, at the end |
| Look | `tools/dev.sh screenshot <path.png>` | U3 |
| Builds | `tools/dev.sh export`, `tools/dev.sh export-windows` | U3 |

## Definition of Done

- R1 to R7 hold, and the gates above pass.
- No abandoned-attempt code is left in the diff.
- Juan Pablo's playtest is the last step and is theirs: watch the comic, walk to 🌸 Ñay and look for the house.
