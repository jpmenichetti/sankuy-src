---
title: "M5c Fixes - Plan"
type: fix
date: 2026-12-28
artifact_contract: ce-unified-plan/v1
product_contract_source: legacy-requirements
execution: code
origin: docs/m5c-fixes.md
---

# M5c Fixes - Plan

## Goal Capsule

- **Objective:** Fix the seven things Juan Pablo saw after M5b, in one round and one PR.
- **Authority:** `docs/m5c-fixes.md` decides behavior and text. This plan decides how.
- **Stop conditions:** The guardian's walk stops at the side view until Juan Pablo approves it. No dialog or library text beyond the approved lines.
- **Tail:** Code review, commit, push, PR, merge, export of `build/Sankuy.app`, plain-language summary.

## Product Contract

### Summary

Seven fixes, all from `docs/m5c-fixes.md` (sections 1 to 7). Its section 8 is the acceptance list.

### Requirements

- R1. While Ulun sits, the carried sword leans beside him and is never also in his hand; it does not take the cone (origin section 1).
- R2. The dialog bubble points at the speaker and does not cover them, in every scene; an unnamed villager's line points at the villager Ulun talks to (section 2).
- R3. The library shows Kalunuyki as the spirit in plain robes and gives Nilpauyki its own entry, just before Kalunuyki, with the approved text (section 3).
- R4. Kalnal sits on the bank with nothing buried, or stands on it at floor level until `kalnal_sit.png` arrives (section 4).
- R5. `house_sword_to_wall` gains the three approved lines, word for word (section 5).
- R6. The guardian steps with 4-frame walk pictures where a sheet exists; only the side sheet is requested now (section 6).
- R7. In dark rooms every listed flat picture is dark far from Ulun and clear when the cone touches it, with the glows of section 7 kept.

### Scope Boundaries

- The other four guardian walk sheets wait for Juan Pablo's approval of the side one. The code accepts them when they arrive.
- The laughter sound stays an observation.

## Planning Contract

### Assumptions

- The pictures of the resting sword and of the dark-room rule need no new art.
- A new line by Kalunuyki in the house is voice only, like the line already there.

### Key Technical Decisions

- KTD1. Ulun owns the resting sword: a `LeaningSword` he shows only while `resting` and while he would otherwise hold the sword. Nothing points `vision.target` at it, so the cone is untouched. Its offset goes in `config/rest.tres`; the lean reuses `home.sword_lean_degrees`.
- KTD2. The bubble's keep-clear area always contains the speaker. Extra figures (spirit, Ulun, guardian) form a wider area that is used only when the bubble fits above or below it. This gives speaker-first priority without scene-specific code.
- KTD3. A speaker's node is resolved as: the villager being talked to when its id matches, else the nearest villager with that id, else Ulun.
- KTD4. Library pictures are copies in `assets/illustrations/` under new names (`library_nilpauyki.png`, `library_kalunuyki_spirit.png`), so re-importing `library_portraits` cannot overwrite them.
- KTD5. The night scene's `turn` part is split into `get_up` and `turn`, so Ulun's line falls between them. The dialog file keeps the order: `lie_down`, first Kalunuyki line, `get_up`, Ulun, `turn`, last line.
- KTD6. Walk frames are optional per view (`guardian_walk_<view>_0..3.png`). With frames, the picture drives the footfall sound and a small shake, and the brain's and the old rocking's effect are skipped for that view. Walk speed and fight timing are unchanged.
- KTD7. One shared dark-room rule: every flat picture that must obey it joins a group and takes one brightness value (`show_light`). The game computes it each frame only where the carried light is on. The statues move to it and their numbers move from `config/puzzle.tres` to `config/vision.tres`.

### Risks

- A walk sheet may import at a different scale or baseline than `guardian_body_side.png`. U6 proves the alignment with a stand-in sheet before the real art exists.
- A sitting picture with legs below the floor can be hidden by the ground or water. U4 draws it pulled toward the camera, as the resting picture is.

## Implementation Units

### U1. Sword beside Ulun while he rests

- **Goal/Requirements:** R1.
- **Dependencies:** none.
- **Files:** `scripts/player/ulun.gd`, `scripts/props/leaning_sword.gd`, `scripts/game.gd`, `scripts/config/rest_config.gd`, `config/rest.tres`, `tests/test_rest.gd` (or the resting test file in `tests/`).
- **Approach:** Per KTD1. Show on sitting, hide on standing and on any other state. Forward the eye glow. Eye toward the player, drawn beside him on screen, not over his face.
- **Test scenarios:** Armed and resting: resting sword visible, hand sword hidden. Stands: only the hand sword. Not armed, or `hands_empty`: neither a resting sword. `vision.target` stays Ulun while resting. A scene played while resting and then standing leaves one sword.
- **Verification:** Screenshot at the stone and on the bed.

### U2. Bubble on the speaker

- **Goal/Requirements:** R2.
- **Dependencies:** none.
- **Files:** `scripts/game.gd`, `scripts/ui/dialog_box.gd`, `tests/test_dialog_box.gd` or the matching test file.
- **Approach:** Per KTD2 and KTD3. The speaker area uses the speaking figure (Ulun, villager, spirit, leaning sword).
- **Test scenarios:** Speaker near the top of the screen: bubble goes below, not over them. Guardian and speaker both fit: neither covered. They cannot both fit: speaker uncovered, pointer toward the speaker. Two crowd villagers, talking to the second: the bubble is over the second.
- **Verification:** Screenshot of a guardian scene line by Ulun.

