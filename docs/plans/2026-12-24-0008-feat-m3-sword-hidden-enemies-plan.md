---
title: M3 Sword and Hidden Enemies - Plan
type: feat
date: 2026-12-24
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# M3 Sword and Hidden Enemies - Plan

## Goal Capsule

- **Objective:** Juan Pablo can fight a few blind, poisoned deer in a test clearing and judge whether the fight is tense but fair. He swings the sword where he looks. He heals the deer instead of killing them. He sidesteps charges so the deer crash into trees. He stands still to make a deer lose him. He loses hearts, dies and comes back. He can't see a deer unless he looks at it, but he can hear it and glimpse it moving in the fog.
- **Means:** A pure deer state machine driven by noise events (KTD1, KTD2). An arc test for the sword (KTD4). A reveal pass in `systems/vision/` that reuses the M2 line-of-sight check (KTD5). Fog shapes drawn above the dimming quad (KTD6). Positional placeholder sounds heard from Ulun's position (KTD7).
- **Authority:** `docs/spec.md` (v0.5, sections 2, 3 and 9) and `docs/story-bible.md` (Poisoned deer) govern product behavior. This plan's Requirements win over its units. KTDs win on mechanism.
- **Execution profile:** One PR on a feature branch. Units land as separate commits in the order below.
- **Stop conditions:**
  - Stop and ask before changing `docs/spec.md` or `docs/story-bible.md`.
  - Stop and ask before adding any third-party add-on.
  - Never modify or delete a file in `assets/incoming/`.
  - Never add roots or words to the Ulmanuyla dictionary.
  - If fog shapes can't be drawn faint but visible above the dimming quad after the U8 screenshot checks (KTD6), stop and report before switching to a screen-space overlay.
- **Who finishes:** `ce-work` builds and verifies U1–U9 and exports the .app. Juan Pablo playtests the fight and says whether it is tense but fair, and which numbers to tune.

---

## Product Contract

### Summary

This plan covers all of M3 in a new test clearing with three poisoned deer. Ulun has the sword from the start and swings it toward where he looks. The deer hunt by sound, charge, crash and get dazed, and lose Ulun when he stands still. Enough sword hits heal a deer, and it runs away. Ulun has hearts, takes damage, dies, and the room resets. Deer outside his sight are hidden, show as faint shapes when they move, and can be heard from any direction. Asset requests for deer art and heart icons are written with this plan: `assets/requests/deer.md` and `assets/requests/heart.md`.

### Problem Frame

M2 made the vision cone feel right, but nothing in the world is hidden yet, so the cone has no stakes. The game's premise is that the farmer sees only where he looks, and that only matters once something dangerous can be behind him. The deer was designed for exactly this. It is blind like the farmer is half-blind. It hunts by sound, so moving is risky and standing still is a defense. It charges in a straight line, so stepping aside is the counter. If this first fight isn't tense but fair, the grey wood in M5 and every later enemy inherit the problem.

The story also sets a rule the combat has to honor: the sword heals, it doesn't kill. The deer are victims of the poison, and beating one has to read as curing it.

Juan Pablo is not a programmer and will judge fairness by feel, so every number that shapes the fight must be tunable in `config/` and reloadable with F5, as the cone is today.

### Requirements

**Sword**
- R1. Pressing attack swings the sword in Ulun's look direction. It hits every poisoned deer inside a short arc in front of him, but never through a wall, tree or rock.
- R2. A swing makes a noise the deer can hear (R6).

**Hearts, damage and respawn**
- R3. Ulun's hearts show on screen at all times. A charging deer that reaches him costs hearts, knocks him back, and leaves him briefly unhurtable, which the game shows.
- R4. When his hearts reach zero, the screen fades and the room restarts: Ulun is back on the level's start with full hearts, and every deer is back on its starting spot, poisoned.

**The poisoned deer**
- R5. A poisoned deer never reacts to what it could see. It reacts only to noises: Ulun's footsteps while he walks, his swings, and crashes.
- R6. A deer hears a noise within its hearing range, scaled by the noise's loudness. Swings and crashes are louder than footsteps, so they reach deer further away. Sound passes through walls and trees.
- R7. When a deer hears a noise, it gives a warning (a snort and a lowered head), then charges in a straight line at the spot it heard. It does not steer during the charge.
- R8. A charge that runs into a wall, tree, rock or water makes a crash (sound and noise) and leaves the deer dazed for the dazed time. A charge that hits nothing runs on a little past the spot and stops.
- R9. A deer that hears nothing for a while loses Ulun and calms down. A calm deer wanders slowly near where it started.
- R10. Every sword hit on a poisoned deer counts toward healing it, whatever it is doing. A hit that lands on a deer that isn't dazed knocks it back and interrupts its charge.
- R11. After enough hits the deer is healed: the grey burns off to warm brown, it runs away from Ulun, and it leaves the room. A healed deer never attacks and is not hidden by the cone.

**Hidden enemies**
- R12. A poisoned deer outside the visible area is not drawn. It appears as soon as any part of its body is in view.
- R13. A hidden deer that is moving shows as a faint, detail-less shape. Its opacity, and whether a still deer shows at all, are set in `config/vision.tres`.
- R14. Deer make positional placeholder sounds (hooves, snorts, crashes) that can be heard in any direction. A sound to Ulun's right on screen comes from the right speaker.

