# Asset request: path
Status: requested           # requested / received / done
Kind: texture                # character / texture / ui
Used in: M4 (the sandy path to each map's exit on the farm and the village; later any trail)
Files to save in assets/incoming/:
  - path.png

Notes for Claude Code:

Used for the `>` tiles. Today a flat sandy color stands in. The stand-in color is `path_color` in `config/level.tres`; once the texture is in, load it in `level_builder.gd` the way grass, stone and soil are, and keep the color as a tint. Show it tiled 2×2 to check the seams before using it. Nothing blocks on this art.

## Prompt 1 — path.png (copy everything in the box)
```
Seamless tileable game texture, square image, seen flat from directly above. Simple stylized painted look that matches cute chunky cel-shaded game art: clean flat colors with subtle tonal variation, gentle hand-painted variation, very little fine detail, readable when small. Small details are scattered irregularly at random, with no rows, no grid and no repeating pattern inside the image. Medium brightness, earthy, slightly muted natural colors, not too dark and not too saturated. The pattern repeats with no visible seams on any edge. No lighting, no shadows, no perspective, no vignette, no outlines, no objects standing out from the surface. No text, no logo, no watermark, no border.
Surface: packed sandy path, pale warm sand beige (like #D9BE8A), with a few tiny pebbles and faint worn grooves placed at random, slightly lighter than the grass around it so it reads as a trail.
```

## Tips
- Save the image as path.png in assets/incoming/.
- If the tool adds a light spot or a dark corner, run it again; the texture must be evenly lit.
- Name the exact color in the prompt if the first result is too bright or too orange.
