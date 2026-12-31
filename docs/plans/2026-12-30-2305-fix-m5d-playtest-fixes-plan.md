---
title: "M5d Fixes - Plan"
type: fix
date: 2026-12-30
artifact_contract: ce-unified-plan/v1
product_contract_source: legacy-requirements
execution: code
origin: docs/m5d-fixes.md
---

# M5d Fixes - Plan

## Goal Capsule

- **Objective:** Everything Juan Pablo saw in the M5c playtest is fixed and ready for him to play.
- **Authority:** `docs/m5d-fixes.md` decides behavior and text. This plan decides how.
- **Stop conditions:** The light Ulun carries does not change until Juan Pablo has seen the great seal screenshot. No dialog words change. Files in `assets/incoming/` are never changed.
- **Execution profile:** One pull request.
- **Tail:** Code review, commit, push, PR, merge, export of `build/Sankuy.app`, a plain-language summary with what to test.

---

## Product Contract

### Summary

The fixes of `docs/m5d-fixes.md` sections 1 to 4 and 6 to 8, with the new eye, cloud and icon art. The six name icons planned for M6c and the 💠 scale icon come in now too.

### Problem Frame

The M5c playtest found places where the chapter looks or behaves unfinished: a well roof that vanishes, a map with flat fog and stepped edges, lights seen through the dark, a guardian that never stops turning, a flat green vision and a last image with Ulun left standing.

### Requirements

- R1. The well's roof stays solid at all times (origin section 1).
- R2. Hidden parts of the map are covered by painted clouds that drift slowly, also while the menu has the game paused, and nothing under them ever shows (section 2).
- R3. Cloud edges are puffy and irregular, open neighbouring areas join without a strip, and a merely named Siltikalun leaves no square hole (section 2).
- R4. The four places have painted icons, no icon or name covers a painted house or another, and every name stays inside the picture (section 2).
- R5. The great seal lights nothing and its crack is a thin, faint line with no halo (section 3).
- R6. The guardian turns once to where the light left it and holds until the cone touches it again (section 4).
- R7. Far from Ulun a sun plate, open or closed, is as dark as its wall, and an opened one keeps a faint gold eye only within the reach of his light (section 6).
- R8. In the vision a painted serpent's eye grows from the scale, its pupil opens onto the valley, and at the end it closes and sinks back (section 7).
- R9. The chapter ends with Ulun asleep in bed, the sword turned to the wall and the last line unanswered, whether the scene is watched or skipped (section 8).
- R10. The names Kalunuyki, Nilpauyki, Sanki, Yalan, Ñay, Kalnal and 💠 scale show their pictures instead of emoji (`assets/requests/name_icons.md`).

### Key Decisions

- The seven extra name icons join this milestone. Their files have arrived, and the request says each is used as soon as it exists. Governs R10. (session-settled: user-approved — chosen over leaving them for M6c: importing is the only work)

### Scope Boundaries

- Section 5, the guardian's other walk views, shipped with PR #43. Only the playtest remains.
- Difficulty is not adjusted after R6 until Juan Pablo has played it.
- The scale's light when cleaned and the shrine door's two eyes do not change.
- No clouds drawn in code: the painted picture has arrived. Without the file the map keeps its current flat color, with the new edges.

---

## Planning Contract

### Key Technical Decisions

