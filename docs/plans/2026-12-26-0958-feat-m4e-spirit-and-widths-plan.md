---
title: M4e Spirit and Widths - Plan
type: feat
date: 2026-12-26
artifact_contract: ce-unified-plan/v1
product_contract_source: legacy-requirements
origin: docs/m4e-spirit-and-widths.md
execution: code
---

# M4e Spirit and Widths - Plan

## Goal Capsule

- **Objective:** The player sees 👁️ Kalunuyki whenever he speaks, while nobody in the story does. No character seems to grow or shrink when turning.
- **Means:** One see-through figure drawn over the dimming (KTD1), placed beside 🌱 Ulun by a testable rule (KTD3), and one narrowing number per character for front pictures (KTD6).
- **Authority:** `docs/m4e-spirit-and-widths.md` is the reference. This plan's Requirements win over its units. KTDs win on mechanism.
- **Execution profile:** One PR. The before-and-after sheet comes first, and the figure is built while Juan Pablo looks at it.
- **Stop conditions:**
  - Do not merge before Juan Pablo approves the before-and-after sheet.
  - Never change dialog words, story order or maps.
  - Never change or delete a file in `assets/incoming/`.
  - Never show `kalunuyki_front.png` or `kalunuyki_side.png` in the game. They are for Act 3.
- **Finish:** Export the app, then hand Juan Pablo a test list and a plain-language summary. M5 waits for his playtest.

---

## Product Contract

Product Contract preservation: carried from the reference. R7 and R12 add the cases Juan Pablo confirmed during planning, and the fear flicker is deferred to M5.

### Summary

M4e adds 👁️ Kalunuyki's figure and a glow in the sword's eye while he speaks. It also narrows the front pictures of six characters.

### Problem Frame

Today 👁️ Kalunuyki is only a name and text in a bubble that points at 🌱 Ulun, so the player has no picture of who is talking. Separately, every picture is scaled to the same height, but the front pictures were drawn wider than the diagonals, so characters seem to swell when they turn to the front.

### Requirements

**How 👁️ Kalunuyki looks**
- R1. He is a semi-transparent figure, starting at about 50% opacity, with soft mist at the bottom and a slow float. The background always shows through him.
- R2. The cone never lights, dims, cuts or tints him, pale or gold.
- R3. He casts no shadow and blocks nothing: walking, sight, the sword and enemies behave as if he were not there.
- R4. He is about 15% taller than Ulun and turns the same way as Ulun, using five views mirrored for the left.
- R5. Until the images arrive, a plain pale-blue shape stands in.

**Where he is**
- R6. He rises like mist from the sword and floats behind Ulun's shoulder. If one side has no room, he uses the other.
- R7. Where neither shoulder has room, he floats straight behind Ulun.
- R8. He never covers Ulun, the person Ulun is talking to, or the speech bubble.

**When he appears**
- R9. He fades in on his first line in a scene, stays through the other speakers' lines, and fades out when the scene ends. Scenes that run on from one another count as one.
- R10. In `ruins_sword_wakes` his first two lines have only the voice and the glowing eye. The figure appears with "I am {Kalunuyki}."
- R11. He never appears outside dialog or when Ulun has no sword in hand.
- R12. While the figure shows, the bubble points at him on his lines and sits clear of both heads. A line too long to fit above goes below their feet.
- R13. The sword's eye glows softly on his lines only.
- R14. On "...Old stories grow strange in the telling.", the figure and the glow get fainter. The approved words stay exactly as they are.
- R15. One setting chooses `figure` (default), `glow` (eye only) or `off`. `off` looks exactly like today, and with `glow` the bubble also stays as it is today.

**Widths**
- R16. One adjustable number per character narrows the front pictures without changing height. Starting values: Ulun 6% (front and back, standing and walking), 🌸 Ñay 5%, 🌧️ Yalan 7%, 🪣 Kalnal 3.5%, adult villager 3.5%, child villager 4%. The deer is not changed.
- R17. Ulun's sword stays in his grip in the narrowed views.
- R18. The walking hop, the idle bob and the swing squash still work on top of the narrowing.
- R19. A sheet shows every character before and after, front next to diagonal, for Juan Pablo's approval.
- R20. The five spirit pictures get the same width check when they arrive.

