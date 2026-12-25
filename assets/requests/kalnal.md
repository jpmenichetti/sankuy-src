# Asset request: kalnal
Status: requested # requested / received / done
Kind: character              # character / texture / ui
Used in: M4 (villager: the well-keeper)
Files to save in assets/incoming/:
  - kalnal_front.png
  - kalnal_side.png
  - kalnal_front_side.png        # received
  - kalnal_back_side.png        # still to generate

Images generated and checked on 2026-12-21; the originals are already in `assets/incoming/`.

Notes for Claude Code:

Standing NPC: no walk sheet. Idle bob and left/right flip are done in code.

Why the diagonal views: when Kalnal talks to Ulun, the game turns Kalnal toward him using the same eight directions as Ulun (front, front-side, side, back-side, back, mirrored for the left). Until `kalnal_front_side.png` and `kalnal_back_side.png` exist, the game shows the side picture instead, and it picks the new pictures up by itself once they are imported. Only the two diagonals are needed; a straight-back view is optional and not requested.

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

## Prompt 3 — kalnal_front_side.png
Attach kalnal_front.png and kalnal_side.png as reference images, then paste:
```
<paste the shared style block from _style.md>
Same character as the reference images, identical design, outfit, colors and proportions.
Three-quarter front view, halfway between the front and side views: Kalnal faces right and toward the viewer, the body turned about 45 degrees, gruff, suspicious expression. He holds the wooden bucket in his near hand; the coil of rope is on the far shoulder, so only a small part of it shows. Square image.
```

## Prompt 4 — kalnal_back_side.png
Attach kalnal_front.png and kalnal_side.png as reference images, then paste:
```
<paste the shared style block from _style.md>
Same character as the reference images, identical design, outfit, colors and proportions.
Three-quarter back view, halfway between the side and back views: Kalnal faces right and away from the viewer, so we see his back, one shoulder and one side of the face from behind, the body turned about 45 degrees. He holds the wooden bucket in his near hand; the coil of rope is on the far shoulder, so only a small part of it shows. Square image.
```
