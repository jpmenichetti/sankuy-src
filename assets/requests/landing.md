# Asset request: landing
Status: requested          # requested / received / done
Kind: illustration          # character / texture / ui / illustration
Used in: M6d, round 2 (the painted title screen, docs/m6d-title-screen.md)
Files to save in assets/incoming/:
  - landing_full.png
  - landing_sky.png
  - landing_hills.png
  - landing_village.png
  - landing_foreground.png

Why: the title screen shows the valley before sunrise, in four layers that move separately. The first picture shows everything together and is the reference for the other four.

Notes for Claude Code:

- **The four layers must keep their full canvas and position.** Today `Canvas.illustration()` in `tools/import/canvas.gd` trims pictures that have transparency, so they wouldn't line up. Add a way to import a picture without trimming it.
- The screen is full size, so the 1536 px limit in `config/import.tres` may look soft on the Mac's display. Allow a larger size for these pictures.
- `landing_full.png` is only a reference and isn't used in the game.
- The fields are painted all green. The game adds the grey patches.
- Until the pictures arrive, flat layers in the same colors stand in.

## Prompt 1 — landing_full.png (reference only)
Attach `assets/illustrations/valley_map.png` as a style reference, then paste:
```
Use the attached image only as a reference for the art style and for the houses with straw roofs. Do not copy its layout, its view from above, its curved hills, its river or its ruins.
Storybook-style illustration for a video game title screen. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Quiet, hopeful mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: a small farming valley in the last minutes before sunrise, seen at eye level from a low grassy rise. Deep blue and violet light, with one thin warm line of light along the horizon. The sun is not visible. The greens are dark but still clearly green. Four clear layers, from back to front:
1. A wide, calm sky, deep blue at the top, changing to violet, with a thin band of soft peach light just above the hills, a few last faint stars and a few thin clouds. Plain and uncluttered. It fills the upper half of the picture.
2. One long, smooth line of low, rounded, grassy green hills along the whole horizon, from the left edge to the right edge. Ordinary hills: no face, no eyes, no scales, no animal shape, not curled, no ring.
3. In the middle distance, a tiny village of about six houses with straw roofs around a stone well, slightly left of center, and small ploughed fields with rows of healthy green plants across the center and right. One or two small windows with warm light.
4. In front, a dark green grassy rise along the bottom edge, higher on the left, empty, with tall grass. It is low on the right.
No people, no animals, no river, no grey plants. Wide image, 16:9 ratio.
```

## Prompt 2 — landing_sky.png
Attach `landing_full.png`, then paste:
```
Same picture as the reference image, with identical style and colors, but only the sky. Remove the hills, the village, the fields and the grass, and continue the sky and its soft colors down to the bottom edge. No text, no border, no logo, no watermark. Wide image, 16:9 ratio, same framing as the reference.
```

## Prompt 3 — landing_hills.png
Attach `landing_full.png`, then paste:
```
Same picture as the reference image, with identical style, colors, size and position, but only the long line of grassy hills. Continue the hills down to the bottom edge, behind where the village and fields were. Everything above the hills is transparent, or if transparency is not possible, plain flat pure magenta (#FF00FF). No sky, no village, no fields, no foreground grass. No face, no eyes, no scales, no animal shape. No text, no border, no logo, no watermark. Wide image, 16:9 ratio, same framing as the reference.
```

## Prompt 4 — landing_village.png
Attach `landing_full.png`, then paste:
```
Same picture as the reference image, with identical style, colors, size and position, but only the village, the well, the fields and the flat ground they stand on. The plants are all healthy and green. Continue the ground down to the bottom edge, behind where the front grass was. Everything above them is transparent, or if transparency is not possible, plain flat pure magenta (#FF00FF). No sky, no hills, no foreground rise. No text, no border, no logo, no watermark. Wide image, 16:9 ratio, same framing as the reference.
```

## Prompt 5 — landing_foreground.png
Attach `landing_full.png`, then paste:
```
Same picture as the reference image, with identical style, colors, size and position, but only the dark green grassy rise along the bottom edge, higher on the left, with tall grass. Everything above it is transparent, or if transparency is not possible, plain flat pure magenta (#FF00FF). No sky, no hills, no village, no people. No text, no border, no logo, no watermark. Wide image, 16:9 ratio, same framing as the reference.
```

## Tips
- Generate `landing_full.png` first and don't continue until you like it. The other four copy it.
- Check that the sky is dark enough for pale and gold letters, and that the grass still looks green.
- Reject any version where the hills look like an animal or curl around the village.
- The violet sky is close to magenta. If a layer comes back with magenta edges or holes, ask for a transparent background.
- Place the four layers on top of each other to see if they line up. Small differences are fine: the layers below continue behind the ones in front.
