# Asset request: map_icons
Status: requested           # requested / received / done
Kind: ui                    # character / texture / ui / illustration
Used in: M5d (the places on the map; three of them also show in the dialog)
Files to save in assets/incoming/:
  - icon_farm.png
  - icon_sankan.png
  - icon_nilpaumpa.png
  - icon_siltikalun.png

Why: the places on the map show plain emoji. These match `icon_ulun.png`, which is already in the game.

Notes for Claude Code:

- `icon_sankan`, `icon_nilpaumpa` and `icon_siltikalun` are the names' own icons, so the dialog uses them too. Check that they read well at text size.
- `icon_farm` belongs to no name in `dialog/terms.json`. It is only for the map.

Make one image at a time. Attach `assets/ui/icon_ulun.png` to each prompt as a style reference.

## Prompt 1 — icon_farm.png
```
Use the attached image only as a reference for art style and outline thickness.
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no letters, no numbers, no logo, no watermark, no border, no frame.
Subject: a small farmhouse with a big golden thatched roof, cream walls and one round-topped wooden door.
```

## Prompt 2 — icon_sankan.png
```
Use the attached image only as a reference for art style and outline thickness.
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no letters, no numbers, no logo, no watermark, no border, no frame.
Subject: a round grey stone well with two wooden posts and a small red-brown pointed roof, with one wooden bucket hanging in the middle.
```

## Prompt 3 — icon_nilpaumpa.png
```
Use the attached image only as a reference for art style and outline thickness.
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no letters, no numbers, no logo, no watermark, no border, no frame.
Subject: a round golden sun with eight short, chunky, wavy rays, carved from old stone, with a small chip on its edge. Its center is a plain smooth circle, with no face and no eye.
```

## Prompt 4 — icon_siltikalun.png
```
Use the attached image only as a reference for art style and outline thickness.
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no letters, no numbers, no logo, no watermark, no border, no frame.
Subject: a small ancient stone shrine: a thick rounded arch of pale grey stone with a dark doorway, two wide steps in front and bright green moss on the top.
```

## Tips
- Shrink each icon to 32 pixels before accepting it. If you can't tell what it is, ask for fewer details.
- The four should look like one set with `icon_ulun.png`: same outline, same light.
