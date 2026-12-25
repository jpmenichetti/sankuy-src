# Sankuy — First scenes rework (M4c) · v1

*Last updated: 2026-12-25 · Status: **decisions and dialog approved by Juan Pablo** (2026-12-25). This file is the reference for M4c. It comes from his playtest of M4 and changes the farm, 🏡 Sankan and ☀️ Nilpaumpa. Built after M4b.*

**For Claude Code**
- Where this file and an older doc disagree about the first scenes, this file wins.
- `docs/dialog-intro.md` still has the M4 text on purpose: `tests/test_dialog_matches_approved.gd` compares it with `dialog/`. **The first step of M4c** is to move the lines from section 2 into `docs/dialog-intro.md` and `dialog/` together, and to update the scene notes there and in the story bible (Act 1, step 2).
- 3D pieces are built in code from simple shapes. No model packs.
- New numbers go in `config/`, map details in `levels/`, and text in data files. Placeholders stand in until the art arrives.
- Items marked *(detail)* are Claude's suggestions that Juan Pablo hasn't tested yet. They can be tuned.

---

## 1. The 13 items

### Round 1 — Story flow and text

**1. Objective text and marker.** A permanent line of text says what to do next, and a permanent, animated **red** marker shows where.
- The text sits in a corner away from the hearts. The text and the marker hide during dialog and in the menu.
- The marker bobs over the target and is never dimmed by the cone. Out of view, it moves to the screen's edge and points to the target. If the target is on another map, it marks the exit that leads there.
- Steps live in a data file, driven by story flags, so M5 can add its own.

| Step | Text | Marker |
|---|---|---|
| Start | Talk to 🌸 Ñay | 🌸 Ñay |
| After 🌸 Ñay | Ask about the grey in 🏡 Sankan | Village exit, then 🌧️ Yalan and 🪣 Kalnal (one each, until talked to) |
| After all three | Check the old stones in your field | Farm exit, then the stones |
| Stairs open | Go down the stairs | Stairs |
| In ☀️ Nilpaumpa | Look around the ruins | None until the statues scene, then the altar |
| After the collapse | Find another way out | None: the sun carving is a puzzle |
| Out of the well | Take 🗡️ Nilpauyki to 🏛️ Siltikalun | None until M5 builds the river |

**2. Village before the tremor.** The tremor needs all three talks: 🌸 Ñay first, then 🌧️ Yalan and 🪣 Kalnal in either order. The village is no longer optional.
- Cause today: the `field_tremor` trigger in `levels/farm.json` has no `when`.

**7. Secret corridor hidden until it opens.** The corridor is drawn from the start today, and the camera sees it from above.
- Until the carving is lit, solid stone covers the corridor and its exit. The secret wall looks like its neighbors.
- When it opens, the camera moves to the wall for about 2 seconds, then returns. The wall shakes, drops dust and slides down.
- The corridor then appears in three sections as Ulun reaches them: the passage, the narrow part, and the climb to the well. Seen sections stay visible but dimmed.
- Build it as a general "hidden area" that any map can declare in its companion file. M5 needs it for the niche, the chest and the sealed chamber.

**8. Sun carving.** A round stone medallion with the sword's wavy rays and eye, about 0.8 tiles wide, replaces the plain disc.
- Unlit: grey, eye closed. With the gold cone on it, the rays fill with gold from the center during the existing 0.5 s. Then the eye opens and glows. The pale cone does nothing.
- The images are grey; the game adds the gold.
- It is the **only sun** in the ruins. Nothing covers it, and nothing else there glows gold.

**9. One tremor per choice.** "Leave it" causes two tremors today.
- *Take it:* sword, 👁️ Kalunuyki wakes, tremor and collapse (as now).
- *Leave it:* tremor and collapse, then the sword, then 👁️ Kalunuyki wakes. No second tremor.

**10. No statues in the secret corridor.** Remove its four statues. The corridor is narrower and rougher than the hall.
- `ruins_statues_after` is an important hint and keeps its text. It now plays in the main hall, once the carving is open, just before Ulun enters the secret door. He turns back to look at the statues, then goes in.

