---
title: M6d round 1, title screen quick fixes - Plan
type: feat
date: 2026-12-31
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# M6d round 1, title screen quick fixes - Plan

## Goal Capsule

- **Objective:** A player opening the game sees a title screen that feels like Sankuy, always knows which option is selected, and knows where Continue will take them.
- **Means:** The title screen draws its own list and effects, and the menu list shared with the pause menu stays as it is (KTD1).
- **Authority:** `docs/m6d-title-screen.md` (sections 1 and 4, round 1) wins over this plan, then `docs/spec.md`, then `CLAUDE.md`.
- **Stop conditions:** Stop and ask if something needs a new image, new story text, or a change to how the pause menu looks or works.
- **Delivery:** One pull request's worth of work on the current branch `feat/m6b-music-sound`, one commit per unit. No push or pull request unless Juan Pablo asks.
- **Finish:** Checks and tests pass, the .app and the Windows .exe are exported, and Juan Pablo gets a test list in plain language.

---

## Product Contract

### Summary

Restyle the plain title screen: a two-line title, a menu with no boxes and a glow on the selected option, the saved place beside Continue, a fade-in and drifting ash. No new images.

### Problem Frame

The plain screen could belong to any game: small gold text on black and a menu that looks like a settings window. Nothing on it says anything about the valley or Ulun.

### Requirements

**Look**

- R1. The title has two lines: **Sankuy** very large and *The Eye of the Serpent* small below it, in Macondo. The app's name doesn't change.
- R2. The menu and the "Start over?" question have no gold panel and no white focus rectangle.
- R3. The selected option has a soft glow, pale white before the sword and warm gold after it, and its words grow by 8%.
- R4. The other choosable options are drawn at 70% strength and stay readable.

**Continue**

- R5. With a save, Continue shows its place, as in "Continue · 🏡 Sankan", using the drawn icon. A place with no icon shows only its name.

**Motion**

- R6. The screen fades in from black over 1.5 seconds each time it appears, including after the ending. Any button skips the fade, and that press chooses nothing.
- R7. About 20 small, soft grey flakes drift slowly across the screen.

**What stays the same**

- R8. Saving, the dimmed Continue, asking before a new game, Settings, Quit, gamepad, keyboard and mouse all work as before.
- R9. The pause menu looks and works as before.

### Success Criteria

- Juan Pablo can tell which option is selected at a glance, with the gamepad and with the mouse.

### Scope Boundaries

**Deferred to Follow-Up Work**

- Round 2: the painted valley, the cone, the menu at the right side and the `landing` music.
- Round 3: the eye in the title, the healing valley and the closing eye.

**Not in this round**

- The Settings screen keeps its gold panel, also when opened from the title screen. The brief removes boxes only from the menu and the question, and the pause menu uses the same Settings screen.

---

## Planning Contract

### Key Technical Decisions

- KTD1. **The title screen builds its own list.** `scripts/ui/menu_list.gd` stays unchanged, and the title keeps using only its gamepad stand-ins (`MenuList.stand_in`). Adding style switches to the shared builder would put the pause menu at risk (R9).
- KTD2. **Title values move to their own config, `config/title.tres`.** The three title fields now in `config/menu.tres` move there, with the new numbers. Rounds 2 and 3 add many more.
- KTD3. **Each choice is a Button inside a fixed-size holder.** Godot containers reset a child's scale, so a Button placed straight in the column can't grow. The holder keeps the row's place while the button scales around its center.
- KTD4. **The Button's content is a row of pieces.** A Button's own text can't hold a picture between words, so Continue's "·", icon and place name are separate items that ignore the mouse. A Button's font colors and size don't reach its children, so the list sets the pieces' colors for the selected, unselected and dimmed states, and sizes each row from its pieces.
- KTD5. **A place name comes from the valley map first, then the level's title.** `library/valley.json` with `dialog/terms.json` gives the farm, Sankan, Nilpaumpa and Siltikalun. The house, river and wood use `title` from `levels/<map>.json` with no icon. This keeps names out of the code, as `CLAUDE.md` requires.
- KTD6. **The icon follows the map screen's rule.** Use `assets/ui/icon_<id>.png`, else the term's emoji (as in `scripts/ui/map_screen.gd`). A plain level title gets neither.
- KTD7. **The fade takes input before the buttons do.** A focused Button reacts before `_unhandled_input`, so the skip must be handled in `_input` and marked as handled. Stick movement is not a button and doesn't skip.
- KTD8. **The glow, ash and fade are drawn in code** from gradients, so no image is needed and every number is in `config/title.tres`.

---

## Implementation Units

### U1. Title, list and glow

- **Goal:** The new still look: two-line title, no boxes, a glow and growth on the selected option.
- **Requirements:** R1, R2, R3, R4, R8, R9
- **Dependencies:** none
- **Files:**
  - `scripts/ui/title_screen.gd`
  - `scripts/ui/title_list.gd` (new)
  - `scripts/config/title_config.gd` (new), `config/title.tres` (new)
  - `scripts/config/menu_config.gd`, `config/menu.tres`, `scripts/autoload/config_store.gd`
  - `tests/test_title_screen.gd`