**General**
- R21. New numbers live in `config/`, and the game still runs smoothly.

### Acceptance Examples

- AE1. Covers R9, R10. Given Ulun draws the sword, when 👁️ Kalunuyki says "Light. After so long... light." and "Peace, farmer. You cannot see me.", then only the eye glows. When he gives his name, the figure fades in. It stays through the collapse and "Find the sun.", then fades out.
- AE2. Covers R7. Given Ulun in the one-tile passage of the ruins, when the shrine speech plays, then the figure floats on the open floor behind him and not inside a wall.
- AE3. Covers R15. Given `off`, when he speaks, then there is no figure and no glow, and the bubble points at Ulun.
- AE4. Covers R2. Given the figure half inside the cone's edge, then no edge shows on him.

### Scope Boundaries

- Not built: the Act 3 look with broken armor, any change to his library picture (it stays the sword), and new character drawings.
- Considered and not built: a check for the sword's eye being covered or turned away. Neither happens in the game yet. The milestone that adds it extends the check in KTD5.
- If someone still looks too wide after the sheet, that front picture is redrawn, not narrowed further.

#### Deferred to Follow-Up Work

- The fear flicker, for M5. No line uses it yet, so it could not be playtested.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **The figure is a blended picture drawn after the dimming.** `docs/solutions/developer-experience/custom-shaders-on-sprites-and-cutouts-need-hand-made-texture-billboard-and-alpha.md` shows that blended things drawn before the dimming vanish and that a `render_priority` above 0 keeps them on top, untouched by the cone. His own small shader handles the picture, the turn toward the camera, the mist and the opacity. It is unlit and ignores fog. It keeps the depth test, so Ulun is always drawn in front of him. He never joins the `light_cards`, `npcs` or `enemies` groups. Governs R1, R2, R3.
- KTD2. **One word at the end of a dialog line marks how he shows.** `@spirit voice` means eye only, and `@spirit faint` means fainter. The parser already cuts `@when` and `@unless` off a line the same way, so the words and `tests/test_dialog_matches_approved.gd` do not change. Rejected: a tagged event line, because events hide the bubble and pause the scene. Governs R10, R14.
- KTD3. **A pure function picks his spot from a short list.** The list is: the shoulder away from where Ulun looks, the other shoulder, then the open floor tile next to Ulun on the side away from the camera. That last tile does not depend on where Ulun looks, so the narrow passage always has one. A spot is skipped when it is nearer the camera than Ulun, on a cell that is not open floor, off screen, or covering the other speaker. When Ulun turns, he eases to the new spot. Governs R6, R7, R8.
- KTD4. **The bubble gets an area to keep clear.** The game passes it the screen area of Ulun and the figure, and it goes above that area or, when it does not fit, below. With no area given, today's placement code runs unchanged. Governs R8, R12, R15.
- KTD5. **The dialog runner announces each shown line, and the figure listens.** The announcement carries the speaker and the `@spirit` mark. Skipped lines are not announced. The existing `scene_finished` signal ends the appearance, and it already fires only after a chain of scenes. Whether he may show is one check: the player's choice, and Ulun holding the sword. Governs R9, R11, R13.
- KTD6. **Narrowing is part of each picture's sideways scale.** The hop, bob and squash multiply onto it, and the sword's hand position already uses that scale, so the sword follows. The percentages live in `config/character_widths.tres`. Governs R16, R17, R18.
- KTD7. **The crowd's recolor shader must respect sideways scale.** `scripts/npc/villager_recolor.gdshader` rebuilds the picture's direction toward the camera and drops its sideways scale, so adult and child villagers would ignore the narrowing. The fix also lets their idle bob widen them slightly, as it does for the named villagers. Governs R16, R18.

### High-Level Technical Design

When the figure and the glow show, for `figure`:

