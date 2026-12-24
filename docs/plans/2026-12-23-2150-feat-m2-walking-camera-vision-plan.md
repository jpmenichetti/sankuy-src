---
title: M2 Walking, Camera and Field of View - Plan
type: feat
date: 2026-12-23
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# M2 Walking, Camera and Field of View - Plan

## Goal Capsule

- **Objective:** Juan Pablo can play a test level as Ulun with a gamepad or with keyboard and mouse, and judge whether "you only see what you face" feels good. He walks and looks independently. Walls, trees and rocks block both his path and his sight. Everything outside the cone is dimmed but readable. He can retune the cone from a text file while the game runs.
- **Means:** A text-grid level loader, Ulun's billboard sprite with separate move and look input, a following camera, and a self-contained vision system in `systems/vision/`. The vision system casts a ray fan (KTD3) and dims the screen with one post-process shader (KTD4).
- **Authority:** `docs/spec.md` (v0.5) governs product behavior. This plan's Requirements win over its units. KTDs win on mechanism.
- **Execution profile:** One PR on a feature branch. Units land as separate commits in the order below.
- **Stop conditions:**
  - Stop and ask before changing `docs/spec.md` or `docs/story-bible.md`.
  - Stop and ask before adding any third-party add-on.
  - Never modify or delete a file in `assets/incoming/`.
  - If the post-process approach (KTD4) cannot keep Ulun's sprite and the walls readable after the U6 screenshot checks, stop and report before switching to per-material shaders.
- **Who finishes:** `ce-work` builds and verifies U1–U7 and exports the .app. Juan Pablo playtests the feel with both input devices and approves or asks for tuning.

---

## Product Contract

### Summary

This plan covers all of M2. Ulun's approved art replaces the capsule, and a camera follows him through a test level read from `levels/`. The pale vision cone is cut by obstacles, and the world outside it is dimmed and greyed. The cone's numbers live in `config/vision.tres`. Two test-only keys help the playtest: one reloads the config files without a restart, and one previews the gold cone. Enemies, the sword, sun carvings and time-of-day presets stay in later milestones.

### Problem Frame

M1 left a green capsule walking in a hand-built room under a fixed camera. Nothing yet tests the game's signature mechanic. Every later milestone builds on the vision cone: hidden enemies (M3), sun carvings and the gold cone (M4), linked carvings, hidden writing and the guardian that follows the light (M5). If the cone feels wrong (too narrow, too dark, sluggish to aim), every one of those suffers.

Juan Pablo is not a programmer, so tuning has to happen in a text file without a code change, and ideally without restarting. The spec tunes the gamepad first, so look feel on the right stick matters more than the mouse. It also lists only a few cone values. A good feel needs more levers: edge softness, desaturation, stick smoothing and camera lead.

### Requirements

**Walking and looking**
- R1. Ulun walks with WASD or the left stick, relative to the screen, at the speed in `config/player.tres`.
- R2. Ulun looks with the right stick or with the mouse cursor's spot on the ground. Look and walk directions are independent. With no right-stick input, he keeps looking in the last direction.
- R3. Whichever device last had real input controls the look. A resting mouse never takes over from the gamepad, and the cursor hides while the gamepad has control.
- R4. Ulun is shown with his approved art and faces where he looks: front, back, or side (flipped for left). While he moves, the side view plays the 4-frame walk cycle, and the front and back views bob in code.

**Camera**
- R5. A fixed isometric camera follows Ulun gently, with no rotation. Its follow speed, zoom and lead toward the look direction live in `config/camera.tres`.

**Levels**
- R6. The level is read from a text grid in `levels/`, using the spec's legend for `#` wall, `.` floor, `~` water, `T` tree, `R` rock and `P` player start.
- R7. Walls, trees and rocks block movement and sight. Water blocks movement but not sight.
- R8. Obstacles are low enough that Ulun stays at least partly visible behind any of them from the camera's angle.
- R9. A level file with a mistake shows a readable message on screen naming the line and column, instead of failing silently.

**Field of view**
- R10. A cone in the look direction shows the world fully clear inside its angle and range, where there is line of sight. Obstacles cut it, so Ulun can't see around corners.
- R11. Outside the visible area, the world is dimmed and desaturated but stays readable.
- R12. The cone has a pale cool white tint. A test-only key switches it to warm gold and back, using the spec's color transition time.
- R13. Every cone value lives in `config/vision.tres`: angle, range, dimming, desaturation, edge softness, the two colors and the transition time. Changing a value changes the cone with no code change.

**Tuning**
- R14. A test-only key reloads the config files while the game runs, and the screen confirms the reload. This works in a project run and in the exported .app.
- R15. A config file with an error or an out-of-range value never crashes the game. The game keeps the last good values or clamps the bad one, and says so on screen.

**Assets**
- R16. Texture requests for grass and stone walls exist in `assets/requests/`. Flat colors stand in until the images arrive.

### Success Criteria

- Juan Pablo can answer the spec's M2 questions from the playtest: is the cone too narrow, is it too dark, and does looking feel natural?
- All four spec "done when" checks for M2 pass on the exported .app.

### Key Decisions

