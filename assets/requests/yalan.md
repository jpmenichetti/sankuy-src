# Asset request: yalan
Status: received  # requested / received / done
Kind: character              # character / texture / ui
Used in: M4 (villager: the storyteller)
Files to save in assets/incoming/:
  - yalan_front.png
  - yalan_side.png
  - yalan_front_side.png        # received
  - yalan_back_side.png        # received

Images generated and checked on 2026-12-21; the originals are already in `assets/incoming/`.

Notes for Claude Code:

Standing NPC: no walk sheet. Idle bob and left/right flip are done in code.

Why the diagonal views: when Yalan talks to Ulun, the game turns Yalan toward him using the same eight directions as Ulun (front, front-side, side, back-side, back, mirrored for the left). Until `yalan_front_side.png` and `yalan_back_side.png` exist, the game shows the side picture instead, and it picks the new pictures up by itself once they are imported. Only the two diagonals are needed; a straight-back view is optional and not requested.

Suggested height in the game: 85% of Ulun. The import tool scales every character to the same height, so the game has to make her smaller.

In the side view her braid is hidden behind the far shoulder. That is correct.

## Prompt 1 — yalan_front.png
Attach farmer_front.png as a reference image, then paste:
```
Use the attached image only as a reference for art style, proportions and outline thickness. Draw a clearly different character, with a different face, hair and footwear.
<paste the shared style block from _style.md>
Subject: an elderly woman, small and slightly hunched, one long grey braid over her shoulder, deep-set kind eyes with soft wrinkles, layered shawls in faded blues and greys over a long dress, simple cloth shoes. She holds a carved wooden walking staff hung with a few small charms, no taller than her head. Warm, slightly mischievous smile.
Front view facing the viewer, relaxed standing pose, one hand on the staff, the other arm at her side. Square image.
```

## Prompt 2 — yalan_side.png
Attach yalan_front.png as a reference image, then paste:
```
<paste the shared style block from _style.md>
Same character as the reference image, identical design, outfit, colors and proportions.
Side view in full profile, facing right, relaxed standing pose, warm, slightly mischievous smile. Her right side is nearest the viewer. She holds the staff upright in her right hand, the near hand, slightly in front of her, with the charms hanging from it. The braid falls over her left shoulder, the far side, so it is mostly hidden. Square image.
```

## Prompt 3 — yalan_front_side.png
Attach yalan_front.png and yalan_side.png as reference images, then paste:
```
<paste the shared style block from _style.md>
Same character as the reference images, identical design, outfit, colors and proportions.
Three-quarter front view, halfway between the front and side views: Yalan faces right and toward the viewer, the body turned about 45 degrees, warm, slightly mischievous smile. She holds the staff in her near hand with the charms hanging from it; the braid falls over the far shoulder, so it is mostly hidden. Square image.
```

## Prompt 4 — yalan_back_side.png
Attach yalan_front.png and yalan_side.png as reference images, then paste:
```
<paste the shared style block from _style.md>
Same character as the reference images, identical design, outfit, colors and proportions.
Three-quarter back view, halfway between the side and back views: Yalan faces right and away from the viewer, so we see her back, one shoulder and one side of the face from behind, the body turned about 45 degrees. She holds the staff in her near hand with the charms hanging from it; the braid falls over the far shoulder, so it is mostly hidden. Square image.
```
