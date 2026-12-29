# Asset request: farmer_sword
Status: requested            # requested / received / done
Kind: character              # character / texture / ui / illustration
Used in: M5b, round 3 (Ulun holding and swinging the sword, the other four views)
Files to save in assets/incoming/:
  - farmer_sword_front_side.png
  - farmer_sword_walk_front_side.png
  - farmer_sword_swing_front_side.png
  - farmer_sword_front.png
  - farmer_sword_walk_front.png
  - farmer_sword_swing_front.png
  - farmer_sword_back_side.png
  - farmer_sword_walk_back_side.png
  - farmer_sword_swing_back_side.png
  - farmer_sword_back.png
  - farmer_sword_walk_back.png
  - farmer_sword_swing_back.png
Import:
  - farmer_sword_front_side.png: body=farmer_front_side
  - farmer_sword_walk_front_side.png: frames=4, body=farmer_walk_front_side_0
  - farmer_sword_swing_front_side.png: frames=4, body=farmer_front_side, feet
  - farmer_sword_front.png: body=farmer_front
  - farmer_sword_walk_front.png: frames=4, body=farmer_walk_front_0
  - farmer_sword_swing_front.png: frames=4, body=farmer_front, feet
  - farmer_sword_back_side.png: body=farmer_back_side
  - farmer_sword_walk_back_side.png: frames=4, body=farmer_walk_back_side_0
  - farmer_sword_swing_back_side.png: frames=4, body=farmer_back_side, feet
  - farmer_sword_back.png: body=farmer_back
  - farmer_sword_walk_back.png: frames=4, body=farmer_walk_back_0
  - farmer_sword_swing_back.png: frames=4, body=farmer_back, feet

The side view is approved, so these can be made now. A view shows the drawn sword only once all three of its pictures are imported, so make them a view at a time.

Why: with the side view approved, these complete Ulun with the sword in all five views.

Notes for Claude Code:

- The `body=` lines above size and place him by his body, exactly as in his current pictures.
- Mark where the sword's eye is in each picture, in a data file, for the glow.
- The game adds the gold trail and the glow. The hit's moment, range and arc don't change.
- Left-facing views are mirrored in code.
- In the two back views the sword shows its back, without the eye.

## Prompt 1 — farmer_sword_front_side.png
Attach `farmer_front_side.png` and `nilpauyki_awake.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference image, identical design, outfit, gear, colors, proportions and calm, serious expression. Only one thing changes: he now holds a sword.
Three-quarter front view, facing right and toward the viewer, relaxed standing pose. He holds the sword in his right hand, on the left side of the image, low, at hip height. His fingers are closed firmly around the grip, in front of it, so the hand clearly holds it. The blade points forward and slightly up, without covering his face. The other arm hangs at his side.
The sword is the one in the sword reference image: old bronze-gold blade, short sun rays as a crossguard, dark leather grip. From tip to pommel it is about two thirds of his height, always the same size. The round amber eye stone faces the viewer and is clearly visible. The sword never rises above the top of his hair and never goes below his feet. No glow. Square image.
```

## Prompt 2 — farmer_sword_walk_front_side.png (sprite sheet)
Attach `farmer_sword_front_side.png` and `farmer_walk_front_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same character as the reference image, with identical design, outfit, gear, colors, proportions and expression, holding the same sword. A 4-frame walk cycle, three-quarter front view, facing right and toward the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, and with clear empty space between the figures. In every frame the character is exactly the same size, with his feet on the same baseline at the bottom of the cell, and he and the whole sword are inside the cell.
Frame 1: right foot forward, left foot behind. Frame 2: passing pose, legs together under the body, body slightly higher. Frame 3: left foot forward, right foot behind. Frame 4: passing pose again.
The sword arm swings with the walk, opposite to his legs, and the sword moves with the hand. This must be clearly visible. Frame 1: the sword hand has swung back, behind where it is in the reference image, and the blade dips a little. Frames 2 and 4: the hand and the sword are as in the reference image. Frame 3: the sword hand has swung forward, ahead of where it is in the reference image, and the blade rises a little. Between frame 1 and frame 3 the hand travels about half the width of his head. His fist stays closed around the grip, the blade keeps pointing the same general way, and the empty arm swings opposite to the sword arm.
The sword is the same as in the reference image: old bronze-gold blade, short sun rays as a crossguard, dark leather grip. From tip to pommel it is about two thirds of his height, always the same size. The round amber eye stone faces the viewer and is clearly visible. The sword never rises above the top of his hair and never goes below his feet. No glow. Wide image, 4:1 ratio.
```

