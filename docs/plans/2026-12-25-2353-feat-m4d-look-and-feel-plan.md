---
title: M4d Look and Feel - Plan
type: feat
date: 2026-12-25
artifact_contract: ce-unified-plan/v1
product_contract_source: legacy-requirements
origin: docs/m4d-look-and-feel.md
execution: code
---

# M4d Look and Feel - Plan

## Goal Capsule

- **Objective:** The farm and 🏡 Sankan look grown and built rather than assembled from balls, boxes and squares. A new player can read what the light shows and what the goal marker means.
- **Means:** 3D pieces built in code (KTD9, KTD10), one blended ground surface (KTD4) and per-part lighting on characters (KTD1), shown first as samples that Juan Pablo approves (KTD3).
- **Authority:** `docs/m4d-look-and-feel.md` is the reference and wins over `docs/m4c-first-scenes.md`. This plan's Requirements win over its units. KTDs win on mechanism.
- **Execution profile:** Two PRs. PR1 is the lighting fix and the samples, then work stops for approval. PR2 is everything else and ends with the playtest.
- **Stop conditions:**
  - Do not start PR2 before Juan Pablo approves the sample screenshots.
  - Never change what blocks walking or sight, any dialog, story flag or map layout. The sample map is the only new map.
  - Never change or delete a file in `assets/incoming/`.
  - Never add roots or words to the Ulmanuyla dictionary.

---

## Product Contract

Product Contract preservation: carried from the reference. One rule is made explicit where the reference was ambiguous (KTD2).

### Summary

M4d covers every point in the reference, in its order: light on characters, then four samples, then everything else, then one playtest.

### Problem Frame

Juan Pablo's playtest of M4c found the world still reads as simple shapes. Tree crowns are spheres, paths and fields are square strips, the grass repeats, the old stones are boxes and the stairs open with nine straight lines. A character turns bright or dim all at once, the sword floats beside a moving arm, and nothing ties the goal text to the red marker. M4d is the last round before M5.

### Requirements

R1 to R11 carry the reference's point numbers. The reference has no point 9, so there is no R9.

**Nature and ground**
- R1. Trees and bushes have uneven, ragged crowns made of clumps. Broad, tall and young trees differ in shape, dry trees stay bare, trunks bend and branch, and crowns still sway and fade.
- R2. Trails, map-exit paths and crop soil have rounded corners and ends, slightly wavy edges and tufts over the border. Healthy soil fades into grey soil. Raised rows follow the rounded ends.
- R3. A grey plant breaks up from the top down into thin flakes that drift, turn and fade, and leaves a small smudge. No effect uses plain spheres; dust is soft and falling debris is small stone chips.
- R10. One grass texture carries separate small details in groups, with plain patches between them, soft large-scale color changes and worn ground where people walk. The farm is drier toward the old stones and the village greener. There are no hills, no red or gold flowers and no grey patches, and less variation where fights happen.

**Built things**
- R4. The ring stones are tapered, chipped, cracked and mossy, with varied height and lean and one or two broken. The builder for them is reusable by the forest.
- R5. The stairs open with shake, sound, dust and falling chunks of soil, and no lines.
- R6. Every house and the well have a front triangle in plaster or planks, layered and ragged thatch with a sagging ridge and patches, and small wall extras that differ by house. The house with a four-sided roof has a small triangle above its door.

**Clarity and characters**
- R7. The heading "Next goal" sits above the goal text with the red arrow beside it. A changed goal slides in with a brief highlight and the marker pulses once. The heading hides with the text.
- R8. On villagers, 🌸 Ñay, 🌧️ Yalan, 🪣 Kalnal, the deer and the statues, only the part the cone touches is lit, with a soft curved edge wider than the ground's. 🌱 Ulun and the sword stay fully lit. Walls still block light. Sunlight and house shadows are not included.
- R11. The sword stays in Ulun's grip in all five views, standing and walking, moves with the arm, and the swing has a short follow-through with a lean. Hit timing, range and arc do not change.

**General**
- R12. Work stops after one sample each of a tree, a house, an old stone and a ground patch with a path corner.
- R13. 3D pieces are built in code, randomness is seeded by cell, numbers live in `config/`, and missing art uses placeholders.
- R14. Walking and sight are blocked in exactly the same places as before.
- R15. Roofs behave near Ulun as they do now, and the goal marker always points down.
- R16. The game still runs smoothly, and Ulun is never lost behind a roof or a tree.

