# Asset request: nilpauyki_back
Status: requested            # requested / received / done
Kind: character              # character / texture / ui / illustration
Used in: M5b, round 2 (Ulun turns the sword to the wall) and round 3 (reference for his back views)
Files to save in assets/incoming/:
  - nilpauyki_back.png

Why: when Ulun turns the sword to the wall, its eye still shows. The back of the sword has no eye, so it is clear that it can't see.

Notes for Claude Code:

- Like the other sword pictures, it uses Kind `character` only because there is no item kind.
- It must line up with `nilpauyki_awake.png`, so the game can swap them when the sword is seen edge-on.

## Prompt 1 — nilpauyki_back.png
Attach `nilpauyki_awake.png`, then paste:
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
The back side of the same sword as the reference image. Identical outline, size, position, proportions, blade, sun rays, grip and pommel, perfectly vertical, blade pointing up.
Only the round center changes: there is no eye, no iris, no pupil and no amber stone. In its place there is a plain, smooth, slightly domed disc of the same old bronze-gold metal, closed and blank, with a thin worn rim. The blade has no engravings on this side, only a few faint scratches.
Slightly duller than the reference. No glow. Square image.
```

## Tips
- The center must not look like a closed eye. If it does, ask for "a blank metal disc, like the back of a coin".
