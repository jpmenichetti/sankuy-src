# Asset request: deer_moves
Status: done                # requested / received / done
Kind: character              # character / texture / ui
Used in: M3 (the poisoned deer walking, wandering and charging; the healed deer running off)
Files to save in assets/incoming/:
  - deer_walk_side.png           # sprite sheet, 4 frames, poisoned, side view
  - deer_walk_front.png          # sprite sheet, 4 frames, poisoned, front view
  - deer_walk_healed_side.png    # sprite sheet, 4 frames, healed, side view
Import:
  - deer_walk_side.png: frames=4
  - deer_walk_front.png: frames=4
  - deer_walk_healed_side.png: frames=4

Why: the deer has only still pictures, so for now the game makes it hop once per step while it moves. When a walk sheet arrives, the game plays it instead, with no code change: slower while the deer wanders, faster while it charges. Left-facing versions are mirrored by the code. Do the side sheet first; it is the one seen most. The other two can follow one at a time.

Images generated and checked on 2026-12-24; the originals are in `assets/incoming/` and the processed frames in `assets/characters/`. The two side sheets came out 3:1 with the figures packed unevenly, so the import cuts them at the gaps between the figures.

Notes for Claude Code:

Each sheet is played at the same height as its still picture (sized from deer_poisoned_side.png, deer_poisoned_front.png and deer_healed_side.png), so small differences in the frames' height don't make the deer grow and shrink.
The antlered stag for the M5 herd comes later; add it here when M5 is planned.

## Prompt 1 — deer_walk_side.png (sprite sheet)
Attach deer_poisoned_side.png as the reference image, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same deer as the reference image, with identical design, colors, cracks and proportions: ash grey cracked fur, clouded milky white eyes, no antlers. A 4-frame walk cycle, side view in full profile facing right, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers. In every frame the deer is exactly the same size, centered in its cell, with its hooves on the same baseline at the bottom of the cell.
Frame 1: right front leg and left back leg reaching forward, the other two pushing back.
Frame 2: passing pose, all four legs close together under the body, body slightly higher.
Frame 3: left front leg and right back leg reaching forward, the other two pushing back.
Frame 4: passing pose again, legs together under the body, body slightly higher.
Only the legs change between frames, with a tiny bob of the head; body, head, ears, tail, colors and cracks stay the same. Wide image, 4:1 ratio.
```

## Prompt 2 — deer_walk_front.png (sprite sheet)
Attach deer_poisoned_front.png as the reference image, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same deer as the reference image, with identical design, colors, cracks and proportions: ash grey cracked fur, clouded milky white eyes, no antlers. A 4-frame walk cycle, front view walking straight toward the viewer, head held low, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers. In every frame the deer is exactly the same size, centered in its cell, with its hooves on the same baseline at the bottom of the cell.
Frame 1: right front leg lifted and stepping forward, left front leg straight; the back legs are seen between the front legs.
Frame 2: passing pose, both front legs straight and together under the chest, body slightly higher.
Frame 3: left front leg lifted and stepping forward, right front leg straight; the back legs are seen between the front legs.
Frame 4: passing pose again, both front legs straight and together, body slightly higher.
Only the legs change between frames, with a tiny bob of the head; body, head, ears, colors and cracks stay the same. Wide image, 4:1 ratio.
```

## Prompt 3 — deer_walk_healed_side.png (sprite sheet)
Attach deer_healed_side.png as the reference image (and the finished deer_walk_side.png too, if the tool takes two references, so the leg poses match), then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same deer as the reference image, with identical design, colors and proportions: warm reddish brown fur, cream belly and throat, small white tail, no cracks, clear dark shining eyes, no antlers. A 4-frame walk cycle, side view in full profile facing right, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers. In every frame the deer is exactly the same size, centered in its cell, with its hooves on the same baseline at the bottom of the cell.
Frame 1: right front leg and left back leg reaching forward, the other two pushing back.
Frame 2: passing pose, all four legs close together under the body, body slightly higher.
Frame 3: left front leg and right back leg reaching forward, the other two pushing back.
Frame 4: passing pose again, legs together under the body, body slightly higher.
Only the legs change between frames, with a tiny bob of the head; body, head, ears, tail and colors stay the same. Wide image, 4:1 ratio.
```

## Tips
- Check the side sheet first. If the legs move but the body or head change shape between frames, run it again; only the legs should move.
- Legs of a four-legged walk are easy to scramble. If a frame shows three legs or five, regenerate that sheet rather than fixing one frame.
- If the background isn't transparent, a flat solid magenta is fine.