### Acceptance Examples

- AE1. Covers R8. Given a villager with the cone's edge crossing only the head, only one side or only the feet, that part is lit and the rest is dim.
- AE2. Covers R8. Given a villager behind a wall whose far side is visible, the villager is not lit.
- AE3. Covers R8. Given a deer outside the cone or behind a wall, it is not drawn solid. Given the cone on only its head, it appears with the head lit.
- AE4. Covers R14. Given any map before and after M4d, the list of bodies that block walking or sight is identical.

### Scope Boundaries

- Not built: new sword drawings (M6), sunlight and house shadows on characters, hills or slopes, model packs, several grass textures, changes to M4c's dialog or objectives beyond the heading.
- Considered and not built: a custom shader on each character for partial light. It repeats the sprite-shader traps in `docs/solutions/developer-experience/custom-shaders-on-sprites-and-cutouts-need-hand-made-texture-billboard-and-alpha.md`. Reconsider if the card test in KTD1 leaves visible fringes.

#### Deferred to Follow-Up Work

- The forest's standing stones, which reuse the stone builder.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **Partial light is computed in the dimming shader from a list of character cards.** Each character registers its feet, half width and height every frame. `systems/vision/vision_post.gdshader` recognises a pixel on a card by its position on that upright plane. For card pixels:
  - Angle and range are tested at the floor point seen behind the pixel, found along the view ray, so the edge crosses the body where it crosses the ground on screen. That point lies behind the feet by the pixel's height times 1.414 at the current camera pitch.
  - Walls are tested separately, by three rays from Ulun to the card's left, middle and right, cast on the CPU and blended across the card. The cone's own ray fan cannot answer this: the feet can be outside the cone while the head's floor point is inside it, and the fan has no distances there.
  - The small circle around Ulun is tested from the feet, so a neighbour stays fully lit.
  - The edge is widened and curved by config values.
  - Ulun and the sword register as always lit.

  `systems/vision/visibility.gd` holds the same math for tests, as `lit_point` already does. Governs R8.
- KTD2. **A deer appears when the cone touches any part of its drawn body.** Walls are still tested from its footprint. The fade in and out is a short dither in the picture only, so `reveal_state` keeps its meaning. Governs R8. (session-settled: user-approved — chosen over keeping the feet-only reveal rule: the reference asks for a deer lit on the head alone.) The same approval covers the fully lit neighbour in KTD1.
- KTD3. **Samples live on a small separate map, `levels/samples.txt`, added to `dev_maps`.** A `samples` flag in its companion file selects the new builders, so the real maps do not change in PR1. PR2 switches every map over and removes the flag. Governs R12. (session-settled: user-approved — chosen over changing one piece of each on the farm: he can walk around them while the farm stays as it is.)
- KTD4. **One lit, opaque ground shader replaces the flat materials.** The builder keeps its flat strips, so holes and hidden sections still work, and all of them sample one per-map mask by world position. The mask holds path, trail, soil, grey soil and worn earth, painted by a pure function that rounds corners. The shader adds edge waviness and large soft tints. It is opaque, so none of the sprite traps apply. The grey ground around the old stones moves into this shader, under paths and trails; left as a separate sheet above the ground it would cover them. Rejected: overlay decals per corner, which need many pieces and leave seams. Governs R2, R10.
- KTD5. **Ground details are two batched layers.** Flat pebbles, clover and leaves are quads just above the ground. Upright tufts and flowers reuse the sway and push of `scripts/props/crop_plants.gdshader`. Placement is a pure function of the cell and the map's ground settings in `levels/<map>.json`. Governs R10.
- KTD6. **A test records what blocks walking and sight before anything changes.** It writes out every body's cell, shape, size and layers per map and compares against a committed fixture. Governs R14.
- KTD7. **Hand positions are a config resource, `config/sword_hands.tres`.** It holds one hand point per standing picture and walking frame, in source-image pixels, with a behind-or-in-front flag. A `.tres` reloads with F5 and ships in the export, where `config/*.json` would not. Converting a pixel to the world uses the upright card's vertical axis, not the camera's up, or the grip drifts low by the camera's tilt. Governs R11.
- KTD8. **The goal heading is text in `dialog/objectives.json`.** Project rules forbid hard-coding it. Governs R7.
- KTD9. **Effects move to one module that owns dust, stone chips, flakes and smudges.** The crumble is a per-plant dissolve in the crop shader plus flake particles. Governs R3, R5.
- KTD10. **Three shared builders.** A clump mesh for trees and bushes, a thatch roof for houses and the well, and a standing stone for the ring and later the forest. Tree and bush crowns are one merged mesh each, drawn from a few seeded variants per kind, because a map holds hundreds of trees. Governs R1, R4, R6, R16.

