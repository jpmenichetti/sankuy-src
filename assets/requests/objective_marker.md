# Asset request: objective_marker
Status: requested            # requested / received / done
Kind: ui                # character / texture / ui / illustration
Used in: M4c round 1 (the red marker that shows where to go)
Files to save in assets/incoming/:
  - objective_marker.png

Notes for Claude Code:
- Generate in the order below: some prompts use an earlier image as reference.
- The prompts start from the shared style block in `assets/requests/_style_ui.md`; keep them in sync with it.
- Ask for a transparent background first; red, blue and grey edges can suffer when magenta is removed.
- Until the images arrive, the game uses placeholder shapes (never block on art). Reference: `docs/m4c-first-scenes.md` section 4.

## Prompt 1 — objective_marker.png
No reference image.
```
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no letters, no numbers, no logo, no watermark, no border, no frame.
Object: a plump, rounded downward-pointing arrowhead, like a soft triangle with its tip at the bottom, bright scarlet red with a small soft highlight in the upper left. Seen straight on, perfectly symmetrical and upright. No shaft or tail.
```
