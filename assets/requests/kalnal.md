# Asset request: kalnal
Status: received            # requested / received / done
Kind: character              # character / texture / ui
Used in: M4 (villager: the well-keeper)
Files to save in assets/incoming/:
  - kalnal_front.png
  - kalnal_side.png

Images generated and checked on 2026-12-21; the originals are already in `assets/incoming/`.

Notes for Claude Code:

Standing NPC: front and side only, no back view or walk sheet. Idle bob and left/right flip are done in code.

Suggested height in the game: 105% of Ulun.

## Prompt 1 — kalnal_front.png
Attach farmer_front.png as a reference image, then paste:
```
Use the attached image only as a reference for art style, proportions and outline thickness. Draw a clearly different character, with a different face, hair and footwear.
<paste the shared style block from _style.md>
Subject: a broad, heavy-set older man, balding, with a thick grey beard and heavy brows, a sleeveless brown tunic over a rough dark grey shirt, a coil of rope on one shoulder, sandals with cloth wraps. He holds a wooden bucket in one hand. Gruff, suspicious expression.
Front view facing the viewer, solid standing pose, the free arm at his side. Square image.
```

## Prompt 2 — kalnal_side.png
Attach kalnal_front.png as a reference image, then paste:
```
<paste the shared style block from _style.md>
Same character as the reference image, identical design, outfit, colors and proportions.
Side view in full profile, facing right, solid standing pose, gruff, suspicious expression. His right side is nearest the viewer. He holds the wooden bucket in his right hand, the near hand, hanging at his side. The coil of rope is on his left shoulder, the far side, so only a small part of it shows. Square image.
```
