# Sankuy — Look and feel round (M4d) · v1

*Last updated: 2026-12-25 · Status: **plan approved by Juan Pablo** (2026-12-25). This file is the reference for M4d. It comes from his playtest of M4c and is the last round before M5.*

**For Claude Code**
- Where this file and `m4c-first-scenes.md` disagree, this file wins. In particular, the cracks when the stairs open (M4c item 6) are removed.
- No story, dialog or map layout changes. What blocks walking and sight stays exactly as it is: only pictures, effects and lighting change.
- 3D pieces are built in code. No model packs. Everything random is seeded by its cell, so a rebuilt map looks the same.
- New numbers go in `config/`. Placeholders stand in until the images arrive.
- Keep the latest fixes: roofs stay as they are now when Ulun is near them, and the goal marker always points down.
- The "Now" lines come from reading the code. The cause given in point 8 has not been checked in the running game, so confirm it first.
- Items marked *(detail)* are Claude's suggestions that Juan Pablo hasn't tested yet. They can be tuned.

---

## 1. Order of work

1. **Light on characters** (point 8). It affects how everything else looks.
2. **Samples:** one tree, one house, one old stone and one patch of ground with a path corner. **Stop here:** take screenshots and wait for Juan Pablo's approval.
3. **Everything else,** following the approved samples. Points 2 and 10 are built together, because both change how the ground is drawn.
4. **Playtest.**

---

## 2. The 11 points

### Nature and ground

**1. Trees.** Now: every crown is one sphere, so the outline is always round.
- Build each crown from 4 to 7 uneven leaf clumps with a bumpy surface and ragged edges.
- Broad trees are wide and lopsided, tall ones have stacked layers, and young ones are one or two small tufts. Dry trees stay bare.
- Trunks bend slightly and show some branches.
- Bushes use spheres too, and get the same treatment.
- Crowns still sway, and still fade when Ulun is behind them.

**2. Paths and crops with rounded shapes.** Now: both are straight strips of square tiles.
- Rounded corners and ends, slightly wavy edges, and a few grass tufts over the border.
- This applies to the trails, the map-exit paths and the soil under the crops. The raised rows follow the same rounded ends.
- Healthy soil fades into grey soil instead of changing at a tile line.
- Where Ulun and the villagers can walk doesn't change.

**3. Crops turning to ash.** Now: the plant vanishes and 16 identical small spheres pop out.
- The plant breaks up from the top down into thin, irregular flakes that drift, turn and fade. A small ash smudge stays on the soil.
- The same spheres are used for the tremor, the falling rubble and the secret wall. Replace them there with soft dust and small stone chips.