**Tuning and levels**
- R15. Hearing range, charge speed, dazed time, hits to heal, hearts and damage, and the other numbers of the fight live in `config/`. F5 reloads them while the game runs.
- R16. `E` in a level file places a poisoned deer. A new `levels/test_clearing.txt` opens by default, and `levels/test_field.txt` stays playable by changing `start_level`.

**Assets**
- R17. Requests for deer art and heart icons exist in `assets/requests/`. Simple shapes stand in until the images arrive, and arriving images are used without code changes.

### Success Criteria

- Juan Pablo can answer the spec's M3 question from the playtest: is it tense but fair?
- All seven spec "done when" checks for M3 pass on the exported .app.

### Key Decisions

- **Ulun has the sword from the start, and the cone stays pale.** Finding the sword and the gold cone belong to M4. The G key still previews gold. Governs R1.
- **The whole room resets on death.** Simple and predictable for a test room, and it matches M5's "dying restarts at the edge of the clearing". Governs R4.
- **Every hit counts, dazed or not.** Being dazed is the safe window, not the only window. Governs R10.
- **Calm deer wander.** A deer standing still makes no sound and shows no fog shape, so wandering is what makes "a moving enemy behind you" testable. Governs R9, R13.
- **Healed deer stop being enemies.** Once healed, a deer is dimmed like terrain instead of hidden, as the spec treats non-enemies. Governs R11.

### Scope Boundaries

- Finding the sword, the gold cone, the farm, NPCs and dialog stay in M4.
- Only the poisoned deer. No antlered stag, no herd choreography (one, then two, then three) and no grey-wood map; those are M5.
- No real sound effects or music; placeholder tones only (M6).
- No attack picture for Ulun. He squashes in code and a placeholder arc shows the swing.
- No save, no checkpoints beyond the room start.

Considered and not built:
- **Deer pathfinding around obstacles.** The charge is straight by design (R7), and a calm deer only wanders a few tiles. Revisit if wandering deer visibly get stuck on trees in the playtest.
- **Walls muffling sound.** The spec says sounds are heard in any direction. Revisit if the playtest finds deer behind walls react unfairly.
- **Deer bumping into each other.** Deer pass through each other. Revisit if the M5 herd needs it.
- **Half hearts.** Whole hearts are enough to judge fairness with three deer. Revisit if tuning damage needs finer steps.
- **A blurred fog shape for the placeholder blocks.** A flat faint silhouette already shows no detail. A soft blur comes when the deer art arrives.

#### Deferred to Follow-Up Work

- A run sheet for the deer and the antlered stag, requested when M5 is planned (noted in `assets/requests/deer.md`).
- An attack pose for Ulun (spec section 4, optional).

---

## Planning Contract

### Key Technical Decisions

- KTD1. **The deer's behavior is a pure state machine, separate from its body.** A `deer_brain` module holds the state, timers, charge target and heal count, and changes only through events the body feeds it: a heard noise, a frame tick, a crash, reaching the end of a charge, touching Ulun, a sword hit. The body (a `CharacterBody3D`) moves as the brain says and reports what physics found. This makes every rule in R5–R11 testable headless without physics, the way `look_input.gd` is. States: calm, warning, charging, dazed, listening, hurt, healed (see the state diagram below).
- KTD2. **Noise is an event on a scene-owned noise bus, not an autoload.** The game scene owns one noise bus node and hands it to Ulun and each deer when they spawn. A noise carries a position and a loudness factor. A deer hears it when the distance is at most its `hearing_range_tiles` times the loudness, with no line-of-sight check (R6). Ulun makes a footstep noise every `footstep_noise_interval` seconds while he walks. Making the bus a scene node keeps tests isolated: each test game gets its own bus, with no global state left between tests. The loudness factors live in `config/deer.tres` with the hearing range, so all the hearing numbers sit in one file.
- KTD3. **A charge is a fixed direction, and a crash is a head-on hit against the `solid` layer.**
  - When the warning ends, the brain fixes the charge direction toward the latest heard spot. The charge length is the distance to that spot plus `charge_overshoot_tiles`, capped at `max_charge_tiles`.
  - Deer sit on a new physics layer 3, `enemies`, and collide with `solid` only. Ulun keeps colliding with `solid` only, so he and the deer pass through each other physically.
  - A crash is a slide collision whose normal faces against the charge direction more than `crash_head_on_dot`. A glancing touch slides along the obstacle instead. Water's invisible collider is on `solid`, so charging into the river is a crash too (R8).
  - Damage to Ulun is a ground-distance check against `contact_radius_tiles` during a charge, not a physics contact. This keeps Ulun's movement unchanged.
  - At the default charge speed of 9 tiles per second and 60 physics frames per second, a deer moves 0.15 tiles a frame, well under a tree's 0.4-tile radius, so it can't skip through a tree. The config clamp caps charge speed at 20, which still moves under 0.35 tiles a frame.
