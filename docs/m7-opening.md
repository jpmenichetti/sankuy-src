# Sankuy — The opening (M7) · v1

*Last updated: 2026-12-27 (music added) · Status: **design and dialog approved by Juan Pablo** (2026-12-25). This file is the reference for M7: the illustrated landing screen, the comic intro and 🌱 Ulun's first scene. Built after M6.*

**For Claude Code**
- M6 comes first and builds saving and a plain title screen (Continue, New game, Quit). M7 replaces that screen's look, not its logic.
- Where this file and an older doc disagree about the opening, this file wins.
- `tests/test_dialog_matches_approved.gd` compares `docs/dialog-intro.md` with `dialog/`. Move the lines from section 3 into both together.
- New numbers go in `config/`, page layouts and positions in data files, and text in `dialog/` or data files. Placeholders stand in until the art arrives.
- Items marked *(detail)* are Claude's suggestions that Juan Pablo hasn't tested yet. They can be tuned.

---

## 1. Landing screen

**Picture.** A painted dawn view of 🏡 Sankan: 🌱 Ulun, small and seen from behind, stands on a grassy rise and looks at the village and the long hills on the horizon. It is a painting in layers, not a game scene, because the game camera looks down and can't show a horizon.

| Layer (back to front) | Made from |
|---|---|
| Sky | `landing_sky.png` |
| Hills | `landing_hills.png` |
| Village and fields | `landing_village.png` |
| Grassy rise | `landing_foreground.png` |
| 🌱 Ulun | The existing processed `farmer_back.png`, placed by the game |

- The layers drift very slightly at different speeds.
- The title is drawn by the game in Macondo: **Sankuy** large, *The Eye of the Serpent* below it.
- 🌱 Ulun's cone reaches from him to the selected option and turns when the selection changes. Every option stays readable outside the cone.

**The picture follows the save**

| Story so far | Cone | Hills | Fields |
|---|---|---|---|
| No save, or before the sword | Pale white | Still | A little grey |
| After the sword (`has_sword`) | Warm gold | Still | A little grey |
| After the first scale (`shrine_scale`) | Warm gold | **Breathe, very slowly** | A little grey |

- Breathing: the hills layer rises and sinks by about 1.5% over about 8 seconds *(detail)*. It should be easy to miss.
- **Before `shrine_scale` the hills never move,** and nothing on this screen may suggest that they are 🐍 Sanki. They are ordinary hills: no ring, no head, no scales.

**Options: Continue, New game, Quit**
- **No save:** Continue is dimmed and can't be chosen. New game is selected.
- **With a save:** Continue comes first, is selected, and shows the place name (for example, Continue · 🏡 Sankan).
- **New game with a save** asks first: *"Start over? Your saved game will be lost."* with **Keep my game** (selected) and **Start over** *(detail: wording)*.
- Works with gamepad and with keyboard + mouse, like the pause menu.
- Continue goes straight to the game. The comic plays only on New game.

**Music:** `landing`, in three layers that follow the save like the picture does. 👁️ Kalunuyki's pipe joins after the sword, and the slow drum joins only after `shrine_scale`, when the hills start to breathe. See `music.md`.

---

## 2. The comic intro: "The night the grey came"

About 60 seconds, **no words**. Three comic pages, 12 frames. It follows the grey water through one night, past the people Ulun is about to meet. Everyone in it is already in the game.

### How it plays
- Each page starts empty, on a near-black background. Frames fade in one at a time, about 4 seconds each, and stay on screen.
- A full page holds for about 1.5 seconds, then fades to the next one *(detail)*.
- Pictures drift or zoom very slowly inside their frames.
- Interact (A / E) or left click brings the next frame early.
- **Holding the button** for about 1 second skips the whole intro and goes to section 3. A small hint appears after the first press.
- The pause menu can't be opened during the comic.
- Frames have slightly uneven, hand-inked edges. **No square spirals as decoration:** they belong to the old priests.
- Pages are 16:9 and centered. On wider or taller windows the background fills the rest.
- Timings, frame order and page layouts live in a data file.