### U3. Library entries

- **Goal/Requirements:** R3.
- **Files:** `library/library.txt`, `assets/illustrations/`, `docs/library.md`, `docs/spec.md` (section 5b), `docs/m4e-spirit-and-widths.md`, `assets/requests/library_portraits.md`, `tests/test_library_book.gd`, `tests/test_library_screen.gd`.
- **Approach:** Per KTD4. Add `[Nilpauyki]` before `[Kalunuyki]`, meaning "eye of the sun", with `@when seen:ruins_sword_wakes` and `@when seen:shrine_scale` texts copied from origin section 3. Replace the old no-figure rule in the four documents.
- **Test scenarios:** After `ruins_sword_wakes` both entries show, Nilpauyki first, with the first approved text only; after `shrine_scale` the second appears. Kalunuyki's picture is the spirit one and never `kalunuyki_front` or `kalunuyki_side`.

### U4. Kalnal by the river

- **Goal/Requirements:** R4.
- **Files:** `scripts/game.gd`, `scripts/npc/villager.gd`, `scripts/config/home_config.gd`, `config/home.tres`, `assets/requests/kalnal_sit.md`, `tests/` (the riverside test).
- **Approach:** Without the picture: not lowered, on the bank tile, bucket beside him. With `assets/characters/kalnal_sit.png`: a sitting picture with its own height and legs drop in config, placed at the edge and pulled toward the camera. `head_height()` returns the drawn head in both cases. The request starts from the shared style block of spec section 4 and attaches `kalnal_front.png`.
- **Test scenarios:** No picture: `lowered` is 0 and he stands on the bank. Stand-in picture: it is used, and `head_height()` is above the floor and below his standing height.

### U5. Lines before the sword turns

- **Goal/Requirements:** R5.
- **Dependencies:** none.
- **Files:** `dialog/house.txt`, `scripts/story/home_night.gd`, `scripts/game.gd`, `docs/dialog-siltikalun.md`, `docs/story-draft.md`, `tests/` (the home night test).
- **Approach:** Per KTD5. Kalunuyki's lines carry `@spirit voice`. The eye gets no glow once it faces the wall.
- **Test scenarios:** Playing the scene shows the five lines in the approved order, with Ulun lying at the first new one and standing at Ulun's. The sword faces the wall before the last line. Skipping still ends with the sword turned and the chapter restarting.

### U6. Guardian walk frames (side view first)

- **Goal/Requirements:** R6.
- **Files:** `scripts/enemies/guardian_visuals.gd`, `scripts/enemies/guardian.gd`, `scripts/config/guardian_config.gd`, `config/guardian.tres`, `tools/make_guardian_healed.gd`, `assets/requests/guardian_walk.md`, `tests/` (guardian visuals test).
- **Approach:** Per KTD6. The frame follows the step clock, two footfalls per 4-frame cycle. Front frames get the same forearm cut as the front body. The healed tool processes whatever walk frames exist. The request asks for `guardian_walk_side.png` only, attaching `guardian_body_side.png`, body and legs with no sword arm or shield, shoulder and head in place in every frame. It carries the import line `- guardian_walk_side.png: body=guardian_body_side`, so frames are placed like the still body (the default sheet import centres the head, which would shift them against the arm); each later sheet needs its own `body=guardian_body_<view>` line.
- **Test scenarios:** With stand-in frames for side: walking cycles the four textures and emits a footfall each step; standing shows the body picture; arm and shield positions match the still picture's. A view without frames rocks as today. Healed with healed frames uses them; without, the healed still picture.
- **Verification:** Run the importer through that `body=` line on stand-in sheets built from the side and front bodies and compare size and position.

### U7. One rule for flat pictures in dark rooms

- **Goal/Requirements:** R7.
- **Files:** `scripts/level/dark_pictures.gd` (new), `scripts/game.gd`, `scripts/story/shrine_rooms.gd`, `scripts/props/watching_statue.gd`, `scripts/props/broken_guardian.gd`, `scripts/props/chest.gd`, `scripts/props/altar.gd`, `scripts/props/sun_carving.gd` and `.gdshader`, `scripts/props/scale_clear.gdshader` and its script, `scripts/enemies/guardian_visuals.gd`, `scripts/config/puzzle_config.gd`, `config/puzzle.tres`, `scripts/config/vision_config.gd`, `config/vision.tres`, `tests/`.
- **Approach:** Per KTD7. Guardian body, arm, forearm, shield and shoulder stone take the value; fog shape and crack glow do not. A sun plate multiplies its stone and gold by the value and keeps a faint eye glow when opened (strength in config).
- **Test scenarios:** Dark room, far and unseen: brightness is the dim value. Cone on it: the seen value, reached over the fade time. Cone leaves: back down. Outdoors: 1. Opened plate far away keeps a non-zero eye glow; closed plate none. Guardian fog and crack unchanged by the rule.
- **Verification:** Screenshots in the ruins and the shrine, near and far.

## Verification Contract

- `tools/dev.sh check` passes after each unit.
- `tools/dev.sh test` passes (exit status is the verdict).
- Screenshots listed in the units, taken with `tools/dev.sh screenshot` or a capture script.

## Definition of Done

- R1 to R7 hold, and origin section 8's items are covered by tests or screenshots, or listed for Juan Pablo's playtest (a new player's reading of the last image, the walk art).
- `assets/requests/guardian_walk.md` and `kalnal_sit.md` exist and are named in the summary.
- No file in `assets/incoming/` changed. No abandoned code left in the diff.
