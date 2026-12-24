# Asset request: yalan
Status: done                # requested / received / done
Kind: character              # character / texture / ui
Used in: M4 (villager: the storyteller)
Files to save in assets/incoming/:
  - yalan_front.png
  - yalan_side.png

Images generated and checked on 2026-12-21; the originals are already in `assets/incoming/`.

Notes for Claude Code:

Standing NPC: front and side only, no back view or walk sheet. Idle bob and left/right flip are done in code.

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
