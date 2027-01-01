# Sankuy: The Eye of the Serpent

A Zelda-like adventure for Mac, built in Godot 4 (GDScript). The full spec is `docs/spec.md`; the story, characters and names are in `docs/story-bible.md`.

## Rules for Claude Code (from spec section 8)

- Follow the Compound Engineering cycle for every milestone: `/ce-plan` → `/ce-work` → playtest → `/ce-code-review` → `/ce-compound`.
- Every plan reads `docs/spec.md`, `docs/story-bible.md` and `docs/solutions/` first.
- Work one milestone at a time; don't start the next until Juan Pablo has playtested and approved.
- When a milestone needs an asset, write a request with a ready-to-paste prompt in `assets/requests/` (format in spec section 4), always starting from the shared style block, and list it in the plan summary.
- After every change: run Godot headless to check for errors; fix all errors before reporting.
- While working, run only the tests for what changed (`tools/dev.sh test <name>...`). Run the whole suite once, when a milestone is completed; it takes more than 10 minutes.
- Keep all tunable numbers in `config/`, never hard-coded.
- Levels are text grids in `levels/`; dialog is in `dialog/`. Never hard-code either.
- In dialog, write names as `{Name}` tags from `dialog/terms.json`; never type a name's icon or an alternate form by hand.
- Use placeholders when art is missing; never block on art.
- Never change or delete files in `assets/incoming/`; only process copies of them.
- Never add roots or words to the Ulmanuyla dictionary without Juan Pablo's approval.
- At the end of each milestone: export the .app, list what to test, and summarize what changed in plain language (Juan Pablo is not a programmer).

## Project notes

- The repo root is the Godot project (`project.godot`).
- Godot 4.8 lives at `/Applications/Godot.app/Contents/MacOS/Godot`.
- `assets/incoming/` has a `.gdignore`, so Godot never writes `.import` files next to the originals. Keep it.
- The game saves to `~/Library/Application Support/Sankuy/save.json`, shared by the project run and the exported app. To try saving without touching it, pass `--save=<path>` with `--new-game` or `--continue`.

## Project commands

Run everything through `tools/dev.sh` (set `GODOT` to use a different Godot binary):

- `tools/dev.sh check`: imports the project and loads every script. It fails on any Godot error line, because headless Godot exits 0 even after script errors. Run it after every change.
- `tools/dev.sh test`: runs every `test_*` method in `tests/test_*.gd` headless. With names (`tools/dev.sh test title save_place`) it runs only the test files with one of them in theirs. Test files extend `res://tests/test_case.gd`.
- `tools/dev.sh run`: opens the game window. In it, F8 jumps to the next part of the chapter (`config/chapter_parts.json`) and F9 starts inside the shrine; both work only while `dev_tools_enabled` is on in `config/debug.tres`.
- `tools/dev.sh import [name]`: processes the images listed in `assets/requests/<name>.md` (or every request) from `assets/incoming/` into `assets/characters/`, `assets/textures/` or `assets/ui/`. Settings in `config/import.tres`. An `Import:` line ending in `layer` keeps an illustration at its full size, untrimmed.
- `tools/dev.sh sounds`: puts the recorded sound effects from `../audio/` (trimmed files in `../audio/ready/` win) into `assets/audio/` and lists the sounds still built in. The music in `assets/audio/music/` comes from `tools/music/compose.py`. Volumes are in `config/sound.tres` and `config/music.tres`.
- `tools/dev.sh screenshot <path.png> [--app]`: runs the game in a window (or the exported app with `--app`), saves a PNG and quits. `--size=1280x960` sets the window's size. Use it to see the game.
- `tools/dev.sh widths <path.png>`: draws every character's front picture before and after the narrowing in `config/character_widths.tres`, next to the diagonal it should match. Run it after changing a width.
- `tools/dev.sh arm-sheet <path.png>`: draws the stone guardian with its sword arm in every pose of `config/guardian.tres`. Run it after changing a shoulder point or an angle.
- `tools/dev.sh eye-sheet <path.png>`: marks the eye of the drawn sword on each picture of Ulun holding it (`config/sword_eyes.tres`). Run it after redrawing those pictures.
- `tools/dev.sh install-templates`: downloads and installs the Godot 4.8 export templates (one time per Mac, about 1.3 GB).
- `tools/dev.sh export`: builds `build/Sankuy.app` with an ad-hoc signature and verifies the signature.
- `tools/dev.sh export-windows`: builds `build/windows/Sankuy.exe`, one unsigned file for 64-bit Windows. It can't be run on the Mac, so test it on a PC.

Godot writes a `.uid` file next to each script. Commit those along with the scripts.
