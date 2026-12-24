# Asset request: farmer
Status: done                 # requested / received / done
Kind: character              # character / texture / ui
Used in: M2 (player character)
Files to save in assets/incoming/:
  - farmer_front.png
  - farmer_back.png
  - farmer_side.png
  - farmer_walk_side.png   # sprite sheet, 4 frames
Import:
  - farmer_back.png: mirror        # the sickle came out on the wrong hip
  - farmer_walk_side.png: frames=4

All four images were approved and delivered on 2026-12-21. Claude Code sets the status to `done` once the sprites are wired into the game (M2).

## Prompt 1 — farmer_front.png (copy everything in the box)
```
<paste the shared style block from _style.md>
Subject: a young adult farmer with a sturdy build, a simple undyed linen tunic and trousers, a rope belt, worn leather boots, short messy dark hair and sun-tanned skin, with a small sickle hanging at the left hip, calm, quiet, serious expression.
Front view facing the viewer, standing in a relaxed neutral pose, arms at the sides. Square image.
```

## Prompt 2 — farmer_back.png
Attach farmer_front.png as a reference image, then paste:
```
<paste the shared style block from _style.md>
Same character as the reference image, identical design, outfit, colors and proportions.
Back view, facing away from the viewer, relaxed neutral pose, arms at the sides.
The hair covers the back of the head; belt and tools visible at the hip. Square image.
```

## Prompt 3 — farmer_side.png
Attach farmer_front.png as a reference image, then paste:
```
<paste the shared style block from _style.md>
Same character as the reference image, identical design, outfit, colors and proportions.
Side view in full profile, facing right, relaxed neutral pose, calm, quiet, serious expression. Square image.
```

## Prompt 4 — farmer_walk_side.png (sprite sheet)
Attach farmer_side.png (and farmer_front.png if the tool takes two references), then paste:
```
<paste the shared style block from _style.md>
Sprite sheet of the same character as the reference image, with identical design,
outfit, colors, proportions and expression. A 4-frame walk cycle, side view in full
profile facing right, laid out in a single horizontal row of 4 equal square cells,
with no dividing lines and no frame numbers. In every frame the character is exactly
the same size, centered in its cell, with feet on the same baseline at the bottom of
the cell. Frame 1: right foot forward, heel touching the ground, left foot behind.
Frame 2: passing pose, legs together under the body, body slightly higher.
Frame 3: left foot forward, heel touching the ground, right foot behind.
Frame 4: passing pose again, legs together, body slightly higher.
Arms swing opposite to the legs. Only the legs and arms change between frames;
head, hair, clothes and gear stay the same. Wide image, 4:1 ratio.
```

## Tips
- Generate the front first; once it's approved, always attach it as reference.
- If the image tool changes more than you asked, run it again without the reference.
- If the background isn't transparent, a flat solid magenta is fine.
- Check the back view: gear worn on one hip often lands on the wrong side. Don't regenerate; the import step mirrors it (see `Import:` above).
