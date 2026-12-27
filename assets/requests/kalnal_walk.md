# Asset request: kalnal_walk
Status: requested            # requested / received / done
Kind: character                # character / texture / ui / illustration
Used in: M5 (Kalnal walks from the well to the river)
Files to save in assets/incoming/:
  - kalnal_walk_front_side.png        # sprite sheet, 4 frames
Import:
  - kalnal_walk_front_side.png: frames=4

Why: after his scene at the well he walks to the river, and at the river he comes walking to the crossing. Both ways go right and toward the viewer, so one sheet is enough.

Notes for Claude Code:
- Until it arrives, his standing pictures move with a small hop (`walk_hop_hz` and `walk_hop_tiles` in `config/npc.tres`).
- The game picks the sheet up by itself once it is imported.

## Prompt 1 — kalnal_walk_front_side.png
Attach `kalnal_front_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference image, identical design, outfit, colors and proportions.
Sprite sheet: a 4-frame walk cycle, three-quarter front view, facing right and toward the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, with clear empty space between the figures. In every frame the character is exactly the same size, centered in its cell, with feet on the same baseline at the bottom of the cell. Frame 1: right foot forward, left foot behind. Frame 2: passing pose, legs together under the body, body slightly higher. Frame 3: left foot forward, right foot behind. Frame 4: passing pose again. The free arm swings opposite to the legs; the other hand keeps holding the wooden bucket at his side. Only the legs and arms change between frames; head and clothes stay the same. Wide image, 4:1 ratio.
```
