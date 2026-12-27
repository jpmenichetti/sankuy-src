---
title: M5 First Dungeon - Plan
type: feat
date: 2026-12-27
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
origin: docs/spec.md
execution: code
---

# M5 First Dungeon - Plan

## Goal Capsule

- **Objective:** A player can go from the village to the river, through the grey wood and 🏛️ Siltikalun, heal its guardian, take the first 💠 scale, walk home at dusk and see the last image in Ulun's house. The herd, the door, the hall and the guardian all depend on where the player looks.
- **Means:** Three rounds, each its own PR, each ending in an exported .app and a playtest (KTD1). Progress that lasts is read from story flags (KTD2). One rule stops the world during scenes, chests and rests (KTD3). The herd and the guardian are decided by plain logic that is tested without 3D (KTD6, KTD10).
- **Authority:** `docs/spec.md` (sections 3, 5, 5b and M5 in 9) and `docs/dialog-siltikalun.md`, whose lines are approved word for word. This plan's Requirements win over its units. KTDs win on mechanism.
- **Execution profile:** `ce-work` builds one round, exports the .app, lists what to test and stops. The next round starts only after Juan Pablo approves.
- **Stop conditions:**
  - Never write or change a dialog line. If a scene cannot work with the approved lines, stop and ask.
  - Never change or delete a file in `assets/incoming/`. Work on copies.
  - Never add roots or words to the Ulmanuyla dictionary, and never draw invented Ulmanuyla words on a wall.
  - Do not start a round before Juan Pablo approves the previous one.
  - Do not build the guardian's fight visuals (U12) before Juan Pablo has seen the arm test (U11).
- **Who finishes:** `ce-work` builds, verifies and exports. Juan Pablo makes the images, approves the arm test and the new objective texts, and playtests each round with a gamepad and with keyboard and mouse.

---

## Product Contract

### Summary

M5 builds the whole first chapter in three playable rounds: the river and the grey wood, then the shrine as far as the watching hall, then the guardian, the first scale and the way home. It adds heart chests, resting places, three times of day and the chapter's map updates. Saving, music and final sounds stay in M6.

### Problem Frame

The game stops when Ulun climbs out of the well with the sword. The objective says to take it to Siltikalun, but no road leads there. The two ideas the game is built on, that looking is a tool and that looking away can be the answer, have only been shown once, with a single carving and a single deer.

### Key Decisions

- **Three rounds with a playtest after each.** Same shape as M4c. (session-settled: user-approved — chosen over one build of the whole chapter.) Governs all rounds.
- **The vision and the memory are painted pictures that move in code.** (session-settled: user-approved — chosen over building both scenes in 3D.) Governs R26, R27.
- **The guardian's sword arm is a separate picture rotated in code, tested before the fight is built around it.** (session-settled: user-approved — chosen over drawing full attack poses.) Governs R22.
- **The first deer and the leader of the herd are antlered stags.** Today's deer stands in until the pictures arrive. (session-settled: user-approved — chosen over keeping one deer design.) Governs R7, R8.
- **After the last image the screen fades to black and the game starts again from the beginning,** until M6 adds the title screen. (session-settled: user-approved.) Governs R31.
- **A test-only key jumps to the start of each part of the chapter.** (session-settled: user-approved.) Governs R32.
- **The walk back out of the shrine is skipped.** After the memory, the picture fades to Ulun outside the shrine's door at dusk. The spec does not say how he gets out, and walking back through six empty rooms would slow the end. The door stays open for a player who missed the second chest. This is the plan's choice, and round 3's playtest can change it. Governs R28.
- **Healed deer stay healed when Ulun falls.** The spec says so for resting, and this plan applies it to falling too, so each new try at the herd is a little easier. Governs R8.

### Requirements

**Round 1: the river and the grey wood**
- R1. A road leaves the village on the east side toward the river. It is closed by a fence until `village_kalnal_after` has played.
- R2. At the river, in the morning light, 🪣 Kalnal waits at the crossing and `river_kalnal` always plays before Ulun can cross. Stepping stones lead to a grey far bank. Kalnal is no longer in the village once he is at the river.
- R3. The grey wood is overcast, flat, cold and foggy, with dry grey trees and a grey stream. The gold cone is easy to read.
- R4. While a scene plays, a chest opens or Ulun rests, enemies stand still and Ulun can't be hurt.
- R5. When Ulun falls, he comes back at the start of that room or fight with full hearts. Opened chests, healed deer and scenes already seen stay as they were.
- R6. New story moments use the approved lines from `docs/dialog-siltikalun.md`, with the same automatic check the intro has.
- R7. One stag stands alone first. In `wood_first_deer` the player must find it with the cone before the scene goes on. Healing it plays `wood_deer_healed`, and it runs from the sword.
- R8. In a clearing with a few thick trees, three deer attack in steps: one charges, the crash of its antlers wakes the second, and the third circles outside the cone until it joins. Two charges never start at the same instant. When all three are healed they gather, look back once and leave together. Then the shrine's door shows between the trees.
- R9. Two heart chests follow the spec's timeline and rules (section 5): one more heart each, a full refill, once only, dimmed but never hidden, and the chapter can be finished without them. Round 1 has the one in the wood, beside the path between the first stag and the herd.
- R10. Resting places follow the spec's rules (section 5). Round 1 has the green stone outside the shrine's door. `first_rest` plays the first time Ulun rests anywhere, once only, while the cone is closed. Rest is refused with an awake enemy nearby.
- R11. The map lifts its fog and shows Ulun's marker for the river, the grey wood and Siltikalun as each is first visited.

**Round 2: the shrine up to the watching hall**
- R12. The shrine's door is a stone serpent's face with two sun carvings for eyes, set far apart. It opens only when the gold cone lights both at the same moment. One eye alone opens and then shuts again when the cone leaves it. Close to the door only one fits in the cone.
- R13. A fallen block hides one eye from the place where both would fit. The player pushes it aside. No sequence of pushes can make the door impossible to open.
- R14. `shrine_door_hint` plays once, only if the player has been trying for a while.
- R15. Inside, the dungeon has six rooms: inscription, offering room, watching hall, resting room, guardian's room and sealed chamber. It has no keys, locked doors or floor switches.
- R16. The inscription is invisible until the gold cone falls on it. Then its letters fill with light. The pale cone does nothing. The third line stays dark under chisel marks, and holding the cone on it shows one faint eye mark and plays the optional scene.
- R17. The offering room has three things to look at: toys, signs of a struggle, and children's drawings. The layout leads to the drawings last. The drawings are visible in any light.
- R18. In the watching hall, statues change pose only while they are outside the cone, and never attack. First every head is raised toward the sword. Near the far door stone scrapes behind Ulun, he turns, and every blade is lifted toward the sword.
- R19. The second chest is in a niche of the watching hall, closed by a sun carving on the wall Ulun has already walked past.