- KTD4. **A sword hit is an arc test plus one line-of-sight ray.** On attack, if the cooldown allows, every node in the `enemies` group that is within `swing_range_tiles` of Ulun and within half of `swing_arc_degrees` of the look direction is hit. A single ray on the `blocks_sight` layer from Ulun to the deer must be clear (R1). The arc math is a pure function, so it can be tested without physics. Enemies take a hit through one method on the node, so a later enemy type only has to provide that method.
- KTD5. **Hiding enemies reuses M2's true line-of-sight check.** A reveal node in `systems/vision/` listens to `visibility_updated`. For each node in the `enemies` group, it asks `Visibility.is_point_visible()` about three ground points: the body's center and its two edges, sideways to the line from Ulun (spec section 3). Any visible point shows the enemy. Otherwise the enemy is hidden, or shown as a fog shape when it moves faster than `fog_shape_min_speed` (KTD6). A shown enemy stays shown for `reveal_linger_seconds` after it leaves view, so it doesn't flicker at the cone's edge. The reveal node talks to enemies only through a small interface (sight points, speed, set reveal state), so it knows nothing about deer, in the same way the vision system knows nothing about Ulun. It uses raw hit distances, not the shader's wall bleed, so a deer behind a tree's front face stays hidden.
- KTD6. **Fog shapes are drawn after the dimming quad, faint on purpose.** The dimming post-process copies the screen after the opaque pass and draws over it, so anything translucent drawn before the quad disappears (M2 KTD5). A fog shape uses an unshaded, transparent material with opacity `fog_shape_opacity` and a render priority above the quad's, so it draws on top of the dimmed world. Depth testing stays on, so walls still cover a fog shape behind them. When a deer goes to the fog state, its visuals get this material as an override. When it's shown again, the override is removed. When the deer art arrives, the same override works on the sprite.
- KTD7. **Sound is heard from Ulun's position, oriented to the screen.** The camera is orthographic and far above, so it would be a poor listener. An `AudioListener3D` rides on Ulun and copies the camera's yaw every frame, so screen-right is the right speaker (R14). Each deer has its own `AudioStreamPlayer3D` for hooves, snorts and crashes, with attenuation and maximum distance from `config/sound.tres`. Ulun's swing and hurt sounds play from Ulun. Placeholder sounds are generated in code once, as short `AudioStreamWAV` clips: filtered noise for hooves and snorts, a low thump for crashes, a sweep for the swing, a blip for hurt, and a chime for healing. A file named like the sound in `assets/audio/` (for example `deer_snort.wav`) replaces the generated one automatically, the same fallback pattern the level builder uses for textures.
- KTD8. **Ulun's health is a small pure module.** It holds the current and maximum hearts and an unhurtable timer, and it reports damage taken and death. Ulun owns one. A hit during the unhurtable time does nothing. Knockback is a short velocity push that fades over `knockback_seconds`, during which walking input is ignored. While unhurtable, Ulun's sprite blinks by toggling visibility, because sprites use alpha discard and can't fade (M2 KTD5).
- KTD9. **The room restarts in place, not by reloading the scene.** On death the game waits `respawn_delay_seconds` behind a fade, then removes every deer, spawns fresh poisoned deer on the grid's `E` cells, puts Ulun on `P` with full hearts, and snaps the camera to him. The level geometry, configs and messages stay as they are. Reloading the scene would also work in the app, but tests add the game as a child node rather than the current scene, and an in-place reset is directly testable.
- KTD10. **Three new config files, and new fields in two existing ones.** Each new file follows the M2 typed-config pattern, so it is clamped, reported and reloaded by `ConfigStore`.
  - `config/deer.tres`: hearing range and noise loudness factors, footstep noise interval, warning time, charge speed, overshoot and cap, crash threshold, dazed time, lose time, hurt time and knockback, hits to heal, wander speed, radius and pauses, flee speed and time, contact radius, body size.
  - `config/combat.tres`: hearts, charge damage, unhurtable time, Ulun's knockback distance and time, swing range, arc and cooldown, respawn delay and fade time.
  - `config/sound.tres`: per-sound volume, attenuation unit size, maximum distance.
  - `config/vision.tres` gains fog shape opacity (25%), fog shapes only when moving (yes), fog shape minimum speed, and reveal linger time.
  - `config/debug.tres` gains `show_enemy_debug`, which draws each deer's hearing range and state for tuning, like `show_vision_fan`.
- KTD11. **The placeholder deer is a few grey boxes, swapped for sprites when the art arrives.** A body, neck, head and four legs, about Ulun's height, colored poisoned grey and lerped to healed brown over `heal_seconds`. When `deer_poisoned_side.png` exists in `assets/characters/`, the deer uses a Y-billboard `AnimatedSprite3D` instead, flipped for left. It uses the front picture when moving toward the camera, and the healed picture after healing. It follows Ulun's sprite setup (alpha discard, feet on the origin). Both kinds of visuals sit under one node the reveal pass toggles, so KTD5 and KTD6 don't care which one is present.
- KTD12. **`E` becomes a deer spawn, and the clearing becomes the start level.** The grid parser records `E` cells in a list and draws them as floor, instead of noting them as "later". The level builder doesn't change. The game spawns the deer. `config/level.tres` sets `start_level = "test_clearing"`. `E` means "poisoned deer" until a companion file can name other enemy types (spec section 5).

### High-Level Technical Design

Deer states (KTD1):

