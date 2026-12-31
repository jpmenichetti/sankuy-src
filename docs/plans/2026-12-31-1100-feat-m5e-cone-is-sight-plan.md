---
title: M5e, the cone is what Ulun sees - Plan
type: feat
date: 2026-12-31
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# M5e, the cone is what Ulun sees - Plan

## Goal Capsule

- **Objective:** A new player understands that the cone is what Ulun sees, not a light coming from the sword.
- **Means:** Out-of-focus world outside the cone, people who blur and vanish, a first scene that teaches looking, and name icons above people (KTD1 to KTD5).
- **Authority:** `docs/m5e-sight.md` wins over this plan. `docs/spec.md` and `CLAUDE.md` come next.
- **Stop conditions:** Stop and ask if a change would alter the cone's shape, reach or colors, or need new dialog text or new images.
- **Delivery:** One branch, one commit per unit. No push or pull request without Juan Pablo asking.
- **Finish:** Tests and checks pass, the .app and Windows .exe are exported, and Juan Pablo gets a test list.

---

## Product Contract

### Summary

Build the four changes in `docs/m5e-sight.md` sections 1 to 4 and update the documents in section 5.

### Problem Frame

Playtesters read the cone as light from the sword. Outside it the world only dims, people never disappear, and nothing before the sword shows that Ulun sees only where he looks.

### Requirements

The source sections are the full text of each requirement, including their *(detail)* values.

- R1. People who aren't enemies are clear in the cone, a blurry pale shape when nearby outside it, and hidden when far or behind a wall (`docs/m5e-sight.md` section 1).
- R2. The world outside the cone is out of focus and paler, with three blur strengths to compare (section 2).
- R3. A new game starts at Ulun's door with `farm_ulun_morning`, hints teach looking then moving, and he can't leave for the village before talking to 🌸 Ñay (section 3).
- R4. Named people show icon and name when close and in the cone, and each speaker's icon flies to the bubble the first time (section 4).
- R5. `spec.md`, `m7-opening.md`, `dialog-intro.md`, `dialog/farm.txt` and `levels/README.md` match what was built (section 5).

### Scope Boundaries

- Cone color inside the cone stays as it is (section 7).
- Saving "met" flags to disk is M6a.
- Considered and not built: removing the old walk-in mechanism (`intro_from`), which the new opening reuses.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **World blur lives in the existing full-screen pass.** `systems/vision/vision_post.gdshader` samples the screen texture's blurred mip levels, with the level set by how unseen the pixel is and how far it is from Ulun. No second render pass, so it stays cheap. A small blur near Ulun also keeps his halo small.
- KTD2. **A person is two pictures.** The sharp picture drops its pixels outside the cone. A blurred, paler copy of the same frame is drawn over the dimming with the opposite alpha. This gives the per-pixel "part clear, part blurry" split, and the post pass never dims the blurry copy twice. Both use the same cone math as the dimming, moved to a shared shader include.
- KTD3. **Presence is decided per person on the CPU.** A new `systems/vision/people_reveal.gd` sets how present each person is (distance fade and walls) and whether they are forced clear (talking). It covers the `npcs` pictures, drinking deer and deer that have left the `enemies` group. Villagers never join `enemies`.
- KTD4. **"Forced clear" covers the talking villager and the current speaker only while present.** Ñay's first shout then needs no special case: she is about 20 tiles away, so she stays hidden.
- KTD6. **Draw order.** Dimming pass, then the blurry copies, then fog shapes, arcs and the spirit, so the spirit and enemy signals are never covered.
- KTD5. **Name labels, the first-time pop and hints are HUD controls.** They are never touched by the blur, and their memory is story flags (`met:<id>`), which M6a will save.

### Assumptions

