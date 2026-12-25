# Asset request: sun_carving
Status: requested            # requested / received / done
Kind: ui                # character / texture / ui / illustration
Used in: M4c round 1 (the sun medallion on the secret wall)
Files to save in assets/incoming/:
  - sun_carving_closed.png
  - sun_carving_open.png

Notes for Claude Code:
- Generate in the order below: some prompts use an earlier image as reference.
- The prompts start from the shared style block in `assets/requests/_style.md`; keep them in sync with it.
- Ask for a transparent background first; red, blue and grey edges can suffer when magenta is removed.
- The images are grey; the game adds the gold. Nothing in them may be gold or glowing.
- Until the images arrive, the game uses placeholder shapes (never block on art). Reference: `docs/m4c-first-scenes.md` section 4.

## Prompt 1 — sun_carving_closed.png
Attach `nilpauyki_dormant.png`, then paste:
```
Use the attached image only as a reference for the sun design: the round eye and the wavy rays around it. Do not draw the sword, blade, crossguard or grip.
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outline, soft light from the top left, no cast shadow.
Subject: an ancient round stone medallion, seen flat from the front, perfectly circular. Carved into it is a sun: a large round eye in the center, closed, with a single curved eyelid line, surrounded by eight short, chunky, wavy rays, evenly spaced. All of it is the same worn, light warm-grey stone, with slightly darker grooves, a few small cracks and chipped edges. No gold, no color, no glow. The sun fills most of the medallion. Centered, nothing cropped, square image. Transparent background. No text, no logo, no watermark, no border.
```

## Prompt 2 — sun_carving_open.png
Attach `sun_carving_closed.png`, then paste:
```
Same stone medallion as the reference image, with identical design, size, position, rays, cracks, outline and style. Change only the eye: it is now open, with a round iris and a vertical slit pupil, carved in the same warm-grey stone. No gold, no color, no glow. Transparent background. Square image.
```
