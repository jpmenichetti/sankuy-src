# Asset request: nay
Status: done                # requested / received / done
Kind: character              # character / texture / ui
Used in: M4 (villager: the neighbor)
Files to save in assets/incoming/:
  - nay_front.png
  - nay_side.png

Images generated and checked on 2026-12-21; the originals are already in `assets/incoming/`.

Notes for Claude Code:

Standing NPC: front and side only, no back view or walk sheet. Idle bob and left/right flip are done in code.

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
