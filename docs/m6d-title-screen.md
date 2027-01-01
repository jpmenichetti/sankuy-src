# Sankuy — M6d: the title screen · v1

*Last updated: 2026-12-31 · Status: **ideas approved by Juan Pablo** (2026-12-31), round 1 built, playtested and approved on 2026-12-31; round 2 built on 2026-12-31, playtested and approved on 2027-01-01; round 3 built, playtested and approved on 2027-01-01. This file is the reference for the illustrated title screen. It replaces section 1 of `m7-opening.md` and is built before M7.*

**For Claude Code**
- M6a's logic stays: saving, dimmed Continue, asking before a new game, gamepad and mouse. This milestone changes how the screen looks and moves.
- New numbers go in `config/`. Positions, cone targets and grey patches go in a data file.
- The pause menu shares `scripts/ui/menu_list.gd` with this screen. **The pause menu must not change.**
- Items marked *(detail)* are Claude's suggestions that Juan Pablo hasn't tested yet. They can be tuned.

---

## Why

The plain screen could belong to any game: small gold text on black, a menu that looks like a settings window, and nothing about sight, the valley or Ulun. The new one shows the game's main idea, **you see where you look**, before the player presses anything.

## The three rounds

| Round | What | Needs images | When |
|---|---|---|---|
| 1 | Quick fixes to the plain screen | No | Any time after M6a is approved |
| 2 | The painted valley, the cone and the menu at the side | Yes, 5 | After M6c (it uses M6b's music player and Settings) |
| 3 | The eye in the title, the valley that heals, the eye that closes | No | After round 2 |

Playtest after each round.

---

## 1. Round 1: quick fixes

- **Title in two lines:** **Sankuy** very large, *The Eye of the Serpent* small below it. Macondo, as now. The app's name doesn't change.
- **No boxes:** remove the gold panel and the white focus rectangle, here and in the "Start over?" question.
- **The selected option glows:** a soft light behind the words, pale white before the sword and warm gold after it (`has_sword`). The words also grow slightly *(detail: 8%)*. The others stay readable at lower strength *(detail: 70%)*.
- **The place name:** Continue · 🏡 Sankan, with the drawn icon. A place with no icon shows only its name.
- **Slow fade-in** from black, about 1.5 seconds *(detail)*. Any button skips it, and that press chooses nothing.
- **Drifting ash:** a few small, soft grey flakes, slow and sparse *(detail: about 20)*.

## 2. Round 2: the valley before sunrise

### The picture
🌱 Ulun, seen from behind, stands on a grassy rise at the left and looks out over 🏡 Sankan and the long hills. It is a painting in layers, not a game scene, because the game camera looks down and can't show a horizon.

| Layer (back to front) | Made from |
|---|---|
| Sky | `landing_sky.png` |
| Hills | `landing_hills.png` |
| Village and fields | `landing_village.png` |
| Grassy rise | `landing_foreground.png` |
| 🌱 Ulun | The existing `farmer_back_side.png`, placed by the game. Never with the sword |

- **The last minutes before sunrise,** not full dawn: deep blue and violet, with one thin warm line of light behind the hills. On a bright sky the pale cone and the gold title would hardly show.
- The layers drift very slightly at different speeds. On wider or narrower windows the picture is cropped, never stretched. Ulun, the title and the options always stay inside.
- The ash from round 1 stays, and drifts in front of the fields.

### Layout

| Part | Where *(detail)* |
|---|---|
| Title | Upper part, over the sky |
| Ulun | Lower left, about a quarter of the way in |
| Options | Right side, in one column, over the hills and fields |

- The column has room for four options, because M6b adds Settings: **Continue, New game, Settings, Quit**.
- The words have a soft dark shadow, so they can be read over any part of the picture, inside or outside the cone.

### The cone
It must read as **what Ulun sees**, not as a lamp (`m5e-sight.md`).

- It reaches from Ulun's head past the selected option, and turns when the selection changes *(detail: about 0.3 s)*.
- **Inside:** the valley is sharp, in its full painted colors, with a light tint: pale white before the sword, warm gold after it.
- **Outside:** the same soft blur and paler colors as in the game. **Paler, never grey:** healthy grass still looks green. Grey belongs to the sickness.
- Soft edges, no bright beam, no hard line, no glow around Ulun.
- Before any input it moves a little by itself, like a slow glance *(detail: 2 degrees)*.
- The selected option is also shown by its glow and size, so the menu never depends on the cone alone.
- In Settings and in the "Start over?" question, the cone rests where it was.

### Music
`landing`, in three layers that follow the save (`music.md`): 👁️ Kalunuyki's pipe joins after `has_sword`, and the slow drum only after the first scale is taken (`took:siltikalun:scale`), together with the breathing hills.

## 3. Round 3: the screen that sees

### The eye in the title
**Removed on 2027-01-01** after Juan Pablo saw it. The notes below are kept for the record.

- The bowl of the "u" in **Sankuy** holds a half-open eye: one curved lid and a round iris. Drawn in code, in the title's color and line thickness, so the letter still reads as a "u".
- **The pupil is round.** A slit would point to the serpent or the sword.
- It blinks now and then *(detail: every 8 to 20 seconds)*, and looks toward the selected option.
- If "Sankuy" becomes hard to read, simplify the eye or remove it. The name comes first.

### The valley follows the story

| Story so far | Cone | Hills | Fields |
|---|---|---|---|
| No save, or before the sword | Pale white | Still | Several grey patches |
| After the sword (`has_sword`) | Warm gold | Still | The same |
| After the first scale (`took:siltikalun:scale`) | Warm gold | **Breathe, very slowly** | **One patch is green again** |
| After each later shrine (M8 to M10) | Warm gold | Breathe | One or more patches fewer |

- The village is painted all green. The game drains the color from soft patches with uneven edges, listed in a data file, each with the story flag that heals it. Later shrines only add a flag.
- This agrees with the story: after 🏛️ Siltikalun, two of 🌸 Ñay's rows sprout, and the rest is still grey.
- Breathing: the hills layer rises and sinks by about 1.5% over about 8 seconds *(detail)*. It should be easy to miss.
- **Before the first scale is taken the hills never breathe** (they keep the slight sideways drift of every layer, decided on 2027-01-01), and nothing on this screen may suggest that they are 🐍 Sanki: no ring, no head, no eyes, no scales.
- The patch turns green without a message. The player finds it alone.

### The eye that closes
- **Quit:** the cone narrows like a closing eye until the screen is black, and then the game closes *(detail: 0.8 s)*.
- **New game:** the same, and then the game starts. In M7 the comic starts from this black.
- **Continue:** a plain, faster fade *(detail: 0.4 s)*. The player wants to play.
- A second press during the closing skips it.

---

## 4. Done when

**Round 1**
- [x] The title has two lines, and there are no boxes around the menu.
- [x] It is always clear which option is selected, with gamepad and with mouse.
- [x] Continue shows the place of the save. With no save it is dimmed and can't be chosen.
- [x] New game never erases a save without asking.
- [x] The pause menu looks and works as before.

**Round 2**
- [x] Every word can be read inside and outside the cone, on a wide and on a narrow window.
- [x] The cone is pale before the sword and gold after it, and points at the selected option.
- [ ] Someone new says that the cone shows what the farmer is looking at, not that he carries a lamp.
- [x] Healthy fields look green outside the cone, only softer.
- [x] The four layers line up, with no gaps or magenta edges.
- [x] The music starts and repeats without a gap or a click.

**Round 3**
- [x] The hills never move before the first scale, and breathe after it.
- [x] One patch is green after the first scale, and none before.
- [x] Quit closes the eye and the game, also in the exported .app.
- [x] Nothing on this screen shows the sword, the priest or the ruins, or suggests that the hills are the serpent.

**Juan Pablo's part:** generate the 5 images in `assets/requests/landing.md`; playtest after each round, and show round 2 to someone who doesn't know the game.

**Start with:** `/ce-plan M6d — The title screen, round 1 (docs/m6d-title-screen.md)`