### Page 1 — Dusk
Layout: frame 1 across the top; 2 and 3 side by side below.

| # | Frame | Shape | What we see |
|---|---|---|---|
| 1 | The old stones | Very wide (3:1) | 🌱 Ulun, small, kneels at the edge of his field beside a small grey patch. The ring of old stones is behind him |
| 2 | His hand | Wide (2:1) | Close-up: grey, ashy soil on his fingers |
| 3 | Going home | Wide (2:1) | He walks to his farmhouse and looks back once |

**The grey patch is near the stones, not among them.** Later, in `field_tremor`, Ulun is surprised that it has reached them.

### Page 2 — Night
Layout: frame 4 is a tall strip on the left. To its right, 5 and 6 on top, 7 and 8 below.

| # | Frame | Shape | What we see |
|---|---|---|---|
| 4 | The drip | Tall (about 2:5) | **Made by the game.** Black. A drop falls, hits dark water and spreads a few rings, slightly grey |
| 5 | The well | 3:2 | 🪣 Kalnal has just tasted the water and frowns |
| 6 | The bucket | Square | Close-up: grey settled at the bottom of the water |
| 7 | The story | 3:2 | 🌧️ Yalan tells a story to three children by lantern light |
| 8 | Her eyes | Square | Close-up: she has stopped, and looks past them into the dark |

### Page 3 — The grey
Layout: frame 9 across the top; 10, 11 and 12 below.

| # | Frame | Shape | What we see |
|---|---|---|---|
| 9 | 🌸 Ñay's beans | Very wide (3.5:1) | Green rows under the night sky, her house behind. Her lamp goes out |
| 10 | A leaf | 4:3 | Close-up: one green bean leaf |
| 11 | Ash | 4:3 | The same leaf, grey, crumbling |
| 12 | Morning | About 3:2 | **Made by the game.** See below |

- **The lamp:** painted lit in frame 9. The game darkens the window.
- **The grey breaks the frames.** After 11 appears, the grey leaks out of it, crosses the gaps, and drains the color from 10 and then from 9. The game does this, so 9 and 10 are painted green and need no second version. Ash drifts across the page.
- **Frame 12 becomes the game.** It starts black. The pale cone opens inside it like an eye, onto the real farm. The frame grows until it fills the screen, and section 3 begins. Load the farm before this frame so there is no pause.

### Sound
- Page 1: evening wind, a few insects.
- Page 2: a slow drip marks each new frame.
- Page 3: near silence, a dry crackle as the leaf crumbles, then nothing.
- Morning: birds far away, no music.
- **Music:** one short, sparse piece per page (`intro_1_dusk`, `intro_2_night`, `intro_3_grey`), with long gaps for the sounds above. On page 3 the melody loses its notes and breaks off as the leaf turns to ash. They never loop, and fade quickly if the player moves on early. See `music.md`.

---

## 3. Ulun's first scene and the walk to 🌸 Ñay

**Built in M5e** (`m5e-sight.md`, section 3), with one change: the hints teach looking first, then moving. M7 keeps the landing screen and the comic, whose frame 12 opens onto this scene.

**Today:** Ulun walks in by himself, and `farm_nay_intro` starts automatically.
**New:** he starts outside his farmhouse, says a few lines, and the player walks to 🌸 Ñay.

**`farm_ulun_morning`** (new; plays once, on a new game, right after frame 12):
```
[farm_ulun_morning]
ULUN: I washed my hands twice last night. Still grey under the nails.
ULUN: It's only a patch. Things grow back.
# Ñay calls from the fence, out of view
ÑAY: {Ulun}! Over here, by the fence. You need to see this.
ULUN: {Ñay} never calls anyone for help.
```

**`farm_nay_intro`** loses its first line, which moved to the scene above. It now starts with:
> 🌱 ULUN: Morning, 🌸 Ñay. What happened?

