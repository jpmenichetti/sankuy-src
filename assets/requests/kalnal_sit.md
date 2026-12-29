# Asset request: kalnal_sit
Status: requested            # requested / received / done
Kind: character              # character / texture / ui / illustration
Used in: M5c (Kalnal sitting on the river bank after the guardian)
Files to save in assets/incoming/:
  - kalnal_sit.png

Why: without a sitting picture he stands on the bank. With it, he sits on the edge with his legs hanging over the water.

Notes for Claude Code:

- The game finds `assets/characters/kalnal_sit.png` by itself. Its height and how much of it hangs below the bank are `sit_height_tiles` and `sit_legs_tiles` in `config/home.tres`: tune them with a screenshot once the picture arrives.

## Prompt 1 — kalnal_sit.png
Attach `kalnal_front.png` as a reference image, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference image, identical design, outfit, colors and proportions. Only the pose changes.
Pose: sitting on the edge of a ledge, seen from the front, his legs hanging down and dangling below him, feet relaxed, both hands resting on his thighs. Calm, watchful face. Do not draw the ledge, the ground, water or a bucket: only him. Square image.
```