- **Ulun faces his look direction, not his walk direction.** Looking is the game's verb, and the sword (M3) swings where he looks. Governs R4.
- **The cone previews gold in M2 through a test-only key.** There's no sword yet, but both colors need judging against the dimming. Governs R12.
- **Live tuning covers the exported .app too.** Juan Pablo playtests the .app, so a reload that only works from the project would fail where he tries it. Governs R14.
- **Grass and stone textures are requested now.** Real textures matter for judging "dimmed but readable". Trees and rocks stay simple 3D shapes. Governs R16.
- **Water blocks walking but not sight.** It lets the test level show looking across a river. Governs R7.

### Scope Boundaries

- Not in M2: enemies, fog shapes and positional sounds (M3); the sword, attacking, the real gold-cone transition on drawing the sword, sun carvings, dialog and NPCs (M4); time-of-day presets and lighting changes per map (M4–M5); exits between maps.
- Not built, considered: walls turning see-through when they stand between the camera and Ulun. Low obstacles (R8) cover M2. Revisit if a later map needs tall walls.
- Not built, considered: an in-game tuning panel with sliders. Editing the file and pressing reload (R14) is enough for one tester. Revisit if tuning sessions get long.
- Not built, considered: reloading the level file without a restart. The level is read at launch. Level edits are rarer than cone edits.
- Not built, considered: a per-material dimming shader on every world material. The single post-process (KTD4) covers M2. It becomes the upgrade path if alpha-blended effects such as particles or transparent water must be dimmed.
- Not built, considered: dimming a character sprite as one piece at the cone's edge. Only Ulun is on screen in M2, and the near radius keeps him lit (KTD5). M3 decides it for enemies, which hide by their foot position anyway.

#### Deferred to Follow-Up Work

- Wiring the grass and stone textures into the level materials once Juan Pablo delivers them. It's a small change in U2's material setup, and the request status then moves to `done`.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **One grid tile is one world unit, with the text's top-left corner at the world origin.** Column `c`, row `r` puts a tile's center at (`c` + 0.5, 0, `r` + 0.5), so columns run toward +X and rows run toward +Z. The top row is the level's −Z edge. Under the 45° camera, the top of the text points to the screen's upper left. A short `levels/README.md` explains this for Juan Pablo. One unit per tile keeps the spec's "8 tiles" equal to 8 world units in every config value.
- KTD2. **Two named physics layers: `solid` (layer 1) and `blocks_sight` (layer 2).** Walls, trees and rocks are on both. Water has an invisible collider on `solid` only. The floor has no collider, because Ulun moves in floating mode as he does today. The layer numbers live in `config/level.tres`, and project.godot names them.
- KTD3. **Line of sight is a uniform fan of rays, each reduced to one hit distance.** In each physics frame the vision system casts `ray_count` rays (default 181) across the cone angle at `sight_height` above the floor, on the `blocks_sight` layer only. It reuses one query and one `PhysicsIntersectRayResult3D` (`intersect_ray_into`, new in 4.8). The result is a list of distances, one per ray, which fully describes the visible area because every ray starts at Ulun. A pure function `is_point_visible(point)` answers from those distances, and M3 enemy hiding and M4 sun carvings will reuse it. The ray cast sits behind a small caster interface, so tests can swap in a grid-based caster. Research measured about 0.15 ms per fan for 180 rays against 446 boxes on this Mac. A uniform fan is enough at that spacing (about 0.07 tiles at 8 tiles), so casting toward obstacle corners isn't needed.
- KTD4. **Dimming is one full-screen post-process quad, not a mask texture.** It is a quad parented to the camera with a spatial shader. The shader reads the screen and depth textures and rebuilds each pixel's world position. For Godot 4.3+ reverse-Z, the quad uses `POSITION = vec4(VERTEX.xy, 1.0, 1.0)`. The shader then computes the pixel's angle and distance from Ulun and compares them with the per-ray distances, passed as a uniform float array sized to a fixed maximum (256) plus the active count. Inside the visible area it applies the cone tint. Outside it applies dimming and desaturation. Soft edges are analytic: `smoothstep` on distance and on angle, with widths from config. This replaces the spec's "render the polygon into a top-down mask" idea. It needs no SubViewport, no texture resolution choice and no update-mode pitfalls, and the same distances drive the CPU test in KTD3. Chosen over per-material shaders: those would mean rewriting every material and replacing Sprite3D's built-in material.
- KTD5. **Three readability rules keep the post-process honest.**
  - Every sprite uses `alpha_cut = Discard`. The screen copy happens after the opaque pass, and alpha-blended sprites would vanish under the quad.
  - A `wall_bleed` distance (default 0.75 tiles) extends a ray past its hit point in the shader only, so the faces and tops of the obstacles Ulun looks at read as seen. It is a display margin: `is_point_visible()` uses the raw hit distances (true line of sight), so M3 never treats a spot behind an obstacle's front face as seen.
  - A small `near_radius` (default 1.0 tile) around Ulun is always clear, with the same soft edge as the cone. His sprite's upper pixels sit up to about 0.9 tiles behind his feet in world space, and without it his head would dim whenever he looks toward the camera.
