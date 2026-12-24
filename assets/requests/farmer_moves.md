# Asset request: farmer_moves
Status: requested            # requested / received / done
Kind: character              # character / texture / ui
Used in: M2 follow-up (diagonal views and front/back walking for Ulun)
Files to save in assets/incoming/:
  - farmer_front_side.png        # three-quarter view, front, facing right
  - farmer_back_side.png         # three-quarter view, back, facing right
  - farmer_walk_front.png        # sprite sheet, 4 frames
  - farmer_walk_back.png         # sprite sheet, 4 frames
  - farmer_walk_front_side.png   # sprite sheet, 4 frames
  - farmer_walk_back_side.png    # sprite sheet, 4 frames
Import:
  - farmer_walk_front.png: frames=4
  - farmer_walk_back.png: frames=4
  - farmer_walk_front_side.png: frames=4
  - farmer_walk_back_side.png: frames=4

Why: with only front, back and side pictures, Ulun has no picture for the diagonals, and in the front and back views he only bobs while walking. The game already supports all of these names: until the images arrive it shows the side picture on diagonals and a code bob in front and back. When an image arrives it is used automatically, and the left-facing versions are mirrored by the code. Do the stills first (two images); the walk sheets can follow one at a time.

## Prompt 1 — farmer_front_side.png
Attach farmer_front.png and farmer_side.png as reference images, then paste:
```
<paste the shared style block from _style.md>
Same character as the reference images, identical design, outfit, colors and proportions.
Three-quarter view: the body turned halfway between the front view and the side view, facing right and toward the viewer, relaxed neutral pose, calm, quiet, serious expression. Square image.
```

## Prompt 2 — farmer_back_side.png
Attach farmer_back.png and farmer_side.png as reference images, then paste:
```
<paste the shared style block from _style.md>
Same character as the reference images, identical design, outfit, colors and proportions.
Three-quarter back view: the body turned halfway between the back view and the side view, facing right and away from the viewer, relaxed neutral pose. The hair covers the back of the head. Square image.
```

## Prompt 3 — farmer_walk_front.png (sprite sheet)
Attach farmer_front.png as the reference image, then paste:
```
<paste the shared style block from _style.md>
Sprite sheet of the same character as the reference image, with identical design,
outfit, colors, proportions and expression. A 4-frame walk cycle, front view facing
the viewer, laid out in a single horizontal row of 4 equal square cells, with no
dividing lines and no frame numbers. In every frame the character is exactly the same
size, centered in its cell, with feet on the same baseline at the bottom of the cell.
Frame 1: right foot forward and lifted slightly. Frame 2: passing pose, legs together,
body slightly higher. Frame 3: left foot forward and lifted slightly. Frame 4: passing
pose again, legs together, body slightly higher. Arms swing a little, opposite to the
legs. Only the legs and arms change between frames; head, hair, clothes and gear stay
the same. Wide image, 4:1 ratio.
```

## Prompt 4 — farmer_walk_back.png (sprite sheet)
Attach farmer_back.png as the reference image, then paste the same text as Prompt 3, replacing "front view facing the viewer" with "back view facing away from the viewer".

## Prompt 5 — farmer_walk_front_side.png (sprite sheet)
Attach farmer_front_side.png as the reference image, then paste the same text as Prompt 3, replacing "front view facing the viewer" with "three-quarter front view facing right and toward the viewer".

## Prompt 6 — farmer_walk_back_side.png (sprite sheet)
Attach farmer_back_side.png as the reference image, then paste the same text as Prompt 3, replacing "front view facing the viewer" with "three-quarter back view facing right and away from the viewer".

## Tips
- Generate the stills first; once approved, attach them as references for the walk sheets.
- If the image tool changes more than you asked, run it again without the reference.
- If the background isn't transparent, a flat solid magenta is fine.