**Round 3: the guardian, the scale and the way home**
- R20. The guardian turns toward whatever the gold cone lights. While Ulun looks at it, it faces him, is shielded and can't be hurt. With the cone on a wall, it turns to the lit spot and the crack in its back opens. It takes three strikes and gets faster after each.
- R21. Its stone sounds tell the player when to strike. A faint shape in the fog also shows it turning, so the fight can be won without sound.
- R22. It threatens the player who only stares: it walks toward Ulun and swings its blade after a clear warning.
- R23. `shrine_guardian_hint` plays once, only if the player is stuck. A strike on the shield glances off with a ring.
- R24. Healed, the guardian kneels in front of the seal with its hand held out. The seal's sun carving works only after that, and opens the sealed chamber.
- R25. In the chamber the player keeps the cone on the scale until the grey burns off. The water then runs clear.
- R26. The vision shows the valley from above, with hills that breathe slowly and three grey streams running in. Nobody says the hills are 🐍 Sanki.
- R27. The memory shows children with blurred faces and a young man's hands on carved letters. It never shows his face.
- R28. After the vision the cone is wider for good. After the memory the story moves to dusk, outside the shrine's door.
- R29. At dusk, in violet and pink light, the healed deer drink at the river, Kalnal waits there, two rows of 🌸 Ñay's field have green shoots, and 🌧️ Yalan has her new scene.
- R30. Ulun's farmhouse can be entered. His bed is a resting place. After both dusk talks it is night inside, and `house_sword_to_wall` plays: the sword is turned to the wall and the cone fades from gold to pale.
- R31. After the last image the screen fades to black and a new game begins with nothing kept.

**All rounds**
- R32. The test key opens each part of the chapter with the right story progress, sword and hearts. It does nothing when test tools are off.
- R33. The objective text and marker guide the player to the shrine and home again. Inside the shrine there is no marker.
- R34. Placeholder sounds use the names in `docs/music.md`, so M6 can replace them one by one.
- R35. Missing pictures never block a round. New numbers live in `config/`, places in `levels/`, and text in `dialog/`.

### Acceptance Examples

- AE1. Covers R5, R8. Given two of the herd healed, when Ulun falls, he returns to the edge of the clearing with full hearts and only the third deer is left to fight.
- AE2. Covers R9. Given the chest opened with 1 of 3 hearts left, Ulun has 4 of 4. After he falls, he still has 4 and the chest shows open.
- AE3. Covers R12. Given Ulun close to the door, sweeping the cone quickly from one eye to the other never opens it. Four tiles back, with the block moved, both light and it opens after the usual half second.
- AE4. Covers R20. Given Ulun walking in circles around the guardian with the cone on it, no strike ever hurts it.
- AE5. Covers R20, R21. Given the cone on a side wall, the guardian grinds round to face the lit spot and stops. Ulun looks back and strikes its back within its reaction time, and the first strike counts.
- AE6. Covers R10. Given a deer still awake within the rest distance, Interact at the stone does nothing to the hearts and shows no closing cone.
- AE7. Covers R18, R19. Given a player who never looks back in the hall, the second scene still plays near the far door, because Ulun turns by himself.
- AE8. Covers R30, R31. Given the last image has ended, the farm opens in the morning with no sword, 3 hearts and a fogged map.

### Success Criteria

- Every check in the spec's M5 "Done when" list passes in Juan Pablo's playtests.
- A player who has not seen the design finishes the door and the guardian with no help beyond the two hint scenes.

### Scope Boundaries

- Not built: saving, title screen, music, final sound effects and volume settings (M6), and the opening (M7).
- Considered and not built: free pushing of blocks in any direction (KTD8). A later shrine with a block puzzle would change that.
- Considered and not built: a general boss framework. There is one guardian, and each later shrine's guardian follows a different rule.
- Considered and not built: a running clock for the time of day. The story sets it.

#### Deferred to Follow-Up Work

- Walking pictures for the stag. The existing hop stands in.
- Keys, locked doors and floor switches wait for a later shrine, as the spec says.

### Open Questions

Nothing here blocks the start of round 1.

- **The new objective texts need Juan Pablo's approval** in the playtest of the round that shows them. Proposed: "Find the scale" (inside the shrine, no marker), "Go back to {Kalnal}", "Tell {Ñay} and {Yalan}", "Go home and sleep". The new prompt words are "Open", "Rest" and "Look".

#### Deferred to Implementation

