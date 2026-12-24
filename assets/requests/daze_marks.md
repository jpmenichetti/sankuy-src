# Asset request: daze_marks
Status: requested            # requested / received / done
Kind: ui                     # character / texture / ui
Used in: M3 (stars and little clouds circling over a dazed deer's head)
Files to save in assets/incoming/:
  - daze_star.png
  - daze_cloud.png

Why: when a deer crashes and is dazed, three stars and three little clouds circle over its head. Until these images arrive, the game draws a plain yellow star and a soft white puff in their place. When an image arrives it is used automatically.

Notes for Claude Code:

Shown small, about a fifth of a tile (roughly 20 to 30 pixels on screen), so both need bold, simple shapes. The star is used as drawn; its color comes from the image, not from `daze_star_color`.

## Prompt 1 — daze_star.png
```
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no letters, no numbers, no logo, no watermark, no border, no frame.
Object: a small chubby five-pointed star with rounded points, warm golden yellow with a tiny soft highlight, like the stars that circle a cartoon character's head after a bump. Seen straight on, upright.
```

## Prompt 2 — daze_cloud.png
Attach daze_star.png as a reference image, then paste:
```
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no letters, no numbers, no logo, no watermark, no border, no frame.
Object: a tiny puffy cloud made of three round bumps, white with a soft pale blue-grey shade underneath, in the same style and outline thickness as the reference star, like the little dizzy puffs over a cartoon character's head.
```

## Tips
- Generate the star first and attach it as the reference for the cloud, so both share the same outline thickness.
- A white cloud on magenta can lose its edges in the import step. Ask for a transparent background first.