## Prompt 3 — farmer_sword_swing_front_side.png (sprite sheet)
Attach `farmer_sword_front_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same character as the reference image, with identical design, outfit, gear, colors, proportions and face, holding the same sword. A 4-frame sword swing, three-quarter front view, facing right and toward the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, and with clear empty space between the figures. In every frame the character is exactly the same size, with his feet on the same baseline at the bottom of the cell, and he and the whole sword are inside the cell. The swing is a wide, level sweep at chest height, not a blow from above.
Frame 1: wind-up. The sword is drawn back behind him, to the left of the image, his body turned back with it, his weight on the back foot.
Frame 2: halfway. The sword sweeps low in front of his body, his body turning with it.
Frame 3: full reach. The sword arm is stretched and the blade points out in front of him, to the lower right of the image. He leans into it, with his weight on the front foot.
Frame 4: recovery. The arm comes back toward the resting pose of the reference image, his body almost upright.
His fist stays closed around the grip in every frame, and his feet stay on the ground.
The sword is the same as in the reference image: old bronze-gold blade, short sun rays as a crossguard, dark leather grip. From tip to pommel it is about two thirds of his height, always the same size. The round amber eye stone faces the viewer and is clearly visible. The sword never rises above the top of his hair and never goes below his feet. No motion lines, no trail and no glow. Wide image, 4:1 ratio.
```

## Prompt 4 — farmer_sword_front.png
Attach `farmer_front.png` and `nilpauyki_awake.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference image, identical design, outfit, gear, colors, proportions and calm, serious expression. Only one thing changes: he now holds a sword.
Front view facing the viewer, relaxed standing pose. He holds the sword in his right hand, on the left side of the image, low, at hip height. His fingers are closed firmly around the grip, in front of it, so the hand clearly holds it. The blade points outward and slightly up, to the left of the image, away from his face. The other arm hangs at his side.
The sword is the one in the sword reference image: old bronze-gold blade, short sun rays as a crossguard, dark leather grip. From tip to pommel it is about two thirds of his height, always the same size. The round amber eye stone faces the viewer and is clearly visible. The sword never rises above the top of his hair and never goes below his feet. No glow. Square image.
```

## Prompt 5 — farmer_sword_walk_front.png (sprite sheet)
Attach `farmer_sword_front.png` and `farmer_walk_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same character as the reference image, with identical design, outfit, gear, colors, proportions and expression, holding the same sword. A 4-frame walk cycle, front view facing the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, and with clear empty space between the figures. In every frame the character is exactly the same size, with his feet on the same baseline at the bottom of the cell, and he and the whole sword are inside the cell.
Frame 1: right foot forward, left foot behind. Frame 2: passing pose, legs together under the body, body slightly higher. Frame 3: left foot forward, right foot behind. Frame 4: passing pose again.
The sword arm swings with the walk, opposite to his legs, and the sword moves with the hand. This must be clearly visible. Frame 1: the sword hand has swung back, behind where it is in the reference image, and the blade dips a little. Frames 2 and 4: the hand and the sword are as in the reference image. Frame 3: the sword hand has swung forward, ahead of where it is in the reference image, and the blade rises a little. Between frame 1 and frame 3 the hand travels about half the width of his head. His fist stays closed around the grip, the blade keeps pointing the same general way, and the empty arm swings opposite to the sword arm.
The sword is the same as in the reference image: old bronze-gold blade, short sun rays as a crossguard, dark leather grip. From tip to pommel it is about two thirds of his height, always the same size. The round amber eye stone faces the viewer and is clearly visible. The sword never rises above the top of his hair and never goes below his feet. No glow. Wide image, 4:1 ratio.
```