- Exact map layouts, drawn by eye within the limits each unit gives and adjusted from screenshots.
- How much wider the cone gets. Start at 20 degrees (90 to 110) and tune in the round 3 playtest.
- All fight timings. The starting points are in U6 and U12.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **Three PRs, one per round.** `CLAUDE.md` requires a playtest and approval before the next step. Governs the PR grouping.
- KTD2. **Anything that lasts is a story flag, and values are worked out from flags.** Chests set `chest:<id>`, healed deer set `healed:<map>:<id>`, and the scale is `seen:shrine_scale`. Maximum hearts are the starting hearts plus the opened chests. The cone's angle is the starting angle plus one step per scale. Gold is "has the sword and its eye is not turned away". Falling or changing maps then can't lose anything, and M6 can save the chapter by saving the flags. Rejected: separate counters in `scripts/combat/health.gd` and the vision system. Governs R5, R9, R28, R30.
- KTD3. **One "world held" rule.** Today a scene only locks Ulun's controls, and a deer keeps charging. The game gets one state with several possible reasons (scene, chest, rest, map change, camera cue). While any reason is active, enemy brains and the guardian do not advance, block pushing stops and Ulun can't be hurt. Pictures and effects keep moving, and a scene can still move one animal on purpose. `_refresh_controls` in `scripts/game.gd` reads the same state. Governs R4, R9, R10.
- KTD4. **Maps change with the story through short lists in the companion file.** `time_of_day` keeps its one-word form and may also be a list of presets with `when`/`unless`, where the last passing one wins, like the objective steps. The same form serves water greyness and green crop rows. Villagers get `when`/`unless` for being present at all. These are read when a map loads, so nothing changes in front of the player, except the shrine's water, which clears during `shrine_scale`. Governs R2, R3, R25, R29, R30.
- KTD5. **Checkpoints are named rectangles in the companion file, each with a return cell.** The last one entered on this map is where Ulun returns, and with none it is the `P` tile as today. Governs R5.
- KTD6. **A herd director decides who may act, and each deer keeps its own brain.** The director is plain logic beside `scripts/enemies/deer_brain.gd`. It wakes the second deer on the first crash, and the third on the next crash or the first healing. It also wakes the next deer after a time limit, so a player who dodges without causing a crash is never stuck. It hands out charge turns with a minimum gap. Rejected: letting three normal deer hear each other, because the order would then depend on luck. Governs R8.
- KTD7. **Linked carvings count what the cone lights now, not which eyes are still open.** An eye stays open briefly after the cone leaves, so counting open eyes would let a fast sweep open the door. The group's timer runs only while every linked carving is gold and in view in the same frame. Single carvings keep today's behavior. Governs R12, R19, R24.
- KTD8. **The push block slides along a fixed track of cells.** The companion file lists the cells. Walking against the block for a moment moves it one cell along the track, and it can always be pushed back. It can't get stuck, so no reset is needed. It is a real body, so it blocks sight and walking wherever it stands. Governs R13.
- KTD9. **One scene event asks the player to look for something.** `look_for <target>` gives back only aiming, waits until the gold cone has rested on the target, and then the scene goes on. After a time limit Ulun turns to it by himself, so a scene can't hang. When the player skips the scene, the event ends at once, because skipped scenes still run their events. It serves the first stag and the scale. Governs R7, R25.
- KTD10. **The guardian is plain logic with one "crack open" state.** The crack opens only when the guardian has finished turning to a lit spot after the player looked away. It shuts when the guardian starts turning back. A strike counts only if the crack is open and Ulun is behind it. Circling it while staring therefore never works, however fast Ulun walks (AE4). The brain takes positions and what the cone lights, and returns facing, movement, sounds and results, like `deer_brain.gd`. Governs R20, R21, R22.
- KTD11. **"Behind" starts at 100 degrees, and the room must be wide.** The cone reaches 45 degrees to each side, so the guardian must be more than 45 degrees off the player's look to be unseen. From one spot, the largest angle a player can reach between the guardian's facing and themselves is then under 135 degrees. The player can improve it by walking during the guardian's reaction time. A stricter rule of about 140 degrees would make the fight impossible from a standstill. The angle is in `config/`. Governs R20.
- KTD12. **The shrine's door stands in the wood map, and everything inside is one map named `siltikalun`.** The other new maps are `river`, `wood` and `house`. The library and the valley map already wait for `visited:river` and `visited:siltikalun`. Governs R11, R15.
- KTD13. **Objects to look at, chests and resting places are interactables like the altar.** `scripts/props/altar.gd` already behaves like a villager for the prompt. The prompt gets a word of its own per object. Governs R9, R10, R17.
- KTD14. **Statues, letters and the door's face are built in code with existing stone looks.** The letters are abstract carved marks, not Ulmanuyla text, because new words need Juan Pablo's approval. The statues use pictures for their three poses when these arrive. Governs R12, R16, R18.

### High-Level Technical Design

The chapter, its maps and its times of day:

```mermaid
flowchart LR
  V[village, morning] -->|after village_kalnal_after| RV[river, morning]
  RV --> W1
  subgraph wood [wood, overcast]
    W1[First stag] --> C1[Chest 1] --> W2[Herd clearing] --> W3[Resting stone and door]
  end
  W3 -->|both eyes lit| S1
  subgraph siltikalun [siltikalun, interior dark]
    S1[Inscription] --> S2[Offering room] --> S3[Watching hall and chest 2] --> S4[Resting room] --> S5[Guardian] --> S6[Sealed chamber]
  end
  S6 -->|fade after the memory| D1[wood, dusk]
  D1 --> D2[river, dusk] --> D3[village and farm, dusk]
  D3 -->|both talks done| H[house, night]
  H --> N[Fade, new game]
```

The guardian (KTD10):

```mermaid
stateDiagram-v2
  [*] --> Kneeling
  Kneeling --> Watching: shrine_guardian_wakes ends
  Watching --> Warning: Ulun in reach
  Warning --> Watching: blade swung
  Watching --> TurningAway: cone leaves it and lights a spot
  Warning --> TurningAway: cone leaves it before the swing
  TurningAway --> CrackOpen: faces the lit spot
  TurningAway --> TurningBack: cone returns
  CrackOpen --> TurningAway: lit spot moves away
  CrackOpen --> Noticing: cone returns
  Noticing --> TurningBack: reaction time over
  TurningBack --> Watching: faces Ulun
  CrackOpen --> Struck: strike from behind
  Noticing --> Struck: strike from behind
  Struck --> Watching: strikes 1 and 2, now faster
  Struck --> Healed: strike 3
  Healed --> [*]
```

If Ulun leaves the room or falls, the guardian returns to Kneeling with no strikes. Its wake scene does not play again.

What reads the story flags (KTD2, KTD4):

```mermaid
flowchart TB
  F[Story flags] --> H[Maximum hearts]
  F --> C[Cone angle and color]
  F --> E[Which deer and chests are left]
  M[Companion file lists] --> P[Preset, water, crops, who is present]
  F --> P
  F --> O[Objective, map and library]
  J[Chapter jump key] --> F
```

### Implementation Constraints

- `scripts/game.gd` already has over 1,000 lines. New behavior goes in its own scripts (chest sequence, rest sequence, herd, guardian, full-screen pictures), and `game.gd` only connects them.
- A picture with its own shader must follow `docs/solutions/developer-experience/custom-shaders-on-sprites-and-cutouts-need-hand-made-texture-billboard-and-alpha.md`.
- Every new config file is registered in `scripts/autoload/config_store.gd`, so the reload key and its checks cover it.
- A story flag that opens or closes an exit rebuilds the whole level (`_refresh_exits`). The shrine's door and the seal therefore lead to exits or rooms with no flag of their own: the solid door is what keeps the player out. Otherwise the block, the statues or an opening animation would jump back to their start.
- Level layouts are part of the design. Each unit gives limits such as distances, and tests check them on the real map files.
- `tests/blocking.json` gains the new maps. In the existing maps only the cells this plan moves may change.

### Asset Requests

All prompts are ready in `assets/requests/`. None blocks a round.

