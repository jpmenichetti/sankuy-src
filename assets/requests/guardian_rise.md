# Asset request: guardian_rise
Status: requested            # requested / received / done
Kind: character              # character / texture / ui / illustration
Used in: M5b, round 2 (the stone guardian getting up, and kneeling again at the end)
Files to save in assets/incoming/:
  - guardian_rise.png

Why: the guardian jumps from kneeling to standing. This pose goes in between, both ways.

Notes for Claude Code:

- One picture serves both moments. Make the healed version from it with `tools/make_guardian_healed.gd`, as for the other views.
- The import step fills the canvas with the figure, so its height in the game goes in `config/guardian.tres`: between the kneeling and the standing one.
- Until it arrives, build the timing with the two existing pictures.

## Prompt 1 — guardian_rise.png
Attach `guardian_kneel.png` and `guardian_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions, short sturdy limbs. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stone guardian as the reference images: identical design, helmet with a carved sun, stone blocks, square spiral patterns, colors and outline. Only the pose changes: it is halfway between the kneeling pose and the standing pose of the references.
Front view. The guardian is getting up, slowly and heavily. Both hands press down on the grip of its stone blade, whose point stands on the ground in front of it. Both feet are on the ground, wide apart, with the knees strongly bent. The back is still a little hunched, and the head is starting to rise, so the dark eye slits can be seen.
Pale, sickly grey-white cracks across the chest and arms, as in the references. No skin, no hair, no cloth. No glow outside the outline. Square image.
```

## Tips
- It should clearly look halfway up: lower than standing, higher than kneeling.
- The blade must be the same size as in `guardian_kneel.png`.