**11. Font and text size.** All game text uses **Macondo** (SIL Open Font License; include the license file), about 50% larger than in M4.
- Cause of the small text: the game runs full screen with fixed pixel sizes. Text and interface must **scale with the screen**.
- This covers dialog, names, choices, prompts, hints, the objective, map names and the M4b menu, map and library.
- Macondo has a single weight, so names and highlights use color and size. Thicken the letters slightly *(detail)*.
- Emoji icons still need the system font as fallback.
- Bubbles stay on screen and show about three lines at most. Check 🌧️ Yalan's legend and the longest library entry.
- Font and size live in `config/`.

### Round 2 — ☀️ Nilpaumpa and the old stones

**3. Ruins that look ancient.**
- Walls: worn blocks of uneven height, with cracks, missing corners and rubble at the base.
- Floor: cracked slabs, dirt and moss. Today it is the farm's grass.
- Fallen columns, faded **serpent** carvings (no suns), and a worn altar with steps.
- Roots break in from the field above. Vines are dry and grey in the hall, and turn green along the secret corridor toward the well.

**6. Real hidden stairs.** Today they are a flat patch of path texture.
- A hole of about 3 × 2 tiles with broken stone edges, torn soil and hanging roots. Worn steps go down into the dark, to a doorway with a faint light.
- Opening: the ground shakes, cracks spread between the stones, soil and slabs fall in with dust, then the steps appear.
- Ulun walks down a few steps as the screen fades.
- The ground inside the ring is grey and dry, and fades into the field. Today it is healthy grass.
- Check early, with a screenshot, that the steps read well from the fixed camera.

**12. Collapsed stairs.** Today cubes replace them.
- In the field: a caved-in hole with jagged edges, broken slabs at different angles, earth and snapped roots. One or two old stones are tipped or cracked. No light, a little dust. Ulun can't cross it, but sees over it.
- In the ruins: the ceiling cracks, and slabs of different sizes fall one after another until they block the stairs, with earth and roots.
- With the sword, walking up to the hole in the field plays a short exchange once (section 2).

**5a. Rocks.** Each rock is an identical cube today. Give them varied, worn shapes. The ring of old stones looks ancient and placed on purpose.

**Lighting bug.** The cone's edge draws dark blotches across the faces of rocks and walls. Anything solid that Ulun can see should look evenly lit. Fix it at the start of this round, because the new walls, houses and trees depend on it.

### Round 3 — 🏡 Sankan and the farm

**4. A living village.**
- **Houses:** stone base, plaster walls, wooden beams, door, windows and a sloped thatched roof, in 3 variations. Ulun's farmhouse matches. Doors stay closed; no interiors yet.
- **Well:** stone ring, small roof, rope and bucket, grey stains at the waterline.
- **Trails:** dirt paths join the farm exit, the houses, the well and 🌧️ Yalan. Add firewood, baskets, small gardens and fences.
- **8 villagers:** 5 adults and 3 children, from two designs recolored in code (clothes, headscarf or cap) with small height differences. About 5 walk the trails and 3 stay near a spot. They pause, and stop for Ulun. No names, icons or markers. Two with the same design don't start side by side.
- Villagers walk only along the grid, so they need just two walking views (front_side and back_side).
- **Build one test house first.** Tall roofs may hide Ulun or be dimmed wrongly. Roofs fade when he is behind them.

**5b. Trees.** Every tree is the same cylinder and sphere, in the exact center of its tile.
- Four kinds from the existing bark and leaf textures: broad, tall, young, and dry (bare and greyish, near the grey). The dry one is the base for M5's grey wood.
- Each varies in height, width, rotation, lean and green. Leaves sway slightly *(detail)*.
- Each is moved a little off-center, always to the same spot. What blocks sight and walking moves with the trunk.
- Map edges are two or three trees deep, with curves, clumps and small clearings, plus bushes, tall grass and stumps. An invisible barrier keeps Ulun inside the map.
- Crowns fade when Ulun is behind them.

