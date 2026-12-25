# Asset request: crop_squash
Status: requested            # requested / received / done
Kind: ui                # character / texture / ui / illustration
Used in: M4c round 3 (squash plants on the farm)
Files to save in assets/incoming/:
  - crop_squash_green.png
  - crop_squash_grey.png

Notes for Claude Code:
- Generate in the order below: some prompts use an earlier image as reference.
- The prompts start from the shared style block in `assets/requests/_style.md`; keep them in sync with it.
- Ask for a transparent background first; red, blue and grey edges can suffer when magenta is removed.
- Until the images arrive, the game uses placeholder shapes (never block on art). Reference: `docs/m4c-first-scenes.md` section 4.

## Prompt 1 — crop_squash_green.png
No reference image.
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border.
Subject: one low, wide squash plant, with a few very large rounded leaves in deep medium green, a curly tendril, and one plump, pale yellow-green squash at its base.
Seen from the front and slightly from above, growing straight up, with the base of the stem at the bottom edge of the image. No soil, no pot. Square image.
```

## Prompt 2 — crop_squash_grey.png
Attach `crop_squash_green.png`, then paste:
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border.
The same squash plant as the reference image, at the same size and position, but withered: the large leaves hang limp, curled and torn, and the squash is sunken and wrinkled. All of it is pale ash grey (like #C9C6BE) with slightly darker grey shading. No green, no brown.
Seen from the front and slightly from above, growing straight up, with the base of the stem at the bottom edge of the image. No soil, no pot. Square image.
```