```mermaid
stateDiagram-v2
  [*] --> Hidden
  Hidden --> EyeOnly: his line, marked voice
  Hidden --> Shown: his line, no mark
  EyeOnly --> Shown: his line, no mark
  Shown --> Fainter: his line, marked faint
  Fainter --> Shown: next line
  Shown --> Fading: scene chain ends
  Fainter --> Fading: scene chain ends
  EyeOnly --> Hidden: scene chain ends
  Fading --> Hidden: fade done or map changes
```

The glow is separate from these states: it is on only while one of his own lines is on screen.

How his spot is picked (KTD3):

```mermaid
flowchart TB
  A[Shoulder away from the look] --> A1{Fits?}
  A1 -->|yes| P[Float there]
  A1 -->|no| B[Other shoulder]
  B --> B1{Fits?}
  B1 -->|yes| P
  B1 -->|no| C[Open tile away from the camera]
  C --> C1{Fits?}
  C1 -->|yes| P
  C1 -->|no| D[First spot that hides nobody]
  D --> P
```

### Risks

- **Long lines at 1280 x 720.** By estimate, the longest shrine line barely fits above or below the two figures. U5 checks every Kalunuyki line at that size. If one fits nowhere, use the side with more room and tell Juan Pablo.
- **Walls near the camera can hide his lower body.** They are one tile tall and he is about 1.6, so his face stays visible. The corridor and altar screenshots check this.
- **Two existing tests expect an un-narrowed Ulun.** `tests/test_ulun.gd` and `tests/test_held_sword.gd` need the new width in their expected values. No other expectation should change.

---

## Implementation Units

### U1. Narrow the front pictures

- **Goal:** Each character's front picture has its own narrowing number.
- **Requirements:** R16, R17, R18, R21
- **Dependencies:** none
- **Files:** `scripts/config/character_widths_config.gd`, `config/character_widths.tres`, `scripts/autoload/config_store.gd`, `scripts/player/ulun.gd`, `scripts/npc/villager.gd`, `scripts/npc/villager_recolor.gdshader`, `tests/test_character_widths.gd`, `tests/test_ulun.gd`, `tests/test_held_sword.gd`, `tests/test_config_store.gd`
- **Approach:**
  - Store percentages, as in the reference table, limited to 0 to 15. Include a spirit entry that starts at 0 (R20).
  - Ulun narrows on `front`, `back` and their walking pictures. Villagers narrow on `front` only.
  - Look villagers up by the same picture name they already use, so an unknown name means no narrowing.
  - Fix the recolor shader as in KTD7.
- **Patterns to follow:** `scripts/config/sword_hands_config.gd` for the config, and the scale code in `_update_sprite` in `scripts/player/ulun.gd`.
- **Test scenarios:**
  - Ulun standing at the front is 6% narrower and the same height. His side and diagonals are unchanged.
  - Ulun walking at the back is narrowed in all four pictures.
  - During the hop and the swing squash, the sideways scale is the narrowing times the squash.
  - The sword's grip lands within half a pixel of the marked hand in the narrowed front and back views, standing and walking.
  - Each named villager and both crowd designs get their own number at the front, and none on a diagonal.
  - A deer's scale is unchanged.
  - A value of 40 is clamped to 15 and reported.
  - Reloading the configs changes a standing villager's width.
- **Verification:** A screenshot shows a crowd villager visibly narrower with an exaggerated value. The headless tests cannot see the shader fix.

### U2. Before-and-after sheet

- **Goal:** Juan Pablo can judge every width on one picture.
- **Requirements:** R19, R20
- **Dependencies:** U1
- **Files:** `tools/width_sheet.gd`, `tools/dev.sh`, `CLAUDE.md`
- **Approach:**
  - Add `tools/dev.sh widths <path.png>`, which draws one labelled row per character: front before, front after, and diagonal. Ulun gets a second row for his back.
  - Read the numbers from the config, so a tuned value can be redrawn at once.
  - Include the spirit's row when his pictures exist.
  - Add in-game screenshots of Ulun with the sword at the front and back.