The rest doesn't change.

- 🌸 Ñay's shout appears at the edge of the screen on her side, or in the normal box if that reads better *(detail)*.
- Then the player takes control. The objective is "Talk to 🌸 Ñay", with the red marker, as in M4c.
- `farm_nay_intro` plays when the player talks to her, not automatically.
- **Two small hints** teach the controls, one after the other. Each fades once the player has done it:
  1. **Move** (left stick / WASD)
  2. **Look around** (right stick / mouse)
- Hints show the controls of the device in use.
- The first automatic save happens when this scene ends, so Continue never lands inside the comic.

---

## 4. Done when

- [ ] The landing screen works with gamepad and with keyboard + mouse, with and without a save.
- [ ] New game never erases a save without asking.
- [ ] The cone on the landing screen is pale before the sword and gold after it.
- [ ] The hills never move before the first scale, and breathe after it.
- [ ] The comic tells its story without words to someone who hasn't read this file.
- [ ] A button brings the next frame early, and holding it skips to Ulun's first scene.
- [ ] On page 3 the grey crosses the frames and drains the color from the beans.
- [ ] Frame 12 grows into the playable farm with no visible jump or pause.
- [ ] A new player learns to move and look on the way to 🌸 Ñay.
- [ ] Characters look like themselves in every picture.
- [ ] Nothing in the opening shows the sword, the priest or the ruins, or views the valley from above.

**Juan Pablo's part:** generate the images below; playtest with someone who doesn't know the story, if possible.

**Start with:** `/ce-plan M7 — The opening (docs/m7-opening.md)`

---

## 5. Image prompts (15)

10 comic pictures, plus 5 for the landing screen. Save each one in `assets/incoming/` with the exact name shown.

**Tips**
- **Start with `intro_01_stones.png`.** Once you like it, attach it to every other prompt as the style reference.
- Compare faces, clothes and proportions with the attached character pictures.
- The game crops each picture to its frame. Keep the important things away from the edges. If your tool can't make a very wide image, use its widest format and keep the subject in the middle band.
- No picture should have a drawn border: the game adds the frames.

**Notes for Claude Code**
- `Kind: illustration`. Comic pictures fill the whole image, with nothing transparent.
- **The four landing layers must keep their full canvas and position.** Today `Canvas.illustration()` in `tools/import/canvas.gd` trims pictures that have transparency, so they wouldn't line up. Add a way to import a picture without trimming it.
- The landing screen is full screen, so the 1536 px limit in `config/import.tres` may look soft on the Mac's display. Allow a larger size for these pictures.
- `landing_full.png` is only a reference and isn't used in the game.

### Page 1

#### 1. `intro_01_stones.png`
Attach `farmer_front.png` and `farmer_side.png`, then paste:
```
Use the attached images only as a reference for the character's design, outfit and colors.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Characters have chunky toy-like proportions, with a big head about one third of body height, short sturdy limbs and small simple facial features (dot eyes, tiny mouth). Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no speech bubbles, no logo, no watermark.
Scene: dusk on a small farm, violet and soft pink light, no orange. Wide view at eye level. On the left third, the young farmer from the reference, small in the picture, kneels on one knee at the edge of a ploughed field with low green plants. He looks down at a small patch of ash-grey soil and withered grey plants in front of him. On the right, a few steps away from the grey patch, stands a loose ring of about ten old, weathered, rounded standing stones of different heights, plain, with no carvings. The ground around the stones is still green. Low trees and plain violet sky behind. The grey patch is the only thing without color. No other people, no animals, no buildings. Very wide image, 3:1 ratio, with empty space at the top and bottom.
```