- **Approach:**
  1. Add the title config and remove the old title fields from the menu config (KTD2).
  2. Split the app's name at ": " into the two lines. Don't retype it.
  3. Build both lists with the new builder (KTD1, KTD3, KTD4), with a soft dark shadow on the words. The "Start over?" question stays as text above its two choices.
  4. Give every button state an empty style box, so no rectangle is drawn.
  5. The glow and the focused word color come from `has_sword` in the save's flags. With no save they are pale.
  6. Keep a dimmed Continue clearly weaker than the 70% options.
  7. Hide the title while Settings is open, because the larger title would overlap its panel.
- **Patterns to follow:** `scripts/ui/menu_list.gd` for focus on mouse hover; `scripts/config/menu_config.gd` for clamping.
- **Test scenarios:**
  - The two title labels read "Sankuy" and "The Eye of the Serpent".
  - No title-screen list has a `PanelContainer`, and each button's focus style is empty.
  - With `has_sword` in the save the glow is the gold color; without it, or with no save, the pale one.
  - Moving focus from Continue to New game moves the glow and scale, and the previous one returns to size 1 and 70% strength.
  - A dimmed Continue has no glow and can't take focus.
  - Settings opens with the title hidden, and Back shows it again with Settings selected.
  - At 1280 × 720, the two title lines overlap neither the main list nor the "Start over?" question and its choices.
  - The existing title and pause-menu tests still pass.
- **Verification:** A screenshot with a test save (`--save=`) shows the two-line title and the glow with no boxes, and `scripts/ui/menu_list.gd` and `scripts/ui/pause_menu.gd` have no changes.

### U2. The place beside Continue

- **Goal:** Continue says where it leads.
- **Requirements:** R5
- **Dependencies:** U1
- **Files:**
  - `scripts/ui/save_place.gd` (new)
  - `scripts/ui/title_screen.gd`
  - `tests/test_save_place.gd` (new), `tests/test_title_screen.gd`
- **Approach:** A small lookup takes the save's map and returns a name, an icon path and an emoji (KTD5, KTD6). It reuses `scripts/library/valley_map.gd` and the map loader rather than parsing the files again. Read the level title from the same levels folder the save store uses.
- **Test scenarios:**
  - `village` gives "Sankan" with `icon_sankan.png`.
  - `farm` gives "Ulun's farm" with `icon_farm.png`.
  - `ruins` and `siltikalun` give their term names and drawn icons.
  - `house`, `river` and `wood` give their level titles with no icon and no emoji.
  - With no save, Continue reads just "Continue".
  - A map with no valley place and no title shows just "Continue".
  - Every map a save can name fits inside the list's width.
- **Verification:** Screenshots with saves in Sankan and at the river show the right words and icon.

### U3. Fade-in and drifting ash

- **Goal:** The screen arrives slowly and has a little movement.
- **Requirements:** R6, R7, R8
- **Dependencies:** U1
- **Files:**
  - `scripts/ui/title_screen.gd`
  - `scripts/ui/drifting_ash.gd` (new)
  - `scripts/config/title_config.gd`, `config/title.tres`
  - `tests/test_title_screen.gd`
- **Approach:**
  1. Ash sits behind the title and the menu; the black fade layer sits above everything.
  2. Flakes that leave one edge come back at the other, including after the window changes size.
  3. A key, gamepad button or mouse button press during the fade ends it and is consumed (KTD7).
  4. The existing test that accepts with the gamepad must end the fade first, or its press will only skip.
- **Test scenarios:**
  - During the fade, a real Cross press (`InputEventJoypadButton`) on Quit ends the fade and doesn't quit; the next press quits.
  - A key press and a mouse click during the fade each end it and choose nothing.
  - A stick movement during the fade leaves it running.
  - After the set time the fade layer is gone and takes no input.
  - The number of flakes matches the config, and they stay inside the screen after many steps and a size change.
  - `--continue` and `--new-game` still start the game at once.
- **Verification:** In the running game the screen fades in, one button press skips it, and the flakes are easy to see but not busy.

---

## Verification Contract

| Gate | Command | Passes when |
|---|---|---|
| Scripts load | `tools/dev.sh check` | No Godot error lines |
| Tests | `tools/dev.sh test` | The `Tests:` summary line is present with no failures |
| Look | `tools/dev.sh screenshot <path.png> --save=<test save>` | Matches R1 to R5 |
| App | `tools/dev.sh export`, then `screenshot <path.png> --app` | The exported title screen matches |
| Windows | `tools/dev.sh export-windows` | The .exe builds |

Always use `--save=` with a test file, so the real save is never touched. Don't export while Juan Pablo's game is running.

**Playtest by Juan Pablo (gamepad and mouse):** the selected option is always clear; Continue shows the right place; New game still asks; one press skips the fade without choosing; the pause menu looks as before.

---

## Definition of Done

- R1 to R9 are met, and the round 1 checks in `docs/m6d-title-screen.md` section 4 can be ticked after the playtest.
- All gates in the Verification Contract pass.
- `docs/spec.md` and `docs/m6d-title-screen.md` say round 1 is built and waiting for the playtest.
- No abandoned attempts or unused config fields remain in the changes.