**10. Varied terrain.** Now: plain grass covers about 60% of the farm and the village, in one almost flat green picture that repeats every 4 tiles.
- **One grass texture, with small details on top.** Keep the current `grass.png` and place separate small pictures over it: pebbles, flowers, clover, tufts, fallen leaves. The game varies which ones appear, where, their size and their direction, so patches always fit together and almost never repeat. Don't make several complete grass textures.
- **Many patches stay plain,** so the detailed ones stand out. Details come in small groups with empty space between them.
- **Soft color changes over large areas,** a little lighter, darker or drier, ignoring the tile grid. Subtle, and made by tinting the same texture.
- **Worn ground where people walk:** bare earth at doors, around the well, at field edges and map exits. Made with the soil texture and the same soft edges as the paths.
- Fallen leaves gather under trees. Tufts and flowers sway, and Ulun walks through them.
- **Farm:** drier and rougher, with fewer plants toward the old stones, until it meets the grey.
- **Village:** greener, with more flowers and more worn ground.
- **Limits:**
  - No real hills or slopes: walking, the camera and the vision cone assume flat ground.
  - No red flowers (goal marker), no gold ones (the sword's light), and no grey patches that look like the corruption.
  - Less variation where fights happen, so enemies are easy to see.

### Built things

**4. The old stones in the field.** Now: each one is a stretched box in a flat color, with a green blob at its foot.
- Tapered standing stones with chipped tops, cracks, stone texture and patchy moss.
- Heights and leans vary. One or two are broken, with the piece lying beside them *(detail)*. Fallen pieces are only pictures and don't block Ulun.
- They still look placed on purpose, in a ring.
- Build them so the forest's standing stones can reuse them later.

**5. Stairs opening.** Now: nine straight dark lines shoot out from the center.
- Remove the lines.
- Keep the shake, the sound and the dust. Chunks of soil fall in before the steps rise.

**6. Houses and the well.**
- **Front of the roof:** the triangle under the roof uses the same thatch as the slopes. Make it plaster with wooden beams, or planks, depending on the house.
- **Slopes:** overlapping thatch layers, a ragged lower edge, a thicker and slightly sagging ridge, and patches of older and newer straw.
- **The house whose roof slopes on all four sides** has no front triangle: add a small one above the door.
- **Walls:** small extras, different on each house, such as an awning, shutters or a woodpile *(detail)*. They stay inside the space the house already blocks, or don't block at all.
- **Well:** the same roof at a smaller scale, with plank triangles. The posts get the wood texture and small diagonal supports.

### Clarity and characters

**7. Goal indicator.**
- A small heading, **"Next goal"**, above the text, with the same red arrow beside it, so the text and the marker clearly belong together.
- When the goal changes, the new text slides in with a brief highlight and the marker pulses once.
- The heading is hidden whenever the text is hidden.

**8. Light on characters.** Now: a whole character turns bright or dim at once, even when the cone touches only part of it.
- **Likely cause:** a character is a flat upright picture, lit by the spot on the ground where it stands. Head and feet share that spot, but on screen a villager's head covers ground about 1.6 tiles behind the feet. The picture is also only about half a tile wide.
- **Only the part the cone touches is lit.** The edge crosses the body where the player sees it cross the ground: the head, one side or the feet.
- The edge on a character is soft and slightly curved, so the body looks rounded. The fade is a bit wider than on the ground.
- It applies to the villagers, 🌸 Ñay, 🌧️ Yalan, 🪣 Kalnal, the deer and the statues. 🌱 Ulun and his sword stay fully lit.
- **Walls still block light.** A character behind a wall doesn't light up because the ground behind them is visible.
- **Enemies:** a deer stays hidden until the cone really reaches its body, as today. Then the touched part is clear and the rest is dim, with a very short fade instead of a pop.
- Sunlight and house shadows on characters are **not** part of M4d.

**11. The sword in Ulun's hand.** Now: the sword has one fixed position per view and rocks on its own, while his arm moves in every walking frame. In a swing, only the sword moves.
- Mark where the hand is in each of the 20 walking frames and 5 standing pictures, so the sword stays in his grip.
- Replace the rocking with a smaller movement that follows the arm.
- Give the swing a short follow-through, and make Ulun lean into it.
- The hit still lands the moment the button is pressed. Range, arc and timing of the hit don't change.
- New drawings of Ulun holding and swinging the sword stay in M6. Keep the hand positions in a data file, so they are easy to redo for those drawings.

---

## 3. Done when

**Nature and ground**
- [ ] No tree or bush looks like a ball.
- [ ] No path or crop field has a square corner.
- [ ] No effect in the game uses plain spheres.
- [ ] Walking across the farm and the village, the grass doesn't look repeated, and no seams or squares show.
- [ ] Deer, villagers and the goal marker are still easy to see over the new ground.

**Built things**
- [ ] The old stones look ancient, with no plain boxes.
- [ ] The stairs open with no straight lines.
- [ ] Every house and the well have a front triangle in a different material from the thatch, and no roof looks uniform.

**Clarity and characters**
- [ ] A new player understands that the text and the red marker show the same next goal.
- [ ] Screenshots of a villager and a deer show partial light with the cone over only the head, only one side and only the feet, and no light leaking onto one beside a wall.
- [ ] A hidden deer is never given away by the new light.
- [ ] The sword stays in Ulun's hand in all five views, standing and walking.

**All**
- [ ] Ulun is never lost behind a roof or a tree.
- [ ] Walking and sight are blocked in exactly the same places as before, and all existing tests pass.
- [ ] The game still runs smoothly.

**Juan Pablo's part:** generate the 8 images below, approve the samples, and playtest at the end.

**Start with:** `/ce-plan M4d — Look and feel round (docs/m4d-look-and-feel.md)`

---

## 4. Image prompts (8)

Save each image in `assets/incoming/` with the exact name shown. `/ce-plan` turns these into request files in `assets/requests/` (kind: `ui`, so each one is cut out from its background).

- Each detail is its own image, because the import step cuts out one object per file.
- They are shown small, so simple shapes work best.
- No reference images are needed. Ask for a transparent background first.
- Bare earth and ash flakes need no image: the game makes them.

#### 1. `ground_pebbles_a.png`
```
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone shading, very little texture. Thin soft outline in a slightly darker tone of the same color, no black outline. Earthy, slightly muted natural colors. No cast shadow. One small group, centered, nothing cropped, with empty space around it. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border. Square image.
Subject: five small smooth pebbles of different sizes, loosely scattered with gaps between them, warm light brown and beige. Seen flat from directly above. No grass, no soil.
```

#### 2. `ground_pebbles_b.png`
```
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone shading, very little texture. Thin soft outline in a slightly darker tone of the same color, no black outline. Earthy, slightly muted natural colors. No cast shadow. One small group, centered, nothing cropped, with empty space around it. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border. Square image.
Subject: one medium flat stone with two tiny pebbles close to one side, warm light brown and beige. Seen flat from directly above. No grass, no soil.
```

#### 3. `ground_clover.png`
```
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone shading, very little texture. Thin soft outline in a slightly darker tone of the same color, no black outline. Earthy, slightly muted natural colors. No cast shadow. One small group, centered, nothing cropped, with empty space around it. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border. Square image.
Subject: a small, loose, irregular patch of about eight clover leaves, each with three rounded leaflets, medium green. Seen flat from directly above. No flowers, no soil.
```

#### 4. `ground_leaves.png`
```
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone shading, very little texture. Thin soft outline in a slightly darker tone of the same color, no black outline. Earthy, slightly muted natural colors. No cast shadow. One small group, centered, nothing cropped, with empty space around it. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border. Square image.
Subject: six small fallen leaves pointing in different directions, loosely scattered with gaps between them, muted brown and olive green. Seen flat from directly above. No red, no gold, no soil.
```

#### 5. `ground_tuft_green.png`
```
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone shading, very little texture. Thin soft outline in a slightly darker tone of the same color, no black outline. Earthy, slightly muted natural colors. No cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border. Square image.
Subject: one short tuft of meadow grass with seven or eight wide, soft blades fanning outward, sage green. Seen from the front, growing straight up, with its base at the bottom edge of the image. No soil, no pot.
```

#### 6. `ground_tuft_dry.png`
```
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone shading, very little texture. Thin soft outline in a slightly darker tone of the same color, no black outline. Earthy, slightly muted natural colors. No cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border. Square image.
Subject: one short, sparse tuft of dry grass with five or six thin blades, some bent over, pale straw brown. Seen from the front, growing straight up, with its base at the bottom edge of the image. No grey, no bright yellow, no soil, no pot.
```

#### 7. `ground_flower_white.png`
```
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone shading, very little texture. Thin soft outline in a slightly darker tone of the same color, no black outline. Earthy, slightly muted natural colors. No cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border. Square image.
Subject: one tiny wild plant with three small flowers on short stems of different heights, each flower with five rounded creamy white petals and a pale green center, and a few small green leaves at the base. Seen from the front, growing straight up, with its base at the bottom edge of the image. No soil, no pot.
```

#### 8. `ground_flower_violet.png`
Ask for a transparent background only: violet edges can be damaged when magenta is removed.
```
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone shading, very little texture. Thin soft outline in a slightly darker tone of the same color, no black outline. Earthy, slightly muted natural colors. No cast shadow. One object, centered, nothing cropped. Transparent background. No text, no logo, no watermark, no border. Square image.
Subject: one tiny wild plant with two small bell-shaped flowers on short curved stems, soft blue-violet, and a few small green leaves at the base. Seen from the front, growing straight up, with its base at the bottom edge of the image. No red, no pink, no soil, no pot.
```
