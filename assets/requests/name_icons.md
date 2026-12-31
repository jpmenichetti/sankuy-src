# Asset request: name_icons
Status: requested           # requested / received / done
Kind: ui                    # character / texture / ui / illustration
Used in: M6c (the icons before each name, in the dialog, the library and the map)
Files to save in assets/incoming/:
  - icon_kalunuyki.png
  - icon_nilpauyki.png
  - icon_sanki.png
  - icon_yalan.png
  - icon_nay.png
  - icon_kalnal.png

Why: these names still show an emoji. `icon_ulun.png` is in the game, and the icons of 🏡 Sankan, ☀️ Nilpaumpa and 🏛️ Siltikalun are in `map_icons.md`.

Notes for Claude Code:

- The game uses each file as soon as it exists. Check them inside a line of dialog, at text size.
- 💠 scale needs no new image: use a copy of `scale_bright.png` as `icon_scale.png`.
- The names of the later chapters keep their emoji for now.

Make one image at a time. Attach `assets/ui/icon_ulun.png` to each prompt as a style reference. For the sword, attach `assets/characters/nilpauyki_awake.png` too.

## Prompt 1 — icon_kalunuyki.png
```
Use the attached images only as a reference for art style, design and outline thickness.
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no letters, no numbers, no logo, no watermark, no border, no frame.
Subject: an almond-shaped open eye in pale blue and blue-grey, seen from the front, with a round pale blue iris, a narrow vertical dark pupil and a simple upper eyelid. Only the eye: no face, no eyebrow, no lashes, no gold.
```

## Prompt 2 — icon_nilpauyki.png
```
Use the attached images only as a reference for art style, design and outline thickness.
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no letters, no numbers, no logo, no watermark, no border, no frame.
Subject: an ancient bronze-gold sword, blade pointing to the upper right, short and chunky, with a round golden stone like an open eye where the blade meets the hilt, short sun rays around it and a dark leather grip.
```

## Prompt 3 — icon_sanki.png
```
Use the attached images only as a reference for art style, design and outline thickness.
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no letters, no numbers, no logo, no watermark, no border, no frame.
Subject: a small jade green serpent coiled in a neat round spiral, its head resting on top with its eyes closed, calm and asleep. No tongue, no fangs.
```

## Prompt 4 — icon_yalan.png
```
Use the attached images only as a reference for art style, design and outline thickness.
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no letters, no numbers, no logo, no watermark, no border, no frame.
Subject: a small, puffy, soft blue-grey rain cloud with three big rounded raindrops below it.
```

## Prompt 5 — icon_nay.png
```
Use the attached images only as a reference for art style, design and outline thickness.
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Fully transparent background, with no color behind the flower. No text, no letters, no numbers, no logo, no watermark, no border, no frame.
Subject: a simple flower with five wide rounded soft pink petals and a yellow center, with one small green leaf.
```

## Prompt 6 — icon_kalnal.png
```
Use the attached images only as a reference for art style, design and outline thickness.
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no letters, no numbers, no logo, no watermark, no border, no frame.
Subject: a wooden bucket with two dark metal bands and a rope handle, full of clear blue water.
```

## Tips
- Shrink each icon to 32 pixels before accepting it. If you can't tell what it is, ask for fewer details.
- **Ñay's flower needs a truly transparent background.** The import removes magenta and would eat into the pink petals.
- The eye must not look like the sword's golden stone: one is pale blue, the other gold.