### High-Level Technical Design

How one pixel of a character card is lit (KTD1):

```mermaid
flowchart TB
  P[Pixel on a character card] --> N{Feet inside the near circle?}
  N -->|yes| L[Lit]
  N -->|no| C{Floor point behind the pixel inside cone angle and range?}
  C -->|no| D[Dim]
  C -->|yes| W{Does the card's own ray to this side hit a wall first?}
  W -->|yes| D
  W -->|no| L
```

The yes and no branches blend over a soft band, so the result is a gradient rather than a switch.

### Assumptions

- The reference's cause for R8 matches the code: a card's pixels all resolve to the floor under the character. U1 confirms it in the running game before U2 changes anything.
- "Where fights happen" means near deer spawn points. The farm and village have none, so this only affects maps with deer.

### Open Questions

- The reference is titled "The 11 points" but has no point 9. If something was dropped, it is not in this plan. This does not block PR1.

### Risks

- **Character cards leave a fringe or catch a sliver of wall.** The card test is a thin slab, so a wall crossing it could show a faint streak. Check in U2's screenshots beside walls.
- **Frame rate.** New tree meshes, ground details and the mask add drawing. U1 records frame time on the farm and village, and U4 and U5 compare against it.
- **The ground patch sample depends on Juan Pablo's 8 images.** With placeholders, he is judging shapes and edges only.

---

## Implementation Units

| Unit | Title | Depends on |
|---|---|---|
| U1 | Safety net and screenshot tools | none |
| U2 | Partial light on characters | U1 |
| U3 | The four samples | U1 |
| U4 | Trees and bushes everywhere | U3 approved |
| U5 | Ground, paths and crop edges everywhere | U3 approved |
| U6 | Ash, dust and stone chips | U5 |
| U7 | Old stones and the stairs opening | U3 approved, U6 |
| U8 | Houses and the well | U3 approved |
| U9 | Goal indicator | U3 approved |
| U10 | Sword in hand | U3 approved |

### PR1: Light and samples

Waits on: nothing. Ends with sample screenshots and a wait for approval.

### U1. Safety net and screenshot tools

- **Goal:** Blocking is recorded as it is today, and a screenshot can put Ulun on any map, looking any way.
- **Requirements:** R14, R16, R8
- **Dependencies:** none
- **Files:** `tests/test_blocking_unchanged.gd`, `tests/fixtures/`, `scripts/autoload/screenshot.gd`, `scripts/game.gd`, `tools/dev.sh`, `tests/test_screenshot_args.gd`
- **Approach:**
  - Add the blocking snapshot test (KTD6) for farm, village, ruins and both test maps, including the states that change blocking: stairs open and collapsed.
  - Add `--map=`, `--look=` and a frame-time printout to the screenshot arguments.
  - Take "before" screenshots of a villager and a deer at the cone's edge, and note frame time.
- **Execution note:** Commit the fixture before any visual change.
- **Test scenarios:**
  - Covers AE4. The recorded bodies of each map equal the fixture.
  - Removing one rock from a test grid makes the comparison fail and names the cell.
  - `--look=` and `--map=` parse to a direction and a map name, and bad values are ignored.
- **Verification:** The suite exits 0, and the before screenshots show a whole character switching at once.

### U2. Partial light on characters

- **Goal:** The cone lights only the part of a character it touches.
- **Requirements:** R8, R13, AE1, AE2, AE3
- **Dependencies:** U1
- **Files:** `systems/vision/vision_post.gdshader`, `systems/vision/vision_system.gd`, `systems/vision/visibility.gd`, `systems/vision/enemy_reveal.gd`, `scripts/npc/villager.gd`, `scripts/enemies/deer.gd`, `scripts/enemies/deer_visuals.gd`, `scripts/props/broken_guardian.gd`, `scripts/player/ulun.gd`, `scripts/config/vision_config.gd`, `config/vision.tres`, `tests/test_visibility.gd`, `tests/test_enemy_reveal.gd`
- **Approach:**
  - Characters join one group that reports their card. The vision system pushes a fixed-size list to the shader each frame (KTD1).
  - The reveal pass adds body and head points tested as in KTD2. Linger and fog shapes stay.
  - Softness, curve, card limit and fade time are config fields.