```mermaid
stateDiagram-v2
  [*] --> Calm
  Calm --> Warning: hears a noise
  Listening --> Warning: hears a noise
  Warning --> Warning: hears a newer noise (target moves)
  Warning --> Charging: warning time ends
  Charging --> Dazed: crashes into an obstacle
  Charging --> Listening: charge runs out
  Charging --> Listening: reaches Ulun (deals damage)
  Dazed --> Listening: dazed time ends
  Listening --> Calm: hears nothing for lose time
  Calm --> Hurt: sword hit
  Warning --> Hurt: sword hit
  Charging --> Hurt: sword hit
  Listening --> Hurt: sword hit
  Hurt --> Warning: hurt time ends (target is the swing)
  Dazed --> Dazed: sword hit (stays dazed)
  Hurt --> Healed: hits reach hits to heal
  Dazed --> Healed: hits reach hits to heal
  Healed --> [*]: flee time ends, deer leaves
```

Dazed and hurt deer ignore noises. Every sword hit adds one to the heal count, in any state.

One physics frame in the clearing:

```mermaid
flowchart TB
  IN[Input] --> ULUN[Ulun: walk, look, attack]
  ULUN -->|footsteps, swings| BUS[Noise bus]
  DEER[Deer bodies] -->|crashes| BUS
  BUS --> BRAIN[Each deer brain: hears within range times loudness]
  BRAIN --> DEER
  DEER -->|charge contact| HEALTH[Ulun health: hearts, unhurtable, death]
  ULUN -->|arc test and ray| DEER
  HEALTH -->|death| RESET[Game: fade, reset room]
  VIS[Vision system: ray fan] --> REVEAL[Enemy reveal: 3 points per deer]
  REVEAL -->|shown, fog or hidden| DEER
  DEER --> AUDIO[Positional sounds]
  LISTEN[Listener on Ulun, camera yaw] --> AUDIO
  HEALTH --> HUD[Hearts on screen]
```

Reveal decision per enemy per frame (directional guidance):

```text
seen = any(is_point_visible(p) for p in enemy.sight_points(from = ulun))
if seen:                       last_seen = now; state = SHOWN
elif now - last_seen < linger: state = SHOWN
elif enemy.speed > fog_min_speed or not fog_only_when_moving: state = FOG
else:                          state = HIDDEN
```

### Output Structure

```text
levels/
  test_clearing.txt     the M3 test level (new)
  README.md             E documented
config/
  deer.tres combat.tres sound.tres     (new)
  vision.tres debug.tres level.tres    (extended)
scripts/
  config/   deer_config.gd combat_config.gd sound_config.gd (new); vision_config.gd debug_config.gd (extended)
  autoload/ config_store.gd (new kinds)
  enemies/  deer.gd deer_brain.gd deer_visuals.gd (new)
  combat/   noise_bus.gd health.gd sword.gd (new)
  audio/    placeholder_sounds.gd (new)
  player/   ulun.gd (footsteps, attack, health, knockback, listener)
  ui/       hearts_hud.gd (new)
  level/    level_grid.gd
  game.gd   (spawning, reset, wiring)
scenes/     game.tscn ulun.tscn deer.tscn (new)
systems/vision/
  enemy_reveal.gd (new)  fog_shape.gdshader or material (new)
tests/      test_deer_brain.gd test_noise_bus.gd test_health.gd test_sword.gd test_enemy_reveal.gd test_deer.gd test_combat_scene.gd test_placeholder_sounds.gd (new); test_level_grid.gd test_config_store.gd test_game_scene.gd test_ulun.gd (extended)
assets/requests/ deer.md heart.md   (written with this plan)
```

### Implementation Constraints

- Godot 4.8.stable at `/Applications/Godot.app/Contents/MacOS/Godot`, Forward+ on Metal.
- Every number the fight depends on lives in `config/` (CLAUDE.md). Shader and generated-sound defaults are only fallbacks.
- Tests extend `res://tests/test_case.gd` and run headless. Headless has no renderer and uses the dummy audio driver, so the look of fog shapes and the sound itself are checked with screenshots and by ear in the playtest, not in unit tests. Audio nodes still run headless, so tests can check which sound was asked for.
- The `attack` action already exists in `project.godot` (left mouse button, gamepad X, and a gamepad axis). U7 confirms the axis is the right trigger and adds a keyboard key only if Juan Pablo has none to use with the mouse.
- Healed deer leave the `enemies` group (R11), so the sword, the reveal pass and contact damage all ignore them without extra checks.

---

## Implementation Units

### U1. Config files for the fight

- **Goal:** Every M3 number has a home in `config/` and reloads with F5.
- **Requirements:** R13, R15
- **Dependencies:** none
- **Files:** `scripts/config/deer_config.gd`, `scripts/config/combat_config.gd`, `scripts/config/sound_config.gd`, `config/deer.tres`, `config/combat.tres`, `config/sound.tres`, `scripts/config/vision_config.gd`, `config/vision.tres`, `scripts/config/debug_config.gd`, `config/debug.tres`, `scripts/autoload/config_store.gd`, `tests/test_config_store.gd`
- **Approach:**
  - Follow KTD10 for the fields. Starting values: hearts 3, charge damage 1, hearing range 7 tiles, footstep loudness 1.0, swing 1.6, crash 2.5, warning 0.6 s, charge speed 9 tiles/s, dazed 2.5 s, lose time 3 s, hits to heal 3, swing range 1.4 tiles, swing arc 120°, swing cooldown 0.35 s, unhurtable 1.0 s, fog opacity 0.25. These are starting points for the playtest.
  - Each field gets a plain-language doc comment and a clamp range, as `player_config.gd` does.
  - Register `deer`, `combat` and `sound` in `ConfigStore`'s kinds.
