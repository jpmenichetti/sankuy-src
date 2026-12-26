# Asset request: ground_details
Status: requested            # requested / received / done
Kind: ui                # character / texture / ui / illustration
Used in: M4d (small things lying flat on the grass)
Files to save in assets/incoming/:
  - ground_pebbles_a.png
  - ground_pebbles_b.png
  - ground_clover.png
  - ground_leaves.png

Notes for Claude Code:
- Each detail is its own image, because the import step cuts out one object per file.
- They are shown small, so simple shapes work best. No reference images are needed.
- Ask for a transparent background first.
- The prompts start from `assets/requests/_style_ground.md`; keep them in sync with it.
- Until the images arrive, the game uses placeholder shapes (never block on art).

## Prompt 1 — ground_pebbles_a.png
```
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone shading, very little texture. Thin soft outline in a slightly darker tone of the same color, no black outline. Earthy, slightly muted natural colors. No cast shadow. One small group, centered, nothing cropped, with empty space around it. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border. Square image.
Subject: five small smooth pebbles of different sizes, loosely scattered with gaps between them, warm light brown and beige. Seen flat from directly above. No grass, no soil.
```

## Prompt 2 — ground_pebbles_b.png
```
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone shading, very little texture. Thin soft outline in a slightly darker tone of the same color, no black outline. Earthy, slightly muted natural colors. No cast shadow. One small group, centered, nothing cropped, with empty space around it. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border. Square image.
Subject: one medium flat stone with two tiny pebbles close to one side, warm light brown and beige. Seen flat from directly above. No grass, no soil.
```

## Prompt 3 — ground_clover.png
```
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone shading, very little texture. Thin soft outline in a slightly darker tone of the same color, no black outline. Earthy, slightly muted natural colors. No cast shadow. One small group, centered, nothing cropped, with empty space around it. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border. Square image.
Subject: a small, loose, irregular patch of about eight clover leaves, each with three rounded leaflets, medium green. Seen flat from directly above. No flowers, no soil.
```

## Prompt 4 — ground_leaves.png
```
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone shading, very little texture. Thin soft outline in a slightly darker tone of the same color, no black outline. Earthy, slightly muted natural colors. No cast shadow. One small group, centered, nothing cropped, with empty space around it. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border. Square image.
Subject: six small fallen leaves pointing in different directions, loosely scattered with gaps between them, muted brown and olive green. Seen flat from directly above. No red, no gold, no soil.
```