- Ñay's icon pops on her first line of `farm_nay_intro`, which is the scene's second line.
- Ulun "steps outside and looks at his field" by walking one tile down from his door and turning away from Ñay.
- Her repeated shout is a new scene, `farm_nay_call`, with the same approved line.
- The old-stones area and the ground before the village exit are the two places that trigger the shout.
- Night and dark-room dimming stay; morning is 0.25, overcast and dusk 0.35.
- Blur starts at medium. F4 switches soft, medium and strong with dev tools on.

### High-Level Technical Design

```mermaid
flowchart TD
  scan[vision_system scan] --> post[post pass: blur, pale, dim the world]
  scan --> people[people_reveal: presence and forced clear]
  people --> sharp[sharp picture: kept where the cone falls]
  people --> soft[blurry copy: drawn where it does not]
  sharp --> post
  post --> soft
  soft --> hud[HUD: labels, icon pop, hints, marker, bubble]
```

### Risks

- Mip-level blur can look blocky at the strong setting. Sample several taps and check screenshots.
- A custom shader on a sprite loses billboard, modulate and texture binding (`docs/solutions/developer-experience/custom-shaders-on-sprites-and-cutouts-need-hand-made-texture-billboard-and-alpha.md`). Cover all three and compare screenshots beside Ulun.
- Judge every test run by exit status (`docs/solutions/workflow-issues/test-run-verdict-is-the-exit-status.md`).

---

## Implementation Units

### U1. The world outside the cone

- **Goal:** R2.
- **Files:** `systems/vision/vision_post.gdshader`, `systems/vision/vision_system.gd`, `scripts/config/vision_config.gd`, `config/vision.tres`, `scripts/config/time_of_day_config.gd`, `config/time_of_day/*.tres`, `scripts/autoload/dev_keys.gd`, `project.godot`, `scripts/game.gd`, `tests/test_vision_system.gd`, `tests/test_time_of_day.gd`, `tests/test_dev_keys.gd`
- **Approach:** KTD1. Desaturation 0.35. A per-preset `paleness` lifts the outside toward a light tone, zero for night and dark rooms. The blur's edge is wider than the tint's, so focus is lost gradually.
- **Test scenarios:**
  - Each preset pushes its dimming and paleness; night and interior keep their dimming and have no paleness.
  - F4 cycles soft, medium, strong and pushes a larger blur each step; it does nothing with dev tools off.
- **Verification:** Screenshots by day, at dusk, at night and in the shrine show blur without a bright halo, and paths and walls are recognizable.

### U2. People who blur and vanish

- **Goal:** R1.
- **Dependencies:** U1.
- **Files:** `systems/vision/people_reveal.gd`, `systems/vision/person_picture.gd`, `systems/vision/person_sharp.gdshader`, `systems/vision/person_soft.gdshader`, `systems/vision/cone_math.gdshaderinc`, `scripts/npc/villager.gd`, `scripts/npc/villager_recolor.gdshader`, `scripts/enemies/deer.gd`, `scripts/enemies/deer_visuals.gd`, `scripts/props/drinking_deer.gd`, `config/vision.tres`, `tests/test_people_reveal.gd`
- **Approach:** KTD2, KTD3, KTD4. Changes fade over `reveal_fade_seconds`. A hidden person is not drawn and casts no shadow. A followed Kalnal never drops below a blurry shape.
- **Test scenarios:**
  - A villager 5 tiles behind Ulun is blurry, at 11 tiles partly faded, at 13 hidden.
  - A villager in the cone behind a wall is hidden.
  - A villager in the cone within reach is clear; turning away fades rather than switches.
  - A talking villager stays clear while Ulun looks away; a speaker 20 tiles off stays hidden.
  - A followed Kalnal behind a wall or far away is still a blurry shape.
  - A healed deer follows these rules; a poisoned one keeps the enemy rules.
  - No villager is in the `enemies` group.
- **Verification:** Screenshot of a village with people inside, near outside and far.

### U3. The first minute

