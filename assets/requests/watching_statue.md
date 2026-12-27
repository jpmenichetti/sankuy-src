# Asset request: watching_statue
Status: received            # requested / received / done
Kind: character              # character / texture / ui / illustration
Used in: M5, round 2 (the two rows of statues in the watching hall)
Files to save in assets/incoming/:
  - statue_bowed.png
  - statue_raised.png
  - statue_blade.png

Why: the statues change pose only while Ulun isn't looking. The three pictures must be the same statue in three poses.

Notes for Claude Code:

- `tools/make_statue_moves.gd` draws the five pictures between the poses (`statue_move_1.png` to `statue_move_5.png`) out of these three. Run it again if one of the three changes.
- The second and third face right, and the code mirrors them so every statue faces the sword.
- The hall is dry and these statues are not poisoned: no pale light in their cracks.
- Until these arrive, statues made of stone blocks stand in.

## Prompt 1 — statue_bowed.png
Attach `guardian_broken.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions, short sturdy limbs. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Use the attached image as the reference for the stone, the helmet and the style. Draw a whole, unbroken statue of the same kind of guardian, but slimmer.
Subject: an ancient stone guard statue standing on a low square stone base. Weathered grey stone, a simple helmet covering the whole face, two dark eye slits. It holds a long stone blade upright in front of it with both hands, point down on the base. Its head is bowed low. A few thin dark cracks, no light in them. No skin, no hair, no cloth.
Front view facing the viewer. Square image.
```

## Prompt 2 — statue_raised.png
Attach `statue_bowed.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions, short sturdy limbs. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same statue as the reference image, with identical design, base, blade, size and outline. Only the head changes: it is raised and turned halfway to the right, as if looking at someone to the right of the viewer. The body, arms and blade stay exactly the same. Square image.
```

## Prompt 3 — statue_blade.png
Attach `statue_raised.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions, short sturdy limbs. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same statue as the reference image, with identical design, base, size and outline, and the head still turned to the right. Now both arms lift the long stone blade and point it straight to the right, level with its chest. Still as stone, not swinging. The whole blade is inside the image. Square image.
```

## Tips
- Compare the three side by side. The base and the feet must be in the same place, or the statue will seem to jump.