**13. Crops.** Soil and plants are one flat picture today, so size can't fix them.
- **Soil:** raised rows with rounded ridges and uneven ends, using the existing soil texture.
- **Plants:** upright cutouts, about knee-high, two or three per tile, with small differences and a few gaps.
- **Beans** on 🌸 Ñay's side and **squash** on Ulun's.
- Rows change from green to yellowish (a tint in code) to ash grey toward the old stones. Withered plants also droop.
- Healthy plants sway and rustle as Ulun walks through. Grey ones crumble into a puff of ash.
- The grey must read as ash under both the pale and the gold cone. Today it looks brown in gold light.

---

## 2. Dialog changes (approved 2026-12-25)

New scene names are suggestions for Claude Code.

**`farm_nay_intro`**: the last line, "Go and check your field. If it's spreading, I want to know how fast.", becomes:
> 🌸 ÑAY: But go and ask her. Ask 🪣 Kalnal too, his well's gone strange. Somebody in 🏡 Sankan must know something.

**`village_yalan_legend`**: added at the end, only if Ulun hasn't talked to 🪣 Kalnal yet:
> 🌧️ YALAN: Ask 🪣 Kalnal about his water. The well knows things before we do.

**`village_both_done`** (new): right after the second of the two village talks:
> 🌱 ULUN: The old stones. I'd better go and look.

**`field_too_early`** (new): if Ulun reaches the stones before all three talks:
> 🌱 ULUN: The grey's thick here. I should ask in the village before I go poking at it.

**`ruins_entrance`**: the first line becomes:
> 🌱 ULUN: Carvings on every wall. Serpents, all of them. And one sun, with an eye.

**`ruins_collapse`**, only on the "Leave it" path: the first line becomes:
> 🌱 ULUN: The stairs are gone. We're trapped.

👁️ Kalunuyki's answer doesn't change.

**`field_collapsed`** (new): once, at the collapsed hole, with the sword:
> 🌱 ULUN: Buried again. Twice as deep.
> 👁️ KALUNUYKI: Good. Let it stay buried.

**Unnamed villagers** (one line each, the same before and after the sword; no speaker name or icon):

| Villager | Line |
|---|---|
| Adult 1 | My beans are fine. I check them every hour, but they're fine. |
| Adult 2 | We boil the water now. It still tastes of stone. |
| Adult 3 | Good morning, 🌱 Ulun. Well. Morning, anyway. |
| Adult 4 | If the harvest fails, my brother says we should leave. Leave for where? |
| Adult 5 | 🌧️ Yalan told me that story when I was small. I slept badly for a week. |
| Child 1 | I touched a grey leaf and it fell apart. Don't tell my mother. |
| Child 2 | The birds don't come to the fields anymore. Did you notice? |
| Child 3 | I'm not scared of the grey. I'm only walking fast. |

---

## 3. Done when

**Round 1**
- [ ] A new player can go from the first line to the village well without asking where to go.
- [ ] The tremor never starts before all three talks.
- [ ] Both sword choices have exactly one tremor and lead to the same place.
- [ ] The corridor can't be seen before the carving is lit, and the player always sees the wall open.
- [ ] Text is easy to read on the Mac's display and on a larger monitor.

**Round 2**
- [ ] The ruins look old and broken, with no grass floor and no plain cubes.
- [ ] The stairs read as stairs, and both sides of the collapse look like a collapse.
- [ ] No dark blotches on stones or walls that Ulun can see.

**Round 3**
- [ ] The village has houses, trails, a proper well and 8 villagers who don't get stuck or block Ulun.
- [ ] No two neighboring trees look the same, and Ulun can't leave the map between them.
- [ ] Crops stand up from the soil, and healthy and grey ones are easy to tell apart in both cone colors.
- [ ] Ulun is never lost behind a roof or a tree.
- [ ] The game still runs smoothly.

**Juan Pablo's part:** generate the images below, and playtest after each round.

**Start with:** `/ce-plan M4c — First scenes rework (docs/m4c-first-scenes.md), in three rounds`

---

## 4. Image prompts (23)

Save each image in `assets/incoming/` with the exact name shown. `/ce-plan` turns these into request files in `assets/requests/`.