- **Patterns to follow:** `scripts/config/player_config.gd`, `scripts/autoload/config_store.gd`, `tests/test_config_store.gd`.
- **Test scenarios:**
  - Reloading loads `deer.tres`, `combat.tres` and `sound.tres` and reports each one ok.
  - A `deer.tres` with a charge speed of 50 is clamped to 20, and the report names the field.
  - A holder of `ConfigStore.deer` sees a changed hearing range after a reload without re-reading the store.
  - `vision.tres` keeps its M2 values and adds the fog fields with their defaults.
- **Verification:** `tools/dev.sh check` and `tools/dev.sh test` pass. The F5 report lists the three new files.

### U2. Deer spawns in level files and the test clearing

- **Goal:** A level file can place deer, and the clearing is the level that opens.
- **Requirements:** R16
- **Dependencies:** none
- **Files:** `scripts/level/level_grid.gd`, `levels/test_clearing.txt`, `levels/README.md`, `config/level.tres`, `tests/test_level_grid.gd`
- **Approach:**
  - Follow KTD12. `E` is removed from the "later" table and collected into an enemy cell list.
  - Design `levels/test_clearing.txt` to test every M3 check. An open clearing with scattered trees and rocks to sidestep against. Ulun's start at one edge. Three `E` spread so that one is close and two are further off (a swing or crash near the first should reach the others). A river strip to charge into. A walled corner where Ulun can stand with his back to an open area, so he can test the "moving enemy behind you" check.
  - Document `E` in `levels/README.md`.
- **Patterns to follow:** the `P` handling in `level_grid.gd`, `tests/test_level_grid.gd`.
- **Test scenarios:**
  - A grid with two `E` lists both cells in reading order and draws them as floor.
  - A grid with `E` no longer adds a "comes in a later milestone" note for it.
  - A grid with no `E` has an empty enemy list and stays valid.
  - `levels/test_clearing.txt` parses with no errors or warnings, one start and three enemies.
- **Verification:** Tests pass. A screenshot of the clearing (before deer exist) shows its layout readable under the cone.

### U3. Placeholder sounds and the listener

- **Goal:** The game can play short positional sounds that pan with the screen.
- **Requirements:** R14, R17
- **Dependencies:** U1
- **Files:** `scripts/audio/placeholder_sounds.gd`, `scripts/player/ulun.gd`, `scenes/ulun.tscn`, `tests/test_placeholder_sounds.gd`, `tests/test_ulun.gd`
- **Approach:**
  - Follow KTD7. `placeholder_sounds` returns a stream by name (`deer_hoof`, `deer_snort`, `deer_crash`, `deer_heal`, `sword_swing`, `ulun_hurt`). It prefers `assets/audio/<name>.wav` or `.ogg` when present, and otherwise builds the clip once and caches it.
  - Add an `AudioListener3D` to Ulun, made current when the game starts, with its yaw set from the camera each physics frame.
- **Patterns to follow:** the texture fallback in `scripts/level/level_builder.gd`, `Ulun._texture()`.
- **Test scenarios:**
  - Asking for each of the six names returns a non-empty stream with a positive length.
  - Asking for the same name twice returns the same object (cached).
  - An unknown name returns null without an engine error.
  - After a physics frame in the game scene, Ulun's listener is the current one, and its forward direction matches the camera's yaw on the ground plane.
- **Verification:** Tests pass. With `tools/dev.sh run`, a deer's sounds (after U6) pan left and right as Ulun walks past it.

### U4. Noise bus and Ulun's footsteps

- **Goal:** Ulun's walking and swinging, and deer crashes, become noises that deer can hear.
- **Requirements:** R2, R5, R6
- **Dependencies:** U1
- **Files:** `scripts/combat/noise_bus.gd`, `scripts/player/ulun.gd`, `tests/test_noise_bus.gd`, `tests/test_ulun.gd`
- **Approach:**
  - Follow KTD2. The bus emits one signal per noise with position, loudness and the source node, so a deer can ignore its own crash.
  - The hearing rule is a pure function next to the bus. It takes the distance, the loudness and the hearing range.
  - Ulun counts walking time and emits a footstep noise every interval while he is moving (`MOVING_SPEED` already defines moving). Standing still emits nothing.
- **Patterns to follow:** signals on `vision_system.gd`, the moving check in `ulun.gd`.
- **Test scenarios:**
  - With a hearing range of 7, a footstep (loudness 1.0) 6.9 tiles away is heard and one 7.1 tiles away is not.
  - A swing (loudness 1.6) 10 tiles away is heard. A footstep at the same distance is not.
  - Ulun walking for 1 second with a 0.4 s interval emits two or three footstep noises at his positions.
  - Ulun standing still for 3 seconds emits no noise.
  - A noise's source is reported, so a listener can skip noises it made itself.
- **Verification:** Tests pass. With `show_enemy_debug` on (after U6), walking shows deer reacting at the expected distance.

### U5. The deer brain

