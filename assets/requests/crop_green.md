# Asset request: crop_green
Status: requested           # requested / received / done
Kind: texture                # character / texture / ui
Used in: M4 (healthy crop rows on the farm)
Files to save in assets/incoming/:
  - crop_green.png

Notes for Claude Code:

Crop tiles marked `=` (healthy fields). Today brown soil with small green blocks stands in. The stand-in color is `crop_green_color` in `config/level.tres`. Once the texture is in, load it in `level_builder.gd` like soil, tiled so one row of plants matches one row of tiles, and drop the small 3D plant blocks if it reads well. Check it tiled 2×2 for seams. Nothing blocks on this art.

## Prompt 1 — crop_green.png (copy everything in the box)
```
Seamless tileable game texture, square image, seen flat from directly above. Simple stylized painted look that matches cute chunky cel-shaded game art: clean flat colors with subtle tonal variation, gentle hand-painted variation, very little fine detail, readable when small. Small details are scattered irregularly at random, with no rows, no grid and no repeating pattern inside the image. Medium brightness, earthy, slightly muted natural colors, not too dark and not too saturated. The pattern repeats with no visible seams on any edge. No lighting, no shadows, no perspective, no vignette, no outlines, no objects standing out from the surface. No text, no logo, no watermark, no border.
Surface: freshly planted crop rows seen flat from above: dark brown tilled soil in soft straight furrows running one direction, with small clumps of bright leafy green plants (like #5FA84A) evenly spaced along the furrows, each clump a simple rounded leaf cluster. The rows repeat seamlessly in both directions.
```

## Tips
- Save the image as crop_green.png in assets/incoming/.
- If the tool adds a light spot or a dark corner, run it again; the texture must be evenly lit.
- Make crop_green first, then use it as the reference for crop_grey so the rows line up.
