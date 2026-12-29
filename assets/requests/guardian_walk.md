# Asset request: guardian_walk
Status: requested            # requested / received / done
Kind: character              # character / texture / ui / illustration
Used in: M5c (the stone guardian takes steps instead of sliding)
Files to save in assets/incoming/:
  - guardian_walk_side.png
Import:
  - guardian_walk_side.png: frames=4, body=guardian_body_side

Why: the guardian slides its still picture. **Make only the side view for now.** It goes into the game and you approve it (the stone armor must stay the same from frame to frame) before the other four views are made.

Notes for Claude Code:

- After importing, run `tools/make_guardian_healed.gd` for the healed walk, then `tools/dev.sh check`.
- The `body=` line places each frame like the still body, so the sword arm and the shield stay on it. The four later sheets need their own line (`body=guardian_body_<view>`).

## Prompt 1 — guardian_walk_side.png (sprite sheet)
Attach `assets/characters/guardian_body_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same stone guardian as the reference image, with identical design: the helmet with its carved sun, every stone block and crack, colors, outline and proportions. It has no sword and no sword arm, and no shield, exactly as in the reference. A slow, heavy 4-frame walk cycle, seen from the same side as the reference, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers. Only the legs move, with a very slight dip of the body as each foot lands: the head, shoulders, torso and remaining arm keep the same shape and size in every frame. Every frame is the same size, centered in its cell, with the standing foot on the same baseline. Frame 1: one foot planted in front, the other behind. Frame 2: the rear foot lifted a little, passing the planted one. Frame 3: the other foot planted in front. Frame 4: the other rear foot lifted, passing.
```