#### 2. `intro_02_hand.png`
Attach `intro_01_stones.png` and `farmer_front.png`, then paste:
```
Same art style, colors and light as the first reference image, and the same farmer.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: close-up of the farmer's open hand, palm up, small and chunky with short rounded fingers and sun-tanned skin, with the cuff of his undyed linen sleeve. Dry, ash-grey powdery soil covers his fingertips and trickles between his fingers. Behind it, out of focus, the ploughed field in violet dusk light. The face is not visible. One hand only, four fingers and a thumb. The grey soil is the only thing without color. Wide image, 2:1 ratio.
```

#### 3. `intro_03_home.png`
Attach `intro_01_stones.png` and `farmer_back_side.png`, then paste:
```
Same art style, colors and light as the first reference image, and the same farmer as the second one.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Characters have chunky toy-like proportions, with a big head about one third of body height, short sturdy limbs and small simple facial features (dot eyes, tiny mouth). Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: late dusk, deep violet light. The farmer walks away from us along a dirt path toward his small farmhouse on the right: stone base, pale clay plaster walls, wooden beams, sloped thatched straw roof, one small warm lit window. He has turned his head to look back over his shoulder, with a calm, uneasy expression. The dark field lies on the left. No other people, no animals. Wide image, 2:1 ratio.
```

### Page 2

#### 4. `intro_05_well.png`
Attach `intro_01_stones.png`, `kalnal_front.png` and `library_kalnal.png`, then paste:
```
Same art style as the first reference image, and the same old man as in the other two, with identical design, outfit and colors.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Characters have chunky toy-like proportions, with a big head about one third of body height, short sturdy limbs and small simple facial features (dot eyes, tiny mouth). Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: night in a small village, deep blue light. The old man stands beside a round stone well with a small wooden roof. He holds a wooden bucket against his chest with one arm. He has just tasted the water from his other hand and wipes his mouth with the back of it, frowning down at the bucket under heavy brows. A small lantern on the well's rim gives a warm, soft light. Dark thatched houses behind. No other people, no animals. Wide image, 3:2 ratio.
```

#### 5. `intro_06_bucket.png`
Attach `intro_05_well.png`, then paste:
```
Same art style, colors and light as the reference image, and the same wooden bucket.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: close-up looking down into the round wooden bucket, half full of dark blue water at night, with a small warm lantern reflection on one side. A cloud of ash-grey silt has settled at the bottom, with one thin grey swirl rising from it. No people, no hands, no face in the reflection. Square image.
```

#### 6. `intro_07_story.png`
Attach `intro_01_stones.png`, `yalan_front.png`, `library_yalan.png` and `villager_child_front.png`, then paste:
```
Same art style as the first reference image. The old woman is the same as in the second and third images, with identical design, outfit and colors. The children follow the design of the last image.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Characters have chunky toy-like proportions, with a big head about one third of body height, short sturdy limbs and small simple facial features (dot eyes, tiny mouth). Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: night outside a village house, deep blue light and one warm lantern on the ground. The old woman sits on a low wooden stool on the right, her staff across her lap, one hand raised in the middle of a story. Three children sit on the ground on the left, seen partly from behind, looking up at her. They wear knitted caps with ear flaps and simple wool tunics, each in different muted colors: green and blue, ochre and brown, dull red and grey-green. She is no longer looking at them: her head is turned to the side, toward the dark. Wide image, 3:2 ratio.
```

#### 7. `intro_08_eyes.png`
Attach `intro_07_story.png` and `yalan_front.png`, then paste:
```
Same art style, colors and light as the first reference image, and the same old woman, with identical face, hair and shawls.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: close-up of the old woman's face at night, turned slightly to the side and looking past the viewer into the dark. Warm lantern light on one cheek, deep blue shadow on the other. Her small kind eyes are wide and attentive, her mouth just closed, as if she has stopped in the middle of a sentence. Worried, not terrified. Plain dark blue background. Square image.
```

### Page 3

#### 8. `intro_09_beans.png`
Attach `intro_01_stones.png` and `intro_03_home.png`, then paste:
```
Same art style as the reference images. Do not draw the farmer.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: a bean field at night under a deep blue sky with a few stars. Long, very straight, tidy rows of healthy green bean plants, about knee-high, run across the whole picture. The green is clearly visible in soft moonlight. On the far right, small in the distance, a village house with a thatched roof and one single warm lit window. A simple wooden fence on the left. No grey plants, no people, no animals. Very wide image, 3.5:1 ratio, with empty space at the top and bottom.
```

