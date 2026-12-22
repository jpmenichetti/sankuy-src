# Asset request: guardian
Status: received            # requested / received / done
Kind: character              # character / texture / ui
Used in: M5 (mini-boss, the stone guardian of the first shrine)
Files to save in assets/incoming/:
  - guardian_front.png

Images generated and checked on 2026-12-21; the originals are already in `assets/incoming/`.

Notes for Claude Code:

Only the front view exists so far. The back, side, walk and attack views are planned for M5; their draft prompts are in the project doc art-requests.md. Add them to the file list here when M5 is planned.

Suggested height in the game: 150% of Ulun.

## Prompt 1 — guardian_front.png
Attach farmer_front.png as a reference image, then paste:
```
Use the attached image only as a reference for art style and outline thickness. Draw a completely different character: a stone statue, not a person.
Cute stylized 2D game character art, chunky toy-like proportions, short sturdy limbs. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Subject: an ancient stone guardian statue that has come to life. Tall, broad and blocky, built from big weathered grey stone blocks, with heavy arms and thick legs. A ceremonial stone helmet with a simple sun carved on the forehead covers the whole face, with two dark eye slits. Cracks run across the chest and arms, filled with pale, sickly grey-white light. It holds a wide stone blade in its right hand, on the left side of the image, pointing down. No skin, no hair, no cloth. No glow outside the outline.
Front view facing the viewer, heavy standing pose. Square image.
```
