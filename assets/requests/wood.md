# Asset request: wood
Status: requested           # requested / received / done
Kind: texture                # character / texture / ui
Used in: M4 (fences around the farm; the well's frame and roof)
Files to save in assets/incoming/:
  - wood.png

Notes for Claude Code:

Used on fence rails and the well's wood. Today a flat brown stands in. The stand-in color is `fence_color` in `config/level.tres`; once the texture is in, load it in `level_builder.gd` the way grass, stone and soil are, and keep the color as a tint. Show it tiled 2×2 to check the seams before using it. Nothing blocks on this art.

## Prompt 1 — wood.png (copy everything in the box)
```
Seamless tileable game texture, square image, seen flat from directly above. Simple stylized painted look that matches cute chunky cel-shaded game art: clean flat colors with subtle tonal variation, gentle hand-painted variation, very little fine detail, readable when small. Small details are scattered irregularly at random, with no rows, no grid and no repeating pattern inside the image. Medium brightness, earthy, slightly muted natural colors, not too dark and not too saturated. The pattern repeats with no visible seams on any edge. No lighting, no shadows, no perspective, no vignette, no outlines, no objects standing out from the surface. No text, no logo, no watermark, no border.
Surface: weathered wooden planks, filling the whole image, medium warm brown (like #8A5E3A), with soft grain lines, a few small knots and faint gaps between planks, boards running in one direction. Seamless in both directions.
```

## Tips
- Save the image as wood.png in assets/incoming/.
- If the tool adds a light spot or a dark corner, run it again; the texture must be evenly lit.
- Name the exact color in the prompt if the first result is too bright or too orange.