#### 9. `intro_10_leaf.png`
Attach `intro_09_beans.png`, then paste:
```
Same art style, colors and light as the reference image.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: close-up of one single healthy bean leaf on its stem, in the center of the picture, broad and heart-shaped, medium green, with simple veins and one small drop of water at its tip. Soft moonlight. Dark blue, out-of-focus bean plants behind. No grey, no people, no insects. Image in 4:3 ratio.
```

#### 10. `intro_11_ash.png`
Attach `intro_10_leaf.png`, then paste:
```
Same picture as the reference image, with identical leaf position, size, stem, background and style. Change only the leaf and its stem: they are now dry and completely ash-grey, with thin cracks, and the tip of the leaf is crumbling into fine grey flakes that drift down. There is no drop of water. No green in the leaf. The background stays dark blue. No border, no frame, no text, no logo, no watermark. Image in 4:3 ratio.
```

### Landing screen

#### 11. `landing_full.png` (reference only)
Attach `intro_01_stones.png` for the style, then paste:
```
Use the attached image only as a reference for the art style. Do not draw the farmer or the standing stones.
Storybook-style illustration for a video game title screen. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Quiet, hopeful mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: a small farming valley at dawn, seen at eye level from a low grassy rise. Four clear layers, from back to front:
1. A wide, calm dawn sky, pale blue and soft lilac, with a few thin clouds. It fills the upper half of the picture.
2. One long, smooth line of low, rounded, grassy green hills along the whole horizon. Ordinary hills: no face, no eyes, no scales, no animal shape.
3. In the middle distance, a tiny village of about six houses with thatched roofs around a stone well, and small ploughed fields with a few patches of grey plants.
4. In front, a dark green grassy rise along the bottom edge, higher on the left, empty, with tall grass.
No people, no animals, no river. Wide image, 16:9 ratio.
```

#### 12. `landing_sky.png`
Attach `landing_full.png`, then paste:
```
Same picture as the reference image, with identical style and colors, but only the sky. Remove the hills, the village, the fields and the grass, and continue the sky and its soft dawn colors down to the bottom edge. No text, no border, no logo, no watermark. Wide image, 16:9 ratio, same framing as the reference.
```

#### 13. `landing_hills.png`
Attach `landing_full.png`, then paste:
```
Same picture as the reference image, with identical style, colors, size and position, but only the long line of grassy hills. Continue the hills down to the bottom edge, behind where the village and fields were. Everything above the hills is transparent, or if transparency is not possible, plain flat pure magenta (#FF00FF). No sky, no village, no fields, no foreground grass. No face, no eyes, no scales, no animal shape. No text, no border, no logo, no watermark. Wide image, 16:9 ratio, same framing as the reference.
```

#### 14. `landing_village.png`
Attach `landing_full.png`, then paste:
```
Same picture as the reference image, with identical style, colors, size and position, but only the village, the well, the fields and the flat ground they stand on. Continue the ground down to the bottom edge, behind where the front grass was. Everything above them is transparent, or if transparency is not possible, plain flat pure magenta (#FF00FF). No sky, no hills, no foreground rise. No text, no border, no logo, no watermark. Wide image, 16:9 ratio, same framing as the reference.
```

#### 15. `landing_foreground.png`
Attach `landing_full.png`, then paste:
```
Same picture as the reference image, with identical style, colors, size and position, but only the dark green grassy rise along the bottom edge, higher on the left, with tall grass. Everything above it is transparent, or if transparency is not possible, plain flat pure magenta (#FF00FF). No sky, no hills, no village, no people. No text, no border, no logo, no watermark. Wide image, 16:9 ratio, same framing as the reference.
```