- KTD1. The guardian brain stores the spot it turns to. While the light has been off for less than a new `choose_spot_seconds` (0.3) in `config/guardian.tres`, the stored spot follows the cone; after that it is fixed. `spot_moved_degrees` is removed. The turn and its sound still start after `lose_seconds`, and the crack opens only once the spot is fixed and faced.
- KTD2. A touch of light that leaves before the guardian reacts counts as the light leaving again, so it turns to the new spot (origin section 4). Today it keeps the crack open.
- KTD3. The dark-room number is converted from screen color to raw light inside the two shaders that use it, through one shared include. GDScript keeps passing and reading the same 0 to 1 value.
- KTD4. The opened plate's gold eye gets its distance fade from the brightness value the plate already receives: nothing at the dim value, growing as Ulun or the cone comes near.
- KTD5. The clouds are a shader on the existing fog layer. Time comes from the layer's own `_process`, which runs under the paused menu, so it can be tested.
- KTD6. The mask stays a plain black and white picture. The edge noise only takes the smaller of the mask here and the mask a little way off, with rounded lobes, so it can add cloud and never remove it. Any point outside every lifted outline is fully opaque.
- KTD7. A place in `library/valley.json` may name an icon file directly. The farm uses that; the other three already find theirs through their names.
- KTD8. The eye's opening is measured on the eye picture, not on the screen, so it stays on the painted pupil at any window shape. The pupil's position and size go in `config/pictures.tres`.
- KTD9. The vision gains a short `look` phase between `grow` and `open` (0.8 s), inside the extra second the origin allows.
- KTD10. The night scene gains a `[night sleep]` step in `dialog/house.txt`, before the last line. It reuses the walk to the bed and the sleeper.

### High-Level Technical Design

The guardian's turning, with R6 applied:

```mermaid
stateDiagram-v2
  WATCHING --> TURNING_AWAY: light leaves
  TURNING_AWAY --> CRACK_OPEN: spot fixed and faced
  TURNING_AWAY --> TURNING_BACK: cone touches it
  CRACK_OPEN --> NOTICING: cone touches it
  NOTICING --> TURNING_BACK: reaction time passes
  NOTICING --> TURNING_AWAY: light leaves again
  TURNING_BACK --> WATCHING: faces Ulun
  TURNING_BACK --> TURNING_AWAY: light leaves
```

The vision's phases and the end of the night scene:

```mermaid
flowchart TB
  subgraph Vision
    G[grow] --> L[look] --> O[open] --> H[hold] --> C[close] --> S[sink]
  end
  subgraph Night
    T[turn the sword, room goes dark] --> W[walk to bed and lie down] --> Q[silence] --> K[last line] --> Z[silence] --> B[black]
  end
```

### Risks

- With the number converted, a sun plate in the cone or at middle distance draws darker than today, like the other pictures. U3's screenshots check it still reads; `dark_picture_seen` is shared, so tune the plate alone if needed.
- A finer mask costs more to build each time the map opens. U7 measures it and, if opening lags, fills the mask by rows.
- The hills and grey streams outlines in `library/valley.json` overlap the edges of some open areas, so slivers of hidden land may show today. U7 tests for it and trims.
- On a very wide window the eye picture is cropped top and bottom and the pupil nearly reaches the edges. U8 screenshots 16:9, 16:10 and 21:9.
- Painted icons replace emoji in dialog, so tests that expect an emoji for one of these names need updating.

---

## Implementation Units

### U1. The well roof stays solid

- **Goal:** R1.
- **Requirements:** R1.
- **Dependencies:** none.
- **Files:** `scripts/props/well.gd`, `tests/test_fadeable.gd`.
- **Approach:** Stop registering the roof as fadeable and fix the file's comment. Tree crowns fade by dithering and stay as they are. If a screenshot shows Ulun lost behind the roof, move or raise it through `config/level.tres`.
- **Test scenarios:**
  - A built well's roof is not in the fade group.
  - A tree crown still is.
- **Verification:** Screenshots with Ulun on each side of the well, and one of him under a tree crown.

### U2. The great seal gives no light

- **Goal:** R5.
- **Requirements:** R5.
- **Dependencies:** none.
- **Files:** `scripts/props/great_seal.gd`, `scripts/config/level_config.gd`, `config/level.tres`, `tests/test_guardian.gd`.
- **Approach:** Remove the seal's lamp and its two numbers. Give its crack no halo, and move the line width beside `seal_glow_strength` in config.
- **Test scenarios:**
  - The closed seal has no light node, and its crack is visible.
  - The opened seal hides the crack.
