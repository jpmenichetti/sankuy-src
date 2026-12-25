---
title: M4b Menu, Map and Library - Plan
type: feat
date: 2026-12-25
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# M4b Menu, Map and Library - Plan

## Goal Capsule

- **Objective:** Juan Pablo can pause the game and see two things. One is a picture of the valley that shows only the places Ulun has visited or heard named. The other is a book of the people he has met, in Ulun's own words, that grows as the story moves. Nothing in either one gives away who 👁️ Kalunuyki is or that the hills are 🐍 Sanki.
- **Means:** A pause menu freezes the whole game tree (KTD1). Library text and map areas live in data files that are read each time the menu opens (KTD2, KTD3). What the menu shows is worked out from the story flags the game already keeps, so no new progress state exists (KTD4). Fog lifts from a small soft mask drawn over the map picture (KTD5).
- **Authority:** `docs/spec.md` section 5b and the M4b entry in section 9 govern product behavior. `docs/library.md` (approved 2026-12-24) governs every library word. This plan's Requirements win over its units. KTDs win on mechanism.
- **Execution profile:** One PR, six units landing as separate commits in order. `ce-work` builds it, exports the .app and stops for Juan Pablo's playtest.
- **Stop conditions:**
  - Never change a word of the library text. Turning names into `{Tags}` and conditions into flags is the only conversion allowed. If an entry can't work without a new or changed line, stop and ask.
  - Stop and ask before editing `docs/spec.md` or `docs/story-bible.md`.
  - Never change or delete a file in `assets/incoming/`. The six library pictures and `valley_map.png` there are untracked; process copies only.
  - Never add roots or words to the Ulmanuyla dictionary.
  - If the hills or the three streams show through the fog in any screenshot, stop and fix it before going on (R9).
- **Who finishes:** `ce-work` builds, verifies and exports. Juan Pablo playtests with gamepad and with keyboard and mouse.

---

## Product Contract

### Summary