- Generate them in order: some use an earlier image as reference.
- Ask for a transparent background first. Red, blue and grey edges can suffer when magenta is removed.
- **Villagers:** the scarf or cap must be flat green and the poncho or tunic flat blue. The game recolors exactly those two. If the tool adds patterns, run it again.
- **Textures:** look at each one tiled 2 × 2 before using it.

### Round 1

#### 1. `objective_marker.png`
No reference image.
```
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no letters, no numbers, no logo, no watermark, no border, no frame.
Object: a plump, rounded downward-pointing arrowhead, like a soft triangle with its tip at the bottom, bright scarlet red with a small soft highlight in the upper left. Seen straight on, perfectly symmetrical and upright. No shaft or tail.
```

#### 2. `sun_carving_closed.png`
Attach `nilpauyki_dormant.png`, then paste:
```
Use the attached image only as a reference for the sun design: the round eye and the wavy rays around it. Do not draw the sword, blade, crossguard or grip.
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outline, soft light from the top left, no cast shadow.
Subject: an ancient round stone medallion, seen flat from the front, perfectly circular. Carved into it is a sun: a large round eye in the center, closed, with a single curved eyelid line, surrounded by eight short, chunky, wavy rays, evenly spaced. All of it is the same worn, light warm-grey stone, with slightly darker grooves, a few small cracks and chipped edges. No gold, no color, no glow. The sun fills most of the medallion. Centered, nothing cropped, square image. Transparent background. No text, no logo, no watermark, no border.
```

#### 3. `sun_carving_open.png`
Attach `sun_carving_closed.png`, then paste:
```
Same stone medallion as the reference image, with identical design, size, position, rays, cracks, outline and style. Change only the eye: it is now open, with a round iris and a vertical slit pupil, carved in the same warm-grey stone. No gold, no color, no glow. Transparent background. Square image.
```

### Round 2

#### 4. `ruin_floor.png`
No reference image.
```
Seamless tileable game texture, square image, seen flat from directly above. Simple stylized painted look that matches cute chunky cel-shaded game art: clean flat colors with subtle tonal variation, gentle hand-painted variation, very little fine detail, readable when small. Small details are scattered irregularly at random, with no rows, no grid and no repeating pattern inside the image. Medium brightness, earthy, slightly muted natural colors, not too dark and not too saturated. The pattern repeats with no visible seams on any edge. No lighting, no shadows, no perspective, no vignette, no outlines, no objects standing out from the surface. No text, no logo, no watermark, no border.
Surface: very old stone paving, cool medium grey (like #8C8A84), made of large irregular worn slabs of different sizes, with thin cracks, narrow gaps filled with brown dirt, and a few small patches of dull green moss.
```

#### 5. `vines.png`
No reference image.
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border.
Subject: one hanging curtain of old vines, attached along the top edge and hanging down to uneven lengths, with a few twisted stems and chunky rounded leaves in medium green, gaps between the stems. Seen flat from the front. Square image.
```

#### 6. `roots.png`
No reference image.
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border.
Subject: a cluster of thick, twisted, bare tree roots, attached along the top edge and hanging down to uneven lengths, dull earthy brown, splitting into a few thinner tips with small clumps of dirt. No leaves. Seen flat from the front. Square image.
```