| Request | Images | Round | Until it arrives |
|---|---|---|---|
| `chest.md` | 2, already in `assets/incoming/` | 1 | Not needed |
| `farmer_rest.md` | 1, already there under another name | 1 | Front picture lowered |
| `stag.md` | 10 | 1 | Today's deer |
| `watching_statue.md` | 3 | 2 | Stone blocks |
| `child_drawings.md` | 1 | 2 | Simple lines drawn in code |
| `guardian_views.md` | 9 (the first 3 are for the arm test) | 3 | Front picture and stone blocks |
| `scale.md` | 2 | 3 | A shape in code |
| `scale_visions.md` | 2 | 3 | The map picture, and soft shapes |

### Risks

- **The guardian may be hard to understand or to reach.** The angles leave a narrow answer (KTD11). U12 plays the fight with simple logic in tests before any polish, and its numbers are all in `config/`.
- **The rotating arm may look wrong.** U11 tests it first. The fight's logic does not depend on it. If it fails, ask for two full attack pictures instead.
- **The herd may be unfair in fog.** Charge turns with a minimum gap, warning sounds and the resting stone right after it reduce that. Round 1's playtest decides.
- **Dusk pinks can hide the gold.** Every new preset is judged from screenshots with the pale and the gold cone before the round ends.

---

## Implementation Units

| Unit | Title | Round | Depends on |
|---|---|---|---|
| U1 | Maps that follow the story, checkpoints and the held world | 1 | none |
| U2 | New times of day and a cone that can change | 1 | U1 |
| U3 | Heart chests | 1 | U1 |
| U4 | Resting places | 1 | U2, U3 |
| U5 | The river | 1 | U1, U2 |
| U6 | The grey wood and the herd | 1 | U3, U4, U5 |
| U7 | Chapter jump key and valley map | 1 | U6 |
| U8 | The two-eyed door and the block | 2 | U6 |
| U9 | Inscription and offering room | 2 | U8 |
| U10 | The watching hall | 2 | U9 |
| U11 | The arm test | 3 | none |
| U12 | The guardian | 3 | U10, U11 |
| U13 | Seal, scale, vision and memory | 3 | U12 |
| U14 | The way home and the last image | 3 | U13 |

### PR1: Round 1, the river and the grey wood

Waits on: nothing.

### U1. Maps that follow the story, checkpoints and the held world

- **Goal:** The ground rules the rest of the chapter needs, with no visible change to the intro.
- **Requirements:** R4, R5
- **Dependencies:** none
- **Files:** `scripts/level/map_companion.gd`, `scripts/level/map_loader.gd`, `scripts/level/level_builder.gd`, `scripts/npc/villager.gd`, `scripts/enemies/deer.gd`, `scripts/player/ulun.gd`, `scripts/game.gd`, `scripts/story/world_hold.gd`, `levels/README.md`, `tests/test_map_companion.gd`, `tests/test_time_of_day.gd`, `tests/test_world_hold.gd`, `tests/test_combat_scene.gd`
- **Approach:**
  - Add the companion fields of KTD4 and KTD5, with file-and-cell messages for mistakes like the existing ones.
  - Add an optional `look` (`ancient`, `house`), because the builder now takes "ancient" from the time of day and the house at night is not ancient.
  - Add an `enemies` field that gives an `E` tile an id, a look and a herd. An `E` with no entry stays today's deer.
  - Build the held world (KTD3) and use it for scenes, map changes and camera cues.
  - On a fall, respawn only deer without a healed flag.
- **Patterns to follow:** the `_read_*` checks in `scripts/level/map_companion.gd`, and the last-passing-step rule in `scripts/story/objective_router.gd`.
- **Test scenarios:**
  - A map with one preset name loads as before. With a list, the last entry whose flags pass wins, and none passing gives the first entry.
  - An unknown preset, a checkpoint outside the map and an enemy entry on a cell that is not `E` each give a message naming the file and cell.
  - A villager whose presence flags fail is not in the map and gives no prompt.
  - A deer in mid-charge stops when a scene starts and goes on when it ends, and Ulun loses no heart in between.
  - Two hold reasons at once: ending one keeps the world held.
  - Falling returns Ulun to the last checkpoint entered, and to `P` when there is none.
  - The intro flow test passes with no edit.
- **Verification:** `tests/test_intro_flow.gd` and `tests/test_blocking_unchanged.gd` pass unchanged.

### U2. New times of day and a cone that can change

- **Goal:** Overcast, Dusk and Night exist, and the cone's width, color and openness can follow the story.
- **Requirements:** R3, R10, R28, R29, R30
- **Dependencies:** U1
- **Files:** `config/time_of_day/overcast.tres`, `config/time_of_day/dusk.tres`, `config/time_of_day/night.tres`, `config/vision.tres`, `scripts/config/vision_config.gd`, `scripts/autoload/config_store.gd`, `systems/vision/ray_fan.gd`, `systems/vision/vision_system.gd`, `scripts/game.gd`, `tests/test_time_of_day.gd`, `tests/test_vision_system.gd`, `tests/test_visibility.gd`
- **Approach:**
  - Take dimming and range from the spec's table. Night is 6 tiles, shorter and not narrower.
  - Let the fan take an angle from the game (KTD2), and use more rays for a wider cone so its edges stay as fine as now.
  - Add an "openness" from 0 to 1 that closes the cone like an eye. Ulun still sees the ground right around him.
  - Gold now also needs the sword's eye not to be turned away.
- **Patterns to follow:** `set_overrides` in `systems/vision/vision_system.gd` and `config/time_of_day/interior_dark.tres`.
- **Test scenarios:**
  - Each new preset loads with the spec's dimming and range.
  - With one scale the cone is 110 degrees, and a point 50 degrees off the look is visible. With none it is not.
  - At night the range is 6 and the angle is unchanged.
  - Openness 0 shows nothing beyond the near circle, and 1 equals today's cone.
  - With the eye turned away the cone fades to pale and `is_gold` is false.
  - A wider cone never uses more rays than the limit.
- **Verification:** Screenshots of the farm in each preset, with pale and gold cones. The gold reads clearly in all.

### U3. Heart chests

