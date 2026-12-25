# Asset request: crop_grey
Status: requested           # requested / received / done
Kind: texture                # character / texture / ui
Used in: M4 (withered crop rows (the grey, sick fields) on the farm)
Files to save in assets/incoming/:
  - crop_grey.png

Notes for Claude Code:

Crop tiles marked `%` (the sick, grey fields). Today brown soil with small grey blocks stands in. Keep the same row layout and clump positions as crop_green so the two match. The stand-in color is `crop_grey_color` in `config/level.tres`. Once the texture is in, load it in `level_builder.gd` like soil, tiled so one row of plants matches one row of tiles, and drop the small 3D plant blocks if it reads well. Check it tiled 2×2 for seams. Nothing blocks on this art.

## Prompt 1 — crop_grey.png (copy everything in the box)
Attach crop_green.png as a reference image, then paste:
```
Seamless tileable game texture, square image, seen flat from directly above. Simple stylized painted look that matches cute chunky cel-shaded game art: clean flat colors with subtle tonal variation, gentle hand-painted variation, very little fine detail, readable when small. Small details are scattered irregularly at random, with no rows, no grid and no repeating pattern inside the image. Medium brightness, earthy, slightly muted natural colors, not too dark and not too saturated. The pattern repeats with no visible seams on any edge. No lighting, no shadows, no perspective, no vignette, no outlines, no objects standing out from the surface. No text, no logo, no watermark, no border.
Surface: the same crop rows as the healthy field, seen flat from above: dark brown tilled soil in soft straight furrows running one direction, but the plants are withered and ashen grey (like #9A968E), drooping dry leaf clumps evenly spaced along the furrows. The rows repeat seamlessly in both directions.
```

## Tips
- Save the image as crop_grey.png in assets/incoming/.
- If the tool adds a light spot or a dark corner, run it again; the texture must be evenly lit.
- Make crop_green first, then use it as the reference for crop_grey so the rows line up.