- **Goal:** R3.
- **Dependencies:** U1, U2.
- **Files:** `levels/farm.txt`, `levels/farm.json`, `scripts/level/map_companion.gd`, `scripts/level/map_loader.gd`, `scripts/game.gd`, `scripts/story/opening.gd`, `scripts/ui/control_hints.gd`, `scripts/ui/dialog_box.gd`, `scripts/config/level_config.gd`, `config/level.tres`, `dialog/farm.txt`, `docs/dialog-intro.md`, `dialog/objectives.json`, `tests/test_opening.gd`, `tests/test_intro_flow.gd`, `tests/test_dialog_matches_approved.gd`
- **Approach:**
  1. Black screen, then the cone opens like an eye (`openness`) at the door, then the step outside.
  2. Companion additions: `start_look`, triggers with `repeat`.
  3. The village exit and `field_too_early` wait for `seen:farm_nay_intro`. The level's invisible outer wall already stops him at a closed exit.
  4. A speaker off screen puts the bubble at that edge.
- **Test scenarios:**
  - A new game starts by the door with `openness` rising from 0 and plays `farm_ulun_morning`, with no talk starting by itself after it.
  - Ñay is hidden during her shout and becomes blurry, then clear, as Ulun walks to her.
  - The exit does not travel before the talk, and does after.
  - Entering the old stones or the exit ground before the talk repeats the shout, again on a second entry.
  - The look hint shows first, then the move hint; each leaves once done; neither returns.
- **Verification:** Screenshots of the opening and the shout.

### U4. Icons above people

- **Goal:** R4.
- **Dependencies:** U2, U3.
- **Files:** `scripts/ui/name_labels.gd`, `scripts/ui/icon_pop.gd`, `scripts/ui/talk_prompt.gd`, `scripts/ui/objective_hud.gd`, `scripts/ui/dialog_box.gd`, `scripts/game.gd`, `scripts/config/npc_config.gd`, `config/npc.tres`, `config/dialog.tres`, `scripts/config/dialog_config.gd`, `tests/test_name_labels.gd`
- **Approach:** KTD5. In talk range the label and the prompt are one bubble, "icon Name · Talk". The marker moves above whichever is on its target.
- **Test scenarios:**
  - A named villager in the cone within 4 tiles has a label; looking away or walking off removes it.
  - No label above a blurry, hidden or unnamed villager.
  - In talk range one bubble shows icon, name and Talk; a blurry villager in talk range shows plain "Talk".
  - The marker sits above the label.
  - Each speaker pops once; a second scene does not repeat it; interact ends it early.
  - The hidden Ñay does not pop on her shout and does in `farm_nay_intro`.
  - Kalunuyki's icon starts at the sword's eye.
  - The bubble's speaker icon is larger than the icons in the text.
- **Verification:** Screenshots of a label, the joined prompt with the marker, and a pop.

### U5. Documents and build

- **Goal:** R5 and the milestone's closing steps.
- **Dependencies:** U1 to U4.
- **Files:** `docs/spec.md`, `docs/m7-opening.md`, `levels/README.md`, `docs/m5e-sight.md`
- **Approach:** Update the documents, the on-screen "M5c" label to M5e, export both builds and compare frame time with `main`.
- **Test expectation:** none -- documents and packaging.

---

## Verification Contract

- `tools/dev.sh check` and `tools/dev.sh test` exit 0.
- `tools/dev.sh screenshot` views of each unit are looked at, not only saved.
- The screenshot tool's frame time is within 1 ms of `main` in the village.
- `tools/dev.sh export` and `export-windows` succeed.

## Definition of Done

- Every check in `docs/m5e-sight.md` section 6 that a machine can verify is covered by a test or screenshot, and the rest are on Juan Pablo's test list, including the Windows speed check and 10 minutes of play at the chosen blur.
- R5 documents are updated, including section 6 of `spec.md` and its new M5e entry.
- No abandoned experiments remain in the diff.
