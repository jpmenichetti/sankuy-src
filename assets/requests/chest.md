# Asset request: chest
Status: requested            # requested / received / done
Kind: character              # character / texture / ui
Used in: M5 (the heart chests in the grey wood and the watching hall)
Files to save in assets/incoming/:
  - chest_closed.png
  - chest_open.png               # sprite sheet, 4 frames
Import:
  - chest_open.png: frames=4

Why: every chapter has two chests, and each one gives Ulun one more heart. The same chest is used in every chapter. Until these images arrive, the game uses a placeholder.

Notes for Claude Code:

This is an item, not a character. It uses Kind character because the import tool has no item kind and only cuts sheets for characters.

In the game, use the first frame of the sheet for the closed chest and the last one for the opened chest. chest_closed.png is mainly the reference for the sheet: it is imported at a different scale, so swapping it with the frames would make the chest change size.

Drawn without glow on purpose: the game adds the gold light, the rattle, the bounce and the dust. The heart that rises is `heart_full`, already in `assets/ui/`. The timings are in `docs/spec.md`, section 5, Hearts and chests.

The square spirals link the chest to the old priests, like the sword and the stone guardians.

## Prompt 1 — chest_closed.png
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Subject: a small, sturdy old treasure chest, closed, seen from the front. Weathered grey stone body with a rounded lid, worn bronze bands and corners, and a simple square spiral pattern carved on the front. A round bronze clasp shaped like a small sun in the center. No glow outside the outline. Square image.
```

## Prompt 2 — chest_open.png (sprite sheet)
Attach chest_closed.png as the reference image, then paste:
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same chest as the reference image, with identical design, colors and proportions. A 4-frame opening animation, seen from the front, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers. In every frame the body of the chest is exactly the same size, centered in its cell, on the same baseline at the bottom of the cell, with clear empty space between the chests.
Frame 1: closed, exactly like the reference image.
Frame 2: the lid lifted just a crack, with a thin line of flat warm gold in the gap.
Frame 3: the lid half open, tilted back, the inside filled with flat warm gold.
Frame 4: the lid fully open, tilted back, the inside dark and empty.
Only the lid and the inside change between frames. No glow, light rays or sparkles outside the outline. Wide image, 4:1 ratio.
```

## Tips
- Generate the closed chest first; once it's approved, attach it as the reference for the sheet.
- Check that the body of the chest keeps the same size in all four frames. If it doesn't, run the sheet again.
