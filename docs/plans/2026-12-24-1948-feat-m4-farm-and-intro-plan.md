---
title: M4 The Farm and the Intro - Plan
type: feat
date: 2026-12-24
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# M4 The Farm and the Intro - Plan

## Goal Capsule

- **Objective:** Juan Pablo can play the opening of the story from the first line to climbing out of the village well. Ulun wakes on a greying farm without the sword. He talks to the three villagers, falls into the ruins and comes out with 🗡️ Nilpauyki in his hand, a gold cone and a voice in his head. Every word on screen comes from files Juan Pablo can edit.
- **Means:** The game scene swaps maps in place and keeps the story in memory (KTD1, KTD7). Maps get companion files (KTD2). Dialog is read from text files by a pure parser and played by a runner that also fires story events (KTD4–KTD6). Lighting comes from per-map time-of-day presets (KTD10). The sun carving reuses M2's line-of-sight check (KTD11). The sword in Ulun's hand is a camera-facing sprite animated in code (KTD12).
- **Authority:** `docs/spec.md` (v0.7, sections 3, 5, 6 and 9) and `docs/story-bible.md` (Act 1, steps 1–3) govern product behavior. `docs/dialog-intro.md` (v3, approved 2026-12-21) governs every line of dialog, word for word. This plan's Requirements win over its units. KTDs win on mechanism.
- **Execution profile:** Two PRs, one per round (see Implementation Units). Units land as separate commits in the order below. Round 2 starts only after Juan Pablo has playtested and approved round 1.
- **Stop conditions:**
  - Never change a line of dialog. Turning icons and names into `{Tags}`, speaker labels into IDs, and prose stage directions into tagged events is the only conversion allowed. If a scene can't work without a new or changed line, stop and ask.
  - Stop and ask before changing `docs/spec.md` or `docs/story-bible.md`, except for the M4 and M6 edits Juan Pablo approved in this session (U15).
  - Stop and ask before adding any third-party add-on.
  - Never modify or delete a file in `assets/incoming/`.
  - Never add roots or words to the Ulmanuyla dictionary.
  - If the name icons can't be drawn as emoji or as images in the dialog box after the U5 screenshots, stop and report before choosing another way to show them.
  - If the inside of the ruins can't be made readable under Interior dark, with the cone as the main light (U10 screenshots), stop and report before adding more lights.
- **Who finishes:** `ce-work` builds and verifies round 1 (U1–U9), exports the .app and stops for Juan Pablo's playtest. After he approves, `ce-work` builds round 2 (U10–U15), exports again, and Juan Pablo playtests the whole intro.

---

## Product Contract

### Summary

This plan builds all of M4 in two rounds, and Juan Pablo playtests after each. Round 1 adds the farm and the village of 🏡 Sankan as two maps joined by a path, with Ñay at the fence and Yalan and Kalnal in the village. It also adds dialog boxes that read `dialog/` and show name icons, and walking between maps. From now on the game starts without the sword. Round 2 adds the tremor that opens stairs in Ulun's field and the ☀️ Nilpaumpa ruins with the Take or Leave choice. Drawing the sword unlocks attacking, turns the cone gold and puts 🗡️ Nilpauyki in Ulun's hand, swinging toward where he looks. Round 2 also adds the collapse, the sun carving that opens the hidden passage, the climb out of the well, the villagers' lines after the sword, and the Morning and Interior dark lighting. The villager, sword and broken-statue art that already arrived is imported. Pictures of Ulun holding the sword are added to M6 in the spec and requested then.

### Problem Frame

Until now the game has been a test field with deer. It proves the cone and the fight, but there is no story, nobody to talk to, and no reason to be anywhere. M4 is where the game becomes *Sankuy*: the player learns why the valley matters (the grey crops), meets the people who will carry the later acts (Yalan's legend, Kalnal's well), and gets the sword and the guide whose lies drive the whole plot. The intro dialog has many hints planted for the twist, so it must play exactly as approved.

M4 also has to set up the tools every later milestone relies on: dialog read from files with name icons, maps that link to each other, story progress that changes what people say, and lighting that changes with the scene. M5's river, grey wood and shrine all build on these.

Juan Pablo is not a programmer. He edits text files and judges by playing, so dialog, maps and every tunable number must live in files he can change without touching code.

### Requirements

**Dialog**
- R1. Ulun talks to a villager by standing close, facing them and pressing Interact. A dialog box shows each line with its speaker, and Interact moves to the next line.
- R2. All dialog text comes from files in `dialog/`. Editing a file changes the text in the game after F5 or a restart, including in the exported .app.
- R3. Every name shows its icon, before the speaker label and inside the text. Names are written as `{Name}` tags and speaker labels as plain IDs, both defined once in `dialog/terms.json`. A tag or speaker that isn't in `terms.json` shows a message naming the file and line.
- R4. Stage directions are never shown. A tagged stage direction starts a game event (a camera shake, the sword waking, the collapse). An untagged one is a note for the reader only.
- R5. A choice line offers its options in the dialog box. The player picks one with the stick, arrow keys or mouse and confirms with Interact or a click, and the dialog follows that branch.
- R6. Every line in `dialog/` matches the approved `docs/dialog-intro.md` word for word once its icons and names are written as tags.

**Maps and the story**
- R7. The game opens on Ulun's farm. His field has crop rows going grey near the old stones, and Ñay stands at the fence between the two farms.
- R8. Ñay's opening lines play by themselves when the game starts.
- R9. A path leads from the farm to the village of 🏡 Sankan, where Yalan and Kalnal stand and the well sits. Walking onto an exit fades to the other map and puts Ulun at the matching arrival spot.
- R10. Talking to Yalan is optional. Nothing in the story requires visiting the village before going down the stairs.
- R11. What a villager says depends on how far the story has gone: the "before the sword" scene, then the "after the sword" scene. Talking again replays that villager's current scene.
- R12. Story progress lasts while the game runs, across map changes. Quitting starts the intro over (saving comes in M6).

**Villagers**
- R13. Ñay, Yalan and Kalnal stand at their spots with a small idle movement, and turn toward Ulun while he talks to them. They are dimmed outside the cone, never hidden.
- R14. When Ulun is close enough to talk, a small prompt shows which button to press.

**The sword**
- R15. The game starts without the sword: the attack button does nothing and the cone is pale white.
- R16. Drawing the sword unlocks attacking and turns the cone from pale white to warm gold over the configured transition time.
- R17. After drawing it, Ulun holds 🗡️ Nilpauyki at his side. It sways in step with his walk and goes behind his body or in front of it depending on which way he faces.
- R18. A swing sweeps the held sword through the arc toward where Ulun looks, with a gold trail in place of the white arc. What a swing hits, and when, stays as in M3.

**The ruins (round 2)**
- R19. When Ulun first reaches the grey patch by the old stones, the tremor scene plays, the camera shakes, and stairs open in his field. Walking onto the stairs leads into ☀️ Nilpaumpa.
- R20. Inside, the entrance and statue scenes play as Ulun walks in. The broken statues all face the altar, and the dull sword rests on it. Pressing Interact at the altar starts the Take or Leave choice.
- R21. "Take it" plays the sword waking. "Leave it" plays its lines and the falling rubble, then the sword waking. Both branches then play the collapse: the stairs are blocked and the stairs in Ulun's field close behind him for good.
- R22. A sun carving on the ruins' wall opens a hidden passage when the gold cone rests on it, with nothing blocking sight, for the configured time. The pale cone never opens it. Opening it plays its scene.
- R23. The way out passes back through the statue hall, where the "statues after" and "call to the shrine" scenes play, and then climbs a narrow passage to the village well. Climbing out puts Ulun beside the well and plays Kalnal's reaction.
- R24. After the sword, Ñay and Yalan say their "after the sword" scenes.

**Light, tuning and tools**
- R25. Each map has a time-of-day preset: Morning for the farm and village, Interior dark for the ruins. A preset sets the sun, the ambient light, the fog, the dimming outside the cone and the cone range, as in spec section 3.
- R26. Every new number (dialog speed, talk distance, carving time, shake, sword hold and sway, presets, fades) lives in `config/` and reloads with F5.
- R27. With dev tools on, a key jumps between the maps, including the M3 deer clearing, and another gives or takes away the sword. The deer clearing gives the sword when it opens, so it plays as it did in M3.
- R28. The art for Ñay, Yalan, Kalnal, the sword and the broken statue is imported and used. Simple shapes stand in for anything missing, and new images are picked up without code changes.

### Success Criteria

- After round 1, Juan Pablo can walk the farm and the village, talk to all three villagers, and check that the text and icons come from the files.
- After round 2, all six spec "done when" checks for M4 pass on the exported .app, and Juan Pablo can play the intro from Ñay's first line to Kalnal at the well, in both choice branches.

### Key Decisions