- **Goal:** A chest anywhere on a map gives one heart, with the spec's animation.
- **Requirements:** R4, R9, R34, AE2
- **Dependencies:** U1
- **Files:** `scripts/props/chest.gd`, `scripts/props/chest_opening.gd`, `scripts/config/chest_config.gd`, `config/chest.tres`, `scripts/combat/health.gd`, `scripts/ui/hearts_hud.gd`, `scripts/ui/talk_prompt.gd`, `scripts/level/level_grid.gd`, `scripts/level/level_builder.gd`, `scripts/level/map_companion.gd`, `scripts/audio/placeholder_sounds.gd`, `config/sound.tres`, `scripts/game.gd`, `assets/requests/chest.md`, `tests/test_chest.gd`, `tests/test_health.gd`
- **Approach:**
  - Import `chest_open.png` as 4 frames. Frame 1 is the closed chest and frame 4 the open one.
  - Build `C` as a solid that blocks walking, not sight. Its id is required in the companion file.
  - Run the timeline from one list of times in config, on top of the held world.
  - The heart flies from the world to its place on screen, and then the hearts refill one by one.
  - Rename the prompt's fixed word to one the object gives (KTD13).
- **Patterns to follow:** `scripts/props/altar.gd` for the prompt, `scripts/props/effects.gd` for dust, and `heal_pop` in `scripts/enemies/deer_visuals.gd` for the bounce.
- **Test scenarios:**
  - Covers AE2. Opening with 1 of 3 hearts ends at 4 of 4, and after a fall it is still 4 with the chest open.
  - Pressing Interact again during and after the opening adds nothing.
  - A deer about to charge stays still for the whole opening and Ulun loses no heart.
  - The frame shown at each time of the spec's table is the right one.
  - Loading a map with the chest's flag set shows frame 4 and offers no prompt.
  - A chest without an id, or with an id used twice, gives a message.
  - With no pictures a placeholder chest opens the same way.
- **Verification:** Screenshots at the start, the middle and the end of the opening.

### U4. Resting places

- **Goal:** Ulun can close his eyes and get his hearts back.
- **Requirements:** R4, R10, AE6
- **Dependencies:** U2, U3
- **Files:** `scripts/props/resting_place.gd`, `scripts/player/rest.gd`, `scripts/config/rest_config.gd`, `config/rest.tres`, `scripts/level/map_companion.gd`, `scripts/player/ulun.gd`, `scripts/game.gd`, `dialog/wood.txt`, `assets/incoming/farmer_rest.png` (a copy), `assets/requests/farmer_rest.md`, `tests/test_rest.gd`
- **Approach:**
  - `resting_places` in the companion file names a cell and a kind: `stone`, `bench` or `bed`.
  - Copy `assets/incoming/Granjero sentado descansando.png` to `farmer_rest.png` next to it and import the copy. The original stays untouched.
  - Sequence: sit, cone closes, hearts refill, cone opens, about 3 s. The first time, `first_rest` plays while the cone is closed, and the cone opens after its last line. It needs the sword, because 👁️ Kalunuyki speaks in it. A rest without the sword does not use it up.
  - "Nearby" counts awake enemies within a distance from config. When rest is refused, the prompt does not show.
- **Test scenarios:**
  - Resting at 1 heart ends at the maximum, any number of times.
  - `first_rest` plays on the first rest with the sword and never again, at any other place either.
  - Covers AE6. With an unhealed deer inside the distance there is no prompt. With only healed deer there is.
  - Controls and enemies are held until the cone is open again.
  - Without the picture the front picture is shown lowered, and Ulun's normal picture comes back afterwards.
- **Verification:** Screenshots of the stone in the dimmed area, where it must be easy to spot, and of Ulun resting.

### U5. The river

- **Goal:** Ulun can leave the village and cross the river.
- **Requirements:** R1, R2, R6, R33
- **Dependencies:** U1, U2
- **Files:** `levels/river.txt`, `levels/river.json`, `levels/village.txt`, `levels/village.json`, `scripts/level/level_grid.gd`, `scripts/level/level_builder.gd`, `scripts/npc/villager.gd`, `dialog/river.txt`, `dialog/objectives.json`, `scripts/dialog/dialog_parser.gd`, `levels/README.md`, `tests/test_dialog_matches_approved.gd`, `tests/test_chapter_flow.gd`, `tests/test_level_grid.gd`, `tests/blocking.json`
- **Approach:**
  - Open the village's east edge on the path beside the well.
  - Add a stepping-stone tile: walkable, drawn as a flat stone in the water.
  - The trigger for `river_kalnal` covers the whole width before the crossing, so it can't be walked around.
  - Make the water move slowly and let its grey follow KTD4. The far bank is dry and grey.
  - Kalnal's place in the village and at the river use presence flags. He is at the river from `village_kalnal_after` to the end of the chapter.
  - Extend the approved-text check to `docs/dialog-siltikalun.md`, with a list of scenes that grows each round. Skip `wood_herd`, which has no lines, and match icons inside a line such as 💠.
  - Point the existing Siltikalun step at the river, then the wood, then the door.
- **Test scenarios:**
  - Before `village_kalnal_after` the east side is closed. After it, walking there opens the river map.
  - Every path from the arrival cell to the stepping stones crosses the trigger.
  - Kalnal is in the village or at the river, never in both and never in neither.
  - Every line of `river_kalnal` matches the approved text, and a changed word fails the test.
  - The objective marker leads from the farm to the village, the river and the wood.
- **Verification:** Screenshots of both banks.

### U6. The grey wood and the herd

- **Goal:** The first real fights, ending at the shrine's door.
- **Requirements:** R3, R5, R7, R8, R9, R10, AE1
- **Dependencies:** U3, U4, U5
- **Files:** `levels/wood.txt`, `levels/wood.json`, `scripts/enemies/herd.gd`, `scripts/enemies/deer.gd`, `scripts/enemies/deer_brain.gd`, `scripts/enemies/deer_visuals.gd`, `scripts/config/herd_config.gd`, `config/herd.tres`, `scripts/story/look_for.gd`, `scripts/player/ulun.gd`, `scripts/game.gd`, `dialog/wood.txt`, `assets/requests/stag.md`, `assets/requests/deer.md`, `tests/test_herd.gd`, `tests/test_look_for.gd`, `tests/test_chapter_flow.gd`, `tests/test_deer_views.gd`
- **Approach:**
  - Order along the path: first stag, chest just beside the path, clearing, resting stone, door. In this round the door is a plain closed shape.
  - `wood_first_deer` uses `look_for` (KTD9) where the stage direction says he finds it. Ulun's controls are now all on or all off, so add an aim-only state. The stag charges when the scene ends.
  - Add to the brain an asleep state, a circling state that keeps outside the cone, and permission to charge. The herd director (KTD6) sets them. A lone deer never needs permission.
  - Start with at least 1.2 s between two charges, and wake the next deer after 12 s without a crash.
  - Healed deer wait at the edge of the clearing until the last one is healed. Then all gather, look back and leave, and the camera shows the door between the trees.
  - A deer that can't reach its waiting or leaving place in a few seconds is placed there or removed while out of view.
  - A checkpoint covers the clearing's entrance, and another covers the first stag.
  - A deer's `look` picks `stag_*` pictures and falls back to `deer_*` one picture at a time.
