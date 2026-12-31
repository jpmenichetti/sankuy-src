# Asset request: map_clouds
Status: requested           # requested / received / done
Kind: texture               # character / texture / ui / illustration
Used in: M5d (the clouds over the undiscovered places on the map)
Files to save in assets/incoming/:
  - map_clouds.png

Why: hidden areas of the map are a flat grey. These clouds cover them and drift slowly.

Notes for Claude Code:

- The picture has no gaps and no transparency, so nothing under it can be seen. The game cuts the edges.
- It must repeat with no visible seams. Check it tiled 2×2 before using it.
- The prompt doesn't use the shared texture block, which asks for earthy ground with no shading.

## Prompt 1 — map_clouds.png
Attach `assets/incoming/valley_map.png` as a style reference, then paste:
```
Use the attached image only as a reference for the painting style. Do not draw any land.
Seamless tileable game texture, square image: a thick, unbroken sea of clouds seen from high above, hand-painted in the same storybook style. Chunky, puffy, rounded cloud shapes of different sizes, clean flat colors with soft two-tone cel shading, thin soft outlines a little darker than the clouds, light from the top left.
Colors: warm cream white on the lit tops, and pale warm grey with a hint of blue in the folds. Low contrast and calm, so dark text can be read on top.
The clouds cover the whole image completely: no gaps, no sky, no land, nothing visible between them. The shapes are scattered irregularly, with no rows, no grid and no single cloud that stands out. The pattern repeats with no visible seams on any edge. No text, no logo, no watermark, no border.
```

## Tips
- Reject versions with dark holes, blue sky or one cloud much bigger than the rest.
