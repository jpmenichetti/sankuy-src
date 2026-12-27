# Asset request: scale
Status: requested            # requested / received / done
Kind: ui              # character / texture / ui / illustration
Used in: M5, round 3 (the first scale in its stone basin)
Files to save in assets/incoming/:
  - scale_clouded.png
  - scale_bright.png

Why: the player holds the cone on the scale until the grey burns off, so the same scale is needed in two states.

Notes for Claude Code:

- The game fades from one picture to the other and adds the light and the water.
- Both must match exactly in shape and position.
- Until these arrive, a shape made in code stands in.

## Prompt 1 — scale_clouded.png
No reference image needed. Paste:
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Subject: one single huge serpent scale, shaped like a wide rounded shield with a soft point at the bottom, thick and slightly curved, with three simple curved ridges. It is poisoned: clouded, dull ash grey, with a few darker cracks like dry clay. No shine, no glow, no snake, no other scales. Seen from the front, standing upright. Square image.
```

## Prompt 2 — scale_bright.png
Attach `scale_clouded.png`, then paste:
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same scale as the reference image, with exactly the same shape, size, position, ridges and outline. Only the surface changes: it is healed, smooth polished jade green with a lighter green edge, two small clean white highlights and no cracks. No glow or rays outside the outline. Square image.
```

## Tips
- Ask for a transparent background first.
