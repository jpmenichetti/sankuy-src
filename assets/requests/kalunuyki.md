# Asset request: kalunuyki
Status: received            # requested / received / done
Kind: character              # character / texture / ui
Used in: M4 (the spirit in the sword)
Files to save in assets/incoming/:
  - kalunuyki_front.png
  - kalunuyki_side.png

Images generated and checked on 2026-12-21; the originals are already in `assets/incoming/`.

Notes for Claude Code:

Drawn solid on purpose: the game adds the translucency, glow, mist and floating, because soft edges are damaged by background removal.

**For Act 3 only.** These two pictures show his bronze armor, and a torn piece of it is a clue in Siltikalun, so the game must not show them before Act 3 (and the armor has to be redrawn broken by then). Until then he wears plain robes: `kalunuyki_spirit.md`.

Front and side only. Suggested height in the game: 115% of Ulun.

## Prompt 1 — kalunuyki_front.png
Attach farmer_front.png as a reference image, then paste:
```
Use the attached image only as a reference for art style, proportions and outline thickness. Draw a clearly different character, with a different face, hair and footwear.
<paste the shared style block from _style.md>
Subject: the spirit of an ancient priest, slimmer and taller than the reference character, with a gaunt face. Pale blue all over: skin, hair and clothes in shades of pale blue and blue-grey. Long thin beard, old ceremonial priest robes with wide sleeves, a few worn bronze armor pieces on the shoulders and chest. His eyes are smooth, blank grey stones with no pupils. He has no legs or feet: the robe narrows below the waist into a few solid curling wisps that touch the bottom edge. Solemn, sorrowful expression. Draw him fully solid and opaque, with no glow, no mist and no transparency.
Front view facing the viewer, upright floating pose, hands folded together in front inside the sleeves. Square image.
```

## Prompt 2 — kalunuyki_side.png
Attach kalunuyki_front.png as a reference image, then paste:
```
<paste the shared style block from _style.md>
Same character as the reference image, identical design, outfit, colors and proportions, including the head size, the bronze headband, the shoulder armor and the square spiral patterns.
Side view in full profile, facing right, upright floating pose, hands folded together in front, solemn, sorrowful expression. The visible eye is a smooth, blank grey stone with no pupil. He has no legs or feet: the robe narrows into the same solid curling wisps, trailing slightly to the left and touching the bottom edge. Fully solid and opaque, with no glow, no mist and no transparency. Square image.
```