- **Verification:** A screenshot from Juan Pablo's spot (healed guardian kneeling, Ulun looking away) and one with the seal still closed. Both go in the summary.

### U3. Sun plates as dark as their wall

- **Goal:** R7.
- **Requirements:** R7.
- **Dependencies:** none.
- **Files:** `scripts/props/sun_carving.gdshader`, `scripts/props/scale_clear.gdshader`, a new `.gdshaderinc` beside them, `tests/test_sun_carving.gd`.
- **Approach:** KTD3 and KTD4. Follow `scripts/props/stone_relief.gdshaderinc` for the include. Both `shade` and the eye glow strength are converted.
- **Test scenarios:**
  - A dark room, far and unseen: the plate receives the dim value.
  - The same value reaches the shader for an open and a closed plate.
  - Outdoors the plate receives 1.
  - The shader itself cannot be judged headless, so screenshots carry the look.
- **Verification:** Screenshots from across the shrine (no plate visible), near an opened and a closed plate (told apart), and of the clouded scale in its dark room.

### U4. The guardian turns once

- **Goal:** R6.
- **Requirements:** R6.
- **Dependencies:** none.
- **Files:** `scripts/enemies/guardian_brain.gd`, `scripts/config/guardian_config.gd`, `config/guardian.tres`, `tests/test_guardian_brain.gd`, `tests/test_guardian.gd`, `docs/spec.md` (M5, mini-boss), `docs/story-draft.md` (fight note).
- **Approach:** KTD1 and KTD2. Replace `test_moving_the_lit_spot_shuts_the_crack_and_makes_it_turn`.
- **Execution note:** Write the new brain tests first.
- **Test scenarios:**
  - With the crack open, moving the lit spot anywhere leaves it facing the same way with the crack open.
  - The spot moved 0.2 s after the light leaves changes where it ends up facing; moved at 0.5 s it does not.
  - The cone touching it and leaving again before the reaction time makes it turn to the new spot.
  - Ulun walking a full circle around it without lighting it does not turn it.
  - A strike on the open back counts; from the front or side it glances.
  - The two simulated players still win the fight.
- **Verification:** All guardian tests pass.

### U5. Ulun goes back to bed

- **Goal:** R9.
- **Requirements:** R9.
- **Dependencies:** none.
- **Files:** `dialog/house.txt`, `scripts/story/home_night.gd`, `scripts/config/home_config.gd`, `config/home.tres`, `docs/dialog-siltikalun.md`, `docs/story-draft.md`, `tests/test_house.gd`, `tests/test_chapter_flow.gd`.
- **Approach:** KTD10. The `sleep` step walks to the bedside, lies down and waits. A second configured silence sits between the last line and the fade. The approved lines and their order do not change.
- **Test scenarios:**
  - The lines come in the approved order, and Ulun is lying when the last one shows.
  - The screen is not black while the last line shows.
  - Skipping at the start and midway both end with Ulun in bed and the sword turned, then the chapter restarts once.
  - Changing map mid-scene leaves Ulun standing and the sword gone.
- **Verification:** A screenshot of the last line. The bed and the sleeper can be made out; if not, add a faint light at the bed with its strength in `config/home.tres`.

### U6. Painted icons for places and names

- **Goal:** Import the eleven pictures and place the map's icons and names well.
- **Requirements:** R4, R10.
- **Dependencies:** none.
- **Files:** `assets/requests/map_icons.md`, `assets/requests/name_icons.md`, `assets/ui/`, `scripts/library/valley_map.gd`, `scripts/ui/map_screen.gd`, `library/valley.json`, `tests/test_map_screen.gd`, `tests/test_valley_map.gd`.
- **Approach:**
  1. Run the importer on both requests.
  2. Copy `assets/ui/scale_bright.png` to `assets/ui/icon_scale.png`.
  3. Add the direct icon field (KTD7).
  4. Move the `at` points off the painted houses and keep every pin inside the picture when laying out.
