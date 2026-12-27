# Asset request: guardian_views
Status: done                # requested / received / done
Kind: character              # character / texture / ui / illustration
Used in: M5, round 3 (the fight with the stone guardian)
Files to save in assets/incoming/:
  - guardian_body_front.png
  - guardian_arm.png
  - guardian_shield.png
  - guardian_body_front_side.png
  - guardian_body_side.png
  - guardian_body_back_side.png
  - guardian_body_back.png
  - guardian_kneel.png
  - guardian_healed_kneel.png

Why: the guardian turns toward the light, shields itself and shows the crack in its back. The sword arm and the shield are separate pictures, so the game can move them. **Make the first three images first.** Claude Code tests the moving arm with them, and you approve it before making the rest.

Notes for Claude Code:

- The first three images arrived and were imported on 2026-12-27.
- The first three images are the arm test (plan U11). If Juan Pablo rejects the moving arm, replace images 4 to 7 with bodies that keep their arm and add two attack poses.
- `guardian_front.png` is the reference and is not replaced. Suggested height in the game: 150% of Ulun.
- Each picture is scaled to fill its canvas, so the real sizes of the arm and the shield, and the shoulder point of each view, live in `config/guardian.tres`.
- The crack in the back is drawn pale. The game makes it glow only while it can be hit.
- Left-facing views are mirrored in code. All nine images are in the game. The healed guardian standing is made from the bodies by `tools/make_guardian_healed.gd` (run it again if a body changes).

## Prompt 1 — guardian_body_front.png
Attach `guardian_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions, short sturdy limbs. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stone guardian as the reference image: identical design, helmet with a carved sun, stone blocks, colors, outline and proportions, and the same total height. Only one thing changes:
The guardian has no sword and no sword arm: the arm that held the blade is missing and its shoulder ends in a clean, rounded stone stump. The other arm hangs at its side, with an empty hand and no shield.
Pale, sickly grey-white cracks across the chest, as in the reference.
Front view facing the viewer, heavy standing pose. No skin, no hair, no cloth. No glow outside the outline. Square image.
```

## Prompt 2 — guardian_arm.png
Attach `guardian_front.png`, then paste:
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Subject: only the sword arm of the stone guardian in the reference image, cut off at the shoulder, with its stone blade in its fist. No body, no head, no legs.
The arm is a thick, straight chain of weathered grey stone blocks, hanging straight down. The shoulder end is a clean rounded stone ball at the very top. The fist is below it, and the wide stone blade continues straight down from the fist in the same line. Same stone, colors, cracks and outline as the reference.
Tall narrow object, vertical, seen from the front, centered in a square image.
```

## Prompt 3 — guardian_shield.png
Attach `guardian_front.png`, then paste:
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One object, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Subject: a big, heavy round shield made of weathered grey stone, matching the stone guardian in the reference image. A simple sun with a round closed eye is carved in the middle, with short chunky wavy rays around it. Chipped edges and a few small dark cracks. No pale light in the cracks, no gold, no glow, no hand and no arm.
Seen flat from the front, perfectly round. Square image.
```

## Prompt 4 — guardian_body_front_side.png
Attach `guardian_body_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions, short sturdy limbs. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stone guardian as the reference image: identical design, helmet with a carved sun, stone blocks, colors, outline and proportions, and the same total height.
The guardian has no sword and no sword arm: the arm that held the blade is missing and its shoulder ends in a clean, rounded stone stump. The other arm hangs at its side, with an empty hand and no shield.
Three-quarter front view: body and head turned halfway between facing the viewer and facing right. Heavy standing pose. No skin, no hair, no cloth. No glow outside the outline. Square image.
```

## Prompt 5 — guardian_body_side.png
Attach `guardian_body_front_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions, short sturdy limbs. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stone guardian as the reference image: identical design, helmet with a carved sun, stone blocks, colors, outline and proportions, and the same total height.
The guardian has no sword and no sword arm: the arm that held the blade is missing and its shoulder ends in a clean, rounded stone stump. The other arm hangs at its side, with an empty hand and no shield.
Side view in full profile, facing right, heavy standing pose. No skin, no hair, no cloth. No glow outside the outline. Square image.
```

## Prompt 6 — guardian_body_back_side.png
Attach `guardian_body_front_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions, short sturdy limbs. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stone guardian as the reference image: identical design, helmet with a carved sun, stone blocks, colors, outline and proportions, and the same total height.
The guardian has no sword and no sword arm: the arm that held the blade is missing and its shoulder ends in a clean, rounded stone stump. The other arm hangs at its side, with an empty hand and no shield.
Three-quarter back view: turned away from the viewer and to the right, so the back and one side show. One large, deep, jagged crack runs down the middle of the back, filled with pale, sickly grey-white light, clearly bigger than any other crack. Heavy standing pose. No skin, no hair, no cloth. No glow outside the outline. Square image.
```

## Prompt 7 — guardian_body_back.png
Attach `guardian_body_back_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions, short sturdy limbs. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stone guardian as the reference image: identical design, helmet with a carved sun, stone blocks, colors, outline and proportions, and the same total height.
The guardian has no sword and no sword arm: the arm that held the blade is missing and its shoulder ends in a clean, rounded stone stump. The other arm hangs at its side, with an empty hand and no shield.
Back view, facing away from the viewer. The same large, deep, jagged crack runs down the middle of the back, filled with pale, sickly grey-white light. Heavy standing pose. No skin, no hair, no cloth. No glow outside the outline. Square image.
```

## Prompt 8 — guardian_kneel.png
Attach `guardian_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions, short sturdy limbs. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stone guardian as the reference image: identical design, helmet with a carved sun, stone blocks, colors, outline and proportions, and the same total height. Only the pose changes.
Front view. The guardian kneels on one knee, head bowed low, both hands resting on the grip of its stone blade, whose point stands on the ground in front of it. Still and heavy, like a statue that has not moved for hundreds of years. Pale, sickly grey-white cracks as in the reference. No skin, no hair, no cloth. No glow outside the outline. Square image.
```

## Prompt 9 — guardian_healed_kneel.png
Attach `guardian_kneel.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions, short sturdy limbs. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stone guardian as the reference image, with identical design, size and outline. It is healed: the cracks are now thin, dark and closed, with no pale light at all, and the stone is a slightly warmer grey.
Front view. It kneels on one knee, head raised and calm. The blade lies flat on the ground beside it. One arm reaches out toward the viewer with a big, open, empty hand, palm up, asking for something. The gesture is gentle. No skin, no hair, no cloth. No glow outside the outline. Square image.
```

## Tips
- Check that the shoulder of the arm and the stump on the body are about the same width.
- The crack in the two back views matters most. It should be visible at a very small size.
- If the guardian looks slimmer or more detailed than the reference, run it again.
