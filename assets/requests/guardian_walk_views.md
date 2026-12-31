# Asset request: guardian_walk_views
Status: requested           # requested / received / done
Kind: character              # character / texture / ui / illustration
Used in: M5c (the stone guardian takes steps instead of sliding)
Files to save in assets/incoming/:
  - guardian_walk_front_side.png
  - guardian_walk_front.png
  - guardian_walk_back_side.png
  - guardian_walk_back.png
Import:
  - guardian_walk_front_side.png: frames=4, body=guardian_body_front_side
  - guardian_walk_front.png: frames=4, body=guardian_body_front
  - guardian_walk_back_side.png: frames=4, body=guardian_body_back_side
  - guardian_walk_back.png: frames=4, body=guardian_body_back

Why: the side view of the walk is in the game and approved. These are the other four views. Left-facing views are mirrored in code. They can arrive one at a time: a view without its walk keeps sliding.

Notes for Claude Code:

- After importing, run `tools/make_guardian_healed.gd` for the healed walk, then `tools/dev.sh check`.
- In the front view the game cuts the forearm off each frame (`forearm` in `config/guardian.tres`) so it can move the arm, so the arm must not shift between frames. Check it in game.

## Prompt 1 — guardian_walk_front_side.png (sprite sheet)
Attach `assets/characters/guardian_body_front_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same stone guardian as the reference image, with identical design: the helmet with its carved sun, every stone block and crack, colors, outline and proportions. It has no sword and no sword arm, and no shield, exactly as in the reference. A slow, heavy 4-frame walk cycle, seen from the same three-quarter front angle as the reference, walking toward the viewer and to the right, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers. Only the legs move, with a very slight dip of the body as each foot lands: the head, shoulders, torso and remaining arm keep the same shape, size and position in every frame. The head is at exactly the same height in frames 1 and 3, and in frames 2 and 4. Every frame is the same size, centered in its cell, with the standing foot on the same baseline. Frame 1: one foot planted a step forward, toward the viewer and to the right, the other behind it. Frame 2: the rear foot lifted a little, passing the planted one. Frame 3: the other foot planted a step forward, toward the viewer and to the right. Frame 4: the other rear foot lifted, passing.
```

## Prompt 2 — guardian_walk_front.png (sprite sheet)
Attach `assets/characters/guardian_body_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same stone guardian as the reference image, with identical design: the helmet with its carved sun, every stone block and crack, colors, outline and proportions. It has no sword and no sword arm, and no shield, exactly as in the reference. A slow, heavy 4-frame walk cycle, seen from the front, walking straight toward the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers. Only the legs move, with a very slight dip of the body as each foot lands: the head, shoulders, torso and remaining arm keep the same shape, size and position in every frame. The head is at exactly the same height in frames 1 and 3, and in frames 2 and 4. Every frame is the same size, centered in its cell, with the standing foot on the same baseline. Frame 1: one foot planted a step toward the viewer, the other behind it. Frame 2: the rear foot lifted a little, passing the planted one. Frame 3: the other foot planted a step toward the viewer. Frame 4: the other rear foot lifted, passing.
```

## Prompt 3 — guardian_walk_back_side.png (sprite sheet)
Attach `assets/characters/guardian_body_back_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same stone guardian as the reference image, with identical design: the helmet, every stone block and the large pale crack down the back, colors, outline and proportions. It has no sword and no sword arm, and no shield, exactly as in the reference. A slow, heavy 4-frame walk cycle, seen from the same three-quarter back angle as the reference, walking away from the viewer and to the right, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers. Only the legs move, with a very slight dip of the body as each foot lands: the head, shoulders, torso and remaining arm keep the same shape, size and position in every frame. The head is at exactly the same height in frames 1 and 3, and in frames 2 and 4. Every frame is the same size, centered in its cell, with the standing foot on the same baseline. Frame 1: one foot planted forward, away from the viewer and to the right, the other nearer the viewer. Frame 2: the nearer foot lifted a little, passing the planted one. Frame 3: the other foot planted forward, away from the viewer and to the right. Frame 4: the other nearer foot lifted, passing.
```

## Prompt 4 — guardian_walk_back.png (sprite sheet)
Attach `assets/characters/guardian_body_back.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same stone guardian as the reference image, with identical design: the helmet, every stone block and the large pale crack down the back, colors, outline and proportions. It has no sword and no sword arm, and no shield, exactly as in the reference. A slow, heavy 4-frame walk cycle, seen from behind, walking straight away from the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers. Only the legs move, with a very slight dip of the body as each foot lands: the head, shoulders, torso and remaining arm keep the same shape, size and position in every frame. The head is at exactly the same height in frames 1 and 3, and in frames 2 and 4. Every frame is the same size, centered in its cell, with the standing foot on the same baseline. Frame 1: one foot planted a step away from the viewer, the other nearer the viewer. Frame 2: the nearer foot lifted a little, passing the planted one. Frame 3: the other foot planted a step away from the viewer. Frame 4: the other nearer foot lifted, passing.
```

## Tips
- Attach `assets/incoming/guardian_walk_side.png` too if the tool takes two images, as an example of the sheet layout.
- Check the four frames next to each other: same head, same crack, same stones. If a stone changes, run it again.
- The front and back views are the hardest. If the steps are unclear there, a foot lifted a little is enough.
