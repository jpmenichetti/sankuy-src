# Asset request: roots
Status: requested            # requested / received / done
Kind: ui                # character / texture / ui / illustration
Used in: M4c round 2 (roots in the ruins and the field hole)
Files to save in assets/incoming/:
  - roots.png

Notes for Claude Code:
- Generate in the order below: some prompts use an earlier image as reference.
- The prompts start from the shared style block in `assets/requests/_style.md`; keep them in sync with it.
- Ask for a transparent background first; red, blue and grey edges can suffer when magenta is removed.
- Until the images arrive, the game uses placeholder shapes (never block on art). Reference: `docs/m4c-first-scenes.md` section 4.

## Prompt 1 — roots.png
No reference image.
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Transparent background, or if transparency is not possible, a plain flat background in pure magenta (#FF00FF). No text, no logo, no watermark, no border.
Subject: a cluster of thick, twisted, bare tree roots, attached along the top edge and hanging down to uneven lengths, dull earthy brown, splitting into a few thinner tips with small clumps of dirt. No leaves. Seen flat from the front. Square image.
```
