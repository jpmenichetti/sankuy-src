---
title: M6b Playtest Fixes - Plan
type: fix
date: 2026-12-31
origin: docs/m6b-fixes.md
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# M6b Playtest Fixes - Plan

## Goal Capsule

- **Objective:** In Juan Pablo's next playtest the eight notes in `docs/m6b-fixes.md` no longer happen, so M6b can be closed before M6c.
- **Authority:** `docs/m6b-fixes.md`, then `CLAUDE.md`, then this plan. Its "(detail)" items are suggestions that may be tuned. Its "Waiting for Juan Pablo" items are not touched.
- **Execution profile:** one branch (`feat/m6b-music-sound`), one PR with the rest of M6b, inline execution.
- **Stop conditions:** a cause that turns out to be different from the note and changes what the player would get; the game being open when an export is due (export waits).
- **Ships it:** Juan Pablo playtests; code review and PR come after their approval.

## Product Contract

### Summary

Seven fixes are finished here: music level on a new install, water and wood ambience, the shrine-door sounds, two replaced recordings, the laughter's volume and timing, and Ulun blurred in bed.

### Problem Frame

The playtest of the M6b build found sounds that are too loud, inaudible or unconvincing, and one visual fault found along the way.

### Requirements

- R1. With no settings file, Music is 5 and Sounds is 10; an existing file keeps its values.
- R2. The river is audible by the river, in the wood and in Siltikalun without covering music or enemy steps.
- R3. Away from water the grey wood has only the branch creaks, and one water sound plays at most.
- R4. An eye lighting, an eye going out and the pillar sinking each have their own audible sound over the shrine music; the thud lands with the pillar.
- R5. `stone_scrape` is audible everywhere else it is used.
- R6. The new watching-hall statue and guardian-hit recordings are in the game at fitting volumes.
- R7. The laughter is clearly heard over the memory cue and has about 3 s before the picture focuses.
- R8. Ulun is sharp whenever he is drawn, asleep or awake, inside or outside the cone; the rest of the room stays soft.
- R9. `docs/music.md` section 5 lists the three new sounds and says which were replaced.

### Scope Boundaries