- KTD6. **Look input is a small pure module that owns device arbitration.**
  - It tracks the last device with real input. The mouse takes over after motion beyond a pixel threshold or a click. The gamepad takes over when the right stick passes its deadzone. The keyboard counts as mouse mode.
  - In mouse mode, the look target is the cursor ray's hit on a plane at `sight_height`, not at y = 0. At y = 0 the aim would drift by about 1.4 × height. Inside a minimum radius around Ulun the last direction is kept.
  - In gamepad mode, the stick vector is rotated by the camera's yaw into the world. Inside the deadzone, the last direction is kept.
  - A spring-back filter keeps the cone from flipping when the stick snaps back to center: it ignores direction samples while the magnitude is falling fast.
  - Turning is smoothed with a frame-rate-independent exponential (`1 − exp(−speed × delta)`).
  - All thresholds live in `config/player.tres`, including the look deadzone (the input map's own deadzone stays at its minimum, so config is the one place). Because the cursor hides in gamepad mode, the game owns the cursor's visibility.
  - The spring-back filter and the facing hysteresis (KTD7) are built now rather than after the playtest. Both guard against well-known analog-stick artifacts, and a flipping cone or flickering sprite in the first build would spoil the feel verdict that this milestone's playtest exists to give.
- KTD7. **(Superseded after playtest: facing now uses eight sectors, with front_side and back_side views, and every view has its own four-frame walk cycle; views without a drawn cycle fall back to a code hop and squash. See `scripts/player/facing.gd`, `assets/requests/farmer_moves.md`.)** Original decision: **Facing picks a view from four screen-aligned sectors, with hysteresis.** The look direction is converted to screen space and split into right, up (back view), left (flipped side) and down (front view). The current view changes only when the direction passes a sector boundary by `facing_hysteresis_degrees` (default 10°), so the sprite doesn't flicker on a diagonal. Ulun is an `AnimatedSprite3D` with Y-billboard, so he stays upright with his feet planted. Its pixel size is set so he stands about 1.4 units tall after the camera's vertical foreshortening. While he moves in a side view (right, or flipped for left), the side walk plays at `walk_fps` (default 9) from `config/player.tres`, whichever direction he walks. Front and back use the still image plus a code bob, as spec section 4 says. Hit squash and turn tilt wait for M3.
- KTD8. **The camera follows in physics time, with interpolation on.** It keeps the M1 isometric angle (yaw 45°, pitch −35.264°, orthographic). Each physics frame it eases toward Ulun's position plus a small lead toward the look direction, using the same exponential smoothing as KTD6. Project physics interpolation is turned on so the sprite doesn't jitter on 120 Hz displays. The orthographic size (default 16), follow speed and lead distance (default 1.0 tile) live in `config/camera.tres`.
- KTD9. **One config store loads every tunable resource and refreshes it in place.**
  - All game code reads configs through one autoload, `ConfigStore`, instead of calling `load()` itself. Configs: `vision`, `player`, `camera`, `level`, `debug`.
  - Reload uses `CACHE_MODE_IGNORE`, validates the new resource, then copies its values onto the live object and emits `changed`. Holders of the reference see the new values, and a failed load leaves the old ones in place (R15).
  - Each config class clamps its own values and reports what it clamped.
  - In a project run, overrides come from `res://config/`. In the exported .app, the store first looks for the repo's `config/` folder next to the app bundle (`build/Sankuy.app` → `../config/`). It falls back to the packed copy when that folder is missing. `debug.tres` is the exception: it is always read from the packed copy (KTD10).
  - Juan Pablo therefore edits the same file however he runs the game. Research verified that loading an absolute-path `.tres` works in an export and that its `res://` script path still resolves inside the pack.
- KTD10. **Test-only keys are on only while `dev_tools_enabled` is true in `config/debug.tres`.** It is on for M2 playtests. F5 reloads configs (KTD9). G, or the gamepad's Back button, toggles the gold preview. The game shows a short message for each. Both are input actions in project.godot, like the M1 actions. The flag is always read from the packed `debug.tres`, never from the repo override folder (KTD9), so a shipped build turns it off in one place.
- KTD11. **The game scene replaces the M1 test room.** A `scenes/game.tscn` main scene loads the level named in `config/level.tres` (default `test_field`), builds it, places Ulun on `P`, and adds the camera and vision system. The M1 test room and placeholder farmer are removed once the new scene covers their tests. Level geometry uses simple meshes: walls are boxes, trees are a trunk plus a low rounded crown, rocks are rounded low boxes, and water is a sunken opaque plane. Heights live in `config/level.tres`: wall 1.0, tree 1.2, rock 0.6. Every collider reaches at least `sight_height` + 0.1, so the ray fan always meets it.

### High-Level Technical Design

Data flow for one physics frame:

```mermaid
flowchart TB
  IN[Input events] --> LOOK[Look input: device arbitration, deadzone, spring-back filter, smoothing]
  IN --> MOVE[Move input]
  MOVE --> ULUN[Ulun body: move_and_slide on solid layer]
  LOOK --> FACE[Facing: screen sector with hysteresis]
  FACE --> SPRITE[AnimatedSprite3D: front, back or side, walk or bob]
  ULUN --> CAM[Camera follow with look lead]
  LOOK --> CAM
  ULUN --> FAN[Vision fan: N rays on blocks_sight]
  LOOK --> FAN
  FAN --> DIST[Per-ray distances]
  DIST --> VIS[is_point_visible, reused in M3 and M4]
  DIST --> POST[Post-process quad uniforms: position, facing, distances]
  CFG[ConfigStore: vision, player, camera, level, debug] --> LOOK
  CFG --> CAM
  CFG --> FAN
  CFG --> POST
```

Per-pixel decision in the post-process shader (directional guidance):

```text
world = reconstruct(depth, screen_uv)
d     = length(world.xz - player.xz)
a     = wrap(angle(world.xz - player.xz) - facing)      # -π..π
if d <= near_radius:                     visible = 1
else:
  in_angle = smoothstep over |a| near half_angle  (angle_softness)
  ray_d    = interpolate(distances, a) + bleed_if_hit   # bleed is display-only
  in_range = smoothstep over d near min(ray_d, range)  (edge_softness)
  visible  = in_angle * in_range
color = mix(dim_and_desaturate(screen), tint(screen, cone_color), visible)
```

Live reload:

```mermaid
flowchart TB
  K[F5 pressed, dev tools on] --> P{Exported app?}
  P -->|no| R1[Read res://config/name.tres]
  P -->|yes| Q{Repo config folder next to the app?}
  Q -->|yes| R2[Read that folder's name.tres]
  Q -->|no| R3[Read packed copy]
  R1 --> V{Loads and is the right type?}
  R2 --> V
  R3 --> V
  V -->|no| E[Keep old values, show error message]
  V -->|yes| C[Clamp values, copy onto live config, emit changed]
  C --> M[Show reloaded message, list clamped fields]
```

### Output Structure

```text
levels/
  README.md            how to read and edit a level
  test_field.txt       the M2 test level
config/
  vision.tres camera.tres level.tres   (new)
  player.tres debug.tres               (extended)
scripts/
  config/   vision_config.gd camera_config.gd level_config.gd (new); player_config.gd debug_config.gd (extended)
  autoload/ config_store.gd dev_keys.gd (new); screenshot.gd (reads debug through the store)
  level/    level_grid.gd level_builder.gd
  player/   ulun.gd look_input.gd facing.gd
  camera/   follow_camera.gd
  ui/       message_overlay.gd
scenes/     game.tscn ulun.tscn
systems/vision/
  vision_system.gd  ray_fan.gd  visibility.gd
  vision_post.gdshader  vision_post.tscn
assets/requests/ grass.md stone_wall.md   (written with this plan)
tests/      test_level_grid.gd test_level_builder.gd test_config_store.gd test_look_input.gd test_facing.gd test_ulun.gd test_follow_camera.gd test_visibility.gd test_vision_system.gd test_game_scene.gd
```

### Implementation Constraints

- Godot 4.8.stable at `/Applications/Godot.app/Contents/MacOS/Godot`, Forward+ on Metal.
- Every number the game depends on lives in `config/` (CLAUDE.md). Shader defaults are only fallbacks. The vision system pushes config values to the shader.
- Tests extend `res://tests/test_case.gd` and run headless, which has no renderer. Shader output and on-screen looks are checked with `tools/dev.sh screenshot`, not unit tests. Shader syntax errors do show up headless, so `tools/dev.sh check` catches them once the scene loads the shader.
- `project.godot` currently has an uncommitted diff from opening the project in the Godot editor, which re-saved the input map in its longer format. Since U3 edits the input map, which re-saves the file in the same format anyway, commit that change together with U3's input changes and don't discard it separately.

---

## Implementation Units

### U1. Config store, new config files and live reload

- **Goal:** Every tunable value is in a typed config, read through one store that can reload it safely while the game runs.
- **Requirements:** R13, R14, R15, R5, R1
- **Dependencies:** none
- **Files:** `scripts/autoload/config_store.gd`, `scripts/autoload/dev_keys.gd`, `scripts/ui/message_overlay.gd`, `scripts/config/vision_config.gd`, `scripts/config/camera_config.gd`, `scripts/config/level_config.gd`, `scripts/config/player_config.gd`, `scripts/config/debug_config.gd`, `config/vision.tres`, `config/camera.tres`, `config/level.tres`, `config/player.tres`, `config/debug.tres`, `scripts/autoload/screenshot.gd`, `project.godot` (autoloads, `debug_reload` and `debug_toggle_gold` actions), `tools/dev.sh` (expected-error markers), `tests/test_case.gd` (expected-error helper), `tests/test_runner_selfcheck.gd`, `tests/test_config_store.gd`
- **Approach:**
  1. Add the config classes in the M1 `PlayerConfig` style, with a typed `@export` and a doc comment on every field.
     - `VisionConfig`: cone angle 90°, range 8, dimming 0.6 (brightness × 0.4 outside), desaturation 0.6, edge softness 0.3 tiles, angle softness 4°, near radius 1.0, wall bleed 0.75, ray count 181 (max 256), sight height 0.5, pale color, gold color, tint strength, transition time 1.0 s.
     - `CameraConfig`: orthographic size 16, follow speed, lead distance 1.0.
     - `LevelConfig`: start level `test_field`, obstacle heights (KTD11), layer numbers (KTD2), placeholder colors.
     - `PlayerConfig` gains the look and facing fields from KTD6 and KTD7, with these first guesses to tune in the playtest: look deadzone 0.25, turn speed 18 (exponential rate per second), spring-back drop 0.35 of stick magnitude per frame, mouse takeover 6 px, mouse minimum radius 0.6 tiles, facing hysteresis 10°, walk 9 fps, bob 0.04 units at 2 Hz.
     - `CameraConfig` follow speed starts at 6 (exponential rate per second).
     - `DebugConfig` gains `dev_tools_enabled` (true), `show_vision_fan` (false), the message display time, and the overlay's font size and backing color.
  2. Each class has a `clamp_values()` that fixes out-of-range fields and returns what it changed.
  3. `ConfigStore` follows KTD9. It exposes the five configs, a `reload_all()` that returns a per-file report, and a `reloaded` signal.
  4. `DevKeys` (KTD10) handles F5 and the gold toggle. It shows results through `MessageOverlay`, a CanvasLayer pinned top-left with a dark backing panel. It has two kinds of message. Persistent ones (level errors and warnings) stay until the game restarts and sit above transient ones. Transient ones (reload reports, the gold toggle) stack one per line and fade after the display time. A reload report gives one line per clamped field and per failed file.
  5. Expected errors in tests: game code reports config and level problems through its report objects and the overlay, not `push_error`. Where a test deliberately makes Godot itself log an error (loading a malformed `.tres`), it wraps that code in a `test_case.gd` helper that prints begin and end markers. `tools/dev.sh test` ignores `ERROR` lines between the markers and still fails on any outside them.
  6. Point `screenshot.gd` at the store instead of its own `load()`.
- **Patterns to follow:** `scripts/config/player_config.gd`, `config/player.tres`, the autoload entry for `Screenshot` in `project.godot`.
- **Test scenarios:**
  - Loading the project's five config files gives the right types, and every value is in range.
  - A temporary `vision.tres` in a fixture folder with `cone_angle_degrees = 120`, reloaded, changes the live config object that an earlier holder still references. `changed` fires once.
  - A fixture file with a syntax error leaves every old value in place, and the report names the file as failed.
  - A fixture file of the wrong resource type (a `CameraConfig` saved as `vision.tres`) is rejected the same way.
  - `cone_angle_degrees = 400` clamps to the maximum, and `cone_range_tiles = -2` clamps to the minimum. The report lists both fields.
  - `ray_count = 1000` clamps to 256.
  - With an override folder present, the store reads from it. With the folder absent, it reads the packed copy. The folder path is injected in the test.
  - With `dev_tools_enabled = false`, the reload and gold actions do nothing.
  - A repo override folder containing a `debug.tres` with `dev_tools_enabled = false` does not change the flag (it is read from the packed copy only).
  - Runner self-check: an `ERROR:` line inside the expected-error markers passes the gate, and the same line outside them fails it.
- **Verification:** `tools/dev.sh test` passes. `tools/dev.sh run` shows the "configs reloaded" message on F5.

### U2. Level grid parser and builder

- **Goal:** A text file in `levels/` becomes a walkable 3D level, and mistakes in the file show up as readable messages.
- **Requirements:** R6, R7, R8, R9, R16
- **Dependencies:** U1
- **Files:** `scripts/level/level_grid.gd`, `scripts/level/level_builder.gd`, `levels/test_field.txt`, `levels/README.md`, `project.godot` (physics layer names), `export_presets.cfg` (`include_filter` adds `levels/*.txt`, because the export packs only Godot resources and would otherwise leave the level out), `tests/test_level_grid.gd`, `tests/test_level_builder.gd`
- **Approach:**
  - `LevelGrid` is pure. It parses text into tiles and a start cell and collects errors with line and column. It accepts CRLF and trailing spaces. It pads ragged rows with floor and reports a warning. Unknown characters become floor with a warning. A missing `P`, or more than one, is an error.
  - Characters from the spec legend that M2 doesn't build (`E`, `N`, `C`, `K`, `D`, `B`, `S`, `>`, `*`) are read as floor, with a note that they come in later milestones. A level can then be drawn ahead of time.
  - `LevelBuilder` turns a grid into nodes under a parent, using KTD1 coordinates, KTD2 layers and KTD11 shapes and heights. Neighbouring wall tiles merge into rows to keep the body count low. If `assets/textures/grass.png` or `stone_wall.png` exists, it's used. Otherwise flat colors from `config/level.tres` stand in (R16).
  - `test_field.txt` is about 30×24 tiles. It has an open meadow, a corridor with a corner to test "can't see around corners", a tree grove, scattered rocks and a river two tiles wide with open banks, so Ulun can look across it. The border is closed by walls.
  - `levels/README.md` explains the legend, the orientation (KTD1) and how to see an edit.
  - In the exported .app, the level is read through the same override rule as configs (KTD9): the repo's `levels/` folder next to the app first, else the packed copy.
- **Patterns to follow:** the request-file parser in `tools/import/request_file.gd`, a pure parser with a report.
- **Test scenarios:**
  - A 3×3 grid `###`, `#P#`, `###` parses to 8 walls and a start at column 1, row 1. The start's world position is (1.5, 0, 1.5).
  - CRLF input gives the same result as LF input.
  - A grid with no `P` reports an error naming the file. A grid with two `P`s reports both positions.
  - `X` at line 3, column 5 reports "unknown character 'X' at line 3, column 5" and becomes floor.
  - A ragged row is padded, with a warning on that line.
  - `E` parses as floor, with a "later milestone" note, and isn't an error.
  - The built level puts a wall body on both `solid` and `blocks_sight`, and a water collider on `solid` only.
  - Every built obstacle's collider top is at or above `sight_height` + 0.1.
  - Wall height comes from `config/level.tres`. Changing it in the config used for the test changes the built height.
  - The real `levels/test_field.txt` parses with no errors and exactly one start.
- **Verification:** `tools/dev.sh test` passes. A screenshot of the built test field shows walls, trees, rocks and water in the expected places (U7).

### U3. Ulun: movement, look input and facing

- **Goal:** Ulun walks and looks independently with both devices, shown with his real art.
- **Requirements:** R1, R2, R3, R4
- **Dependencies:** U1, U2
- **Files:** `scenes/ulun.tscn`, `scripts/player/ulun.gd`, `scripts/player/look_input.gd`, `scripts/player/facing.gd`, `project.godot` (input actions), `assets/requests/farmer.md` (status `done`), `tests/test_look_input.gd`, `tests/test_facing.gd`, `tests/test_ulun.gd`
- **Approach:**
  - Port the movement in `scripts/farmer_placeholder.gd` into `ulun.gd`, with the same camera-relative math and floating motion mode. Collide on `solid` only, with a capsule of radius 0.35, so one-tile gaps stay passable.
  - `LookInput` follows KTD6. It is a RefCounted with no node dependencies. It takes events, the stick vector, the cursor's ground point, the player position and delta. It returns the look direction and the active device. `ulun.gd` feeds it from `_input` and `_physics_process`, and sets the mouse mode (visible or hidden) when the device changes.
  - `Facing` follows KTD7, as a pure function with state for the hysteresis.
  - The sprite is an `AnimatedSprite3D` with a SpriteFrames resource built from `assets/characters/farmer_*.png`. Its animations are `front`, `back`, `side` and `walk_side`. Bob amplitude and frequency live in `config/player.tres`.
  - Ulun exposes his look direction and position for the camera and the vision system.
  - Set `farmer.md` to `Status: done` once the sprites show in the game.
- **Patterns to follow:** `tests/test_farmer_placeholder.gd` for physics-frame tests (`_spawn_*`, `_hold_action`, `_physics_seconds`).
- **Test scenarios:**
  - The M1 movement scenarios carry over to Ulun: configured speed along camera right, no drift without input, diagonal not faster, walls stop him, speed from config.
  - Water stops Ulun. A water collider built by `LevelBuilder` two tiles ahead stops him short of it.
  - Holding `move_right` while the look direction points left leaves the look direction unchanged.
  - A right-stick vector (1, 0) rotated by a 45° camera yaw gives the matching world direction.
  - A stick vector inside the deadzone keeps the previous direction.
  - Spring-back: a stick sequence (0.9, 0) → (0.3, 0) → (−0.25, 0) → (0, 0) over four frames leaves the look direction pointing right.
  - Device arbitration: with the gamepad active, a mouse motion of 2 px (below the threshold) keeps the gamepad active, and a motion of 10 px switches to the mouse. A stick push past the deadzone switches back.
  - The mouse target at the player's own position (inside the minimum radius) keeps the previous direction.
  - Smoothing: with a turn speed in config, a 180° change of target reaches within 5° of it after the expected time and is never overshot.
  - Facing: a look direction straight to screen right gives `side` unflipped, and screen left gives `side` flipped. Screen down gives `front`, and screen up gives `back`.
  - Facing hysteresis: at 44°, after facing right, the view stays `side`. It changes to `back` only past 55°, with 10° hysteresis.
  - While moving, the sprite plays `walk_side` at `walk_fps` when facing sideways. When still, it shows the static view.
- **Verification:** `tools/dev.sh test` passes. In `tools/dev.sh run`, the gamepad and the mouse both aim. The cursor hides when the stick takes over. Ulun's views change cleanly as the look direction circles.

### U4. Follow camera

- **Goal:** The camera follows Ulun gently and leans a little toward where he looks.
- **Requirements:** R5
- **Dependencies:** U1, U3
- **Files:** `scripts/camera/follow_camera.gd`, `project.godot` (`physics/common/physics_interpolation`), `tests/test_follow_camera.gd`
- **Approach:** Follow KTD8. Snap to the target on the first frame, so the level doesn't open with the camera sliding in. Re-read `CameraConfig` when it emits `changed`.
- **Test scenarios:**
  - On the first frame, the camera is already framed on Ulun.
  - After Ulun moves 5 tiles and stops, the camera settles within 0.05 tiles of its target in under the time its follow speed implies.
  - With a lead of 1.0 and Ulun looking along +X, the settled target is 1.0 tile along +X from Ulun. With a lead of 0, it's Ulun's position.
  - The camera's rotation never changes while following.
  - Changing `orthographic_size` in the config and emitting `changed` updates the camera's size.
- **Verification:** `tools/dev.sh test` passes. In `tools/dev.sh run`, the camera follows with no visible jitter.

### U5. Vision system: ray fan and visibility

- **Goal:** The game knows exactly what Ulun can see each frame, cut by obstacles.
- **Requirements:** R10, R13
- **Dependencies:** U1, U2, U3
- **Files:** `systems/vision/vision_system.gd`, `systems/vision/ray_fan.gd`, `systems/vision/visibility.gd`, `tests/test_visibility.gd`, `tests/test_vision_system.gd`
- **Approach:**
  - `Visibility` holds the raw per-ray distances, the cone parameters and the bleed value, and answers `is_point_visible()` from the raw distances (KTD3, with KTD5's near radius but not its bleed). It's pure data and math.
  - `RayFan` casts through a caster interface: the physics caster in the game, a grid caster in the tests (KTD3).
  - `VisionSystem` is a node that runs the fan in `_physics_process` from Ulun's position and look direction. It publishes a `Visibility` and a `visibility_updated` signal, and keeps the cone color state, including the timed transition toward gold or pale (R12). Its debug draw of the fan is off by default and toggled by `show_vision_fan` in `config/debug.tres`.
  - The system knows nothing about Ulun's script. It reads a position and a direction from whichever node it's given, so it stays self-contained (spec section 3).
- **Execution note:** Build `Visibility` and `RayFan` test-first against the grid caster, then add the physics caster.
- **Test scenarios:**
  - Open floor, looking +X: a point 5 tiles along +X is visible, and a point 9 tiles along +X (beyond range 8) is not.
  - A point 5 tiles away at 50° off the look direction (outside half-angle 45°) is not visible, and one at 40° is.
  - A wall 3 tiles ahead: a point 2 tiles ahead is visible, and a point 5 tiles straight ahead behind the wall is not.
  - Corner: Ulun in a corridor looking at a wall end. A point around the corner is not visible.
  - Water 2 tiles ahead (on `solid` only): a point 5 tiles ahead across the water is visible.
  - A point within the near radius directly behind Ulun is visible.
  - A point 0.3 tiles behind the front face of a wall Ulun looks at is not visible, even though the shader's bleed lights it.
  - A rock (0.6 high) blocks sight, because its collider reaches the ray height.
  - Rays at the ±π wrap: looking along −X, points just above and below the −X axis are both classified correctly.
  - Changing `ray_count` or `cone_angle_degrees` in a reloaded config changes the next frame's fan with no restart.
  - Physics caster integration: a level built by `LevelBuilder` with one wall gives the same visible and hidden results as the grid caster for the same layout.
  - Color transition: switching to gold reaches the gold color after `color_transition_seconds` and is halfway there at half the time.
- **Verification:** `tools/dev.sh test` passes. With the debug fan on, a screenshot shows the rays stopping at walls, trees and rocks and passing over water.

### U6. Dimming post-process and cone tint

- **Goal:** The player sees the cone: clear and tinted inside, dimmed and greyed outside, with soft edges.
- **Requirements:** R10, R11, R12, R13
- **Dependencies:** U5
- **Files:** `systems/vision/vision_post.gdshader`, `systems/vision/vision_post.tscn`, `systems/vision/vision_system.gd` (pushes uniforms), `scenes/ulun.tscn` (sprite alpha cut), `tests/test_vision_system.gd` (uniform push)
- **Approach:**
  - Follow KTD4 and KTD5. The quad is a 2×2 QuadMesh with flipped faces. It has `extra_cull_margin` so it's never culled, and `render_mode unshaded, fog_disabled`.
  - Each physics frame, `VisionSystem` pushes Ulun's position, the facing angle, the distances, `ray_count`, every softness and strength value and the current cone color.
  - Pixels with no geometry, such as the background, count as outside the cone.
  - Confirm that Ulun's sprite uses `alpha_cut = Discard`.
- **Execution note:** This is visual. Prove it with screenshots at each step, not unit tests: first the dim alone, then the cone shape, then the soft edges and the tint.
- **Test scenarios:**
  - After a physics frame, the post material's uniforms equal the vision system's current values: `ray_count`, cone angle in radians, range, and the first and last distances.
  - Changing `dimming` in a reloaded config changes the pushed uniform on the next frame.
  - Loading `vision_post.tscn` headless reports no shader compile error. `tools/dev.sh check` also covers this.
- **Verification (screenshots):**
  - Looking along an open meadow: the cone is clear, and the rest is dimmed and greyed but you can still tell grass from water and walls.
  - Looking at a wall at close range: the wall's face is lit, and the area behind it is dim.
  - Looking toward the camera, away from it and sideways: Ulun's whole sprite is lit, and the near radius shows no hard circle around his feet.
  - The gold preview key turns the cone gold over about a second.
  - Changing `dimming` to 0.9 and pressing F5 visibly darkens the outside.

### U7. Game scene, test level and milestone wrap-up

- **Goal:** The app opens straight into the test level, and Juan Pablo has a build and a test list.
- **Requirements:** R1–R16 (integration), R8
- **Dependencies:** U1–U6
- **Files:** `scenes/game.tscn`, `project.godot` (main scene), `scenes/test_room.tscn` (delete), `scenes/farmer_placeholder.tscn` (delete), `scripts/farmer_placeholder.gd` (delete), `tests/test_farmer_placeholder.gd` (delete, scenarios moved to `tests/test_ulun.gd`), `tests/test_game_scene.gd`, `CLAUDE.md` (only if commands change)
- **Approach:**
  - Follow KTD11. `game.tscn` holds a WorldEnvironment and sun similar to the test room's, plus the level root, Ulun, the follow camera, the vision system, the post quad and the message overlay.
  - Level errors and warnings from U2 go to the overlay as persistent messages (R9).
  - On a fatal level error (missing file, no `P`, two `P`s), the scene builds a small open floor with Ulun at its center, so the camera, the cone and F5 still work behind the error message. Fixing the file and restarting clears it.
  - The corner label reads "Sankuy M2 test field" and, while dev tools are on, lists the test keys (F5 reload, G or Back gold preview).
  - Take screenshots from four spots around the field (U6 cases, plus R8): Ulun just behind a wall, a tree and a rock on the camera's side.
  - Export the .app. Then check that a reload in the exported app picks up an edit to the repo's `config/vision.tres` (KTD9).
- **Test scenarios:**
  - Loading `game.tscn` builds the level named in `config/level.tres`, puts Ulun on the level's `P`, and has an active camera and a vision system wired to Ulun.
  - A level config naming a missing level file shows an on-screen error and does not crash.
  - A level file with two `P`s shows the error in the overlay.
- **Verification:**
  - `tools/dev.sh check`, `tools/dev.sh test` and `tools/dev.sh export` pass.
  - Screenshots show Ulun at least partly visible behind each obstacle type (R8).
  - `tools/dev.sh screenshot <path> --app` shows the test field loaded in the exported app, with no level error.
  - With `build/Sankuy.app` open, editing `config/vision.tres` in the repo and pressing F5 changes the cone, and the message names the repo folder it read.

---

## Verification Contract

| Gate | Command | Passes when |
|---|---|---|
| Script and shader health | `tools/dev.sh check` | exit 0, no error lines |
| Automated tests | `tools/dev.sh test` | exit 0, every `test_*` passes |
| Visual checks | `tools/dev.sh screenshot <scratch path>` | the U6 and U7 screenshot cases look as described |
| Mac build | `tools/dev.sh export` | `build/Sankuy.app` exists and passes `codesign --verify` |
| Exported-app tuning | edit `config/vision.tres`, press F5 in the running app | the cone changes, and the reload message appears |
| Human check | Juan Pablo playtests the .app with gamepad and with mouse | the four spec M2 "done when" items hold, and he reports on cone width, darkness and look feel |

`check` and `test` run after every unit. Screenshots run after U2, U5, U6 and U7. `export` runs at the end.

---

## Definition of Done

- Every requirement R1–R16 is met.
- Every gate in the Verification Contract passes.
- `assets/incoming/` is unchanged.
- `farmer.md` is `done`. `grass.md` and `stone_wall.md` are `requested`.
- No hard-coded tunable number outside `config/` (the shader defaults are fallbacks only).
- The M1 test room, placeholder farmer and their test file are gone, and their scenarios live on in the Ulun and game-scene tests.
- No leftover experimental code, debug prints or abandoned approaches remain in the diff.
- The milestone summary for Juan Pablo, in plain language, covers:
  - what to test, with both devices;
  - which file to edit to tune the cone, camera and look, and which key reloads them;
  - the gold preview key;
  - how to read and edit `levels/test_field.txt`;
  - the two texture requests waiting for him;
  - the questions to answer: is the cone too narrow, is it too dark, and does looking feel natural?

---

## Risks and Dependencies

| Risk | Mitigation |
|---|---|
| Reconstructing world position from depth goes wrong (whole screen dimmed or offset) | Use the 4.3+ reverse-Z quad setup (KTD4), and prove it step by step with screenshots in U6 |
| Ulun or walls look half-dimmed at the cone's edge | The near radius and wall bleed (KTD5) are tunable, and a stop condition applies if they can't fix it |
| Alpha-blended content vanishes under the post-process | Every sprite uses Discard, and water is opaque (KTD5, KTD11). Per-material shaders stay the recorded upgrade path |
| The exported app can't find the repo config folder, so live tuning silently uses packed values | The store's reload message names the folder it read (KTD9), and U7 verifies it on the real .app |
| The look feels sluggish or twitchy on the gamepad | Every look value is in `config/player.tres` and reloadable. The spring-back filter is covered by tests (U3) |
| Sprite jitter with a moving camera on 120 Hz displays | Physics interpolation is on, and the camera moves in physics time (KTD8) |
| Large maps later hit the physics body count | Wall tiles merge into rows (U2). The measured cost leaves wide headroom (KTD3) |

---

## Sources and Research

- Godot docs, advanced post-processing (full-screen quad, reverse-Z, depth reconstruction): https://docs.godotengine.org/en/stable/tutorials/shaders/advanced_postprocessing.html
- Godot docs, screen-reading shaders (copy after the opaque pass, before transparents): https://docs.godotengine.org/en/stable/tutorials/shaders/screen-reading_shaders.html
- Godot docs, shading language (uniform arrays allowed, global and instance uniforms can't be arrays): https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/shading_language.html
- Godot docs, `PhysicsIntersectRayResult3D` (4.8), the reusable ray result: https://docs.godotengine.org/en/stable/classes/class_physicsintersectrayresult3d.html
- Godot docs, `ResourceLoader` cache modes, and data paths (`res://` is read-only and packed in exports): https://docs.godotengine.org/en/stable/classes/class_resourceloader.html, https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html
- Local measurement during planning (Godot 4.8, this Mac, headless): a 180-ray fan against 446 boxes cost about 0.23 ms with `intersect_ray` and about 0.15 ms with `intersect_ray_into`. Loading an absolute-path `.tres` in an export resolves its `res://` script.
- Existing patterns: `scripts/farmer_placeholder.gd` (camera-relative movement), `tests/test_farmer_placeholder.gd` (physics-frame tests), `scripts/config/player_config.gd` (typed config), `tools/import/request_file.gd` (pure parser with a report), `scripts/autoload/screenshot.gd` (autoload and argument pattern).
- `docs/solutions/` doesn't exist yet. M1 recorded no learnings.
