# Asset request: nay
Status: received  # requested / received / done
Kind: character              # character / texture / ui
Used in: M4 (villager: the neighbor)
Files to save in assets/incoming/:
  - nay_front.png
  - nay_side.png
  - nay_front_side.png        # received
  - nay_back_side.png        # received

Images generated and checked on 2026-12-21; the originals are already in `assets/incoming/`.

Notes for Claude Code:

Standing NPC: no walk sheet. Idle bob and left/right flip are done in code.

Why the diagonal views: when Ñay talks to Ulun, the game turns Ñay toward him using the same eight directions as Ulun (front, front-side, side, back-side, back, mirrored for the left). Until `nay_front_side.png` and `nay_back_side.png` exist, the game shows the side picture instead, and it picks the new pictures up by itself once they are imported. Only the two diagonals are needed; a straight-back view is optional and not requested.

Suggested height in the game: 100% of Ulun.

## Prompt 1 — nay_front.png
Attach farmer_front.png as a reference image, then paste:
```
Use the attached image only as a reference for art style, proportions and outline thickness. Draw a different character.
<paste the shared style block from _style.md>
Subject: a farmer woman in her thirties, strong build, sleeves rolled up, dirt on her hands and apron, hair tied back in a cloth wrap, ochre and green work clothes, sturdy boots. Tired but determined expression.
Front view facing the viewer, standing in a relaxed neutral pose, arms at the sides. Square image.
```

## Prompt 2 — nay_side.png
Attach nay_front.png as a reference image, then paste:
```
<paste the shared style block from _style.md>
Same character as the reference image, identical design, outfit, colors and proportions.
Side view in full profile, facing right, relaxed neutral pose, tired but determined expression. Square image.
```

## Prompt 3 — nay_front_side.png
Attach nay_front.png and nay_side.png as reference images, then paste:
```
<paste the shared style block from _style.md>
Same character as the reference images, identical design, outfit, colors and proportions.
Three-quarter front view, halfway between the front and side views: Ñay faces right and toward the viewer, the body turned about 45 degrees, tired but determined expression. Her hair wrap and the apron show from the new angle; keep the rolled sleeves and the dirt on her hands. Square image.
```

## Prompt 4 — nay_back_side.png
Attach nay_front.png and nay_side.png as reference images, then paste:
```
<paste the shared style block from _style.md>
Same character as the reference images, identical design, outfit, colors and proportions.
Three-quarter back view, halfway between the side and back views: Ñay faces right and away from the viewer, so we see her back, one shoulder and one side of the face from behind, the body turned about 45 degrees. Her hair wrap and the apron show from the new angle; keep the rolled sleeves and the dirt on her hands. Square image.
```