- **Patterns to follow:** `lit_point` in `systems/vision/visibility.gd` for the mirrored math.
- **Test scenarios:**
  - Covers AE1. With the cone over only the projected head, the head sample is lit and the feet sample is dim. The same holds for one side and for the feet.
  - Covers AE2. A card behind a wall is dim even when the floor behind it is visible.
  - A card whose feet are outside the cone angle, with no wall between, lights on the part whose floor point is inside it.
  - A card half past a wall's corner is lit on the open side only.
  - A card whose feet are in the near circle is fully lit.
  - Covers AE3. A deer behind a wall or outside the cone on every sample stays unshown. A deer with only its head in the cone is shown.
  - A newly shown deer reaches full opacity within the fade time, and the daze stars still hide with a hidden deer.
  - With more characters than the list holds, the nearest to Ulun are kept.
- **Verification:** Screenshots cover head, side and feet for a villager and a deer, and a villager beside a wall with no leak or streak.

### U3. The four samples

- **Goal:** One tree, one house, one old stone and one ground patch with a path corner stand on the sample map in their final style.
- **Requirements:** R12, R1, R2, R4, R6, R10, R13
- **Dependencies:** U1
- **Files:** `levels/samples.txt`, `levels/samples.json`, `levels/README.md`, `config/debug.tres`, `scripts/level/level_builder.gd`, `scripts/level/map_companion.gd`, `scripts/props/clump_mesh.gd`, `scripts/props/tree.gd`, `scripts/props/tree_crown.gdshader`, `scripts/props/standing_stone.gd`, `scripts/props/thatch_roof.gd`, `scripts/props/house.gd`, `scripts/props/ground.gd`, `scripts/props/ground.gdshader`, `scripts/props/ground_details.gd`, `scripts/config/level_config.gd`, `scripts/config/ground_config.gd`, `config/level.tres`, `config/ground.tres`, `tests/test_tree.gd`, `tests/test_ground.gd`, `tests/test_level_builder.gd`
- **Approach:**
  - Build each sample as the real class the rest of PR2 will use, selected by the `samples` flag (KTD3).
  - The tree is a broad one. The house is a gable with a plank front. The stone is a whole ring stone with moss and cracks.
  - The patch has a path corner, a soil edge with a grey fade, tints, worn earth and each detail type.
  - Placeholders stand in for any of the 8 images that have not arrived.
- **Test scenarios:**
  - The same cell builds the same crown, stone and details; a neighbour differs.
  - A crown is one mesh and still registers for fading.
  - The mask leaves a convex tile corner uncovered and fills the tile's middle.
  - No detail is placed on a path, soil, water or building cell.
  - Without the flag, the farm builds as before.
  - Covers AE4. The blocking test still passes.
- **Verification:** Screenshots of the four samples under morning light, pale cone and gold cone, sent to Juan Pablo. Export the app so he can walk the sample map with F6.

### PR2: Everything else

Waits on: PR1, merged, and Juan Pablo's approval of the samples, both needed before this group starts. It is separate because the reference requires that stop.

### U4. Trees and bushes everywhere

- **Goal:** No tree or bush on any map looks like a ball.
- **Requirements:** R1, R16
- **Dependencies:** U3 approved
- **Files:** `scripts/props/tree.gd`, `scripts/props/clump_mesh.gd`, `scripts/props/village_props.gd`, `scripts/props/tree_crown.gdshader`, `config/level.tres`, `tests/test_tree.gd`
- **Approach:** Add the tall, young and dry shapes and bent trunks with branches. Bushes use the same clump mesh. The collider stays where it is and the trunk bends only above the sight height.
- **Test scenarios:**
  - Tall trees have stacked layers, young ones one or two tufts and dry ones no crown.
  - The fade box encloses the whole crown.
  - A map with many trees reuses crown meshes rather than building one per tree.