- **Goal:** All of the deer's rules live in one pure, tested state machine.
- **Requirements:** R5, R7, R8, R9, R10, R11
- **Dependencies:** U1
- **Files:** `scripts/enemies/deer_brain.gd`, `tests/test_deer_brain.gd`
- **Approach:**
  - Follow KTD1 and the state diagram. The brain reads `ConfigStore.deer` (or a config given in tests) and never touches nodes.
  - Each tick returns what the body should do: stand, wander toward a point, turn toward a point, charge in a direction at a speed, stagger back, or flee from a point.
  - It emits or returns one-shot events the body turns into sounds and noise: warning started, crash, dazed ended, hit taken, healed.
  - The wander target is picked within `wander_radius_tiles` of the spawn point, with pauses between walks. A random source can be passed in, so tests are repeatable.
- **Execution note:** Implement test-first. Each rule in R5–R11 has a scenario below, and the body in U6 should add no rules of its own.
- **Test scenarios:**
  - A calm deer that hears a footstep in range goes to warning and faces the noise spot.
  - A deer that hears a noise out of range stays calm.
  - A warning deer that hears a newer noise keeps warning and moves its target to the newer spot, without restarting the warning time.
  - When the warning time ends, the deer charges in the fixed direction toward the target at the charge speed.
  - A charging deer ignores new noises and keeps its direction.
  - A charge whose length passes the distance to the target plus the overshoot ends in listening, with no crash.
  - A charge toward a spot 30 tiles away stops at the maximum charge length.
  - A crash during a charge leads to dazed, and the crash event is reported once.
  - A dazed deer ignores noises. After the dazed time it is listening.
  - A listening deer that hears nothing for the lose time becomes calm. One that hears a footstep before then goes to warning.
  - Touching Ulun during a charge reports contact once and ends the charge in listening.
  - A sword hit on a charging deer interrupts the charge, staggers it back for the hurt time, and counts one hit. Afterward it warns toward the swing spot.
  - A sword hit on a dazed deer counts one hit and leaves it dazed, with its dazed timer unchanged.
  - The hit that reaches hits to heal makes the deer healed in any state, and the healed event is reported once.
  - A healed deer ignores noises and hits and flees away from the given point. After the flee time it reports it is done.
  - A calm deer with a fixed random source wanders only to points within the wander radius of its spawn.
  - A reloaded config (a new dazed time) applies to the next daze.
- **Verification:** Tests pass, covering every transition in the state diagram.

### U6. The deer body and placeholder look

- **Goal:** Deer stand in the clearing, move, crash, make sounds and noise, and look poisoned or healed.
- **Requirements:** R7, R8, R11, R14, R17
- **Dependencies:** U2, U3, U4, U5
- **Files:** `scenes/deer.tscn`, `scripts/enemies/deer.gd`, `scripts/enemies/deer_visuals.gd`, `project.godot` (layer 3 name), `config/level.tres` (`enemies_layer`), `scripts/config/level_config.gd`, `scripts/game.gd`, `tests/test_deer.gd`
- **Approach:**
  1. Follow KTD3 for layers, movement and crash detection, and KTD11 for the look. The deer joins the `enemies` group, listens to the noise bus, feeds the brain, and applies its orders with `move_and_slide`.
  2. Sounds: hooves at a step rhythm while moving, a snort when the warning starts, a crash thump, a heal chime. A crash also emits a crash noise on the bus.
  3. Healing: leave the `enemies` group, lerp to brown over `heal_seconds`, flee, then free the node once it is hidden from view or the flee time runs out.
  4. Contact: during a charge, the deer checks its ground distance to Ulun and reports contact to the brain and to Ulun's health (U7). Until U7 lands, contact is only reported.
  5. The game spawns one deer per enemy cell and gives each the noise bus and Ulun.
  6. With `show_enemy_debug` on, draw the hearing circle and a state label above each deer.
- **Patterns to follow:** `scripts/player/ulun.gd` (body, sprite setup, config changed signal), `scripts/level/level_builder.gd` (meshes and materials), `tests/test_game_scene.gd` (physics-frame tests).
- **Test scenarios:**
  - The clearing spawns three deer at its `E` cells, each in the `enemies` group, on layer 3 with mask `solid`.
  - A deer placed 3 tiles from a tree, given a noise on the tree's far side, charges and ends dazed within the expected time, and a crash noise is emitted at its position.
  - A deer charging across open floor toward a noise ends listening past the noise spot, with no crash.
  - A deer that charges along a wall at a shallow angle slides along it and doesn't count it as a crash.
  - A deer that crashes makes a second deer in range start its warning (R6 integration through the bus).
  - A healed deer is no longer in the `enemies` group and is freed after the flee time.
  - A deer ignores the crash noise it made itself.
- **Verification:** Tests pass. A screenshot shows three grey placeholder deer in the clearing. In `tools/dev.sh run`, walking near a deer makes it snort and charge.

### U7. Sword, hearts and damage

- **Goal:** Ulun can heal deer with the sword, and a charge can hurt him.
- **Requirements:** R1, R2, R3, R10
- **Dependencies:** U4, U6
- **Files:** `scripts/combat/sword.gd`, `scripts/combat/health.gd`, `scripts/player/ulun.gd`, `project.godot` (attack bindings, only if needed), `tests/test_sword.gd`, `tests/test_health.gd`, `tests/test_ulun.gd`
- **Approach:**
  - Follow KTD4 for the swing and KTD8 for health and knockback. The sword module owns the cooldown, the pure arc test, and the line-of-sight ray through the vision system's caster or a direct physics ray on `blocks_sight`.
  - A swing emits a swing noise at Ulun's position, plays the swing sound, squashes his sprite briefly, and shows a short placeholder arc mesh in the look direction.
  - A swing calls the hit method on each deer it hits, passing Ulun's position, so a hurt deer warns toward the swing.
  - Deer contact (U6) calls `health.take(charge_damage, from)`. Ulun is pushed away from the deer and blinks while unhurtable.
  - Confirm the `attack` bindings (Implementation Constraints).