- **Test scenarios:**
  - With the first deer awake, the others ignore footsteps. Its crash wakes the second.
  - The third keeps out of the cone while circling, and joins on the next crash or the first healing.
  - With no crash at all, all three are awake after two time limits.
  - Over a long simulated fight no two charges start closer than the gap.
  - Healing in any order ends the fight, including the third one first.
  - Covers AE1. After two healed and a fall, one deer is left, and it wakes first.
  - `look_for` waits while the cone is elsewhere, goes on after resting on the stag, turns Ulun after its time limit, and ends at once when the scene is skipped. Ulun can aim but not walk meanwhile.
  - The clearing has at least four thick trees, and every open cell can be reached.
  - The chest is in reach without crossing the clearing, and the wood can be finished without it.
- **Execution note:** Write the herd director and its tests first, with no 3D.
- **Verification:** Screenshots of the wood, the clearing with a shape in the fog, and the door between the trees.

### U7. Chapter jump key and valley map

- **Goal:** Any part of the chapter can be tested in seconds, and the map knows the new places.
- **Requirements:** R11, R32
- **Dependencies:** U6
- **Files:** `config/chapter_parts.json`, `scripts/story/chapter_parts.gd`, `scripts/autoload/dev_keys.gd`, `project.godot`, `scripts/game.gd`, `config/debug.tres`, `library/valley.json`, `CLAUDE.md`, `tests/test_chapter_parts.gd`, `tests/test_valley_map.gd`
- **Approach:**
  - `F8` opens the next part, and after the last one the first. Each part names its map, arrival and only the flags added since the part before it.
  - A jump starts from an empty story, so earlier play can't change the result. A message shows the part's name.
  - Rounds 2 and 3 add their own parts.
  - Change the label on screen from "Sankuy M4" to "Sankuy M5" and add the new key to it.
  - Give the river and Siltikalun their map names and markers, and add a grey wood area. Split the river's or the shrine's outline if the wood's trees fall inside it.
- **Test scenarios:**
  - Every part loads its map with Ulun on open floor and no messages.
  - The flags of a part equal the flags the chapter flow test has at the same point.
  - With test tools off the key does nothing.
  - Each area's fog lifts on its first visit and not before, and the marker is in the right area on every new map.
- **Verification:** A screenshot of the map after the wood.

### PR2: Round 2, the shrine up to the watching hall

Waits on: PR1, because `CLAUDE.md` requires Juan Pablo's playtest and approval of round 1 before the next one starts.

### U8. The two-eyed door and the block

- **Goal:** The door opens only for a player who steps back and lights both eyes.
- **Requirements:** R12, R13, R14, R6, AE3
- **Dependencies:** U6
- **Files:** `scripts/props/serpent_door.gd`, `scripts/props/linked_carvings.gd`, `scripts/props/sun_carving.gd`, `scripts/props/push_block.gd`, `scripts/story/stuck_timer.gd`, `scripts/config/puzzle_config.gd`, `config/puzzle.tres`, `scripts/level/level_grid.gd`, `scripts/level/level_builder.gd`, `scripts/level/map_companion.gd`, `scripts/game.gd`, `levels/wood.txt`, `levels/wood.json`, `dialog/shrine.txt`, `tests/test_linked_carvings.gd`, `tests/test_push_block.gd`, `tests/test_shrine_door.gd`
- **Approach:**
  - Carvings may share a `link` name. Each opens and shuts its own eye, and the group opens the door (KTD7).
  - Put the eyes 6 tiles apart. Both then fit in the 90 degree cone from 3 tiles back, and the test place is 4 tiles back.
  - The block stands where it hides one eye from every open cell that would show both. Moving it along its track (KTD8) clears that line.
  - `shrine_door_one_eye` plays when an eye first shuts again. The stuck timer counts only time spent near the door after that scene, starting at 45 s.
  - The mouth opens with the camera cue the first carving already uses. The opening stays for good.
- **Patterns to follow:** `scripts/props/carving_timer.gd` for the timer, `scripts/props/sealed_wall.gd` and `_reveal_cue` in `scripts/game.gd` for the opening.
- **Test scenarios:**
  - Covers AE3. Sweeping between the eyes at any speed from a close cell never opens the door.
  - On the real map, with the block at its start, no reachable cell and look direction lights both eyes. With it moved, at least one does.
  - A search over every block position and every reachable cell shows the door can always still be opened.
  - Pushing the block toward a wall, off its track or into Ulun does nothing.
  - The pale cone opens no eye.
  - The hint plays once after the time limit, and never if the door opens first.
  - Leaving and coming back after the door is open finds it open.
- **Verification:** Screenshots from close up, from behind the block and with both eyes lit.

### U9. Inscription and offering room

- **Goal:** The first two rooms of the shrine tell their story.
- **Requirements:** R15, R16, R17, R6
- **Dependencies:** U8
- **Files:** `levels/siltikalun.txt`, `levels/siltikalun.json`, `scripts/props/hidden_writing.gd`, `scripts/props/hidden_writing.gdshader`, `scripts/props/examine_spot.gd`, `scripts/props/offerings.gd`, `scripts/level/level_builder.gd`, `scripts/level/map_companion.gd`, `scripts/game.gd`, `dialog/shrine.txt`, `assets/requests/child_drawings.md`, `tests/test_hidden_writing.gd`, `tests/test_examine_spot.gd`, `tests/test_chapter_flow.gd`
- **Approach:**
  - The game tells the wall how much of each line the gold cone lights, so the test and the picture use the same answer.
  - `shrine_inscription` starts when the cone first shows the writing, and its two events fill the first and second line. The third needs the cone held on it for about 1.5 s.
  - `examine` spots in the companion file name a cell, a scene and the prompt "Look".
  - Place toys near the entrance, the struggle in the middle, and the drawings low on the wall by the way out.
  - The drawings are a flat picture on the wall that needs no gold.
  - A grey channel runs from the guardian's side under the floor, as the story says. The watching hall stays dry.