- **Verification:** Farm and village edge screenshots, Ulun visible behind crowns, frame time near the U1 figure.

### U5. Ground, paths and crop edges everywhere

- **Goal:** No path or field has a square corner, and the grass does not look repeated.
- **Requirements:** R2, R10
- **Dependencies:** U3 approved
- **Files:** `scripts/level/level_builder.gd`, `scripts/props/ground.gd`, `scripts/props/ground.gdshader`, `scripts/props/grey_ground.gd`, `scripts/props/ground_details.gd`, `scripts/props/crops.gd`, `scripts/level/map_companion.gd`, `levels/farm.json`, `levels/village.json`, `config/ground.tres`, `tests/test_ground.gd`, `tests/test_crops.gd`, `tests/test_map_companion.gd`
- **Approach:**
  - Switch every map except the ruins to the ground shader. The ruins keep their slab floor.
  - Draw the grey ground in the shader and remove its separate sheet (KTD4).
  - Each companion file gets ground settings for dryness, greenness, flower amount and extra worn spots. Doors, the well, field edges and exits are worn automatically.
  - Dryness rises toward the grey ground's center. Ridge ends pull in to match rounded soil.
- **Test scenarios:**
  - Worn earth appears at a house door, around the well and at an exit.
  - Detail density on the farm falls toward the old stones.
  - No detail color setting is red or gold.
  - A bad ground setting reports the file and field, and the map still opens.
  - Ridge ends stop inside a rounded field end.
  - A path cell inside the grey ring still draws as path.
- **Verification:** Long walks on both maps show no seams, squares or repeats, and villagers and the marker read clearly over the ground.

### U6. Ash, dust and stone chips

- **Goal:** Grey plants crumble into flakes, and no effect uses a sphere.
- **Requirements:** R3, R13
- **Dependencies:** U5
- **Files:** `scripts/props/effects.gd`, `scripts/props/crops.gd`, `scripts/props/crop_plants.gdshader`, `scripts/game.gd`, `config/level.tres`, `scripts/config/level_config.gd`, `tests/test_crops.gd`
- **Approach:** Move `_add_dust` into the effects module with soft dust and stone chip variants (KTD9). Add the top-down dissolve, flakes and smudge to the crumble. The deer's hit flakes are already flat quads and stay.
- **Test scenarios:**
  - A touched grey plant dissolves over the configured time, then is not drawn, and leaves one smudge.
  - Touching it again does nothing.
  - No particle emitter in a built map uses a sphere mesh.
  - Effects free themselves after they finish.
- **Verification:** Screenshots mid-crumble, during a tremor and during the secret wall opening.

### U7. Old stones and the stairs opening

- **Goal:** The ring looks ancient and the ground opens without lines.
- **Requirements:** R4, R5
- **Dependencies:** U3 approved, U6
- **Files:** `scripts/props/standing_stone.gd`, `scripts/props/rock.gd`, `scripts/level/level_builder.gd`, `scripts/game.gd`, `config/level.tres`, `scripts/config/level_config.gd`, `tests/test_level_builder.gd`, `tests/test_story_events.gd`
- **Approach:**
  - All ring cells use the standing stone. A fixed pick by cell order marks one or two as broken, so the count is never zero.
  - Fallen pieces are pictures only. A broken stump still stands above the sight height.
  - Delete the crack lines in `_open_stairs`. Soil chunks fall into the hole, then the steps rise.
- **Test scenarios:**
  - The farm ring has one or two broken stones, the same ones on every rebuild.
  - Fallen pieces add no body.
  - Opening the stairs creates no crack nodes, still sets `stairs_open` and finishes once.
- **Verification:** Screenshots of the ring and of the opening sequence.

### U8. Houses and the well

- **Goal:** No roof looks uniform, and every front triangle differs from the thatch.
- **Requirements:** R6, R15, R16
- **Dependencies:** U3 approved
- **Files:** `scripts/props/house.gd`, `scripts/props/thatch_roof.gd`, `scripts/props/well.gd`, `config/level.tres`, `scripts/config/level_config.gd`, `tests/test_level_builder.gd`
- **Approach:**
  - Both gable directions get a plaster-and-beam or plank front. The four-sided roof gets a small gable above the door.
  - Extras differ by variant and stay against the walls without new colliders.
  - Roof height and overhang stay as they are, so roofs hide no more of Ulun than now. `house_roofs_fade` stays off.
  - The well reuses the roof at a small scale, with wooden posts and diagonal supports.
