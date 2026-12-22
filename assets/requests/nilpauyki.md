# Asset request: nilpauyki
Status: received            # requested / received / done
Kind: character              # character / texture / ui
Used in: M3 (sword), M4 (the scene where Ulun finds it)
Files to save in assets/incoming/:
  - nilpauyki_awake.png
  - nilpauyki_dormant.png

Images generated and checked on 2026-12-21; the originals are already in `assets/incoming/`.

Notes for Claude Code:

This is an item, not a character. It uses Kind character only because the import tool has no item kind yet; Claude Code can add one or keep this.

Drawn without glow on purpose: the game adds it. The two images line up almost exactly, so the game can swap dormant for awake when the eye opens.

The slit pupil is intended.

## Prompt 1 — nilpauyki_awake.png
Attach farmer_front.png as a reference image, then paste:
```
Use the attached image only as a reference for art style and outline thickness. Do not draw the character. Draw only a sword.
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Subject: an ancient sacred sword, perfectly vertical, blade pointing up, seen flat from the front. Straight, slightly broad blade in old bronze-gold metal, with a few faint worn abstract engravings down the middle. Where the blade meets the hilt sits a large round golden stone that looks like an open eye, with a bright amber iris; it is the brightest point of the sword. Short, chunky sun rays surround the stone and form the crossguard, so it reads as a sun with an eye at its center. Dark, simple grip wrapped in old leather, small round pommel. Warm gold and amber colors. No glow, halo or light rays outside the outline. Square image.
```

## Prompt 2 — nilpauyki_dormant.png
Attach nilpauyki_awake.png as a reference image, then paste:
```
Same sword as the reference image, with identical design, size, position, proportions, outline and style. Change only this: the round stone is dull, clouded grey-amber and looks like a closed eye, with a single curved eyelid line and no iris. The metal is duller and slightly dusty. No glow. Plain flat background in pure magenta (#FF00FF) or transparent. Square image.
```