- **Test scenarios:**
  - With the pale cone, and with the gold cone elsewhere, no letter shows. With gold on a line, that line fills.
  - The scratched scene plays only after holding the cone on the third line, once, and is never required to go on.
  - Each offering scene plays from its own spot, in any order.
  - The straight way through the room passes the drawings last.
  - All lines match the approved text.
- **Verification:** Screenshots of the wall in pale and gold light, and of the room.

### U10. The watching hall

- **Goal:** Statues that move only when nobody looks, and a chest for looking back.
- **Requirements:** R18, R19, R15, R6, AE7
- **Dependencies:** U9
- **Files:** `scripts/props/watching_statue.gd`, `scripts/props/watching_hall.gd`, `scripts/level/map_companion.gd`, `scripts/game.gd`, `levels/siltikalun.txt`, `levels/siltikalun.json`, `dialog/shrine.txt`, `config/puzzle.tres`, `assets/requests/watching_statue.md`, `tests/test_watching_hall.gd`, `tests/test_chapter_flow.gd`
- **Approach:**
  - The hall holds a wanted pose. Each statue takes it at once, with a low scrape, only after it has been fully outside the cone for a moment. It is never shown between poses.
  - Heads are wanted raised once Ulun is among the statues. `shrine_watching_hall_1` plays when the cone next falls on a raised one.
  - Near the far door a scrape sounds, the world is held, the blades go up, and Ulun turns round by himself. Then `shrine_watching_hall_2` plays. If the first scene never played, it is left out from then on.
  - Statues still in the cone at that moment wait until Ulun has turned past them.
  - The niche's carving is on the wall behind him, inside the turned cone's reach but off its center, so the player finds it with a small movement. The niche is a hidden area like the corridor in `levels/ruins.json`.
  - After the hall comes the resting room with its mossy bench. Its far side is sealed in this round.
- **Test scenarios:**
  - A statue in the cone never changes pose, whatever is wanted.
  - A statue half in the cone counts as seen.
  - Covers AE7. Walking through without looking back plays the second scene and not the first.
  - Raised heads and blades point at the sword from each statue's place.
  - Ulun is never hurt in the hall.
  - The niche is not visible before the carving opens. Its chest gives a heart, and the hall can be passed without it.
  - The room count from the door to the sealed chamber is six on the finished map.
- **Verification:** Screenshots of the three poses, and of what Ulun sees right after he turns.

### PR3: Round 3, the guardian, the scale and the way home

Waits on: PR2, because `CLAUDE.md` requires Juan Pablo's playtest and approval of round 2 before the next one starts.

### U11. The arm test

- **Goal:** Decide whether a separate, rotating arm looks right before the fight uses it.
- **Requirements:** R22
- **Dependencies:** none
- **Files:** `scripts/enemies/guardian_visuals.gd`, `scripts/config/guardian_config.gd`, `config/guardian.tres`, `scripts/autoload/config_store.gd`, `tools/arm_sheet.gd`, `tools/dev.sh`, `assets/requests/guardian_views.md`, `tests/test_guardian_visuals.gd`
- **Approach:**
  - Import the first three images: body without the sword arm, arm with blade, and shield.
  - Each view has a shoulder point in config and says whether the arm is in front of or behind the body, like `config/sword_hands.tres`.
  - Draw one sheet with the arm at rest, raised, mid-swing, down and held out, and record the swing in the game.
  - Show Juan Pablo both and wait for the answer. If the images have not arrived, test with a cut-out copy of `guardian_front.png` and say so.
- **Test scenarios:**
  - The arm's shoulder stays on its marked point at every angle.
  - A flipped view mirrors the point and the angle.
  - With no pictures the stone blocks show an arm that rotates the same way.
- **Verification:** Juan Pablo has approved the arm or chosen full pictures.

### U12. The guardian

- **Goal:** A fight won by looking away.
- **Requirements:** R20, R21, R22, R23, R5, R6, AE4, AE5
- **Dependencies:** U10, U11
- **Files:** `scripts/enemies/guardian_brain.gd`, `scripts/enemies/guardian.gd`, `scripts/enemies/guardian_visuals.gd`, `scripts/config/guardian_config.gd`, `config/guardian.tres`, `config/sound.tres`, `scripts/audio/placeholder_sounds.gd`, `systems/vision/enemy_reveal.gd`, `scripts/game.gd`, `levels/siltikalun.txt`, `levels/siltikalun.json`, `dialog/shrine.txt`, `tests/test_guardian_brain.gd`, `tests/test_guardian.gd`, `tests/test_chapter_flow.gd`
- **Approach:**
  - Build the state machine above. The lit spot is where the middle of the cone meets a wall, or the end of its reach.
  - Starting numbers for the three stages: reaction time 1.4, 1.1 and 0.8 s; turning 120, 160 and 210 degrees per second; warning before a swing 1.0, 0.8 and 0.65 s.
  - Make the room at least 13 by 11 tiles, open in the middle, with plain walls on every side to light.
  - The grinding sound lasts exactly as long as the turn, so silence means the crack is open. `guardian_step`, `guardian_hit` and `shield_ring` cover the rest.
  - The crack glows only while it is open. A turning guardian counts as moving, so its fog shape shows (R21).
  - A strike that lands pushes Ulun back and gives a short pause with no attacks.
  - The hint plays after three glancing strikes or 60 s without a hit, whichever is first.
  - The checkpoint is the room's entrance.
- **Execution note:** Build the brain and its tests first. Then play it with plain blocks before adding pictures.
- **Test scenarios:**
  - Covers AE4. A simulated player circling at full speed with the cone on it lands no strike.
  - Covers AE5. A simulated player who lights a side wall, waits for silence, looks back and strikes wins in three rounds at every stage's speed.
  - The same player with a 0.4 s human delay still wins at stage three.
  - A strike from the front or the side while the crack is open glances off.
  - Moving the lit spot makes it turn again and shuts the crack.
  - Standing still and staring gets Ulun hurt, and always after the full warning.
  - Falling or leaving the room resets the strikes, and the wake scene does not repeat.
  - The guardian does not move, turn or strike during the hint scene.
  - The guardian never leaves its room and never pushes Ulun into a wall.
- **Verification:** The fight is played through in the game with plain blocks, then with pictures. Record a full win and a fall.

### U13. Seal, scale, vision and memory

