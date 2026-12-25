# Asset request: villager_child
Status: requested            # requested / received / done
Kind: character                # character / texture / ui / illustration
Used in: M4c round 3 (the child villager design)
Files to save in assets/incoming/:
  - villager_child_front.png
  - villager_child_front_side.png
  - villager_child_back_side.png
  - villager_child_walk_front_side.png        # sprite sheet, 4 frames
  - villager_child_walk_back_side.png        # sprite sheet, 4 frames
Import:
  - villager_child_walk_front_side.png: frames=4
  - villager_child_walk_back_side.png: frames=4

Notes for Claude Code:
- Generate in the order below: some prompts use an earlier image as reference.
- The prompts start from the shared style block in `assets/requests/_style.md`; keep them in sync with it.
- Ask for a transparent background first; red, blue and grey edges can suffer when magenta is removed.
- The scarf or cap must be flat green (#4E9A4A) and the poncho or tunic flat blue (#3D6FB6). The game recolors exactly those two, so the importer must keep them flat. If the tool adds patterns, run it again.
- Until the images arrive, the game uses placeholder shapes (never block on art). Reference: `docs/m4c-first-scenes.md` section 4.

## Prompt 1 — villager_child_front.png
Attach `farmer_front.png`, then paste:
```
Use the attached image only as a reference for art style, proportions and outline thickness. Draw a clearly different character, with a different face, hair and footwear.
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Subject: a village child of about eight, clearly shorter and rounder than the reference character. A knitted wool cap with ear flaps in flat medium green (#4E9A4A) covers most of the short dark hair. A simple long wool tunic in flat medium blue (#3D6FB6). Grey-brown leggings, simple cloth shoes, empty hands. Curious, wide-eyed expression. Each garment is one single flat color with no pattern, and those colors appear nowhere else in the image.
Front view facing the viewer, standing in a relaxed neutral pose, arms at the sides. Square image.
```

## Prompt 2 — villager_child_front_side.png
Attach `villager_child_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, identical design, outfit, colors and proportions.
Three-quarter front view, halfway between the front and side views: the character faces right and toward the viewer, the body turned about 45 degrees, curious, wide-eyed expression. Relaxed neutral pose. Square image.
```

## Prompt 3 — villager_child_back_side.png
Attach `villager_child_front.png` and `villager_child_front_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, identical design, outfit, colors and proportions.
Three-quarter back view, halfway between the side and back views: the character faces right and away from the viewer, so we see the back, one shoulder and one side of the face from behind, the body turned about 45 degrees. The cap and the tunic show from the new angle. Relaxed neutral pose. Square image.
```

## Prompt 4 — villager_child_walk_front_side.png
Attach `villager_child_front_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, identical design, outfit, colors and proportions.
Sprite sheet: a 4-frame walk cycle, three-quarter front view, facing right and toward the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, with clear empty space between the figures. In every frame the character is exactly the same size, centered in its cell, with feet on the same baseline at the bottom of the cell. Frame 1: right foot forward, left foot behind. Frame 2: passing pose, legs together under the body, body slightly higher. Frame 3: left foot forward, right foot behind. Frame 4: passing pose again. Arms swing opposite to the legs. Only the legs and arms change between frames; head and clothes stay the same. Wide image, 4:1 ratio.
```

## Prompt 5 — villager_child_walk_back_side.png
Attach `villager_child_back_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, identical design, outfit, colors and proportions.
Sprite sheet: a 4-frame walk cycle, three-quarter back view, facing right and away from the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers, with clear empty space between the figures. In every frame the character is exactly the same size, centered in its cell, with feet on the same baseline at the bottom of the cell. Frame 1: right foot forward, left foot behind. Frame 2: passing pose, legs together under the body, body slightly higher. Frame 3: left foot forward, right foot behind. Frame 4: passing pose again. Arms swing opposite to the legs. Only the legs and arms change between frames; head and clothes stay the same. Wide image, 4:1 ratio.
```
