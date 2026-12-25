# Asset request: thatch
Status: requested            # requested / received / done
Kind: texture                # character / texture / ui / illustration
Used in: M4c round 3 (house roofs)
Files to save in assets/incoming/:
  - thatch.png

Notes for Claude Code:
- Generate in the order below: some prompts use an earlier image as reference.
- The prompts start from the shared style block in `assets/requests/_style_texture.md`; keep them in sync with it.
- Ask for a transparent background first; red, blue and grey edges can suffer when magenta is removed.
- Look at each texture tiled 2 x 2 before using it.
- Until the images arrive, the game uses placeholder shapes (never block on art). Reference: `docs/m4c-first-scenes.md` section 4.

## Prompt 1 — thatch.png
No reference image.
```
Seamless tileable game texture, square image, seen flat from directly above. Simple stylized painted look that matches cute chunky cel-shaded game art: clean flat colors with subtle tonal variation, gentle hand-painted variation, very little fine detail, readable when small. Small details are scattered irregularly at random, with no grid and no repeating pattern inside the image. Medium brightness, earthy, slightly muted natural colors, not too dark and not too saturated. The pattern repeats with no visible seams on any edge. No lighting, no shadows, no perspective, no vignette, no outlines, no objects standing out from the surface. No text, no logo, no watermark, no border.
Surface: thatched straw roof, muted golden brown (like #B0905A), made of short, chunky, overlapping straw strokes that all run from top to bottom, slightly uneven, with a few darker strands.
```