- **Execution note:** Send the sheet to Juan Pablo as soon as it exists, then carry on with U3. Merging waits for his answer.
- **Test expectation:** none -- a developer tool whose output is judged by eye.
- **Verification:** The sheet shows all six characters with readable names, and no face looks squeezed.

### U3. Marks on dialog lines

- **Goal:** The game knows which line is showing, who says it and how the spirit should look.
- **Requirements:** R9, R10, R14
- **Dependencies:** none
- **Files:** `scripts/dialog/dialog_parser.gd`, `scripts/dialog/dialog_runner.gd`, `dialog/ruins.txt`, `docs/spec.md`, `tests/test_dialog_parser.gd`, `tests/test_dialog_runner.gd`
- **Approach:**
  - Add `@spirit voice` and `@spirit faint` beside the existing line endings (KTD2).
  - Mark two lines in `ruins_sword_wakes` with `voice` and one with `faint`.
  - Announce each shown line (KTD5).
  - Describe the mark in the spec's dialog format section.
- **Test scenarios:**
  - A marked line keeps its text without the mark, and the mark works together with `@when` in either order.
  - An unknown mark is an error naming the file and line.
  - The runner announces each shown line once with its speaker and mark.
  - Skipping a scene announces none of the skipped lines.
  - `tests/test_dialog_matches_approved.gd` passes with no edit.
- **Verification:** The dialog files load with no messages.

### U4. The figure and his spot

- **Goal:** A see-through figure can be shown, placed, turned and faded.
- **Requirements:** R1, R2, R3, R4, R5, R6, R7, R8, R21, AE2, AE4
- **Dependencies:** U1
- **Files:** `scripts/spirit/spirit_figure.gd`, `scripts/spirit/spirit_place.gd`, `scripts/spirit/spirit.gdshader`, `scripts/config/spirit_config.gd`, `config/spirit.tres`, `scripts/autoload/config_store.gd`, `assets/requests/kalunuyki.md`, `tests/test_spirit_figure.gd`, `tests/test_spirit_place.gd`
- **Approach:**
  - Config holds the three-way choice, opacity, faint opacity, height share, mist, float, fade times, shoulder distance, and glow size, strength and color. Cap opacity below solid, so R1 always holds. An unknown choice becomes `figure` and is reported.
  - Load `kalunuyki_spirit_<view>.png`. A missing diagonal uses the side picture, a missing back uses the back diagonal, and with no front picture the pale-blue shape stands in.
  - While fading in, he moves from the sword hand to his spot.
  - Follow Ulun's drawn position between physics ticks, so the figure does not jitter.
  - Note in `assets/requests/kalunuyki.md` that the armored pictures are for Act 3 only.
- **Patterns to follow:** `scripts/npc/villager_recolor.gdshader` for facing the camera, `scripts/enemies/deer_visuals.gd` for drawing over the dimming, and `Facing` for the views.
- **Test scenarios:**
  - On open ground with Ulun looking right, he floats at the left shoulder, and the mirror case holds.
  - With a wall on the preferred side, he takes the other shoulder.
  - Covers AE2. At both cells of the shrine trigger in the ruins, for all eight look directions, his spot is open floor and not nearer the camera than Ulun.
  - A person standing at the preferred shoulder moves him to the other side.
  - Every spot returned for all eight look directions is no nearer the camera than Ulun.
  - The figure tree holds no physics body, casts no shadow, and is in none of the groups in KTD1.
  - His draw priority is above the dimming's, and an opacity of 1.0 in the config is clamped.
  - With no spirit pictures the stand-in shows, and the armored pictures are never loaded.
- **Verification:** Screenshots with the figure across the cone's edge, in pale and gold light, in the ruins and in the morning (AE4).

### U5. Showing him in the scenes

