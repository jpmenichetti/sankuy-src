# Asset request: guardian_broken
Status: done                # requested / received / done
Kind: character              # character / texture / ui
Used in: M4 (scenery: the hall of statues in the buried ruins)
Files to save in assets/incoming/:
  - guardian_broken.png

Images generated and checked on 2026-12-21; the originals are already in `assets/incoming/`.

Notes for Claude Code:

This is scenery, not a character. It uses Kind character only because the import tool has no scenery kind yet; Claude Code can add one or keep this.

The fallen blade points right. In the intro dialog every blade points at the altar, and a flat card can only be mirrored, not turned. So the hall should run sideways on screen, with the altar at the right end.

## Prompt 1 — guardian_broken.png
Attach guardian_front.png as a reference image, then paste:
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One group of objects, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Subject: the same stone guardian as the reference image, now a shattered, lifeless statue. Only the legs and lower body still stand. The helmet, one arm and pieces of the chest lie on the ground in front, close to the legs. The stone blade lies among them, unbroken. Plain weathered grey stone, dark empty cracks with no light in them. Square image.
```