## Prompt 6 — farmer_sword_swing_front.png (sprite sheet)
Attach `farmer_sword_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same character as the reference image, with identical design, outfit, gear, colors, proportions and face, holding the same sword. A 4-frame sword swing, front view facing the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, and with clear empty space between the figures. In every frame the character is exactly the same size, with his feet on the same baseline at the bottom of the cell, and he and the whole sword are inside the cell. The swing is a wide, level sweep at chest height, not a blow from above.
Frame 1: wind-up. The sword is drawn back out to the left side of the image, his body turned back with it, his weight on the back foot.
Frame 2: halfway. The sword sweeps low in front of his body, pointing toward the viewer, his body turning with it.
Frame 3: full reach. The sword arm is stretched and the blade points across to the right side of the image. He leans into it, with his weight on the front foot.
Frame 4: recovery. The arm comes back toward the resting pose of the reference image, his body almost upright.
His fist stays closed around the grip in every frame, and his feet stay on the ground.
The sword is the same as in the reference image: old bronze-gold blade, short sun rays as a crossguard, dark leather grip. From tip to pommel it is about two thirds of his height, always the same size. The round amber eye stone faces the viewer and is clearly visible. The sword never rises above the top of his hair and never goes below his feet. No motion lines, no trail and no glow. Wide image, 4:1 ratio.
```

## Prompt 7 — farmer_sword_back_side.png
Attach `farmer_back_side.png` and `nilpauyki_back.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference image, identical design, outfit, gear, colors, proportions and calm, serious expression. Only one thing changes: he now holds a sword.
Three-quarter back view, facing right and away from the viewer, relaxed standing pose. He holds the sword in his right hand, on the right side of the image, low, at hip height. His fingers are closed firmly around the grip, in front of it, so the hand clearly holds it. The blade points forward and slightly up, to the right of the image. The other arm hangs at his side.
The sword is the one in the sword reference image: old bronze-gold blade, short sun rays as a crossguard, dark leather grip. From tip to pommel it is about two thirds of his height, always the same size. It is seen from behind, so its center is the blank metal disc of the reference, with no eye. The sword never rises above the top of his hair and never goes below his feet. No glow. Square image.
```

## Prompt 8 — farmer_sword_walk_back_side.png (sprite sheet)
Attach `farmer_sword_back_side.png` and `farmer_walk_back_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same character as the reference image, with identical design, outfit, gear, colors, proportions and expression, holding the same sword. A 4-frame walk cycle, three-quarter back view, facing right and away from the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, and with clear empty space between the figures. In every frame the character is exactly the same size, with his feet on the same baseline at the bottom of the cell, and he and the whole sword are inside the cell.
Frame 1: right foot forward, left foot behind. Frame 2: passing pose, legs together under the body, body slightly higher. Frame 3: left foot forward, right foot behind. Frame 4: passing pose again.
The sword arm swings with the walk, opposite to his legs, and the sword moves with the hand. This must be clearly visible. Frame 1: the sword hand has swung back, behind where it is in the reference image, and the blade dips a little. Frames 2 and 4: the hand and the sword are as in the reference image. Frame 3: the sword hand has swung forward, ahead of where it is in the reference image, and the blade rises a little. Between frame 1 and frame 3 the hand travels about half the width of his head. His fist stays closed around the grip, the blade keeps pointing the same general way, and the empty arm swings opposite to the sword arm.
The sword is the same as in the reference image: old bronze-gold blade, short sun rays as a crossguard, dark leather grip. From tip to pommel it is about two thirds of his height, always the same size. It is seen from behind, so its center is the blank metal disc of the reference, with no eye. The sword never rises above the top of his hair and never goes below his feet. No glow. Wide image, 4:1 ratio.
```

## Prompt 9 — farmer_sword_swing_back_side.png (sprite sheet)
Attach `farmer_sword_back_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same character as the reference image, with identical design, outfit, gear, colors, proportions and face, holding the same sword. A 4-frame sword swing, three-quarter back view, facing right and away from the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, and with clear empty space between the figures. In every frame the character is exactly the same size, with his feet on the same baseline at the bottom of the cell, and he and the whole sword are inside the cell. The swing is a wide, level sweep at chest height, not a blow from above.
Frame 1: wind-up. The sword is drawn back behind him, to the left of the image, his body turned back with it, his weight on the back foot.
Frame 2: halfway. The sword sweeps beside his body, his body turning with it.
Frame 3: full reach. The sword arm is stretched and the blade points out in front of him, to the upper right of the image, but never higher than the top of his hair. He leans into it, with his weight on the front foot.
Frame 4: recovery. The arm comes back toward the resting pose of the reference image, his body almost upright.
His fist stays closed around the grip in every frame, and his feet stay on the ground.
The sword is the same as in the reference image: old bronze-gold blade, short sun rays as a crossguard, dark leather grip. From tip to pommel it is about two thirds of his height, always the same size. It is seen from behind, so its center is the blank metal disc of the reference, with no eye. The sword never rises above the top of his hair and never goes below his feet. No motion lines, no trail and no glow. Wide image, 4:1 ratio.
```