This plan builds all of M4b. Start or Esc opens a menu with Resume, Map, Library and Quit, and the game freezes behind it. The map is the generated valley picture under a fog that lifts area by area on first visits, with Ulun's marker on the area he is in and a faint named icon for places he has only heard of. The library has one entry per character met, with a special-pose picture, the name's meaning and a background that gains paragraphs as the story moves. Pieces that belong to M5 (the river, the grey wood, 🏛️ Siltikalun's fog, the hills, the three streams and the M5 library paragraphs) are written into the data files now and stay dormant until M5 sets their flags.

### Problem Frame

M4 gave the game a story but no way to look back at it. A player who walks away for a day has no reminder of who Yalan is, what her story said or where Ulun has been. The spec's answer is a menu with a map that rewards exploring and a library that records Ulun's own view of the people he meets.

Two things make this more delicate than an ordinary menu. The map must not become a minimap: showing what is around corners would weaken the field of view the whole game is built on. And the library is written from what Ulun believes, so a careless line or picture would spoil the twist about Kalunuyki and the hills.

Juan Pablo is not a programmer. He edits text files and judges by playing, so library text, map areas and every tunable number must live in files he can change without touching code. The pictures he generated are already in `assets/incoming/` and are the real art.

### Requirements

**Menu**
- R1. Start or Esc opens the menu. The game freezes completely while it is open, and closing it continues exactly where it was.
- R2. The menu cannot be opened during dialog, a map change, a respawn or the intro walk-in.
- R3. The options are Resume, Map, Library and Quit. Quit asks for a yes or no first, with No chosen by default.
- R4. Every option works with gamepad and with keyboard and mouse. Gamepad B or Esc goes back one step, and from the main list it resumes.

**Map**
- R5. The map is the one illustrated valley picture. It shows no floor plan and no position inside an area.
- R6. Fog covers every area not yet discovered. An area's fog lifts on the first visit to its map (`visited:<map>`) and stays lifted.
- R7. A marker with Ulun's icon sits on the area he is in. On a map that has no area on the valley picture, no marker shows.
- R8. A place that has been named but not visited shows as a faint icon in the fog with its name. 🏛️ Siltikalun is named by `seen:village_yalan_legend` or `seen:ruins_call_to_shrine`.
- R9. The hills, the river crossing, the grey wood, the marsh, the forest and the mountain stay fully fogged in M4b. The three streams and the hills are prepared to lift together on `seen:shrine_scale`, and the marsh, forest and mountain stay fogged after it (M5). Nothing in M4b ever reveals the hills.
- R10. Fog areas, their outlines, icon positions, names and unlock flags live in a data file, not in code.

**Library**
- R11. Each character met has one entry: a special-pose picture, the name with its icon, what the name means, and a short background.
- R12. An entry appears when its first paragraph's condition is met. Later paragraphs are added below the earlier ones, and nothing is replaced. A character met late shows every paragraph whose condition is met, in order.
- R13. All library text comes from `library/`, with names written as `{Name}` tags. Editing the text file changes the text in the game.
- R14. Nothing may reveal who 👁️ Kalunuyki is or that the hills are 🐍 Sanki. 👁️ Kalunuyki's picture is the sword, never his portrait.
- R15. The M5 paragraphs (Ñay, Yalan, Kalnal at the river, Kalunuyki and Sanki after the first scale) are in the file with their conditions and show only once their flags are set.
- R16. A missing picture never blocks the menu: a library entry falls back to the character's front view or to a plain shape, and the map to a plain drawn rectangle.

**General**
- R17. All tunable numbers (colors and sizes) live in `config/`.
- R18. Like all progress, what the menu shows is lost on quitting until M6 adds saving.

### Success Criteria

- Juan Pablo opens the menu in the first minute of the game and again after the sword, and the library visibly grew between the two.
- A player looking at the map after the first scene can tell where they are and cannot tell what lies beyond the hills.
- A reader of every library paragraph, taken alone or together, learns nothing the player doesn't already know at that moment.

### Key Decisions

- **The ruins get an icon, not a fog patch.** ☀️ Nilpaumpa lies under the standing stones that the farm area already shows, so its icon appears on the stones on the first visit and nothing else lifts. Governs R6, R8.
- **The farm and the village are two map areas.** The spec lists only one row for "Ulun's farm, 🏡 Sankan", but the game has two maps and a path between them, so each gets its own fog patch and marker spot. The village is labelled `{Sankan}` and the farm "Ulun's farm". (session-settled: user-directed — chosen over one combined Sankan area: Juan Pablo confirmed the two are separate.) Governs R6, R7.

### Scope Boundaries

- Not built: the scenes, flags and pictures of M5. This plan only prepares their data.
- Not built: saving (M6), the settings screen (M6) and any new dialog.
- Not built: "new entry" badges, map zoom or scrolling, or a second map. The spec asks for none, and the picture fits the screen.
- Considered and not built: a fade-out when fog lifts, a drifting fog effect and a record of which areas were clear when last viewed. The spec only asks that fog lifts after a first visit, the fade could be added later with no stored format, and the record would be new state for M6 saving to carry. Evidence that would change the call: Juan Pablo finding the lift too abrupt in the playtest.
- Considered and not built: remembering which paragraphs the player has read. Nothing in the spec needs it, and it would add state that M6 saving must carry. Evidence that would change the call: Juan Pablo asking for a "new" marker after the playtest.

#### Deferred to Follow-Up Work

- The M5 scenes that set `shrine_scale`, the M5 `seen:` flags and the river area. M5's own plan must use the exact flag names in `library/library.txt` and `library/valley.json`.

### Open Questions

#### Deferred to Implementation

- The exact outlines of the fog areas and the icon spots are traced on `valley_map.png` by eye and adjusted from screenshots.
- Whether a library paragraph that outgrows the page needs scrolling depends on how the final text sits at the configured font size. U5 checks the longest entries.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **The menu freezes the game by pausing the scene tree.** The menu is a child of the game's `Hud` layer and keeps running while everything else is paused. This stops Ulun, the deer, the carving timers and the sounds without each one needing a check. Rejected: turning off Ulun's controls (`_refresh_controls`), which would leave deer, timers and audio running. Governs R1.
- KTD2. **Library and map data are read from files every time the menu opens.** No reload key or cache is needed, and in the exported .app the files come from the repo folder next to the app when it exists, as dialog does. Governs R13, R10.
- KTD3. **The library file reuses the dialog file's habits.** It is plain text with `{Name}` tags resolved through `dialog/terms.json` (`scripts/dialog/terms.gd`), so a name always shows its icon and a mistake shows a message naming the file and line. Each entry has a name meaning and a picture id. Each paragraph carries a condition made of flags, where `|` separates alternatives of which any one is enough. Governs R11–R13, R15.
- KTD4. **What is shown is computed from story flags, never stored.** Entries come from `seen:<scene>` and story flags, fog from `visited:<map>` and `seen:shrine_scale`. The menu keeps no state of its own, so M6 saving carries only the flags it already carries. A fog fade-out or a "last viewed" memory is not built (Scope Boundaries). Governs R6, R12, R18.
- KTD5. **Fog is a small mask image stretched over the picture.** Each lifted area's outline is drawn into a low-resolution image, and linear filtering gives soft edges. A small shader tints the fogged part. A lifted area is simply clear whenever the map opens. The picture itself is never altered, so fogged hills cannot show through. Rejected: one fog sprite per area (hard edges, many nodes). Governs R6, R9.
- KTD6. **The map picture is processed as an illustration, not a UI icon.** The import tool gets a new `illustration` kind that keeps the aspect ratio and caps the long side from `config/import.tres`, and does not remove a background color. The valley map and the six library pictures use it. Rejected: working from a hand-made copy outside the tool (not repeatable, and the request files expect the tool). Governs R11, R16.
- KTD7. **Quit asks first.** There is no saving until M6, so one stray press would lose the whole playthrough. A small yes/no with No chosen keeps it cheap. Governs R3.
- KTD8. **Menu navigation uses Godot's own `ui_*` actions and focus.** Stick, D-pad, arrow keys and Tab work through the focus system. Mouse works through hover and click. Back is the `pause` action and `ui_cancel`. Governs R4.

### High-Level Technical Design

```mermaid
flowchart TB
  Pause[Start or Esc pressed] --> Gate{dialog, map change,<br/>respawn or walk-in?}
  Gate -->|yes| Existing[Existing use: skip or ignored]
  Gate -->|no| Open[Pause the tree, show menu]
  Open --> Main[Main list]
  Main --> Map[Map screen]
  Main --> Lib[Library screen]
  Main --> Quit[Quit? yes or no]
  Map -->|Esc or B| Main
  Lib -->|Esc or B| Main
  Main -->|Esc, B or Resume| Close[Unpause, hide menu]
  Files[(library/library.txt<br/>library/valley.json)] --> Book[Library book and valley map, pure parsers]
  Flags[(Story flags)] --> Book
  Book --> Map
  Book --> Lib
```

The two parsers are pure objects with no nodes, like `scripts/story/story_flags.gd` and the dialog parser, so tests can feed them text and flags without a scene.

### Implementation Constraints

- Follow the Godot rules in `CLAUDE.md`: numbers in `config/`, text in `library/`, names as `{Name}` tags, a `.uid` file committed with each script.
- Never edit `assets/incoming/`. `export_presets.cfg` `include_filter` must also take `library/*.txt, library/*.json` so the exported app has them.
- `tools/dev.sh check` after every unit. Judge `tools/dev.sh test` by its exit status, never the summary line (`docs/solutions/workflow-issues/test-run-verdict-is-the-exit-status.md`).
- Scene tests that wait for a freed node hold a `WeakRef` (same learning).

---

## Implementation Units

### U1. Illustration pictures through the import tool

- **Goal:** The valley map and the six library portraits are processed into the project at a size the menu can draw.
- **Requirements:** R11, R16
- **Dependencies:** none
- **Files:** `tools/import/importer.gd`, `tools/import/request_file.gd`, `tools/import/canvas.gd`, `scripts/config/import_config.gd`, `config/import.tres`, `assets/requests/library_portraits.md`, `assets/requests/valley_map.md`, `assets/illustrations/` (new), `tests/test_import_request_file.gd`, `tests/test_import_end_to_end.gd`
- **Approach:**
  - Add the `illustration` kind to the request-file parser and the importer's output folders (`assets/illustrations/`).
  - Add an illustration size cap to the import config. It keeps aspect ratio, never upscales, and does not key out a background color.
  - For the library portraits, trim to the figure and keep transparency. The map is kept whole.
  - Change both request files to `Kind: illustration`, drop the note that says to avoid the tool, run the import, look at the seven results and set both statuses to `done`.
- **Patterns to follow:** the existing `character` and `ui` branches in `tools/import/importer.gd`, and the end-to-end test with fixtures in `tests/import_fixtures.gd`.
- **Test scenarios:**
  - A request with `Kind: illustration` parses, and an unknown kind still reports an error.
  - A 1536×1024 image with no transparency comes out the same aspect ratio, at or below the cap, with no pixel made transparent.
  - An image smaller than the cap is not scaled up.
  - A 1254×1254 image with transparent margins comes out trimmed, with its transparency kept and its figure uncropped.
  - The originals in a fixture `incoming` folder are byte-for-byte unchanged after a run.
- **Verification:** Seven files exist in `assets/illustrations/` with `.import` files, the map looks whole and the portraits are clean at their edges, and `git status` shows nothing changed under `assets/incoming/`.

### U2. Library and valley data, and their parsers

- **Goal:** The approved library text and the valley's fog areas exist as data files, and pure parsers turn them plus the story flags into what the menu should show.
- **Requirements:** R6, R8, R9, R10, R12, R13, R14, R15, R18
- **Dependencies:** U1
- **Files:** `library/library.txt`, `library/valley.json`, `library/README.md`, `scripts/library/library_book.gd`, `scripts/library/valley_map.gd`, `scripts/story/story_flags.gd`, `tests/test_library_book.gd`, `tests/test_valley_map.gd`, `tests/test_library_matches_approved.gd`
- **Approach:**
  - Write `library/library.txt` from `docs/library.md`: six entries, each with its picture id, the name's meaning and paragraphs with their conditions. Flags use the game's real names, such as `seen:farm_nay_intro`, `has_sword` and `seen:shrine_scale`.
  - Add an "any of these flags" check to `story_flags.gd` next to `passes`, used for the `|` alternatives. Conditions in one paragraph are alternatives only; a single flag is the common case.
  - `library_book.gd` parses the file, reports problems as lines naming file and line (as the dialog parser does), and answers: which entries are visible for a story, and which paragraphs each shows, in file order.
  - `valley.json` lists areas: id, outline points as fractions of the picture, which maps they belong to, the flags that lift them, optional icon term and spot, and the flags that name them. `valley_map.gd` answers: which areas are lifted, which icons show (full when visited, faint when only named), and which area holds a given map.
  - Areas for M4b: farm, village, a ruins icon spot on the standing stones (no fog patch of its own, KTD above). Also in M4b: the 🏛️ Siltikalun icon spot with its two naming flags (R8), faint until visited. Dormant for M5: the river and grey wood, Siltikalun's own fog patch, the hills ring and the three streams lifting on `shrine_scale`, and the marsh, forest and mountain that never lift.
  - A small loader reads both files from the repo's `library/` folder next to the exported app when it exists, else from the packed copy, the way `scripts/dialog/dialog_store.gd` finds `dialog/` (KTD2). It reads on every call.
  - `library/README.md` explains both files in plain language for Juan Pablo, like `levels/README.md`.
  - The fidelity test reads `docs/library.md` its own way and checks every paragraph of `library/library.txt` against it, as `tests/test_dialog_matches_approved.gd` does for dialog.
- **Patterns to follow:** `scripts/dialog/dialog_parser.gd` and `scripts/dialog/terms.gd` for tags and error lines, `scripts/level/map_companion.gd` for a validated companion data file.
- **Test scenarios:**
  - With no flags set, the book shows 🌱 Ulun with only his first paragraph, and nobody else.
  - With `seen:farm_nay_intro`, 🌸 Ñay appears, and her M5 paragraph stays hidden.
  - With `seen:village_yalan_legend` alone, 🌧️ Yalan and 🐍 Sanki appear. With only `seen:ruins_sword_wakes`, Sanki appears and Yalan does not.
  - Setting `has_sword` adds Ulun's second paragraph below the first and replaces nothing.
  - A villager met late (`seen:village_yalan_after` with no legend flag) shows every paragraph whose condition is met, in file order.
  - A `{Tag}` not in `terms.json`, a missing meaning and a paragraph with no text each produce a message naming the file and line, and the rest of the book still loads.
  - 👁️ Kalunuyki's entry names the sword picture and never a portrait id.
  - The valley map with only `visited:farm` lifts the farm and nothing else. After `visited:village` the village lifts too, and the hills and streams stay fogged.
  - `seen:ruins_call_to_shrine` alone makes the Siltikalun icon show faint, and `visited:siltikalun` makes it full.
  - `shrine_scale` lifts the hills and streams, and marsh, forest and mountain stay fogged.
  - The map names for `farm`, `village` and `ruins` resolve to their areas, and `test_clearing` resolves to none.
  - Covers R14. A scan of every paragraph in `library/library.txt` finds no sentence that says Kalunuyki is a priest before `seen:shrine_first_memory`'s paragraph, and none that names the hills as Sanki.
  - Every paragraph in `library/library.txt` equals its approved text in `docs/library.md` once tags are written out.
- **Verification:** `tools/dev.sh test` passes, and a malformed copy of each file in a test fixture reports lines instead of crashing.

### U3. The pause menu shell

- **Goal:** Start or Esc opens a menu that freezes the game, lists Resume, Map, Library and Quit, works with every input device and closes where it began.
- **Requirements:** R1, R2, R3, R4, R17
- **Dependencies:** none
- **Files:** `scripts/ui/pause_menu.gd`, `scripts/game.gd`, `scenes/game.tscn`, `scripts/config/menu_config.gd`, `config/menu.tres`, `scripts/autoload/config_store.gd`, `scripts/autoload/screenshot.gd`, `tools/dev.sh`, `tests/test_pause_menu.gd`, `tests/test_screenshot_args.gd`
- **Approach:**
  - Build the menu as a child of `Hud` in code, in the style of `scripts/ui/dialog_box.gd` and `scripts/ui/talk_prompt.gd`, reading colors and sizes from `ConfigStore.menu` (a new `config/menu.tres`, registered in the config store like the others).
  - The menu keeps processing while paused (KTD1). Opening sets the tree's pause flag and shows the main list with Resume focused. Closing clears it.
  - In `game.gd`, add the open check after the existing `pause` branches in `_unhandled_input`, so skipping the walk-in and dialog keep their meaning (R2). A single "can the menu open" check covers dialog, map change, respawn and walk-in.
  - Inside the menu: `ui_up`/`ui_down`, hover and click choose; `ui_accept` or click confirms; `pause` and `ui_cancel` go back one step, and from the main list resume (KTD8).
  - Quit shows a yes or no with No chosen (KTD7).
  - Add dev-only screenshot arguments next to `--screenshot=`: one to open a menu screen (`--menu=map`, `--menu=library`) and one to set story flags (`--story=a,b`), so the later units can be seen. Without them nothing changes. `cmd_screenshot` in `tools/dev.sh` today reads only the path and `--app`, so change it to accept `--app` anywhere in the trailing arguments and pass every other trailing argument after `--screenshot=<path>` to both the project run and the exported-app run. Then `screenshot <path> --menu=map --story=has_sword` works.
- **Execution note:** Write the open and close tests first. Pausing a live tree can cause surprises with timers and tweens, and a failing test shows them early.
- **Patterns to follow:** `scripts/ui/hearts_hud.gd` (code-built UI), `tests/test_dialog_box.gd`, `tests/test_game_scene.gd` (real scene tests).
- **Test scenarios:**
  - Pressing `pause` in the game opens the menu, `get_tree().paused` is true and Ulun's position doesn't change over 0.5 s.
  - Closing with Resume leaves Ulun, the deer and a running carving timer exactly where they were, and play continues.
  - Covers R2. With a dialog playing, `pause` still skips it and the menu stays closed.
  - Covers R2. During a map change fade, during the death fade and during the intro walk-in, `pause` doesn't open the menu.
  - `pause` pressed again with the main list showing closes the menu.
  - Choosing Quit then No returns to the list with the game still open, and Yes is the only way the tree quits (the quit call is injected in the test).
  - A mouse click on Map opens the map screen, and `ui_cancel` returns to the main list.
  - A dead-zone stick tilt doesn't move the focus.
  - A bad value in `config/menu.tres` is clamped and reported, like other configs.
- **Verification:** `check` and `test` pass. A screenshot of the open menu shows a readable list over the dimmed, frozen game.

### U4. The map screen

- **Goal:** The map shows the valley picture under fog that lifts on first visits, with Ulun's marker, named icons and a faint icon for named places.
- **Requirements:** R5, R6, R7, R8, R9, R10, R16, R17
- **Dependencies:** U1, U2, U3
- **Files:** `scripts/ui/map_screen.gd`, `scripts/ui/fog_layer.gd`, `systems/vision/map_fog.gdshader`, `scripts/ui/pause_menu.gd`, `scripts/config/menu_config.gd`, `config/menu.tres`, `tests/test_map_screen.gd`, `tests/test_fog_layer.gd`
- **Approach:**
  - Each time the map opens, re-read `library/valley.json` and ask the parser (U2) which areas are lifted and which icons show.
  - Draw the picture, the fog layer, then icons with names (names through the same tag-and-icon path the dialog box uses, so emoji draw the same way) and Ulun's marker with `assets/ui/icon_ulun.png`.
  - The fog layer builds a small mask from the lifted outlines (KTD5). Areas fogged for good never enter the mask.
  - File problems (a damaged `valley.json`, an unknown tag) go to `MessageOverlay.add_persistent`, like dialog errors, so they show on screen with the file and line and not only in the log.
  - Returning from the map refocuses the Map item on the main list.
  - If the picture is missing, draw a plain rectangle with the areas outlined faintly (R16) so the screen still reads.
  - Show a one-line hint at the bottom for going back, matching the device in use, as the dialog box hint does.
- **Technical design (directional):** mask = filled fog colour, with each lifted outline painted clear into a low-resolution image; the shader reads the mask's channel and tints the fogged part a flat parchment grey.
- **Patterns to follow:** `scripts/ui/dialog_box.gd` for icon rendering, `assets/ui/` image-or-emoji fallback, `systems/vision/` for shader files.
- **Test scenarios:**
  - On a new game, only the farm's outline is clear in the mask. The village, hills, streams, marsh, forest and mountain are fogged.
  - Covers R9. After setting `visited:farm`, `visited:village` and `visited:ruins`, the mask at the hills ring and the three streams is still fully fogged.
  - After `shrine_scale`, the hills and streams are clear, and marsh, forest and mountain still fogged.
  - The marker sits on the village area on the `village` map, on the ruins spot on `ruins`, and is hidden on `test_clearing`.
  - The faint Siltikalun icon shows with its name when only named, and is stronger once visited.
  - With the picture file missing, the screen opens without a message storm and draws the stand-in.
  - Opening the map with `library/valley.json` damaged shows an on-screen message naming the file, and the picture still draws with every area fogged.
- **Verification:** Screenshots of the map in three states (new game, after the village and ruins, `shrine_scale` set) look right. At the first state the hills, river, marsh, forest, mountain and streams cannot be seen.

### U5. The library screen

- **Goal:** A page lists the characters met. Choosing one shows its picture, name with icon, meaning and paragraphs.
- **Requirements:** R11, R12, R13, R14, R16, R17
- **Dependencies:** U1, U2, U3
- **Files:** `scripts/ui/library_screen.gd`, `scripts/ui/pause_menu.gd`, `scripts/config/menu_config.gd`, `config/menu.tres`, `tests/test_library_screen.gd`
- **Approach:**
  - Re-read `library/library.txt` on open and ask the book (U2) for the visible entries for the current story.
  - A list of the characters on one side, with icon and name, each focusable and clickable. The selected one fills the other side: the picture, the name with icon, "meaning", and the paragraphs in order.
  - Names inside paragraphs render with their icon, through the same path as dialog text.
  - A character without a picture file falls back to its front view in `assets/characters/`, then to a plain shape (R16).
  - With no entries yet (not possible in play, since Ulun is always there) the screen still shows an empty page and no error.
  - The list and the text area are two focus regions. Up and down move the selection in the list. If the entry overflows the page at the configured font size, `ui_right` or `ui_accept` moves focus to the text area, where up and down scroll it. `ui_left` or `ui_cancel` returns to the list, and `ui_cancel` from the list returns to the main menu.
  - The library opens with the first entry in file order selected, and returning to the main list refocuses the Library item. File problems show on screen through `MessageOverlay.add_persistent`.
- **Patterns to follow:** `scripts/ui/dialog_box.gd` (`_markup`, icon fallback) and the list highlight in its choice options.
- **Test scenarios:**
  - On a new game, the list holds only 🌱 Ulun, and its page shows the earth-hand meaning and his first paragraph.
  - After `seen:farm_nay_intro`, 🌸 Ñay is added to the list in the file's order.
  - After `has_sword`, Ulun's page shows two paragraphs, the first one unchanged and above.
  - Changing the text in a temporary copy of the file and reopening shows the new text.
  - A paragraph with `{Kalnal}` shows the 🪣 icon before the name in the rendered page text.
  - Covers R14. 👁️ Kalunuyki's page uses the sword picture id and no other.
  - Moving the selection with `ui_down` and with a click selects the same entry and updates the page.
  - With a picture file missing, the entry shows the fallback and no error message.
  - With a long entry, `ui_right` moves focus to the text area and `ui_down` scrolls it without changing the selected entry. `ui_left` returns focus to the list.
- **Verification:** Screenshots of the page for Ulun, Yalan and Kalunuyki at the configured font size show every paragraph and picture fully in the page, with no cropping.

### U6. Export, notes for Juan Pablo and the full pass

- **Goal:** The exported .app includes the library and map files and reads edits to them, and the milestone is ready for Juan Pablo's playtest.
- **Requirements:** R1–R18 (the final pass)
- **Dependencies:** U1–U5
- **Files:** `export_presets.cfg`, `README.md`, `scripts/ui/pause_menu.gd`, `tests/test_game_scene.gd`, `tests/test_story_events.gd`
- **Approach:**
  - Extend `include_filter` with `library/*.txt, library/*.json`, so the packed copy exists for the loader built in U2.
  - Add one integration test that plays the intro flow with the menu opened at several moments and checks that the story is unaffected by opening and closing.
  - Run the full set of checks, take the screenshots from U3–U5, export and verify the app.
  - Note the new folders and screenshot arguments in `README.md` in a short paragraph.
  - Set `assets/requests/library_portraits.md` and `valley_map.md` to `done` (already done in U1) and check that `assets/incoming/` is unchanged.
- **Test scenarios:**
  - Integration. Playing the real farm map through `farm_nay_intro`, then walking to the village, the menu's library lists Ulun and Ñay, and the map's village area is lifted.
  - Integration. After the sword is drawn in the ruins (flags set as the scene sets them), the library shows Kalunuyki with the sword picture and Sanki with its first paragraph.
  - Integration. Opening and closing the menu three times during the ruins walk-in does not change `story.all_flags()`.
  - The exported app's `library/` folder is found by the same lookup that finds `dialog/` (the lookup tested with a fixture folder).
- **Verification:** `build/Sankuy.app` passes `codesign --verify`, opens, shows the menu, and a line edited in the repo's `library/library.txt` shows after reopening the library.

---

## Verification Contract

| Gate | Command | Passes when |
|---|---|---|
| Script and shader health | `tools/dev.sh check` | exit 0, no error lines |
| Automated tests | `tools/dev.sh test`, output saved to a file and exit code printed | exit 0 (not the summary line), every `test_*` passes |
| Library fidelity | `tests/test_library_matches_approved.gd` (part of the test run) | every paragraph matches `docs/library.md` |
| Visual checks | `tools/dev.sh screenshot <scratch path> --menu=map` and `--menu=library`, with `--story=` | the U3, U4 and U5 cases look as described |
| Mac build | `tools/dev.sh export` | `build/Sankuy.app` exists, passes `codesign --verify`, contains `library/` |
| Exported-app editing | edit `library/library.txt` in the repo, reopen the library in the app | the edit shows |
| Human check | Juan Pablo playtests with gamepad and with keyboard and mouse | the seven spec M4b "done when" items hold |

`check` and `test` run after every unit. Screenshots run at U3, U4 and U5. `export` runs at the end.

---

## Definition of Done

- **Per unit:**
  - U1: seven illustrations imported, requests set to `done`.
  - U2: both data files parse clean, the fidelity test passes, no hidden-truth text leaks.
  - U3: the menu opens, freezes and closes with every device, and the gates in R2 hold.
  - U4: the map lifts fog on first visits and never shows the hills early.
  - U5: every entry reads in full with its picture.
  - U6: the .app is exported and verified.
- **The milestone is done when:**
  - R1–R18 hold and every gate in the Verification Contract passes.
  - `docs/spec.md`, `docs/story-bible.md` and `docs/library.md` are unchanged.
  - `assets/incoming/` is unchanged.
  - No library text, fog area or tunable number is hard-coded outside `library/` and `config/`.
  - No leftover experimental code, debug prints or abandoned approaches remain in the diff.
- **The summary for Juan Pablo, in plain language, covers:**
  - what to test, mapped to the seven spec checks, with both devices;
  - where things live: `library/library.txt` for the book, `library/valley.json` for the map's areas, icons and unlock flags, `config/menu.tres` for look and timing, and that reopening the menu reads edits;
  - the flag names M5 must set (`seen:shrine_scale`, `seen:village_nay_first_scale`, `seen:village_yalan_first_scale`, `seen:river_kalnal`, `seen:shrine_first_memory`);
  - the questions to answer: is the map easy to read, and do the library pictures look right?

---

## Risks and Dependencies

| Risk | Mitigation |
|---|---|
| Pausing the tree leaves something running (a timer, a tween, a sound) | The open check blocks the cases that use such timers (dialog, map change, respawn, walk-in). U3 tests that Ulun, deer and carving timers stay still, and the playtest checks sounds |
| The fog edge hides, or shows, part of the hills | The mask is separate from the picture, and U4 screenshots check the first state at full size. A stop condition applies |
| The generated map's places sit too close to be fogged one by one | The areas are outlines in a data file, adjusted from screenshots without code changes |
| A library line spoils the twist | The fidelity test ties the file to the approved text, and U2 scans for the two forbidden reveals |
| The final portraits don't fit the page or have a leftover magenta edge | U1 checks every result by eye, and U5 screenshots the pages |
| M5 sets a flag under a different name than the data file expects | The names are listed in the plan summary and in `library/README.md`, and U2 tests prove the dormant rows fire on exactly those flags |
| Opening the menu changes the story | U6 asserts the flags are the same before and after opening |

---

## Sources and Research

- Spec: `docs/spec.md` section 5b (menu, map, library) and section 9, M4b and M5 entries.
- Library text and conditions: `docs/library.md` (approved 2026-12-24).
- Asset requests: `assets/requests/library_portraits.md`, `assets/requests/valley_map.md`, and the pictures in `assets/incoming/` (`library_*.png`, `valley_map.png`, untracked).
- M4 plan: `docs/plans/2026-12-24-1948-feat-m4-farm-and-intro-plan.md` (dialog store, story flags, map companion data, config store pattern).
- Code to build on:
  - `scripts/game.gd` (`_unhandled_input`, `_refresh_controls`, `load_map`, where `visited:<map>` is set)
  - `scripts/story/story_flags.gd`
  - `scripts/dialog/dialog_store.gd`, `terms.gd`, `dialog_parser.gd`
  - `scripts/ui/dialog_box.gd`, `talk_prompt.gd`, `hearts_hud.gd`
  - `scripts/autoload/config_store.gd`, `screenshot.gd`
  - `tools/import/importer.gd`, `canvas.gd`, `request_file.gd`
  - `export_presets.cfg` (`include_filter`)
- Learning: `docs/solutions/workflow-issues/test-run-verdict-is-the-exit-status.md`.