- **Patterns to follow:** `scripts/player/look_input.gd` (pure module owned by Ulun), `systems/vision/physics_caster.gd` (ray on a layer).
- **Test scenarios:**
  - The arc test hits a deer 1 tile straight ahead, misses one 1 tile directly behind, and misses one 2 tiles ahead with a 1.4-tile range.
  - With a 120° arc, a deer 55° off the look direction is hit and one 65° off is not.
  - Two deer in the arc are both hit by one swing.
  - A deer within range behind a rock is not hit (ray blocked).
  - A second attack inside the cooldown does nothing, and one after the cooldown swings.
  - A swing emits one noise with the swing loudness at Ulun's position.
  - Health with 3 hearts takes 1 and has 2. A second hit within the unhurtable time is ignored. A hit after it lands.
  - Taking the last heart reports death once, and further damage reports nothing.
  - In the game scene, a deer charging into Ulun costs one heart and moves him away from the deer.
  - Three swings on a dazed deer in the game scene heal it (Covers R10, R11).
- **Verification:** Tests pass. In `tools/dev.sh run`, a deer can be healed with the sword, and a charge that lands takes a heart.

### U8. Hidden enemies and fog shapes

- **Goal:** Deer outside Ulun's sight disappear, show as faint shapes when moving, and reappear when he looks at them.
- **Requirements:** R12, R13
- **Dependencies:** U1, U6
- **Files:** `systems/vision/enemy_reveal.gd`, `systems/vision/fog_shape.gdshader` (or a `StandardMaterial3D` built in code, whichever can take the render priority), `scripts/enemies/deer.gd`, `scripts/enemies/deer_visuals.gd`, `scripts/game.gd`, `tests/test_enemy_reveal.gd`
- **Approach:**
  - Follow KTD5 for the decision and KTD6 for drawing. The reveal node is created by the game next to the vision system and connected to `visibility_updated`.
  - The deer provides its sight points, its speed and a way to set shown, fog or hidden on its visuals node.
  - Check in screenshots that a fog shape is faint, drawn over the dimmed ground, and covered by a wall in front of it. If the screenshots fail, the stop condition in the Goal Capsule applies.
- **Patterns to follow:** `systems/vision/vision_system.gd` (no knowledge of the actor), `tests/grid_caster.gd` with `tests/test_vision_system.gd` (scans without physics).
- **Test scenarios:**
  - With a grid caster, an enemy straight ahead inside the cone is shown.
  - An enemy behind Ulun that is moving is in fog. Standing still, it is hidden.
  - With fog only when moving turned off, a still enemy behind Ulun is in fog.
  - An enemy behind a wall inside the cone's angle is hidden or in fog, never shown.
  - An enemy whose center is hidden but whose edge sticks out past a tree's side is shown.
  - An enemy that leaves the cone stays shown for the linger time, then switches.
  - An enemy inside the near radius behind Ulun is shown.
  - A healed deer (out of the `enemies` group) is never hidden.
- **Verification:** Tests pass. Screenshots show the three cases: a deer in the cone drawn clearly, a moving deer behind Ulun as a faint shape, and a still deer behind Ulun not drawn.

### U9. Hearts on screen, death and respawn, and milestone wrap-up

- **Goal:** The fight loop is complete, and Juan Pablo has a build and a test list.
- **Requirements:** R3, R4, R15, R16, R17, and all requirements through integration
- **Dependencies:** U1–U8
- **Files:** `scripts/ui/hearts_hud.gd`, `scenes/game.tscn`, `scripts/game.gd`, `tests/test_combat_scene.gd`, `tests/test_game_scene.gd`, `assets/requests/deer.md`, `assets/requests/heart.md`
- **Approach:**
  - The hearts row sits under the corner label. It uses `assets/ui/heart_full.png` and `heart_empty.png` when present, and simple drawn shapes otherwise.
  - On death, input stops, the screen fades over the fade time, and the game resets the room (KTD9), then fades back in.
  - The corner label reads "Sankuy M3 test clearing" and, with dev tools on, lists F5, G or Back.
  - Take screenshots of the full set: clearing at start, a deer in view, a fog shape behind Ulun, the hearts row after a hit, the fade.
  - Export the .app. Check that an F5 reload in the app picks up an edit to the repo's `config/deer.tres`.
- **Patterns to follow:** `scenes/game.tscn` Hud, `scripts/ui/message_overlay.gd`.
- **Test scenarios:**
  - The game scene opens `test_clearing` by default, spawns three deer and shows three full hearts.
  - A hit shows two full hearts and one empty.
  - Reaching zero hearts resets the room after the respawn delay: Ulun is on `P` with full hearts, there are three poisoned deer on the `E` cells, and none is healed.
  - A deer healed before death is back, poisoned, after the reset.
  - Damage during the fade does nothing, and the reset happens once.
  - Changing `start_level` to `test_field` still opens the M2 field with no deer and no errors.