## Prompt 10 — farmer_sword_back.png
Attach `farmer_back.png` (from `assets/characters/`, which is already mirrored) and `nilpauyki_back.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference image, identical design, outfit, gear, colors, proportions and calm, serious expression. Only one thing changes: he now holds a sword.
Back view, facing away from the viewer, relaxed standing pose. He holds the sword in his right hand, on the right side of the image, low, at hip height. His fingers are closed firmly around the grip, in front of it, so the hand clearly holds it. The blade points outward and slightly up, to the right of the image. The other arm hangs at his side.
The sword is the one in the sword reference image: old bronze-gold blade, short sun rays as a crossguard, dark leather grip. From tip to pommel it is about two thirds of his height, always the same size. It is seen from behind, so its center is the blank metal disc of the reference, with no eye. The sword never rises above the top of his hair and never goes below his feet. No glow. Square image.
```

## Prompt 11 — farmer_sword_walk_back.png (sprite sheet)
Attach `farmer_sword_back.png` and `farmer_walk_back.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same character as the reference image, with identical design, outfit, gear, colors, proportions and expression, holding the same sword. A 4-frame walk cycle, back view, facing away from the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, and with clear empty space between the figures. In every frame the character is exactly the same size, with his feet on the same baseline at the bottom of the cell, and he and the whole sword are inside the cell.
Frame 1: right foot forward, left foot behind. Frame 2: passing pose, legs together under the body, body slightly higher. Frame 3: left foot forward, right foot behind. Frame 4: passing pose again.
The sword arm swings with the walk, opposite to his legs, and the sword moves with the hand. This must be clearly visible. Frame 1: the sword hand has swung back, behind where it is in the reference image, and the blade dips a little. Frames 2 and 4: the hand and the sword are as in the reference image. Frame 3: the sword hand has swung forward, ahead of where it is in the reference image, and the blade rises a little. Between frame 1 and frame 3 the hand travels about half the width of his head. His fist stays closed around the grip, the blade keeps pointing the same general way, and the empty arm swings opposite to the sword arm.
The sword is the same as in the reference image: old bronze-gold blade, short sun rays as a crossguard, dark leather grip. From tip to pommel it is about two thirds of his height, always the same size. It is seen from behind, so its center is the blank metal disc of the reference, with no eye. The sword never rises above the top of his hair and never goes below his feet. No glow. Wide image, 4:1 ratio.
```

## Prompt 12 — farmer_sword_swing_back.png (sprite sheet)
Attach `farmer_sword_back.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same character as the reference image, with identical design, outfit, gear, colors, proportions and face, holding the same sword. A 4-frame sword swing, back view, facing away from the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, and with clear empty space between the figures. In every frame the character is exactly the same size, with his feet on the same baseline at the bottom of the cell, and he and the whole sword are inside the cell. The swing is a wide, level sweep at chest height, not a blow from above.
Frame 1: wind-up. The sword is drawn back out to the right side of the image, his body turned back with it, his weight on the back foot.
Frame 2: halfway. The sword sweeps in front of him, mostly hidden by his body, his body turning with it.
Frame 3: full reach. The sword arm is stretched and the blade points across to the left side of the image. He leans into it, with his weight on the front foot.
Frame 4: recovery. The arm comes back toward the resting pose of the reference image, his body almost upright.
His fist stays closed around the grip in every frame, and his feet stay on the ground.
The sword is the same as in the reference image: old bronze-gold blade, short sun rays as a crossguard, dark leather grip. From tip to pommel it is about two thirds of his height, always the same size. It is seen from behind, so its center is the blank metal disc of the reference, with no eye. The sword never rises above the top of his hair and never goes below his feet. No motion lines, no trail and no glow. Wide image, 4:1 ratio.
```

## Tips
- For each view, make the standing picture first and use it as the reference for its two sheets.
- Attach the approved `farmer_sword_side.png` too if the tool takes three references: it keeps the sword the same size.
- The back views need `nilpauyki_back.png` (request `nilpauyki_back.md`).
- Compare each new picture with the approved side view: same sword, same Ulun.
