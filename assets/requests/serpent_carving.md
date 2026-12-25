# Asset request: serpent_carving
Status: requested            # requested / received / done
Kind: ui                # character / texture / ui / illustration
Used in: M4c round 2 (serpent reliefs on the ruin walls)
Files to save in assets/incoming/:
  - serpent_carving.png

Notes for Claude Code:
- Generate in the order below: some prompts use an earlier image as reference.
- The prompts start from the shared style block in `assets/requests/_style.md`; keep them in sync with it.
- Ask for a transparent background first; red, blue and grey edges can suffer when magenta is removed.
- Until the images arrive, the game uses placeholder shapes (never block on art). Reference: `docs/m4c-first-scenes.md` section 4.

## Prompt 1 — serpent_carving.png
No reference image.
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border.
Subject: an ancient stone wall relief, seen flat from the front: one long serpent coiled in smooth, wide curves on a rectangular slab with chipped corners, with simple square spiral patterns along its body. All of it is the same worn, medium warm-grey stone with slightly darker grooves and a few cracks. No sun, no gold, no color, no glow. Wide image, 2:1 ratio.
```