- **Waiting on Juan Pablo:** the longer laughter recording (R7's last part), and whether the scale sound changes.
- **Elsewhere:** title-screen music is M6d.
- **Not built:** reviving a still-fading ambience player when a map is re-entered within 2 s. River, wood and the neighbouring water maps share the sound, so it plays on unbroken; build it if two streams are ever heard.

## Planning Contract

### Key Technical Decisions

- KTD1. The music default is a new number in `config/music.tres`, handed to the settings store as its fallback; the store stays free of config access. Sounds keeps the loudest step.
- KTD2. The sleeping picture gets its own "keep this sharp" test in `systems/vision/vision_post.gdshader`, in view space. It is a billboard tilted toward the camera, so the upright-card test used for standing characters misses its pixels. Its transparent pixels write no depth, so the bed around him stays soft.
- KTD3. Volumes are set from loudness measurements of the imported recordings against the level each had or the music it must be heard over, not by taste; Juan Pablo's ear decides afterwards.
- KTD4. The three new sounds get built-in stand-ins like every other name, so a missing file never breaks the game.

### Assumptions

- The bed stays soft unless a screenshot shows the sharp sleeper looking pasted on.
- Volume numbers in "(detail)" items are starting points.

## Implementation Units

### U1. Music starts at 5

- **Goal / Requirements:** R1.
- **Files:** `scripts/config/music_config.gd`, `config/music.tres`, `scripts/save/settings_store.gd`, `scripts/autoload/audio_settings.gd`, `tests/test_settings.gd`.
- **Approach:** per KTD1.
- **Test scenarios:**
  - No file: Music 5, Sounds 10.
  - A file with Music 8 and Sounds 3 reads back unchanged.
  - A file without a `music` key, or unreadable, gives Music 5.
- **Verification:** the Settings screen shows 5 and 10 on a clean settings path.

### U2. Door-puzzle sounds

- **Goal / Requirements:** R4.
- **Files:** `scripts/audio/placeholder_sounds.gd`, `tools/sounds.py`, `scripts/config/sound_config.gd`, `config/sound.tres`, `scripts/story/door_puzzle.gd`, `tests/test_placeholder_sounds.gd`, the door-puzzle test file.
- **Approach:** add `eye_open`, `eye_shut`, `pillar_sink`. An eye opening or shutting plays its own sound; the sound that starts with the pillar's movement becomes `pillar_sink`. The floor button and the jaws keep `stone_scrape`.
- **Test scenarios:**
  - A disc lighting plays `eye_open`; going out plays `eye_shut`.
  - Pressing the button plays `stone_scrape`, then `pillar_sink` when the pillar starts down.
  - Each new name has a stream and a volume.
- **Verification:** the sounds tool reports no built-in sound.

### U3. Recordings and volumes

- **Goal / Requirements:** R2, R3, R5, R6, R7.
- **Dependencies:** U2.
- **Files:** `assets/audio/`, `config/sound.tres`, `config/pictures.tres`, `scripts/config/pictures_config.gd`, `scripts/config/sound_config.gd`, `tests/test_full_picture.gd`, `tests/test_music.gd` or the ambience test.
- **Approach:** run `tools/dev.sh sounds`, then set per KTD3: stream about -19; wood wind so only creaks are noticed; statue, guardian hit, `stone_scrape`, and the three new sounds; laughter about -4 and `memory_laughter_seconds` about 3.
- **Test scenarios:**
  - Walking river to wood and back leaves exactly one `stream_loop` player.
  - The memory picture stays in its laughter phase for the configured seconds before focusing.
- **Verification:** measured levels are recorded in the hand-over; no import leaves a sound out.

### U4. Ulun sharp in bed

- **Goal / Requirements:** R8.
- **Files:** `systems/vision/vision_post.gdshader`, `systems/vision/vision_system.gd`, `systems/vision/light_card.gd`, `scripts/props/resting_place.gd`, `tests/test_house.gd`.
- **Approach:** per KTD2. The bed reports the sleeping picture's centre and half size only while it is shown; the vision system passes it to the shader, or nothing.
- **Execution note:** reproduce in screenshots first (both lie-downs), then confirm the same shots are sharp.
- **Patterns to follow:** `LightCard` group and `card()` on `scripts/player/ulun.gd`; `docs/solutions/developer-experience/custom-shaders-on-sprites-and-cutouts-need-hand-made-texture-billboard-and-alpha.md`.
- **Test scenarios:**
  - An empty bed reports no sharp picture.
  - With him lying, it reports one centred on the picture, `sleeper_tiles` across.
  - In the night scene the vision system receives it while he sleeps outside the cone, and drops it when he gets up.
- **Verification:** screenshots of both lie-downs show him sharp with the room soft. Headless tests cannot see the shader, so the screenshots are the proof.

### U5. Notes and build

- **Goal / Requirements:** R9.
- **Dependencies:** U1-U4.
- **Files:** `docs/music.md`, `docs/m6b-fixes.md` (committed as written).
- **Approach:** add the three sounds, mark `statue_scrape`, `guardian_hit` (now two takes) and `wood_wind_loop` as replaced, and put Juan Pablo's new laughter prompt on its row. Then export the Mac and Windows apps.
- **Test expectation:** none -- documentation and packaging.

## Verification Contract

| Check | Command | Passes when |
|---|---|---|
| Scripts load | `tools/dev.sh check` | no Godot error line |
| Tests | `tools/dev.sh test` (background) | exit status 0 |
| Sounds | `tools/dev.sh sounds` | 0 built-in, nothing left out |
| Blur | `tools/dev.sh screenshot` | sleeper sharp, room soft |
| Apps | `tools/dev.sh export`, `export-windows` | built and Mac signature verified, with the game closed |

## Definition of Done

- R1-R9 met, or named as waiting (the longer laughter).
- All checks pass and no experimental code or scratch test files remain.
- Juan Pablo has a plain list of what to test.