- **Goal:** The chapter's reward and its two revelations.
- **Requirements:** R24, R25, R26, R27, R28, R6, R34
- **Dependencies:** U12
- **Files:** `scripts/ui/full_picture.gd`, `scripts/ui/vision_picture.gdshader`, `scripts/ui/memory_picture.gdshader`, `scripts/config/pictures_config.gd`, `config/pictures.tres`, `scripts/props/scale_basin.gd`, `scripts/spirit/spirit_figure.gd`, `scripts/config/spirit_config.gd`, `config/spirit.tres`, `scripts/dialog/dialog_parser.gd`, `scripts/game.gd`, `levels/siltikalun.txt`, `levels/siltikalun.json`, `dialog/shrine.txt`, `docs/spec.md`, `assets/requests/scale.md`, `assets/requests/scale_visions.md`, `tests/test_full_picture.gd`, `tests/test_spirit_scenes.gd`, `tests/test_chapter_flow.gd`
- **Approach:**
  - During `shrine_guardian_falls` the guardian walks back to the seal, kneels and holds out its hand. If the way takes too long it is placed there during a short fade.
  - The seal's carving has a `when` flag and stays dark before that.
  - The scale uses `look_for` with a longer rest (about 3 s). The grey burns off as the gaze is held.
  - Full pictures cover the whole screen, hide the hearts and the objective, and block the menu. They ease in and out.
  - The vision's hills swell slowly along the ridge, and its streams are lines in config that flow in code. The memory's faces stay blurred and drift a little.
  - The cone widens slowly at the `# the cone widens` direction.
  - Add `@spirit afraid`, a flicker, to the line where 👁️ Kalunuyki admits he is in the dark. The words do not change.
- **Test scenarios:**
  - Before the guardian is healed the seal's carving ignores the gold cone.
  - The scale does not clear under a cone that looks away, and clears after the full rest.
  - The vision and the memory each show at their place in the scene, and the next line waits for them.
  - Skipping a scene from any line still ends with the wider cone, clear water, no picture left on screen and the right flags.
  - The menu can't open over a picture.
  - Missing pictures show the stand-ins, and the scene still finishes.
  - After `shrine_scale` the map shows the hills and the streams.
- **Verification:** Screenshots of the basin before and after, both pictures and the wider cone.

### U14. The way home and the last image

- **Goal:** The chapter closes at home, in the dark.
- **Requirements:** R28, R29, R30, R31, R33, AE8
- **Dependencies:** U13
- **Files:** `levels/house.txt`, `levels/house.json`, `levels/farm.txt`, `levels/farm.json`, `levels/village.json`, `levels/river.json`, `levels/wood.json`, `scripts/level/level_builder.gd`, `scripts/level/map_companion.gd`, `scripts/props/house_interior.gd`, `scripts/props/drinking_deer.gd`, `scripts/props/crops.gd`, `scripts/game.gd`, `dialog/river.txt`, `dialog/village.txt`, `dialog/house.txt`, `dialog/objectives.json`, `library/library.txt`, `config/chapter_parts.json`, `tests/test_chapter_flow.gd`, `tests/test_house.gd`, `tests/test_library_matches_approved.gd`
- **Approach:**
  - From `seen:shrine_first_memory`, the wood, river, village and farm use Dusk.
  - The three healed deer at the river are scenery with the healed pictures. They are never enemies.
  - `river_kalnal_return` plays from a trigger the way home always crosses. The two village scenes play by talking, in either order.
  - Kalnal sits on the bank with his picture lowered behind the edge. Filling the bucket is a sound and a small movement, with no new drawing.
  - The doorstep of the farmhouse leads into `house` from the start of the game: morning light by day, Dusk after the memory, and Night once both dusk talks are done. The arrival cell outside is one step away from the doorstep, so leaving does not lead straight back in.
  - At night `house_sword_to_wall` plays on entering. Turning the sword sets the eye-turned flag, and the cone fades slowly to pale.
  - Then black, a pause, and the main scene loads again. The story lives in that scene, so nothing is kept. The test passes its own reload step, so the test runner is not restarted.
  - Check that the chapter's paragraphs in `library/library.txt` appear at their moments.
- **Test scenarios:**
  - Each map uses Dusk after the memory and its old preset before.
  - Walking from the shrine to the farm always plays `river_kalnal_return` first.
  - After only one of the two talks the house is not at night. After both, in either order, it is.
  - Two crop rows are green after the scale and grey before.
  - Resting in the bed by day refills the hearts and does not end the chapter.
  - Covers AE8. The ending asks for a reload exactly once, and a new game starts clean.
  - One run of the chapter flow test goes from `village_kalnal_after` to the reload without opening a chest.
- **Verification:** Screenshots of each dusk map and of the house before and after the sword is turned. A full playthrough in the exported app.

---

## Verification Contract

| Check | Command or method | Applies to |
|---|---|---|
| Scripts load | `tools/dev.sh check` | every unit |
| Tests | `tools/dev.sh test`, judged by exit status | every unit |
| Looks | `tools/dev.sh screenshot`, images reviewed | every unit with a Verification screenshot |
| Gold cone in every light | screenshots in the five presets, pale and gold | U2, end of each round |
| Images | `tools/dev.sh import <name>` | when a requested picture arrives |
| Frame time | printed by the screenshot command, compared with the farm | wood clearing, guardian's room |
| Apps | `tools/dev.sh export` | end of each round |
| Input | the round played with a gamepad and with keyboard and mouse | end of each round |

Judge tests by exit status, as `docs/solutions/workflow-issues/test-run-verdict-is-the-exit-status.md` explains.

## Definition of Done

**Each round**
- Its requirements pass, and its exported .app has a list of what to test and a plain-language summary.
- Every scene it adds matches the approved text by test.
- The chapter jump key reaches each of its parts.
- Images that arrived are imported. Those still missing are listed with their stand-ins.
- No abandoned experiments remain in the diff, including unused arm-test files if full pictures were chosen.

**The milestone**
- All 13 checks of the spec's M5 "Done when" list pass, and Juan Pablo has approved round 3.
- The chapter is finished once with 3 hearts and no chest.
- `docs/spec.md`, `levels/README.md` and `CLAUDE.md` describe the new tiles, companion fields, dialog mark and key.

## Sources & Research

- `docs/spec.md`, `docs/dialog-siltikalun.md`, `docs/story-bible.md`, `docs/story-draft.md` (section 2, design notes) and `docs/music.md` (section 5, sound names)
- `docs/plans/2026-12-25-1507-feat-m4c-first-scenes-rework-plan.md` for the three-round shape, and `docs/plans/2026-12-26-0958-feat-m4e-spirit-and-widths-plan.md` for the dialog marks
- `docs/solutions/` for shader, menu and test-runner lessons
- No outside research was needed: every mechanism extends one already in the project.