- **Goal:** He appears, glows, fades and shares the screen with the bubble as the reference describes.
- **Requirements:** R8, R9, R10, R11, R12, R13, R14, R15, AE1, AE3
- **Dependencies:** U3, U4
- **Files:** `scripts/game.gd`, `scripts/player/held_sword.gd`, `scripts/config/sword_look_config.gd`, `config/sword_look.tres`, `scripts/ui/dialog_box.gd`, `tests/test_spirit_scenes.gd`, `tests/test_held_sword.gd`, `tests/test_dialog_box.gd`
- **Approach:**
  - Connect the figure to the runner's signals (KTD5) and remove it at once on a map change.
  - Add the eye glow to the held sword, with the eye's place on the picture in the sword's config. It is drawn over the dimming like the figure.
  - Give the bubble its clear area and the below-the-feet placement, with its pointer turned up (KTD4).
  - Make `--play` wait for scene events, so a screenshot can reach lines after the sword is drawn.
- **Test scenarios:**
  - Covers AE1. In the real game, the figure is hidden on his first two lines, visible from his name, still there during the collapse, and gone after `ruins_guide`. Both the Take it and the Leave it paths behave this way.
  - The glow is on during his lines and off during Ulun's lines, choices and events.
  - On the "Old stories" line the figure and glow are fainter, and the next line restores them.
  - Skipping a scene from its first line never shows him.
  - Without the sword he does not show, even on his own line.
  - Covers AE3. With `off` there is no figure or glow, and the bubble's position equals the position from the unchanged code. With `glow` only the eye shows.
  - Changing the choice and reloading during a scene takes effect.
  - At 1280 x 720, the bubble for every approved Kalunuyki line overlaps neither figure's head.
  - A bubble that does not fit above goes below with its pointer up, and one that fits stays above.
  - During his lines, enemies, walking and sight give the same results as with `off`.
- **Verification:** Screenshots of each Kalunuyki scene in all three choices, and of the shrine speech in the passage.

### U6. Pictures, export and hand-off

- **Goal:** Juan Pablo can playtest the finished milestone.
- **Requirements:** R5, R20
- **Dependencies:** U2, U5
- **Files:** `assets/requests/kalunuyki_spirit.md`, `assets/characters/`, `config/character_widths.tres`
- **Approach:**
  - If the five images have arrived, import them, redraw the width sheet with the spirit's row, and mark the request received. If not, ship with the stand-in.
  - Compare frame time with and without the figure.
  - Export the app and write the test list.
- **Test expectation:** none -- import, measurement and packaging of behavior tested above.
- **Verification:** The exported app shows the figure, and the reference's "Done when" list is checked line by line.

---

## Verification Contract

| Check | Command or method | Applies to |
|---|---|---|
| Scripts load | `tools/dev.sh check` | every unit |
| Tests | `tools/dev.sh test`, judged by exit status | every unit |
| Looks | `tools/dev.sh screenshot`, images reviewed | U1, U2, U4, U5 |
| Widths | `tools/dev.sh widths`, approved by Juan Pablo | U2, U6 |
| Frame time | printed by the screenshot command, `figure` against `off` | U6 |
| App | `tools/dev.sh export` | U6 |

Judge tests by exit status, as `docs/solutions/workflow-issues/test-run-verdict-is-the-exit-status.md` explains. Tests cannot judge transparency or widths, so screenshots are the proof for those.

## Definition of Done

- The reference's section 2 checklist passes.
- Juan Pablo has approved the before-and-after sheet, and any number he changed is in the config.
- `tests/test_dialog_matches_approved.gd` and `tests/test_blocking_unchanged.gd` pass with no edits.
- The five image prompts are in `assets/requests/kalunuyki_spirit.md`, and missing images do not block the milestone.
- The app is exported, with a test list and a plain-language summary.
- No abandoned experiments remain in the diff.

## Sources & Research

- `docs/m4e-spirit-and-widths.md`, `docs/story-bible.md` (who can see him, and his two looks), `docs/spec.md`
- `docs/plans/2026-12-25-2353-feat-m4d-look-and-feel-plan.md` (character lighting and hand positions)
- `levels/ruins.txt` and `levels/ruins.json`: the shrine speech triggers in a passage one tile wide.
