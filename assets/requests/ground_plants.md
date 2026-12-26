# Asset request: ground_plants
Status: requested            # requested / received / done
Kind: ui                # character / texture / ui / illustration
Used in: M4d (tufts and small flowers that stand on the grass and sway)
Files to save in assets/incoming/:
  - ground_tuft_green.png
  - ground_tuft_dry.png
  - ground_flower_white.png
  - ground_flower_violet.png

Notes for Claude Code:
- Each detail is its own image, because the import step cuts out one object per file.
- They are shown small, so simple shapes work best. No reference images are needed.
- Ask for a transparent background first. The violet flower needs it: violet edges can be damaged when magenta is removed.
- The prompts start from `assets/requests/_style_ground.md`; keep them in sync with it.
- The import step leaves padding under the plant. The game must sink each cutout by that padding so it does not float.
- Until the images arrive, the game uses placeholder shapes (never block on art).

## Prompt 1 — ground_tuft_green.png
```
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone shading, very little texture. Thin soft outline in a slightly darker tone of the same color, no black outline. Earthy, slightly muted natural colors. No cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border. Square image.
Subject: one short tuft of meadow grass with seven or eight wide, soft blades fanning outward, sage green. Seen from the front, growing straight up, with its base at the bottom edge of the image. No soil, no pot.
```

## Prompt 2 — ground_tuft_dry.png
```
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone shading, very little texture. Thin soft outline in a slightly darker tone of the same color, no black outline. Earthy, slightly muted natural colors. No cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border. Square image.
Subject: one short, sparse tuft of dry grass with five or six thin blades, some bent over, pale straw brown. Seen from the front, growing straight up, with its base at the bottom edge of the image. No grey, no bright yellow, no soil, no pot.
```

## Prompt 3 — ground_flower_white.png
```
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone shading, very little texture. Thin soft outline in a slightly darker tone of the same color, no black outline. Earthy, slightly muted natural colors. No cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border. Square image.
Subject: one tiny wild plant with three small flowers on short stems of different heights, each flower with five rounded creamy white petals and a pale green center, and a few small green leaves at the base. Seen from the front, growing straight up, with its base at the bottom edge of the image. No soil, no pot.
```

## Prompt 4 — ground_flower_violet.png
Ask for a transparent background only.
```
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone shading, very little texture. Thin soft outline in a slightly darker tone of the same color, no black outline. Earthy, slightly muted natural colors. No cast shadow. One object, centered, nothing cropped. Transparent background. No text, no logo, no watermark, no border. Square image.
Subject: one tiny wild plant with two small bell-shaped flowers on short curved stems, soft blue-violet, and a few small green leaves at the base. Seen from the front, growing straight up, with its base at the bottom edge of the image. No red, no pink, no soil, no pot.
```
