# Asset request: heart
Status: received            # requested / received / done
Kind: ui                     # character / texture / ui
Used in: M3 (Ulun's hearts in the corner of the screen)
Files to save in assets/incoming/:
  - heart_full.png
  - heart_empty.png

Images generated and checked on 2026-12-24; the originals are in `assets/incoming/` and the processed copies in `assets/ui/`. The status becomes `done` when M3 wires them into the hearts row.

Why: Ulun's health shows as a row of hearts. Until these icons arrive, the game draws plain red and dark shapes in their place. When an image arrives it is used automatically.

Notes for Claude Code:

Shown at about 32 pixels on screen. The empty heart must line up exactly with the full one, so generate the full heart first and use it as the reference for the empty one.

## Prompt 1 — heart_full.png
```
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no letters, no numbers, no logo, no watermark, no border, no frame.
Object: a plump rounded heart, warm red with a small soft highlight in the upper left. Seen straight on, perfectly upright.
```

## Prompt 2 — heart_empty.png
Attach heart_full.png as a reference image, then paste:
```
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no letters, no numbers, no logo, no watermark, no border, no frame.
Object: exactly the same heart as the reference image, same size, same outline and same position, but empty: filled with a dark muted grey-brown instead of red, no highlight.
```

## Tips
- A red heart on magenta can lose its edges in the import step. Ask for a transparent background first.