- **Test scenarios:**
  - With every flag set, each of the four places shows a picture and no emoji.
  - At 1280×720 and 1600×1000 every icon, name and Ulun's marker is inside the picture and none overlap.
  - A place with an icon name that has no file falls back to the pin emoji.
- **Verification:** Screenshots of the map and of one dialog line with each new name icon, checked at text size.

### U7. Clouds over the map

- **Goal:** R2, R3.
- **Requirements:** R2, R3.
- **Dependencies:** U6, so outlines and icons are judged together.
- **Files:** `assets/requests/map_clouds.md`, `assets/textures/`, `systems/vision/map_fog.gdshader`, `scripts/ui/fog_layer.gd`, `scripts/ui/map_screen.gd`, `scripts/config/menu_config.gd`, `config/menu.tres`, `library/valley.json`, `tests/test_map_screen.gd`.
- **Approach:**
  1. Import the cloud picture and check it tiled 2×2.
  2. Draw two layers of it at different sizes and speeds, both fully opaque (KTD5).
  3. Cut the edges per KTD6, with a finer mask. Mask size, layer sizes, speeds and lobe size are config.
  4. The cut between cloud and picture starts above the mask's half value; today's soft edge lets a little picture through outside the outline.
  5. Keep the grey streams whole: they are thin lines, so the edge offset must stay under half their width, or their `line_width` grows.
  6. Overlap the outlines of farm, village, river and wood, and round the bay around Siltikalun.
  7. Trim open outlines off the hills and streams.
- **Test scenarios:**
  - Before `seen:shrine_scale`, no clear mask pixel falls inside the hills outline or a stream's width.
  - With both neighbours open, the points between farm and village, village and river, and river and wood are clear.
  - After `seen:shrine_scale`, every point along each stream stays clear after the edge offset.
  - With Siltikalun only named, its spot is still cloud.
  - The drift value advances while the tree is paused.
  - Without the cloud picture the map opens with the flat color.
- **Verification:** Screenshots at a new game, mid-chapter before the vision (at two moments of the drift) and fully open. No straight or stepped edge, no hills or streams showing.

### U8. The serpent's eye

- **Goal:** R8.
- **Requirements:** R8.
- **Dependencies:** none.
- **Files:** `assets/requests/vision_eye.md`, `assets/illustrations/`, `scripts/ui/full_picture.gd`, `scripts/ui/vision_picture.gdshader`, `scripts/config/pictures_config.gd`, `config/pictures.tres`, `tests/test_full_picture.gd`.
- **Approach:** KTD8 and KTD9.
  - The eye covers the screen, cropped and never stretched, and grows from the scale as the green does now.
  - The opening starts in the painted pupil's shape and widens until the valley fills the screen. The valley fades in over its first moments, so there is no jump from black.
  - The iris tightens a little as the pupil opens, and a soft light crosses it. No blink. Their strengths are in `config/pictures.tres`.
  - Without the picture the green stays. The memory is untouched.
- **Test scenarios:**
  - The phases come in order, with `look` before `open`.
  - With the picture the shader gets the eye and the pupil's numbers; with an empty picture folder it gets none.
  - The valley's own animation clock still starts as the pupil opens, not during `look`.
  - Skipping removes the picture at once.
- **Verification:** Screenshots at the start, half open, open and closing, at three window shapes.

---

## Verification Contract

| Gate | How | Applies |
|---|---|---|
| No script errors | `tools/dev.sh check` | after every unit |
| Tests | `tools/dev.sh test`, judged by exit status | after every unit |
| Looks | `tools/dev.sh screenshot`, or a capture script for mid-scene states | the screenshots named in U1 to U8 |
| Export | `tools/dev.sh export` | at the end |

---

## Definition of Done

- R1 to R10 hold, and each item of origin section 9 is covered by a test or a screenshot, or listed for Juan Pablo's playtest.
- The great seal screenshots are in the summary, and the carried light is unchanged.
- The four request files used here are marked done.
- No file in `assets/incoming/` changed, and no abandoned code is left in the diff.