- **Verification:**
  - `tools/dev.sh check`, `tools/dev.sh test` and `tools/dev.sh export` pass.
  - `tools/dev.sh screenshot <path> --app` shows the clearing loaded in the exported app, with no level error.
  - With `build/Sankuy.app` open, editing `config/deer.tres` in the repo and pressing F5 changes the deer's behavior, and the message names the repo folder.

---

## Verification Contract

| Gate | Command | Passes when |
|---|---|---|
| Script and shader health | `tools/dev.sh check` | exit 0, no error lines |
| Automated tests | `tools/dev.sh test` | exit 0, every `test_*` passes |
| Visual checks | `tools/dev.sh screenshot <scratch path>` | the U2, U6, U8 and U9 screenshot cases look as described |
| Mac build | `tools/dev.sh export` | `build/Sankuy.app` exists and passes `codesign --verify` |
| Exported-app tuning | edit `config/deer.tres`, press F5 in the running app | the deer change, and the reload message appears |
| Human check | Juan Pablo playtests the .app with gamepad and with mouse | the seven spec M3 "done when" items hold, and he says whether the fight is tense but fair |

`check` and `test` run after every unit. Screenshots run after U2, U6, U8 and U9. `export` runs at the end.

---

## Definition of Done

- Every requirement R1–R17 is met.
- Every gate in the Verification Contract passes.
- `assets/incoming/` is unchanged.
- `assets/requests/deer.md` and `heart.md` are `requested` (or `done` if the images arrived and were wired in during the work).
- No tunable number of the fight is hard-coded outside `config/`. Shader and generated-sound defaults are fallbacks only.
- No leftover experimental code, debug prints or abandoned approaches remain in the diff.
- The milestone summary for Juan Pablo, in plain language, covers:
  - what to test, with both devices, mapped to the seven spec checks;
  - which file holds which numbers (`config/deer.tres` for the deer, `config/combat.tres` for the sword and hearts, `config/sound.tres` for volumes, `config/vision.tres` for the fog shapes), and that F5 reloads them;
  - how to turn on `show_enemy_debug` to see the hearing ranges, noting that it works with `tools/dev.sh run` or after a re-export, not by editing the repo's `config/debug.tres` while the .app is open (the app always reads `debug.tres` from its packed copy);
  - how to move the deer in `levels/test_clearing.txt`;
  - the two asset requests waiting for him;
  - the question to answer: is it tense but fair?

---

## Risks and Dependencies

| Risk | Mitigation |
|---|---|
| Fog shapes vanish or get dimmed like the world, because of draw order with the dimming quad | Render priority above the quad (KTD6), proven by U8 screenshots. A stop condition applies before switching to a screen-space overlay |
| Grazing a wall or tree counts as a crash, or a head-on hit slides along instead | The head-on threshold is in `config/deer.tres` (KTD3), and U6 tests both cases in physics |
| A deer that just recovered from a daze next to a tree hears a swing behind the tree and crashes again at once, so it feels stuck | Hurt and dazed deer ignore noises (U5), so this can only happen once it is listening again. Watch for it in the playtest and tune lose and dazed times |
| The fight feels unfair because a hidden deer charges with no warning | The snort plays from the deer's position whether it is shown or hidden (KTD7), and the warning time is tunable |
| Sounds are too quiet or don't pan, because the listener sits on the far camera | Listener on Ulun with the camera's yaw (KTD7), checked in U3 |
| Headless tests can't hear or see the sounds and fog shapes | Tests check which sound and reveal state were set. Screenshots and the playtest cover the rest (Implementation Constraints) |

---

## Sources and Research

- Spec: `docs/spec.md` sections 2 (controls, swing in look direction), 3 (hidden enemies, fog shapes, positional sounds, visibility from 2–3 body points, tunables), 5 (level legend, companion files) and 9 (M3 build and done-when list).
- Story bible: `docs/story-bible.md`, "Poisoned deer" (role and art notes) and outline step 4 (the grey wood).
- M2 plan: `docs/plans/2026-12-23-2150-feat-m2-walking-camera-vision-plan.md`, KTD3 (`is_point_visible` meant for M3 reuse), KTD5 (post-process and alpha), KTD9 (config store).
- Existing code to build on: `systems/vision/visibility.gd` (true line of sight), `systems/vision/vision_system.gd` (`visibility_updated` signal), `systems/vision/physics_caster.gd` (rays on a layer), `scripts/player/ulun.gd` (body, sprite and texture fallback), `scripts/level/level_grid.gd` (`P` handling, the "later" table), `tests/grid_caster.gd` (physics-free scans), `tests/test_game_scene.gd` (scene tests).
- Godot docs, `AudioListener3D` and `AudioStreamPlayer3D` (attenuation, current listener): https://docs.godotengine.org/en/stable/classes/class_audiolistener3d.html, https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer3d.html
- Godot docs, `AudioStreamWAV` (clips built from PCM data in code): https://docs.godotengine.org/en/stable/classes/class_audiostreamwav.html
- Godot docs, `Material.render_priority` (draw order among transparent materials): https://docs.godotengine.org/en/stable/classes/class_material.html
- `docs/solutions/` doesn't exist yet. M1 and M2 recorded no learnings.
