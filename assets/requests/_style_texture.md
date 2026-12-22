# Shared style block: textures

Paste this at the start of every texture prompt. Approved by Juan Pablo on 2026-12-21 after two tests with `soil.md` (the second fixed a visible pebble grid and a faint seam).

```
Seamless tileable game texture, square image, seen flat from directly above. Simple stylized painted look that matches cute chunky cel-shaded game art: clean flat colors with subtle tonal variation, gentle hand-painted variation, very little fine detail, readable when small. Small details are scattered irregularly at random, with no rows, no grid and no repeating pattern inside the image. Medium brightness, earthy, slightly muted natural colors, not too dark and not too saturated. The pattern repeats with no visible seams on any edge. No lighting, no shadows, no perspective, no vignette, no outlines, no objects standing out from the surface. No text, no logo, no watermark, no border.
```

Describe the surface in plain terms and name its exact color (for example: "dry farm soil, greyish clay brown, with small pebbles"). General words like "muted" don't steer the image tool; a named color does. Final color can also be tuned in the game with a tint or color grading. Never name existing games in prompts.

Why these choices:
- No lighting or shading in the texture: the game adds its own light, fog and color grading.
- Medium brightness: outside the vision cone the world is dimmed and desaturated, so textures must stay readable when darkened.
- No outlines: outlines on floor tiles would draw a grid across the ground.
- Irregular details: a regular grid of details makes the repetition obvious across a big field.
- Image tools often miss "seamless". Check each new texture tiled 2×2 before using it.