- **Test scenarios:**
  - Every house variant has a front piece whose material differs from the thatch.
  - No extra adds a body outside the house's block.
  - Roof bounds are no larger than the values recorded before the change.
- **Verification:** Screenshots of each house, the farmhouse and the well, with Ulun walking behind them.

### U9. Goal indicator

- **Goal:** The goal text and the red marker read as one thing.
- **Requirements:** R7, R15
- **Dependencies:** U3 approved
- **Files:** `scripts/ui/objective_hud.gd`, `scripts/story/objective_router.gd`, `dialog/objectives.json`, `scripts/config/objective_config.gd`, `config/objective.tres`, `scripts/game.gd`, `tests/test_objective_hud.gd`, `tests/test_objective_router.gd`
- **Approach:** Add the heading with a small copy of the marker picture (KTD8). Slide, highlight and pulse run only when the text changes, not when it reappears after dialog or the menu.
- **Test scenarios:**
  - The heading shows with the text and hides when the text is empty, during a scene and in the menu.
  - A new step starts the slide and one pulse; the same step shown again does not.
  - An off-screen marker still points down.
  - The heading and the longest goal fit at 1280 x 720 without covering the hearts.
  - A missing heading in the file hides the heading and keeps the goal.
- **Verification:** Screenshots before, during and after a goal change.

### U10. Sword in hand

- **Goal:** The sword stays in Ulun's grip and the swing carries through.
- **Requirements:** R11
- **Dependencies:** U3 approved
- **Files:** `scripts/player/held_sword.gd`, `scripts/player/ulun.gd`, `scripts/config/sword_hands_config.gd`, `config/sword_hands.tres`, `scripts/autoload/config_store.gd`, `scripts/config/sword_look_config.gd`, `config/sword_look.tres`, `tests/test_held_sword.gd`
- **Approach:**
  - Mark the 25 hand points by reading the farmer pictures, then check them with a developer overlay dot in screenshots.
  - The pose takes the hand point for the shown frame (KTD7). Roll follows the hand's swing from its standing place, replacing the sway and bob settings.
  - The follow-through runs after the current sweep time. The lean tilts Ulun's card about his feet for the swing only, by turning off billboarding for those moments and facing the camera by hand.
- **Test scenarios:**
  - Each of the 25 entries exists and lies inside the picture.
  - The sword's grip projects onto the marked hand for every view and frame, including mirrored views.
  - The hit is applied on the press frame, with range and arc unchanged.
  - After the follow-through, roll, lean and billboarding return to rest.
  - Without the sword, no hand data is used and Ulun looks as before.
- **Verification:** A screenshot grid of five views, standing and four walking frames, plus a swing.

---

## Verification Contract

| Check | Command or method | Applies to |
|---|---|---|
| Scripts load | `tools/dev.sh check` | every unit |
| Tests | `tools/dev.sh test`, judged by exit status | every unit |
| Looks | `tools/dev.sh screenshot`, images reviewed | U2 to U10 |
| Frame time | U1 printout on farm and village, compared | U4, U5, PR2 |
| App | `tools/dev.sh export` | end of PR1 and PR2 |

Screenshots are the proof for how things look; tests cannot judge that.

## Definition of Done

- The reference's section 3 checklist passes.
- PR1: AE1 to AE3 screenshots and the four sample screenshots are sent to Juan Pablo, and the app is exported.
- PR2: the `samples` flag is gone, the old crown, box-stone and sphere-dust code is removed, the image requests reflect what arrived, and the app is exported.
- Each PR ends with a test list and a plain-language summary for Juan Pablo.
- No abandoned experiments remain in the diff.

## Sources & Research

- `docs/m4d-look-and-feel.md`, `docs/plans/2026-12-25-1507-feat-m4c-first-scenes-rework-plan.md`
- `docs/solutions/developer-experience/custom-shaders-on-sprites-and-cutouts-need-hand-made-texture-billboard-and-alpha.md`
- `docs/solutions/workflow-issues/test-run-verdict-is-the-exit-status.md`
- Asset requests written with this plan: `assets/requests/ground_details.md`, `assets/requests/ground_plants.md`, `assets/requests/_style_ground.md`