#### 7. `serpent_carving.png`
No reference image.
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border.
Subject: an ancient stone wall relief, seen flat from the front: one long serpent coiled in smooth, wide curves on a rectangular slab with chipped corners, with simple square spiral patterns along its body. All of it is the same worn, medium warm-grey stone with slightly darker grooves and a few cracks. No sun, no gold, no color, no glow. Wide image, 2:1 ratio.
```

### Round 3

#### 8. `plaster.png`
No reference image.
```
Seamless tileable game texture, square image, seen flat from directly above. Simple stylized painted look that matches cute chunky cel-shaded game art: clean flat colors with subtle tonal variation, gentle hand-painted variation, very little fine detail, readable when small. Small details are scattered irregularly at random, with no rows, no grid and no repeating pattern inside the image. Medium brightness, earthy, slightly muted natural colors, not too dark and not too saturated. The pattern repeats with no visible seams on any edge. No lighting, no shadows, no perspective, no vignette, no outlines, no objects standing out from the surface. No text, no logo, no watermark, no border.
Surface: old hand-smoothed clay plaster wall, pale warm cream (like #DCCDAE), with gentle uneven patches, a few hairline cracks and tiny bits of straw.
```

#### 9. `thatch.png`
No reference image.
```
Seamless tileable game texture, square image, seen flat from directly above. Simple stylized painted look that matches cute chunky cel-shaded game art: clean flat colors with subtle tonal variation, gentle hand-painted variation, very little fine detail, readable when small. Small details are scattered irregularly at random, with no grid and no repeating pattern inside the image. Medium brightness, earthy, slightly muted natural colors, not too dark and not too saturated. The pattern repeats with no visible seams on any edge. No lighting, no shadows, no perspective, no vignette, no outlines, no objects standing out from the surface. No text, no logo, no watermark, no border.
Surface: thatched straw roof, muted golden brown (like #B0905A), made of short, chunky, overlapping straw strokes that all run from top to bottom, slightly uneven, with a few darker strands.
```

#### 10. `villager_adult_front.png`
Attach `farmer_front.png`, then paste:
```
Use the attached image only as a reference for art style, proportions and outline thickness. Draw a clearly different character, with a different face, hair and footwear.
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Subject: an adult villager who could be a man or a woman, average build. A headscarf in flat medium green (#4E9A4A) covers all the hair. A loose knee-length poncho in flat medium blue (#3D6FB6). Plain grey-brown trousers, simple leather sandals, empty hands. Calm, slightly worried expression. Each garment is one single flat color with no pattern, and those colors appear nowhere else in the image.
Front view facing the viewer, standing in a relaxed neutral pose, arms at the sides. Square image.
```

#### 11. `villager_adult_front_side.png`
Attach `villager_adult_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, identical design, outfit, colors and proportions.
Three-quarter front view, halfway between the front and side views: the character faces right and toward the viewer, the body turned about 45 degrees, calm, slightly worried expression. Relaxed neutral pose. Square image.
```

#### 12. `villager_adult_back_side.png`
Attach `villager_adult_front.png` and `villager_adult_front_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, identical design, outfit, colors and proportions.
Three-quarter back view, halfway between the side and back views: the character faces right and away from the viewer, so we see the back, one shoulder and one side of the face from behind, the body turned about 45 degrees. The headscarf is tied at the back of the neck and the poncho hangs loose. Relaxed neutral pose. Square image.
```

#### 13. `villager_adult_walk_front_side.png`
Attach `villager_adult_front_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, identical design, outfit, colors and proportions.
Sprite sheet: a 4-frame walk cycle, three-quarter front view, facing right and toward the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, with clear empty space between the figures. In every frame the character is exactly the same size, centered in its cell, with feet on the same baseline at the bottom of the cell. Frame 1: right foot forward, left foot behind. Frame 2: passing pose, legs together under the body, body slightly higher. Frame 3: left foot forward, right foot behind. Frame 4: passing pose again. Arms swing opposite to the legs. Only the legs and arms change between frames; head and clothes stay the same. Wide image, 4:1 ratio.
```

#### 14. `villager_adult_walk_back_side.png`
Attach `villager_adult_back_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, identical design, outfit, colors and proportions.
Sprite sheet: a 4-frame walk cycle, three-quarter back view, facing right and away from the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, with clear empty space between the figures. In every frame the character is exactly the same size, centered in its cell, with feet on the same baseline at the bottom of the cell. Frame 1: right foot forward, left foot behind. Frame 2: passing pose, legs together under the body, body slightly higher. Frame 3: left foot forward, right foot behind. Frame 4: passing pose again. Arms swing opposite to the legs. Only the legs and arms change between frames; head and clothes stay the same. Wide image, 4:1 ratio.
```

#### 15. `villager_child_front.png`
Attach `farmer_front.png`, then paste:
```
Use the attached image only as a reference for art style, proportions and outline thickness. Draw a clearly different character, with a different face, hair and footwear.
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Subject: a village child of about eight, clearly shorter and rounder than the reference character. A knitted wool cap with ear flaps in flat medium green (#4E9A4A) covers most of the short dark hair. A simple long wool tunic in flat medium blue (#3D6FB6). Grey-brown leggings, simple cloth shoes, empty hands. Curious, wide-eyed expression. Each garment is one single flat color with no pattern, and those colors appear nowhere else in the image.
Front view facing the viewer, standing in a relaxed neutral pose, arms at the sides. Square image.
```

#### 16. `villager_child_front_side.png`
Attach `villager_child_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, identical design, outfit, colors and proportions.
Three-quarter front view, halfway between the front and side views: the character faces right and toward the viewer, the body turned about 45 degrees, curious, wide-eyed expression. Relaxed neutral pose. Square image.
```

#### 17. `villager_child_back_side.png`
Attach `villager_child_front.png` and `villager_child_front_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, identical design, outfit, colors and proportions.
Three-quarter back view, halfway between the side and back views: the character faces right and away from the viewer, so we see the back, one shoulder and one side of the face from behind, the body turned about 45 degrees. The cap and the tunic show from the new angle. Relaxed neutral pose. Square image.
```

#### 18. `villager_child_walk_front_side.png`
Attach `villager_child_front_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, identical design, outfit, colors and proportions.
Sprite sheet: a 4-frame walk cycle, three-quarter front view, facing right and toward the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, with clear empty space between the figures. In every frame the character is exactly the same size, centered in its cell, with feet on the same baseline at the bottom of the cell. Frame 1: right foot forward, left foot behind. Frame 2: passing pose, legs together under the body, body slightly higher. Frame 3: left foot forward, right foot behind. Frame 4: passing pose again. Arms swing opposite to the legs. Only the legs and arms change between frames; head and clothes stay the same. Wide image, 4:1 ratio.
```

#### 19. `villager_child_walk_back_side.png`
Attach `villager_child_back_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, identical design, outfit, colors and proportions.
Sprite sheet: a 4-frame walk cycle, three-quarter back view, facing right and away from the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, with clear empty space between the figures. In every frame the character is exactly the same size, centered in its cell, with feet on the same baseline at the bottom of the cell. Frame 1: right foot forward, left foot behind. Frame 2: passing pose, legs together under the body, body slightly higher. Frame 3: left foot forward, right foot behind. Frame 4: passing pose again. Arms swing opposite to the legs. Only the legs and arms change between frames; head and clothes stay the same. Wide image, 4:1 ratio.
```

#### 20. `crop_beans_green.png`
No reference image.
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border.
Subject: one short, bushy bean plant, with chunky rounded leaves in fresh medium green and a few plump green bean pods.
Seen from the front and slightly from above, growing straight up, with the base of the stem at the bottom edge of the image. No soil, no pot. Square image.
```

#### 21. `crop_beans_grey.png`
Attach `crop_beans_green.png`, then paste:
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border.
The same bean plant as the reference image, at the same size and position, but withered: the stems droop, the leaves are curled and shrivelled, and the pods hang thin and empty. All of it is pale ash grey (like #C9C6BE) with slightly darker grey shading. No green, no brown.
Seen from the front and slightly from above, growing straight up, with the base of the stem at the bottom edge of the image. No soil, no pot. Square image.
```

#### 22. `crop_squash_green.png`
No reference image.
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border.
Subject: one low, wide squash plant, with a few very large rounded leaves in deep medium green, a curly tendril, and one plump, pale yellow-green squash at its base.
Seen from the front and slightly from above, growing straight up, with the base of the stem at the bottom edge of the image. No soil, no pot. Square image.
```

#### 23. `crop_squash_grey.png`
Attach `crop_squash_green.png`, then paste:
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border.
The same squash plant as the reference image, at the same size and position, but withered: the large leaves hang limp, curled and torn, and the squash is sunken and wrinkled. All of it is pale ash grey (like #C9C6BE) with slightly darker grey shading. No green, no brown.
Seen from the front and slightly from above, growing straight up, with the base of the stem at the bottom edge of the image. No soil, no pot. Square image.
```

