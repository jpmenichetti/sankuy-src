# Asset request: farmer_sword_side
Status: received            # requested / received / done
Kind: character              # character / texture / ui / illustration
Used in: M5b, round 3 (test: Ulun holding and swinging the sword, side view only)
Files to save in assets/incoming/:
  - farmer_sword_side.png
  - farmer_sword_walk_side.png
  - farmer_sword_swing_side.png
Import:
  - farmer_sword_side.png: body=farmer_side
  - farmer_sword_walk_side.png: frames=4, body=farmer_walk_side_0
  - farmer_sword_swing_side.png: frames=4, body=farmer_side, feet

`farmer_sword_walk_side.png` was made again with Prompt 2 so that the sword arm swings while he walks. After importing a new one, mark the eye again in the four walk pictures.

Why: the sword is a separate picture laid over an empty fist, so it never matches his movements. These three images test drawing it in his hand. **Make only these three first.** Claude Code puts them in the game, and Juan Pablo approves the result before the other 12 in `farmer_sword.md`.

Notes for Claude Code:

- The `body=` lines above size and place him by his body, exactly as in his current pictures, on a canvas as wide as the sword needs. The sword stays below the top of his hair so that his height can still be measured.
- The sword's eye is marked per picture in `config/sword_eyes.tres`; check it with `tools/dev.sh eye-sheet`.
- The game adds the gold trail and the glow. The hit's moment, range and arc don't change.
- Left-facing views are mirrored in code.
- Stop after this test and wait for approval.

## Prompt 1 — farmer_sword_side.png
Attach `farmer_side.png` and `nilpauyki_awake.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference image, identical design, outfit, gear, colors, proportions and calm, serious expression. Only one thing changes: he now holds a sword.
Side view in full profile, facing right, relaxed standing pose. He holds the sword in his right hand, the one nearest the viewer, low, at hip height. His fingers are closed firmly around the grip, in front of it, so the hand clearly holds it. The blade points forward and slightly up, to the right of the image. The other arm hangs at his side.
The sword is the one in the sword reference image: old bronze-gold blade, short sun rays as a crossguard, dark leather grip. From tip to pommel it is about two thirds of his height, always the same size. The round amber eye stone faces the viewer and is clearly visible. The sword never rises above the top of his hair and never goes below his feet. No glow. Square image.
```

## Prompt 2 — farmer_sword_walk_side.png (sprite sheet)
Attach `farmer_sword_side.png` and `farmer_walk_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same character as the reference image, with identical design, outfit, gear, colors, proportions and expression, holding the same sword. A 4-frame walk cycle, side view in full profile, facing right, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, and with clear empty space between the figures. In every frame the character is exactly the same size, with his feet on the same baseline at the bottom of the cell, and he and the whole sword are inside the cell.
Frame 1: right foot forward, left foot behind. Frame 2: passing pose, legs together under the body, body slightly higher. Frame 3: left foot forward, right foot behind. Frame 4: passing pose again.
The sword arm swings with the walk, opposite to his legs, and the sword moves with the hand. This must be clearly visible. Frame 1: the sword hand has swung back, behind where it is in the reference image, and the blade dips a little. Frames 2 and 4: the hand and the sword are as in the reference image. Frame 3: the sword hand has swung forward, ahead of where it is in the reference image, and the blade rises a little. Between frame 1 and frame 3 the hand travels about half the width of his head. His fist stays closed around the grip, the blade keeps pointing the same general way, and the empty arm swings opposite to the sword arm.
The sword is the same as in the reference image: old bronze-gold blade, short sun rays as a crossguard, dark leather grip. From tip to pommel it is about two thirds of his height, always the same size. The round amber eye stone faces the viewer and is clearly visible. The sword never rises above the top of his hair and never goes below his feet. No glow. Wide image, 4:1 ratio.
```

## Prompt 3 — farmer_sword_swing_side.png (sprite sheet)
Attach `farmer_sword_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same character as the reference image, with identical design, outfit, gear, colors, proportions and face, holding the same sword. A 4-frame sword swing, side view in full profile, facing right, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, and with clear empty space between the figures. In every frame the character is exactly the same size, with his feet on the same baseline at the bottom of the cell, and he and the whole sword are inside the cell. The swing is a wide, level sweep at chest height, not a blow from above.
Frame 1: wind-up. The sword is drawn back behind him, to the left of the image, his body turned back with it, his weight on the back foot.
Frame 2: halfway. The sword sweeps in front of his body, his body turning with it.
Frame 3: full reach. The sword arm is stretched and the blade points straight out in front of him, to the right of the image. He leans into it, with his weight on the front foot.
Frame 4: recovery. The arm comes back toward the resting pose of the reference image, his body almost upright.
His fist stays closed around the grip in every frame, and his feet stay on the ground.
The sword is the same as in the reference image: old bronze-gold blade, short sun rays as a crossguard, dark leather grip. From tip to pommel it is about two thirds of his height, always the same size. The round amber eye stone faces the viewer and is clearly visible. The sword never rises above the top of his hair and never goes below his feet. No motion lines, no trail and no glow. Wide image, 4:1 ratio.
```

## Tips
- Get the standing picture right first. It is the reference for the other two.
- Compare the sword in all the frames. If its size or shape changes, run it again: that is the main risk of this test.
- If the sickle disappears from his belt or changes sides, run it again.
