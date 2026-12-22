# Shared style block: UI icons

Paste this at the start of every UI icon prompt. Approved by Juan Pablo on 2026-12-21 after testing with `icon_ulun.md`.

```
Simple game UI icon, one object centered in a square image with empty space around it. Cute stylized look that matches chunky cel-shaded game art: bold simple rounded shape with a silhouette you can recognize at 32 pixels, clean flat colors with soft two-tone shading, thick clean dark outline, soft light from the top left. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no letters, no numbers, no logo, no watermark, no border, no frame.
```

Describe the object in plain terms (for example: "a small green sprout with two leaves"). Never name existing games in prompts.

Why these choices:
- Recognizable at 32 pixels: name icons appear inline in dialog text, at about text size.
- Light from the top left: matches the character art.
- Transparent background preferred. For pink or purple objects (for example Ñay's flower) a transparent background is required, because the import step removes magenta and would eat into the object's edges.