- **Three maps: the farm, the village and the ruins.** The farm and village are joined by a path. The ruins are entered by the stairs in the field and left through the well. Governs R7, R9, R19, R23. (session-settled: user-approved — chosen over one big farm-and-village map: separate maps test the exits early and keep each grid readable.)
- **The game starts without the sword from round 1 on, and the deer clearing stays reachable through a dev key.** Governs R15, R27. (session-settled: user-approved — chosen over keeping the M3 sword at the start until round 2: the story's first half should feel right in the round 1 playtest.)
- **Round 1 ends at the field.** The grey patch is there, but the tremor and stairs come in round 2. Governs R7, R19. (session-settled: user-approved — chosen over putting the tremor in round 1: round 1 stays about walking, talking and exits.)
- **Story progress is in memory only until M6.** Governs R12. (session-settled: user-approved — chosen over a temporary save file: saving is M6's job.)
- **Yalan's legend stays optional.** Governs R10. (session-settled: user-approved — as the approved dialog marks it.)
- **The sword in Ulun's hand is animated in code with the existing sword picture, in round 2.** Governs R17, R18. (session-settled: user-directed — chosen over requesting pictures of Ulun holding the sword now: no new art needed, and the code version can change before art is made.)
- **The held sword sways while Ulun walks.** Governs R17. (session-settled: user-directed — chosen over a sword that stays still while walking.)
- **Pictures of Ulun holding and swinging the sword move to M6, and their request is written when M6 is planned.** (session-settled: user-approved — chosen over writing the request now: Juan Pablo doesn't generate 10+ images before the code version settles.)
- **Ñay's opening plays at once when the game starts, and talking to her replays it.** The dialog says it "opens the game." Governs R8, R11.
- **Ñay stays at the fence after the sword.** Her "after" scene plays there. Moving villagers with the story waits until a scene needs it. Governs R24.
- **Once the ruins collapse, the stairs in the field are rubble.** Re-entering a finished map would replay its triggers out of order. Governs R21.

### Scope Boundaries

- No chests (the farm and ☀️ Nilpaumpa have none, spec section 5), no save, no title screen (M6).
- No river, grey wood, 🏛️ Siltikalun, linked carvings or hidden writing (M5).
- No Overcast, Dusk or Night presets (M5).
- No new or changed dialog lines. A villager with no "repeat" line replays their scene.
- 👁️ Kalunuyki is never drawn. His art stays unimported until a scene shows him.
- No portraits in the dialog box. Speakers show as icon and name.
- No real sounds or music. New placeholder sounds only: a rumble, a stone scrape and a text tick (M6).

Considered and not built:
- **Villagers walking around or moving with the story.** No approved scene needs it. Revisit if a later scene puts a villager somewhere new.
- **Pathfinding or a minimap between maps.** Two links per map are easy to remember. Revisit if the M5 overworld grows.
- **A hand-made name icon set.** Emoji stand in, as the spec says, and an image in `assets/ui/` replaces one when it exists (KTD5). Revisit when icons are drawn.
- **Skipping or fast-forwarding whole scenes.** Interact already finishes a line at once. Revisit if replays feel slow in the playtest.

#### Deferred to Follow-Up Work

- An asset request for pictures of Ulun holding and swinging the sword, written when M6 is planned (U15 adds it to the spec's M6 build list).
- A Kalunuyki spirit picture for a later scene (art already received).

---

## Planning Contract

### Key Technical Decisions

- KTD1. **One game scene, maps swapped in place.** The game keeps Ulun, the camera, the vision system, the HUD, the story state and the dialog runner. Loading a map frees the current map's nodes (level geometry, villagers, deer, props, triggers) and builds the new one under a fresh map root. Ulun moves to the arrival spot and the camera snaps. A fade hides the swap, using the existing `Hud/Fade` rect. This follows M3's in-place room restart (M3 plan KTD9). Reloading the scene would lose the story state and break the tests' child-node setup.
- KTD2. **Each map has a JSON companion file next to its grid.** `levels/farm.txt` pairs with `levels/farm.json` (spec section 5). Cells are written as `[line, column]`, counted from 1, the same way level messages name them, so Juan Pablo can find them. A pure loader validates the companion against the grid. Problems become persistent on-screen messages like grid errors, and the map still loads. Fields:
  - `title`, shown in the corner label.
  - `time_of_day`, a preset name (KTD10).
  - `grants_sword`, true for the deer clearing (R27).
  - `arrivals`: named spots, for example `{"from_village": [12, 3]}`.
  - `exits`: `{at, to, arrive, when, unless, hidden_as, closed_as}`. Touching `>` cells form one exit, and `at` names any one of them. An exit whose `when` flags aren't all set is not active yet and draws as the `hidden_as` tile. An exit closed by an `unless` flag draws as the `closed_as` tile. That is how the field stairs look like grey crops (`%`) before the tremor and like rubble (`R`, a rock) after the collapse.
  - `npcs`: `{at, id, scenes: [{scene, when, unless}]}`. The first entry whose conditions pass is the current scene.
  - `triggers`: `{cells: [[l, c], [l, c]], scene, when, unless}`. The cells give the corners of a rectangle. Each trigger fires once per game.
  - `start_scene`: a scene played when the map first loads in a game (Ñay's opening).
  - `carvings`: `{at, opens: [[l, c], ...]}` (KTD11).
  - `altar`: `{at, scene}`.
  - `when` and `unless` are lists of story flags (KTD7).
  - A `>`, `N`, `*` or `A` in the grid with no companion entry is an error message, and so is a companion entry pointing at the wrong tile.
  - An arrival on a `>` cell is an error, because Ulun would land on an exit and bounce straight back.
- KTD3. **New tiles in the level legend.**

  | Char | Meaning | Blocks walking | Blocks sight | Round |
  |---|---|---|---|---|
  | `=` | Crop row, green | no | no | 1 |
  | `%` | Crop row, grey and dry | no | no | 1 |
  | `-` | Fence | yes | no | 1 |
  | `O` | Well | yes | no | 1 |
  | `N` | Villager (who: companion file) | yes | no | 1 |
  | `>` | Exit (where to: companion file) | no | no | 1 |
  | `A` | Altar | yes | no | 2 |
  | `G` | Broken stone guardian | yes | no | 2 |
  | `D` | Sealed wall that a carving opens | yes until open | yes until open | 2 |
  | `*` | Sun carving on a wall | yes | yes | 2 |

  Crop rows use `assets/textures/soil.png` with small green or grey placeholder plants. Fence and well are simple shapes. `C K B S` stay "later". Water stays as it is. Walls, trees and rocks keep their M2 meaning.
- KTD4. **Dialog files are parsed by a pure module into scenes, and the format extends spec section 6 in two places.** All `dialog/*.txt` files are read, one per place (`farm.txt`, `village.txt`, `ruins.txt`, plus later ones). A scene ID must be unique across all files. A duplicate is an error that names both files. The two extensions:
  - Choice options name their branch: `> choice: Take it -> ruins_sword_wakes | Leave it -> ruins_find_sword_leave`.
  - A stage direction that starts the game event begins with a tag in square brackets: `# [shake] the ground shakes; Ulun stumbles; camera shake`. The prose after the tag stays for the reader. `# [goto ruins_sword_wakes]` continues into another scene. A direction with no tag is a note.

  Files are read from the repo's `dialog/` folder next to the exported app first, then from the packed copy, the same rule as levels (`Store.exported_app_levels_dir()`). The parser reports each problem with file and line.
- KTD5. **Lines are drawn as rich text, and an icon is an image when one exists, else the emoji.** `dialog/terms.json` lists `{id, name, icon, speaks}` for every name in spec section 6. The tag is the ID (`{Ñay}`, `{Nilpauyki}`, `{scale}`). A speaker label matches an ID ignoring case, so `ÑAY:` finds `Ñay`. When `assets/ui/icon_<id>.png` exists (`icon_ulun.png` already does), the icon is drawn as an inline image at the text's height. Otherwise the emoji is drawn through the system font fallback, which on macOS gives Apple Color Emoji. Text from files is escaped before markup is added, so a `[` in a line can't break the box.
- KTD6. **A scene-owned dialog runner plays scenes and hands events to the game.** It walks a scene's items in order. A line is shown in the box with a typewriter effect: the first Interact finishes the line, the next moves on. A choice waits for a pick. An event is handed to the game's event table and the runner waits until the game says the event is done, so a shake or the sword waking finishes before the next line. An unknown event shows a message and is skipped. While a scene plays, Ulun's controls are off, which reuses `controls_enabled`. The runner records `seen:<scene>` in the story when a scene ends. Events in M4:
  - `shake`
  - `open_stairs`
  - `rubble`
  - `draw_sword`
  - `collapse`
  - `goto <scene>`
  - `set <flag>`
- KTD7. **The story is a small set of flags owned by the game.** A pure module holds flags such as `stairs_open`, `has_sword`, `ruins_collapsed` and `seen:<scene>`, and answers `when` and `unless` checks. It belongs to the game node, not an autoload, so every test game starts clean, the same reasoning as M3's noise bus (M3 plan KTD2). Ulun asks the game whether he can attack: he can when `has_sword` is set or the map has `grants_sword`. The cone's color follows the same answer through `vision.set_gold`.
- KTD8. **A villager is a small body with a two-picture sprite, found by distance and look.** Each villager is a `StaticBody3D` on `solid` (not `blocks_sight`) with a Y-billboard `AnimatedSprite3D`, set up like the deer's sprite: alpha discard, feet on the origin, height from config. The front picture shows while idle. While talking, the side picture faces Ulun, flipped for left. Missing art falls back to a colored capsule with the name above it. Each frame the game finds the villager Ulun can talk to: the nearest one within `talk_range_tiles` whose direction is within `talk_angle_degrees` of where Ulun looks. That villager shows the prompt (R14). Villagers sit in a `npcs` group and never in `enemies`, so the dimming treats them like terrain (spec section 3).
- KTD9. **Triggers are checked from Ulun's cell.** Each physics frame, outside a scene, the game turns Ulun's position into a grid cell. If the cell sits inside an active trigger rectangle whose scene hasn't been seen and whose conditions pass, that scene starts. Exits work the same way, so stepping onto any `>` cell of an active exit starts the fade.
- KTD10. **Time-of-day presets are typed config files, and the vision system takes their overrides.** `config/time_of_day/morning.tres` and `interior_dark.tres` follow the typed-config pattern (`config_base.gd`), are clamped and reload with F5. Each holds:
  - sky (background) color
  - ambient color and energy
  - fog on or off, color and density
  - sun color, energy, height and direction
  - dimming outside the cone
  - cone range
  - the energy and color of a light that travels with Ulun

  Loading a map applies its preset to `WorldEnvironment` and `Sun`. The vision system keeps `vision.tres` as the default and gets the preset's dimming and range as overrides that win while set (spec: "the preset's dimming replaces the default value"). Interior dark turns the sun off and the light that travels with Ulun on, so the cone area stays readable while everything outside it is near black. Starting values come from the spec table: Morning 60% dimming and 8 tiles, Interior dark 80% and 8 tiles.
- KTD11. **The sun carving is a pure timer fed by M2's line-of-sight check.** Each physics frame, a carving asks two things: is the cone gold, and is its sight point visible (`Visibility.is_point_visible`, raw distances). The sight point sits just in front of the carving's face, on the side where the floor is. While both answers are yes, the carving's progress grows. When either is no, the progress falls back to zero. When it reaches `carving_rest_seconds` (0.5 s), the carving opens, stays open, glows, and lowers its `D` cells into the floor over `door_open_seconds` with a scrape. Their collision leaves the `solid` and `blocks_sight` layers when the lowering ends. The timer is pure, so M5's linked carvings can reuse it and add "closes again".
- KTD12. **The held sword is a sprite that faces the camera through code, so it can roll in the screen plane.** A Y-billboard can't roll, and a swing is a roll. So the sword is a plain `Sprite3D` child of Ulun whose basis is copied from the camera every frame, then turned by the roll angle. Its offset puts the pivot at the grip (the picture is point-up with the grip near the bottom, so `grip_fraction` defaults to about 0.85).
  - **Hold:** a screen offset and a resting roll per facing view, and a flag for behind or in front. Behind means a small shift away from the camera along its forward axis, so the depth test puts the sword behind Ulun's sprite. In front means toward the camera. Left views mirror the right ones.
  - **Walk sway:** a roll and a bob whose phase follows Ulun's walk animation, so the sword swings with his steps. Standing still, it rests.
  - **Swing:** the roll sweeps across the look direction's screen angle, from one side of the arc to the other, over `sweep_seconds` with an ease-out. The sword reaches out to the swing range at mid-sweep. The existing crescent is drawn in `trail_color` (gold) and grows with the sweep, then fades. Hits still land on the press (M3 plan KTD4), so the sweep is only the picture and the tuned fight doesn't change.
  - **Placeholder:** a thin gold quad when `nilpauyki_awake.png` is missing. The altar shows `nilpauyki_dormant.png`.
  - All numbers live in a new `config/sword_look.tres`. The squash on swing and the white arc color stay as fallbacks.
- KTD13. **The camera shake is an offset in the follow camera.** A shake adds a decaying random offset to the camera's position for `shake_seconds` with `shake_tiles` of strength, both in `config/camera.tres`. The focus point and the cone are not moved, so sight doesn't wobble.
- KTD14. **Dev keys for the story.** F6 opens the next map in `dev_maps` (a list in `config/debug.tres`: farm, village, ruins, test_clearing) at its first arrival spot. F7 gives or takes the sword. Both work only with dev tools on, like F5 and G. The G gold preview stays.
- KTD15. **Two PRs, one per round.** Round 1 goes to Juan Pablo as an exported .app for a playtest before round 2 is built. Fixes from that playtest land in PR1 before it merges. PR2 builds on the merged round 1.

### High-Level Technical Design

How the pieces talk (KTD1, KTD6–KTD9):

```mermaid
flowchart TB
  FILES[levels/*.txt + *.json<br/>dialog/*.txt + terms.json<br/>config/time_of_day/*.tres] --> LOAD[Map loader]
  LOAD --> MAP[Map root: level, villagers,<br/>props, carvings, exits, triggers]
  LOAD --> TOD[Time-of-day preset]
  TOD --> ENV[WorldEnvironment + Sun]
  TOD --> VIS[Vision system overrides]
  ULUN[Ulun] -->|cell each frame| GAME[Game]
  GAME -->|exit cell| LOAD
  GAME -->|trigger cell / Interact on villager or altar| RUN[Dialog runner]
  RUN --> BOX[Dialog box]
  RUN -->|events| GAME
  GAME -->|flags| STORY[Story flags]
  STORY -->|has_sword| ULUN
  STORY -->|has_sword| VIS
  STORY -->|when / unless| MAP
  VIS -->|visibility + gold| CARV[Sun carving timer]
  CARV -->|open| MAP
```

The intro's story flow, with the scene IDs from `docs/dialog-intro.md`:

```mermaid
flowchart TB
  S[Game starts on the farm] --> NAY[farm_nay_intro]
  NAY --> FREE{Walk the farm and village}
  FREE -->|talk| YAL[village_yalan_legend, optional]
  FREE -->|talk| KAL[village_kalnal_before]
  FREE -->|reach the grey patch| TREM[field_tremor: shake, stairs open]
  TREM --> ENT[ruins_entrance]
  ENT --> STAT[ruins_statues]
  STAT --> ALT[Interact at altar: ruins_find_sword]
  ALT -->|Take it| WAKE[ruins_sword_wakes: sword drawn, cone gold]
  ALT -->|Leave it| LEAVE[ruins_find_sword_leave: rubble]
  LEAVE --> WAKE
  WAKE --> COL[ruins_collapse: stairs blocked]
  COL --> CARVE[Gold cone on the carving: ruins_sun_carving, wall opens]
  CARVE --> AFTER[ruins_statues_after]
  AFTER --> CALL[ruins_call_to_shrine]
  CALL --> END[ruins_passage_end]
  END --> WELL[Out of the well: village_kalnal_after]
  WELL --> REACT[village_nay_after, village_yalan_after]
```

Dialog file grammar (directional guidance, extends spec section 6):

```text
file        := { scene }
scene       := "[" scene_id "]" NEWLINE { item }
item        := line | choice | direction | blank
line        := SPEAKER_ID ":" text            # text may hold {Tag} names
choice      := "> choice:" option { "|" option }
option      := label "->" scene_id
direction   := "#" [ "[" event { arg } "]" ] prose
event       := shake | open_stairs | rubble | draw_sword | collapse | goto | set
```

### Output Structure

```text
levels/
  farm.txt farm.json village.txt village.json        (round 1)
  ruins.txt ruins.json                               (round 2)
  test_clearing.json                                 (grants_sword)
  README.md                                          (new tiles, companion files)
dialog/
  terms.json farm.txt village.txt ruins.txt
config/
  dialog.tres npc.tres sword_look.tres               (new)
  time_of_day/morning.tres time_of_day/interior_dark.tres   (new)
  camera.tres debug.tres level.tres vision.tres      (extended)
scripts/
  dialog/   dialog_parser.gd terms.gd dialog_store.gd dialog_runner.gd   (new)
  story/    story_flags.gd                                               (new)
  level/    level_grid.gd level_builder.gd map_companion.gd (new) map_loader.gd (new)
  npc/      villager.gd                                                  (new)
  props/    sun_carving.gd carving_timer.gd sealed_wall.gd altar.gd broken_guardian.gd (new)
  player/   ulun.gd held_sword.gd (new)
  ui/       dialog_box.gd talk_prompt.gd                                  (new)
  config/   dialog_config.gd npc_config.gd sword_look_config.gd time_of_day_config.gd (new)
  game.gd
scenes/     game.tscn villager.tscn (new) dialog_box.tscn (new)
tests/      test_dialog_parser.gd test_terms.gd test_dialog_store.gd test_dialog_runner.gd
            test_dialog_matches_approved.gd test_story_flags.gd test_map_companion.gd
            test_map_loader.gd test_villager.gd test_carving_timer.gd test_sun_carving.gd
            test_held_sword.gd test_time_of_day.gd test_intro_flow.gd (new); existing tests extended
```

### Implementation Constraints

- Godot 4.8.stable at `/Applications/Godot.app/Contents/MacOS/Godot`, Forward+ on Metal.
- Judge every test run by the exit status of `tools/dev.sh test`, never by its summary line, and never pipe it into `grep` or `tail` (`docs/solutions/workflow-issues/test-run-verdict-is-the-exit-status.md`). In scene tests that wait for a node to be freed, hold a `WeakRef`.
- `export_presets.cfg` packs only `levels/*.txt` today. Its `include_filter` must add `levels/*.json`, `dialog/*.txt` and `dialog/*.json`, or the exported app has no companion files or dialog.
- Sprites use alpha discard and can't fade (M2 plan KTD5). Fades and dimming of villagers, the sword and props go through the post-process and the HUD fade, not sprite alpha.
- The `interact` action already exists in `project.godot` (E and gamepad A). Choices also need up and down, using the move actions, and mouse clicks.
- Headless tests have no renderer. The look of icons, presets, the held sword and the carving glow is checked with `tools/dev.sh screenshot`, not unit tests.
- `docs/` is not exported, so `test_dialog_matches_approved.gd` runs only in the project, which is where tests run.
- The M3 tests open `test_clearing` by name and expect the sword. `test_clearing.json` (`grants_sword: true`) keeps them valid when the start level becomes `farm`.

---

## Implementation Units

| U-ID | Title | Key files | Depends on |
|---|---|---|---|
| U1 | Import the villager art | `assets/requests/nay.md` `yalan.md` `kalnal.md` | none |
| U2 | New tiles and map companion files | `scripts/level/level_grid.gd` `map_companion.gd` | none |
| U3 | Building the new tiles | `scripts/level/level_builder.gd` | U2 |
| U4 | Dialog files, terms and the dialog store | `scripts/dialog/*` `dialog/terms.json` | none |
| U5 | The dialog box | `scripts/ui/dialog_box.gd` | U4 |
| U6 | Story flags and the dialog runner | `scripts/story/story_flags.gd` `scripts/dialog/dialog_runner.gd` | U4, U5 |
| U7 | Villagers and talking | `scripts/npc/villager.gd` `scripts/ui/talk_prompt.gd` | U1, U2, U6 |
| U8 | Maps, exits and starting without the sword | `scripts/level/map_loader.gd` `scripts/game.gd` `scripts/player/ulun.gd` | U2, U3, U6 |
| U9 | Farm and village, round 1 wrap-up | `levels/farm.*` `levels/village.*` `dialog/farm.txt` `village.txt` | U1–U8 |
| U10 | Time-of-day presets | `scripts/config/time_of_day_config.gd` `config/time_of_day/*` | U8 |
| U11 | Ruins tiles and props | `scripts/props/*` | U2, U3 |
| U12 | The sun carving | `scripts/props/carving_timer.gd` `sun_carving.gd` `sealed_wall.gd` | U11 |
| U13 | Choices, story events and the camera shake | `scripts/dialog/dialog_runner.gd` `scripts/ui/dialog_box.gd` `scripts/game.gd` | U6, U8 |
| U14 | The sword in Ulun's hand | `scripts/player/held_sword.gd` `config/sword_look.tres` | U8 |
| U15 | The ruins, the field stairs and the well, round 2 wrap-up | `levels/ruins.*` `dialog/ruins.txt` `docs/spec.md` | U9–U14 |

### PR1: Round 1, the farm, the villagers, dialog and exits

Waits on: none.

### U1. Import the villager art

- **Goal:** Ñay, Yalan and Kalnal have processed pictures ready for the game.
- **Requirements:** R28
- **Dependencies:** none
- **Files:** `assets/requests/nay.md`, `assets/requests/yalan.md`, `assets/requests/kalnal.md`, `assets/characters/nay_front.png`, `nay_side.png`, `yalan_front.png`, `yalan_side.png`, `kalnal_front.png`, `kalnal_side.png`
- **Approach:**
  - Run `tools/dev.sh import` for each of the three requests. It processes copies, and the originals in `assets/incoming/` stay as they are.
  - Look at each result for trimming, a clean outline and feet on the bottom edge. Set each request's status to `done`.
- **Patterns to follow:** the deer and farmer imports (`assets/requests/deer_views.md`).
- **Test expectation:** none. This is asset processing, covered by the existing import tests. It is checked by looking at the six results.
- **Verification:** The six files exist in `assets/characters/` with `.import` files. `git status` shows no change under `assets/incoming/`.

### U2. New tiles and map companion files

- **Goal:** A level can place crops, fences, the well, villagers and exits, and say who and where in its companion file.
- **Requirements:** R7, R9, R11, R27
- **Dependencies:** none
- **Files:** `scripts/level/level_grid.gd`, `scripts/level/map_companion.gd`, `levels/README.md`, `levels/test_clearing.json`, `tests/test_level_grid.gd`, `tests/test_map_companion.gd`
- **Approach:**
  1. Follow KTD3 for the round 1 tiles (`= % - O N >`). The grid keeps their characters in its rows and lists `N` and `>` cells. The other legend characters stay "later" until U11.
  2. Follow KTD2 for the companion. `map_companion.gd` parses the JSON, checks it against the grid, groups touching `>` cells into exits, and reports problems with the file name and `[line, column]`. A missing companion is fine for a map with no `N` or `>`.
  3. Add `levels/test_clearing.json` with `grants_sword: true`.
  4. Document the new tiles and the companion fields in `levels/README.md`, in Juan Pablo's terms.
- **Patterns to follow:** `scripts/level/level_grid.gd` (`P` and `E` handling, error wording), `tests/test_level_grid.gd`.
- **Test scenarios:**
  - A grid with `=`, `%`, `-` and `O` keeps each character in its rows with no "later" note.
  - Three touching `>` cells and one separate `>` make two exits, and an entry whose `at` is any cell of the three-cell exit matches it.
  - A `>` with no companion entry gives an error naming its line and column.
  - A companion exit whose `at` points at a floor tile gives an error.
  - An `N` matched to `{"id": "Ñay", "scenes": [...]}` lists that villager at its cell.
  - A companion that isn't valid JSON gives one message with the file name, and the grid still loads.
  - `when: ["has_sword"]` and `unless: ["ruins_collapsed"]` are read as flag lists.
  - `test_clearing.json` loads with `grants_sword` true and no messages.
- **Verification:** Tests pass. The existing level tests still pass.

### U3. Building the new tiles

- **Goal:** The new tiles appear in 3D and block walking and sight as KTD3 says.
- **Requirements:** R7, R9
- **Dependencies:** U2
- **Files:** `scripts/level/level_builder.gd`, `scripts/config/level_config.gd`, `config/level.tres`, `tests/test_level_builder.gd`
- **Approach:**
  - Crop rows are flat soil (`assets/textures/soil.png`, else a brown color) with small plant shapes on top, green or grey.
  - The fence is a low post-and-rail shape on `solid` only. The well is a low stone ring on `solid` only.
  - `N` and `>` cells build as floor. The game places villagers and exits (U7, U8).
  - Colors, heights and plant counts go in `config/level.tres`.
- **Patterns to follow:** `_add_tree` and `_add_box` in `level_builder.gd`, the water collider (blocks walking, not sight).
- **Test scenarios:**
  - A fence tile makes a body on the `solid` layer and not on `blocks_sight`.
  - A well tile makes a body on `solid` only.
  - Green and grey crop tiles make no collision body.
  - A grid with every round 1 tile builds with no engine errors.
- **Verification:** Tests pass. A screenshot of a test grid shows soil rows, grey plants, a fence and a well, readable under the cone.

### U4. Dialog files, terms and the dialog store

- **Goal:** The game can read every scene from `dialog/` with its names and icons resolved, and report mistakes clearly.
- **Requirements:** R2, R3, R4, R5
- **Dependencies:** none
- **Files:** `scripts/dialog/dialog_parser.gd`, `scripts/dialog/terms.gd`, `scripts/dialog/dialog_store.gd`, `dialog/terms.json`, `scripts/autoload/dev_keys.gd`, `export_presets.cfg`, `tests/test_dialog_parser.gd`, `tests/test_terms.gd`, `tests/test_dialog_store.gd`
- **Approach:**
  1. Follow KTD4 for the grammar. The parser turns text into scenes of items (line, choice, event, note) and reports problems with file and line.
  2. Follow KTD5 for `terms.json`. It lists every name and icon from spec section 6. `terms.gd` resolves a speaker label and splits a line into text and name pieces, so the box can draw each icon its own way.
  3. The store reads all `dialog/*.txt` and `terms.json` (KTD4 folder rule) and keeps the scenes by ID. F5 also reloads the store and reports problems like configs do.
  4. Add the dialog and companion files to the export `include_filter` (Implementation Constraints).
- **Execution note:** Implement the parser and terms test-first. They are pure and every rule has a scenario.
- **Patterns to follow:** `scripts/level/level_grid.gd` (pure parse with errors), `scripts/autoload/config_store.gd` (repo folder next to the app, reload report).
- **Test scenarios:**
  - `[a]` with two speaker lines gives scene `a` with two lines in order.
  - `> choice: Take it -> b | Leave it -> c` gives one choice with two labels and targets.
  - `# [shake] the ground shakes` gives an event `shake` and never a line. `# just a note` gives a note.
  - `# [goto b]` gives an event `goto` with argument `b`.
  - A line before any `[id]` gives an error with its line number.
  - A choice option without `->` gives an error naming the line.
  - The same scene ID in two files gives an error naming both files.
  - `ÑAY:` resolves to the `Ñay` term, and `KALUNUYKI:` to its term.
  - `{Nilpauyki}, the eye of the sun` splits into a name piece (with its icon and display name) and a text piece.
  - `{scale}s` gives the scale name piece followed by the text `s`.
  - `{Nobody}` gives an error naming the file and line, and the piece shows as plain text.
  - A speaker that is in terms but has `speaks: false` gives an error.
  - Reloading after a file changes returns the new text for that scene.
- **Verification:** Tests pass. `tools/dev.sh export` packs `dialog/terms.json` (checked in the .app's contents).

### U5. The dialog box

- **Goal:** Lines show on screen with the speaker's icon and name, typed out, with icons inside the text.
- **Requirements:** R1, R3
- **Dependencies:** U4
- **Files:** `scenes/dialog_box.tscn`, `scripts/ui/dialog_box.gd`, `scripts/config/dialog_config.gd`, `config/dialog.tres`, `scripts/autoload/config_store.gd`, `scenes/game.tscn`, `scripts/audio/placeholder_sounds.gd`, `tests/test_dialog_box.gd`
- **Approach:**
  - A panel along the bottom of the screen, on the HUD layer below the messages. Speaker row (icon and name), then the text in a `RichTextLabel`.
  - Follow KTD5 for drawing names: escape the text, then add the icon image or emoji and the name.
  - Typewriter through `visible_characters`, at `characters_per_second`, with a soft tick every few characters (placeholder `text_tick`).
  - The box reports "line finished" so the runner (U6) knows whether Interact finishes or advances.
  - `config/dialog.tres` holds text speed, box size and margins, font size, tick volume and tick interval.
- **Patterns to follow:** `scripts/ui/hearts_hud.gd` (image if present, else drawn), `scripts/ui/message_overlay.gd`.
- **Test scenarios:**
  - Showing a line by `ULUN` with `{Ñay}` in it sets the speaker name to "Ulun" and puts "Ñay" in the text after its icon.
  - With `assets/ui/icon_ulun.png` present, the Ulun speaker icon is an image. A name with no image uses its emoji.
  - A line containing `[b]` shows the brackets as text, not bold.
  - After half the expected typing time, only part of the text is visible. `finish()` shows it all and reports the line finished.
  - A line with zero characters per second configured shows at once.
- **Verification:** Tests pass. Screenshots show a line by Ñay with icons before the speaker and inside the text, and a long line wrapping inside the box. If an icon doesn't draw, the stop condition applies.

### U6. Story flags and the dialog runner

- **Goal:** A scene can be played start to finish, with Ulun frozen during it and the story remembering it.
- **Requirements:** R1, R4, R11, R12
- **Dependencies:** U4, U5
- **Files:** `scripts/story/story_flags.gd`, `scripts/dialog/dialog_runner.gd`, `scripts/game.gd`, `tests/test_story_flags.gd`, `tests/test_dialog_runner.gd`
- **Approach:**
  - Follow KTD7 for flags and KTD6 for the runner. The runner gets the store, the box, the story and an event handler from the game. It emits `scene_started` and `scene_finished`.
  - Round 1 handles `set` and `goto`. Other events show the unknown-event message until U13.
  - The game turns Ulun's controls off on `scene_started` and back on at `scene_finished`.
  - Interact advances. A mouse click on the box does the same.
- **Execution note:** Test the runner with a fake box and a fake event handler, so the rules are checked without the UI.
- **Patterns to follow:** `scripts/player/look_input.gd` (pure module with a thin node around it).
- **Test scenarios:**
  - Flags: `when: ["a"]` fails until `a` is set. `unless: ["b"]` passes until `b` is set. An empty list always passes.
  - Playing a two-line scene shows line 1. Interact while it types finishes it. The next Interact shows line 2. The next finishes the scene and records `seen:<id>`.
  - Notes are skipped without a pause.
  - `# [set stairs_open]` sets the flag and moves on.
  - `# [goto b]` continues straight into scene `b`, and both are recorded seen.
  - An unknown event shows one message naming it and the scene continues.
  - Asking to play a scene ID that doesn't exist shows a message and starts nothing.
  - During a scene, Ulun's controls are off. After it, they are on.
  - Starting a scene while one is playing is ignored.
- **Verification:** Tests pass.

### U7. Villagers and talking

- **Goal:** Ñay, Yalan and Kalnal stand in the world, and Ulun can talk to them.
- **Requirements:** R1, R11, R13, R14, R28
- **Dependencies:** U1, U2, U6
- **Files:** `scenes/villager.tscn`, `scripts/npc/villager.gd`, `scripts/ui/talk_prompt.gd`, `scripts/config/npc_config.gd`, `config/npc.tres`, `scripts/autoload/config_store.gd`, `scripts/game.gd`, `tests/test_villager.gd`
- **Approach:**
  1. Follow KTD8. The villager's picture name comes from its ID in lower case without accents (`Ñay` → `nay_front.png`), so new art needs no code.
  2. The idle movement is a slow bob and squash, done in code with values from `config/npc.tres`.
  3. While a villager's scene plays, it faces Ulun with its side picture, then goes back to its front picture.
  4. The prompt is a small label above the villager, reading "E" or "A" depending on the last device Ulun used. It shows only for the villager that can be talked to.
  5. Interact on that villager plays the first scene in its list whose conditions pass (KTD2, R11).
  6. `config/npc.tres` holds talk range (1.6 tiles), talk angle (70°), height, bob values and prompt offset.
- **Patterns to follow:** `scripts/enemies/deer_visuals.gd` (sprite setup and picture fallback), `scripts/player/ulun.gd` (`look.device`).
- **Test scenarios:**
  - A villager with ID `Ñay` uses `nay_front.png` when present. A villager with ID `Nobody` uses the capsule placeholder.
  - With Ulun 1 tile away and looking at the villager, it can be talked to and shows the prompt.
  - With Ulun 1 tile away but looking away, or 3 tiles away, there's no prompt.
  - With two villagers in range, the one closer to the look direction is chosen.
  - Pressing Interact plays the first scene whose conditions pass. After `has_sword` is set, it plays the "after" scene.
  - During its scene, the villager faces Ulun (flipped when he is to its left).
  - A villager is in `npcs`, not in `enemies`, and sits on `solid` only.
- **Verification:** Tests pass. A screenshot shows Ñay with the prompt above her while Ulun faces her, and a villager outside the cone dimmed, not hidden.

### U8. Maps, exits and starting without the sword

- **Goal:** The game opens on the farm without the sword, walking onto an exit changes maps, and the deer clearing still plays as in M3 through a dev key.
- **Requirements:** R9, R12, R15, R26, R27
- **Dependencies:** U2, U3, U6
- **Files:** `scripts/level/map_loader.gd`, `scripts/game.gd`, `scripts/player/ulun.gd`, `scripts/autoload/dev_keys.gd`, `scripts/config/level_config.gd`, `config/level.tres`, `scripts/config/debug_config.gd`, `config/debug.tres`, `tests/test_map_loader.gd`, `tests/test_game_scene.gd`, `tests/test_combat_scene.gd`, `tests/test_ulun.gd`
- **Approach:**
  1. Follow KTD1. Move today's `_ready` build steps into a map loader that builds a map root (level, villagers, deer, exits, triggers) and frees the old one. The deer restart on death keeps working within the current map.
  2. Follow KTD9 for exits. An exit fades out over `map_fade_seconds`, loads the target map at the named arrival, and fades in.
  3. Follow KTD7 for the sword. Ulun asks a `can_attack` callable from the game before swinging. The game sets the cone gold or pale from the same answer when a map loads and when the flag changes.
  4. `start_level` becomes `farm` and also accepts an arrival name. The corner label shows the map's `title`.
  5. Follow KTD14 for F6 and F7, and add `dev_maps` to `config/debug.tres`.
- **Patterns to follow:** `restart_room()` in `scripts/game.gd`, `_on_ulun_died()` (fade tween), `scripts/autoload/dev_keys.gd`.
- **Test scenarios:**
  - The game opens `farm` with Ulun on `P`, the cone pale, and attack doing nothing (no swing noise, no arc).
  - Opening `test_clearing` by name gives the sword: attack swings and the cone goes gold.
  - Walking Ulun onto an exit cell loads the target map with Ulun on the named arrival and the camera snapped to him.
  - After a map change, the old map's nodes are gone and the new map has its villagers.
  - A story flag set on the farm is still set after going to the village and back.
  - An exit whose `when` flag isn't set doesn't fire and shows its `hidden_as` tile. Once the flag is set it fires, and once its `unless` flag is set it stops again and shows its `closed_as` tile.
  - A companion arrival placed on a `>` cell gives an error naming it.
  - Stepping onto an exit during a fade does nothing more, and the load happens once.
  - A companion exit naming a map that doesn't exist shows a message, and Ulun stays where he is.
  - F7 with dev tools on gives the sword, and pressing it again takes it away. With dev tools off it does nothing.
  - F6 cycles through `dev_maps` in order.
  - The M3 combat scene tests still pass by opening `test_clearing`.
- **Verification:** Tests pass. In `tools/dev.sh run`, attack does nothing on the farm, and F6 to the clearing brings back the M3 fight with a gold cone.

### U9. Farm and village, round 1 wrap-up

- **Goal:** The farm and the village exist with their villagers and round 1 scenes, and Juan Pablo has a build and a test list.
- **Requirements:** R2, R3, R6, R7, R8, R9, R10, R11, R13, R14, and round 1 integration
- **Dependencies:** U1–U8
- **Files:** `levels/farm.txt`, `levels/farm.json`, `levels/village.txt`, `levels/village.json`, `dialog/farm.txt`, `dialog/village.txt`, `config/level.tres`, `tests/test_dialog_matches_approved.gd`, `tests/test_intro_flow.gd`
- **Approach:**
  1. Design the farm: Ulun's house and his field with crop rows, grey rows spreading near a ring of old stones (rocks), a fence with Ñay on her side among her grey beans, and a path exit toward the village. Leave a clear spot by the old stones where round 2 puts the stairs.
  2. Design the village: a few houses (walls), Yalan in a sitting spot, Kalnal by the well, and the path exit back to the farm. Leave room beside the well for the round 2 arrival from the ruins.
  3. Write `dialog/farm.txt` (`farm_nay_intro`, `field_tremor`, `village_nay_after`) and `dialog/village.txt` (`village_yalan_legend`, `village_kalnal_before`, `village_yalan_after`, `village_kalnal_after`) by converting the approved scenes (stop condition on dialog). Keep every prose stage direction as an untagged note. Round 2 adds the tags.
  4. Companions: the farm's `start_scene` is `farm_nay_intro` (R8). Each villager's scene list puts the "after" scene first with `when: ["has_sword"]`.
  5. `test_dialog_matches_approved.gd` reads each fenced block in `docs/dialog-intro.md`, turns icon-plus-name into `{Name}` and speakers into IDs, and compares each scene's lines with `dialog/` (R6). It runs again in U15 with `ruins.txt`.
  6. The corner label shows the map title. With dev tools on, it also lists F5, F6, F7 and G.
  7. Take screenshots: the farm at start with Ñay's first line, the village with Yalan and Kalnal, a dimmed villager outside the cone.
  8. Export the .app. Check that editing `dialog/farm.txt` in the repo and pressing F5 in the app changes Ñay's next line.
- **Patterns to follow:** `levels/test_clearing.txt` (layout for the cone), M3 plan U9 (wrap-up).
- **Test scenarios:**
  - `farm.txt` and `village.txt` parse with no errors or warnings, one start each, and companions with no messages.
  - Every round 1 scene in `docs/dialog-intro.md` exists in `dialog/` with the same speakers and lines (R6).
  - Starting the game plays `farm_nay_intro` at once. Ulun can't move until it ends.
  - Walking from the farm exit reaches the village, and the village exit returns to the farm's arrival.
  - Talking to Yalan plays `village_yalan_legend`, and to Kalnal plays `village_kalnal_before`.
  - Talking to Ñay again replays `farm_nay_intro`.
  - Every `{Tag}` in `dialog/` exists in `terms.json` (no messages after loading).
- **Verification:**
  - `tools/dev.sh check`, `tools/dev.sh test` and `tools/dev.sh export` pass.
  - `tools/dev.sh screenshot <path> --app` shows the farm with Ñay's first line in the box.
  - The round 1 summary for Juan Pablo covers what to test (both devices), where the dialog files and maps are, how to edit a line and press F5, how F6 and F7 work, and what comes in round 2.

### PR2: Round 2, the ruins, the sword, the carving and the light

Waits on: PR1 (merge order only). Kept as its own PR because round 1 must reach Juan Pablo as a playable build, and be approved, before round 2 is built (CLAUDE.md, one step at a time with a playtest).

### U10. Time-of-day presets

- **Goal:** Each map sets its light, and the cone's dimming and range follow the preset.
- **Requirements:** R25, R26
- **Dependencies:** U8
- **Files:** `scripts/config/time_of_day_config.gd`, `config/time_of_day/morning.tres`, `config/time_of_day/interior_dark.tres`, `scripts/autoload/config_store.gd`, `systems/vision/vision_system.gd`, `scripts/game.gd`, `scenes/game.tscn`, `levels/farm.json`, `levels/village.json`, `tests/test_time_of_day.gd`, `tests/test_vision_system.gd`, `tests/test_config_store.gd`
- **Approach:**
  - Follow KTD10. Register both presets in `ConfigStore`, so they are clamped, reported and reloaded with F5. A reload re-applies the current map's preset.
  - The vision system gets `set_overrides(dimming, range)` and `clear_overrides()`. The ray fan and the shader use the override when set.
  - Add the light that travels with Ulun as a child of Ulun (an `OmniLight3D`) whose range follows the cone range.
  - The farm and village name `morning`. A map with no preset keeps today's scene lighting and `vision.tres`.
  - Starting values: Morning has a soft, warm sun low in the sky with long shadows, a light haze, 60% dimming and 8 tiles. Interior dark has no sun, very low cool ambient light, 80% dimming, 8 tiles, and the light on Ulun on. The dusk and night rules (violet, never orange) wait for M5.
- **Patterns to follow:** `scripts/config/vision_config.gd`, `_push_uniforms()` in `vision_system.gd`.
- **Test scenarios:**
  - Loading a map with `time_of_day: "morning"` sets the sun energy and color and the ambient color from `morning.tres`.
  - With Morning, the shader's dimming is 0.6 even though `vision.tres` says 0.45. With no preset, it is 0.45.
  - With a preset cone range of 6, the ray fan scans 6 tiles.
  - Interior dark turns the sun's energy to 0 and the light on Ulun on.
  - A companion naming an unknown preset shows a message and keeps the default lighting.
  - F5 after editing `morning.tres` changes the sun on the current map.
- **Verification:** Tests pass. Screenshots: the farm in Morning with the pale cone readable, and a test room in Interior dark where the cone area is readable and the rest near black. If the ruins can't be made readable, the stop condition applies.

### U11. Ruins tiles and props

- **Goal:** The ruins can be built from a grid: the altar with the dull sword, broken statues facing it, sealed walls and sun carvings.
- **Requirements:** R20, R22, R28
- **Dependencies:** U2, U3
- **Files:** `scripts/level/level_grid.gd`, `scripts/level/map_companion.gd`, `scripts/level/level_builder.gd`, `scripts/props/altar.gd`, `scripts/props/broken_guardian.gd`, `scripts/props/sealed_wall.gd`, `scripts/props/sun_carving.gd`, `levels/README.md`, `assets/requests/nilpauyki.md`, `assets/requests/guardian_broken.md`, `assets/characters/nilpauyki_awake.png`, `nilpauyki_dormant.png`, `guardian_broken.png`, `tests/test_level_grid.gd`, `tests/test_map_companion.gd`, `tests/test_level_builder.gd`
- **Approach:**
  1. Import `nilpauyki` and `guardian_broken` and set their requests to `done`.
  2. Add the round 2 tiles from KTD3 (`A G D *`) and the `carvings` and `altar` companion fields (KTD2).
  3. Altar: a stone block with the dormant sword lying on it (`nilpauyki_dormant.png`, else a grey quad). It can be talked to like a villager (KTD8 distance and look) and plays its companion scene.
  4. Broken guardian: a Y-billboard card of `guardian_broken.png`, mirrored so its fallen blade points toward the altar. The picture's blade points right, so the hall runs sideways on screen with the altar at the right end (`assets/requests/guardian_broken.md`). Missing art falls back to grey blocks.
  5. Sealed wall and carving: wall blocks on `solid` and `blocks_sight`. The carving shows a faint sun disc on the face toward the floor. It glows when lit (U12).
  6. Document the new tiles in `levels/README.md`.
- **Patterns to follow:** `scripts/enemies/deer_visuals.gd` (cards and fallback), `level_builder.gd`.
- **Test scenarios:**
  - `A`, `G`, `D` and `*` parse with no "later" note, and the companion links a carving to its `D` cells.
  - A carving whose `opens` list names a cell that isn't `D` gives an error naming it.
  - An `A` with no `altar` entry gives an error.
  - A broken guardian to the left of the altar is not flipped, and one to the right is flipped.
  - A sealed wall cell blocks walking and sight. An altar and a guardian block walking but not sight.
  - The carving's face is placed on the side of its wall that touches floor.
- **Verification:** Tests pass. A screenshot of a test hall shows statues facing the altar and the dull sword on it.

### U12. The sun carving

- **Goal:** Resting the gold cone on a carving opens its sealed wall, and the pale cone never does.
- **Requirements:** R22, R26
- **Dependencies:** U11
- **Files:** `scripts/props/carving_timer.gd`, `scripts/props/sun_carving.gd`, `scripts/props/sealed_wall.gd`, `scripts/config/vision_config.gd`, `config/vision.tres`, `scripts/audio/placeholder_sounds.gd`, `scripts/game.gd`, `tests/test_carving_timer.gd`, `tests/test_sun_carving.gd`
- **Approach:**
  - Follow KTD11. The pure timer takes "gold", "seen" and the time step, and reports progress and "opened".
  - The carving node listens to `visibility_updated` and asks the vision system whether the cone is gold. On opening, it glows, plays `stone_scrape`, lowers its walls, and tells the game, which plays the carving's scene if the companion names one.
  - `carving_rest_seconds` (0.5), `door_open_seconds`, the glow color and strength go in `config/vision.tres` with the other sight values (spec section 3 puts the rest time there).
- **Execution note:** Implement the timer test-first.
- **Patterns to follow:** `systems/vision/enemy_reveal.gd` (listening to visibility, sight points), `tests/grid_caster.gd` (scans without physics).
- **Test scenarios:**
  - Gold and seen for 0.5 s opens the carving. 0.4 s does not.
  - Pale and seen for 2 s never opens it.
  - Gold and seen for 0.3 s, then unseen for one frame, then seen for 0.3 s does not open it (progress fell back).
  - Once opened, it stays opened when the cone leaves.
  - With a grid caster, a carving straight ahead within range is seen, and one behind a wall in the same direction is not.
  - In a scene with physics, opening the carving removes its walls' collision after the open time, and Ulun can walk through.
  - A carving 10 tiles away with a cone range of 8 is not seen.
- **Verification:** Tests pass. In `tools/dev.sh run` with F7 (sword) in a test room, looking at the carving opens the wall, and with the pale cone it stays shut.

### U13. Choices, story events and the camera shake

- **Goal:** Scenes can branch on a choice and drive the story: shakes, stairs, rubble, the sword waking and the collapse.
- **Requirements:** R4, R5, R16, R19, R21, R26
- **Dependencies:** U6, U8
- **Files:** `scripts/dialog/dialog_runner.gd`, `scripts/ui/dialog_box.gd`, `scripts/game.gd`, `scripts/camera/follow_camera.gd`, `scripts/config/camera_config.gd`, `config/camera.tres`, `scripts/audio/placeholder_sounds.gd`, `tests/test_dialog_runner.gd`, `tests/test_dialog_box.gd`, `tests/test_follow_camera.gd`, `tests/test_game_scene.gd`
- **Approach:**
  1. Choices: the box lists the options. Up and down (move actions or arrows) change the highlight, and the mouse hovers to highlight. Interact or a click confirms. The runner continues into the chosen scene.
  2. Follow KTD13 for the shake. `shake` plays the `rumble` placeholder and waits for the shake to end.
  3. The game's event table:
     - `open_stairs` sets `stairs_open`, which activates the field exit (its `when`).
     - `rubble` drops rubble blocks and dust at the companion's `rubble` cells.
     - `draw_sword` sets `has_sword`. The cone turns gold, the altar's sword disappears, and the held sword appears (U14).
     - `collapse` sets `ruins_collapsed` and shakes. The ruins' stairs exit then shows its `closed_as` rubble, because its `unless` closes it.
  4. A trigger (KTD9) or the altar can start a scene. Triggers now check `when` and `unless`.
- **Patterns to follow:** U6's fake box and handler tests, `follow_camera.gd`.
- **Test scenarios:**
  - A choice with two options shows both. Moving down then pressing Interact plays the second option's scene.
  - Clicking the first option plays its scene.
  - A `shake` event makes the camera position move from its follow point during the shake, and return to it after. The runner waits until then.
  - `draw_sword` sets `has_sword`, starts the cone's turn to gold, and Ulun can attack after the scene.
  - `collapse` sets `ruins_collapsed`, and the ruins' stairs exit stops working and shows rubble.
  - A trigger with `when: ["has_sword"]` doesn't fire before the sword and fires after.
  - A trigger fires once: walking off and back on its cells doesn't replay it.
- **Verification:** Tests pass.

### U14. The sword in Ulun's hand

- **Goal:** After the sword is drawn, Ulun carries it, it sways as he walks, and a swing sweeps it toward where he looks with a gold trail.
- **Requirements:** R17, R18, R26, R28
- **Dependencies:** U8
- **Files:** `scripts/player/held_sword.gd`, `scripts/player/ulun.gd`, `scripts/config/sword_look_config.gd`, `config/sword_look.tres`, `scripts/autoload/config_store.gd`, `tests/test_held_sword.gd`, `tests/test_ulun.gd`
- **Approach:**
  1. Follow KTD12. The pose math (the roll and offset for a view, a walk phase or a sweep time) is a pure function in `held_sword.gd`, and the node only applies it.
  2. Ulun shows the held sword when he can attack and hides it when he can't. It follows the facing view and the flip that `facing.gd` already gives.
  3. The walk phase comes from Ulun's walk animation frame and its progress. Views without a walk sheet use the code bob time, so the sway still keeps step.
  4. On a swing, the sweep plays and the crescent draws in `trail_color`, growing with the sweep and then fading. The hit test and its timing don't change.
  5. `config/sword_look.tres` holds:
     - the picture height
     - `grip_fraction`
     - the hold offset, resting roll and behind or in front for each of the five views
     - walk sway roll and bob
     - sweep time, ease and reach
     - trail color and fade time
- **Patterns to follow:** `_update_sprite()` and `_show_arc()` in `ulun.gd`, `scripts/player/facing.gd`.
- **Test scenarios:**
  - Without the sword the held sword is hidden. With it, it is shown.
  - In the `back` view the sword is placed behind Ulun (farther from the camera than his sprite). In `front` it is placed in front.
  - In a flipped view, the hold offset is mirrored on the screen's horizontal axis.
  - Standing still, the roll equals the view's resting roll. Walking, the roll moves within the sway amount and repeats with the walk cycle.
  - A swing with the look pointing screen-right sweeps the roll from one side of the arc to the other across screen-right, and ends at the resting pose after the sweep time.
  - A swing still hits a deer 1 tile ahead on the press, before the sweep ends (M3 timing kept).
  - With `nilpauyki_awake.png` missing, the placeholder quad is used with no error.
- **Verification:** Tests pass. Screenshots of Ulun holding the sword in the five views, standing and mid-walk, and a mid-swing frame with the gold trail. Judge by eye that the sword stays in his hand and doesn't float in front of his body when he walks away from the camera.

### U15. The ruins, the field stairs and the well, round 2 wrap-up

- **Goal:** The whole intro plays from Ñay's first line to Kalnal at the well, in both branches, and Juan Pablo has a build and a test list.
- **Requirements:** R6, R19–R25, and all requirements through integration
- **Dependencies:** U9–U14
- **Files:** `levels/ruins.txt`, `levels/ruins.json`, `levels/farm.txt`, `levels/farm.json`, `levels/village.json`, `dialog/ruins.txt`, `dialog/farm.txt`, `dialog/village.txt`, `docs/spec.md`, `tests/test_intro_flow.gd`, `tests/test_dialog_matches_approved.gd`
- **Approach:**
  1. Farm: add the stairs exit by the old stones with `when: ["stairs_open"]`, `unless: ["ruins_collapsed"]`, `hidden_as: "%"` and `closed_as: "R"`, and the `field_tremor` trigger on the grey patch around it.
  2. Design the ruins (`interior_dark`): the stairs arrival and the `ruins_entrance` trigger, then a hall running sideways on screen with broken statues facing the altar at its right end (the `ruins_statues` trigger), then the altar.
  3. The collapse drops rubble that leaves the carving's sealed wall as the only way out. The carving sits where Ulun can find it by looking along the walls.
  4. Behind the sealed wall, the passage leads back through the statue hall (the `ruins_statues_after` trigger, after the sword), then a narrow passage with the `ruins_call_to_shrine` trigger, then `ruins_passage_end`, then the exit to the village's well arrival.
  5. The well arrival in the village has `start_scene`-like behavior through a trigger on the arrival cell: `village_kalnal_after` with `when: ["has_sword"]`.
  6. Write `dialog/ruins.txt` from sections 4–7 of the approved dialog, and add event tags to the round 1 notes that need them:
     - `field_tremor`: `shake`, `open_stairs`
     - `ruins_find_sword_leave`: `shake`, `rubble`, `goto ruins_sword_wakes`
     - `ruins_sword_wakes`: `draw_sword`, then `goto ruins_collapse`
     - `ruins_collapse`: `collapse`
  7. Update `docs/spec.md` (approved this session): in M4's build list, the sword is in Ulun's hand, sways as he walks and swings in code. In M6's build list, add pictures of Ulun holding and swinging the sword, with the request written when M6 is planned.
  8. Take screenshots: the tremor, the hall with statues, the choice box, the cone turning gold, the carving glowing, the passage, Kalnal at the well.
  9. Export the .app.
- **Patterns to follow:** U9.
- **Test scenarios:**
  - `ruins.txt` parses with no errors or warnings, and its companion has no messages.
  - Every scene in `docs/dialog-intro.md` exists in `dialog/` with the same lines (R6, full set).
  - Integration, "Take it": the game is driven through the farm (tremor, stairs), the ruins (entrance, statues, altar, take, collapse), the carving with the gold cone, the passage triggers and the well. Kalnal's after-scene plays and `has_sword` is set. Covers R19–R23.
  - Integration, "Leave it": the same path with "Leave it" plays the leave scene, then the sword waking, then the collapse, and ends at the well with the sword.
  - Before the tremor, the stairs cell is grey crops and can't be used. After the collapse, it is rubble.
  - After the sword, Ñay plays `village_nay_after` and Yalan plays `village_yalan_after`.
  - The ruins load with Interior dark, and the farm and village with Morning.
  - Before the collapse, the carving's sealed wall is closed even with the gold cone, because the sword isn't drawn yet. After drawing it, the wall opens.
- **Verification:**
  - `tools/dev.sh check`, `tools/dev.sh test` and `tools/dev.sh export` pass.
  - `tools/dev.sh screenshot <path> --app` shows the farm at start in Morning.
  - The milestone summary for Juan Pablo (Definition of Done).

---

## Verification Contract

| Gate | Command | Passes when |
|---|---|---|
| Script and shader health | `tools/dev.sh check` | exit 0, no error lines |
| Automated tests | `tools/dev.sh test`, output saved to a file and exit code printed | exit 0 (not the summary line), every `test_*` passes |
| Dialog fidelity | `tests/test_dialog_matches_approved.gd` (part of the test run) | every approved scene matches `dialog/` line for line |
| Visual checks | `tools/dev.sh screenshot <scratch path>` | the U3, U5, U7, U9, U10, U11, U14 and U15 cases look as described |
| Mac build | `tools/dev.sh export` | `build/Sankuy.app` exists, passes `codesign --verify`, and contains `dialog/` and the `levels/*.json` files |
| Exported-app editing | edit `dialog/farm.txt` in the repo, press F5 in the running app | Ñay's next line shows the edit |
| Human check, round 1 | Juan Pablo playtests the round 1 .app with gamepad and with mouse | he walks both maps, talks to all three villagers, and edits a line |
| Human check, round 2 | Juan Pablo playtests the round 2 .app | the six spec M4 "done when" items hold in both choice branches |

`check` and `test` run after every unit. Screenshots run at the units listed. `export` runs at the end of each round.

---

## Definition of Done

- **Round 1 is done when:**
  - U1–U9 are built and R1–R4, R6–R15 and R26–R28 hold for the farm and the village (the parts of R6 and R28 that round 1 touches).
  - Every gate except "Human check, round 2" passes.
  - The round 1 summary for Juan Pablo is given. Round 2 starts only after he approves.
- **Round 2 (the milestone) is done when:**
  - Every requirement R1–R28 is met.
  - Every gate in the Verification Contract passes.
  - `docs/spec.md` has the approved M4 and M6 sword edits, and nothing else changed in `docs/spec.md` or `docs/story-bible.md`.
- **Both rounds:**
  - `assets/incoming/` is unchanged.
  - The imported requests (`nay`, `yalan`, `kalnal`, `nilpauyki`, `guardian_broken`) are `done`.
  - No dialog text, map layout or tunable number is hard-coded outside `dialog/`, `levels/` and `config/`. Shader and code defaults are fallbacks only.
  - No leftover experimental code, debug prints or abandoned approaches remain in the diff.
- **The milestone summary for Juan Pablo, in plain language, covers:**
  - what to test, with both devices, mapped to the six spec checks, including both choice branches;
  - where things live: `dialog/` for every line (and how `{Name}` tags and `# [event]` lines work), `dialog/terms.json` for names and icons, `levels/` and the `.json` companions for maps, villagers and exits, `config/time_of_day/` for the light, `config/sword_look.tres` for the sword in hand, `config/npc.tres` and `config/dialog.tres` for talking;
  - that F5 reloads configs and dialog, and that map edits need a restart;
  - the dev keys: F6 to jump between maps (including the deer clearing), F7 to give or take the sword, G to preview gold;
  - that M6 will request the pictures of Ulun holding the sword;
  - the question to answer: does the story flow read well, and does the sword feel like it's in his hand?

---

## Risks and Dependencies

| Risk | Mitigation |
|---|---|
| Emoji icons don't draw, or draw grey, in the dialog box | System font fallback gives Apple Color Emoji on macOS (KTD5). An image in `assets/ui/` overrides any icon. U5 screenshots check it, and a stop condition applies |
| The ruins are too dark to read, or Interior dark looks the same as Morning | A light travels with Ulun, with energy per preset (KTD10). U10 screenshots check it, and a stop condition applies |
| The held sword looks wrong in some views (floats in front when walking away, or detaches from the hand) | Per-view offsets and behind or in front live in `config/sword_look.tres` for tuning without code (KTD12). U14 screenshots cover all five views |
| A converted dialog line drifts from the approved text | `test_dialog_matches_approved.gd` compares every scene (R6) |
| A mistake in a map's companion file breaks the story silently | The companion loader reports every mismatch on screen with `[line, column]` (KTD2). U9 and U15 tests assert no messages |
| The player gets stuck: the carving is hard to find, or the collapse traps him in the wrong place | The ruins layout leaves the sealed wall as the only exit (U15), and the integration test walks both branches end to end. The playtest judges how easy the carving is to find |
| The exported app has no dialog or companion files | The export filter is extended (Implementation Constraints), and the Mac build gate checks the app's contents |
| Changing the start level breaks M3 tests | `test_clearing.json` gives the sword, and the M3 tests open the clearing by name (U8) |

---

## Sources and Research

- Spec: `docs/spec.md` sections 2 (Interact), 3 (cone color, sun carvings, time of day and its preset table), 5 (legend, companion files, chests not on the farm), 6 (dialog format, `terms.json`, icons) and 9 (M4 build and done-when list, M6).
- Story bible: `docs/story-bible.md` section 3, Act 1 steps 1–3, and section 4 villagers and stone guardians.
- Dialog: `docs/dialog-intro.md` v3, approved 2026-12-21, including the hints planted for the twist.
- Asset requests: `assets/requests/nay.md`, `yalan.md`, `kalnal.md`, `nilpauyki.md`, `guardian_broken.md` (statues mirror only, so the hall runs sideways with the altar at the right end).
- M3 plan: `docs/plans/2026-12-24-0008-feat-m3-sword-hidden-enemies-plan.md`, KTD2 (scene-owned state for test isolation), KTD4 (hits on the press), KTD9 (in-place restart).
- M2 plan: `docs/plans/2026-12-23-2150-feat-m2-walking-camera-vision-plan.md`, KTD3 (`is_point_visible`) and KTD5 (post-process, alpha discard).
- Code to build on:
  - `scripts/game.gd` (level build, restart, fade)
  - `scripts/level/level_grid.gd` and `level_builder.gd`
  - `scripts/player/ulun.gd` (`controls_enabled`, swing, arc, sprite views)
  - `scripts/player/facing.gd` (views and flips)
  - `systems/vision/vision_system.gd` (`set_gold`, uniforms)
  - `systems/vision/enemy_reveal.gd`
  - `scripts/autoload/config_store.gd` (typed configs, repo folder next to the app)
  - `scripts/autoload/dev_keys.gd`
  - `scripts/ui/hearts_hud.gd`
  - `export_presets.cfg` (`include_filter`)
- Learnings: `docs/solutions/workflow-issues/test-run-verdict-is-the-exit-status.md`.
