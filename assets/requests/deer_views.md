# Asset request: deer_views
Status: done                # requested / received / done
Kind: character              # character / texture / ui
Used in: M3 (the deer seen from every direction, like Ulun); M5 (the grey wood)
Files to save in assets/incoming/:
  # Batch 1: the poisoned deer (the one you fight). Do these first.
  - deer_poisoned_front_side.png      # three-quarter view, front, facing right
  - deer_poisoned_back_side.png       # three-quarter view, back, facing right
  - deer_poisoned_back.png            # back view
  - deer_walk_front_side.png          # sprite sheet, 4 frames
  - deer_walk_back_side.png           # sprite sheet, 4 frames
  - deer_walk_back.png                # sprite sheet, 4 frames
  # Batch 2: the healed deer (seen for a few seconds as it runs off). Optional.
  - deer_healed_front.png
  - deer_healed_front_side.png
  - deer_healed_back_side.png
  - deer_healed_back.png
  - deer_walk_healed_front.png        # sprite sheet, 4 frames
  - deer_walk_healed_front_side.png   # sprite sheet, 4 frames
  - deer_walk_healed_back_side.png    # sprite sheet, 4 frames
  - deer_walk_healed_back.png         # sprite sheet, 4 frames
Import:
  - deer_walk_front_side.png: frames=4
  - deer_walk_back_side.png: frames=4
  - deer_walk_back.png: frames=4
  - deer_walk_healed_front.png: frames=4
  - deer_walk_healed_front_side.png: frames=4
  - deer_walk_healed_back_side.png: frames=4
  - deer_walk_healed_back.png: frames=4

Why: the deer has pictures for side and front only, so it snaps between them and shows its side when it walks away from the camera. The game now picks the view from eight directions, like Ulun: side, the two diagonals, front and back, mirrored for the left. Until a view is drawn, the side picture stands in. Each image is used as soon as it arrives, with no code change, so they can come one at a time. Do the stills before their walk sheets: each sheet uses its still as the reference.

Both batches generated and checked on 2026-12-24; the originals are in `assets/incoming/` and the processed pictures and frames in `assets/characters/`.

Notes for Claude Code:

Each walk sheet is sized from its still picture (the tallest frame stands as tall as the still). The import cuts unevenly packed sheets at the gaps between figures, so 3:1 sheets are fine as long as the figures don't touch.

# Batch 1: the poisoned deer

## Prompt 1 — deer_poisoned_front_side.png
Attach deer_poisoned_side.png and deer_poisoned_front.png as reference images, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same deer as the reference images, identical design, colors and proportions: ash grey cracked fur, clouded milky white eyes, no antlers. Ears up and alert, listening, head held low.
Three-quarter front view: the body turned halfway between the front view and the side view, facing right and toward the viewer, standing on all four legs. Square image.
```

## Prompt 2 — deer_poisoned_back_side.png
Attach deer_poisoned_side.png and deer_poisoned_front_side.png as reference images, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same deer as the reference images, identical design, colors and proportions: ash grey cracked fur, clouded milky white eyes, no antlers. Ears up and alert, listening, head held low.
Three-quarter back view: the body turned halfway between the back view and the side view, facing right and away from the viewer, standing on all four legs; we see the rump, the tail and one side of the face from behind. Square image.
```

## Prompt 3 — deer_poisoned_back.png
Attach deer_poisoned_side.png and deer_poisoned_back_side.png as reference images, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same deer as the reference images, identical design, colors and proportions: ash grey cracked fur, clouded milky white eyes, no antlers. Ears up and alert, listening, head held low.
Back view, walking straight away from the viewer: we see its rump, small tail and the backs of its ears; the face is not visible. Square image.
```

## Prompt 4 — deer_walk_front_side.png (sprite sheet)
Attach deer_poisoned_front_side.png as the reference image, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same deer as the reference image, with identical design, colors and proportions: ash grey cracked fur, clouded milky white eyes, no antlers. A 4-frame walk cycle, three-quarter front view, the body turned halfway between front and side, facing right and toward the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers. In every frame the deer is exactly the same size, centered in its cell, with its hooves on the same baseline at the bottom of the cell, and clear empty space between the frames.
Frame 1: right front leg and left back leg reaching forward, the other two pushing back.
Frame 2: passing pose, all four legs close together under the body, body slightly higher.
Frame 3: left front leg and right back leg reaching forward, the other two pushing back.
Frame 4: passing pose again, legs together under the body, body slightly higher.
Only the legs change between frames, with a tiny bob of the head; body, head, ears, tail, colors and cracks stay the same. Wide image, 4:1 ratio.
```

## Prompt 5 — deer_walk_back_side.png (sprite sheet)
Attach deer_poisoned_back_side.png as the reference image, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same deer as the reference image, with identical design, colors and proportions: ash grey cracked fur, clouded milky white eyes, no antlers. A 4-frame walk cycle, three-quarter back view, the body turned halfway between back and side, facing right and away from the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers. In every frame the deer is exactly the same size, centered in its cell, with its hooves on the same baseline at the bottom of the cell, and clear empty space between the frames.
Frame 1: right front leg and left back leg reaching forward, the other two pushing back.
Frame 2: passing pose, all four legs close together under the body, body slightly higher.
Frame 3: left front leg and right back leg reaching forward, the other two pushing back.
Frame 4: passing pose again, legs together under the body, body slightly higher.
Only the legs change between frames, with a tiny bob of the head; body, head, ears, tail, colors and cracks stay the same. Wide image, 4:1 ratio.
```

## Prompt 6 — deer_walk_back.png (sprite sheet)
Attach deer_poisoned_back.png as the reference image, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same deer as the reference image, with identical design, colors and proportions: ash grey cracked fur, clouded milky white eyes, no antlers. A 4-frame walk cycle, back view walking straight away from the viewer, rump and tail toward us, face not visible, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers. In every frame the deer is exactly the same size, centered in its cell, with its hooves on the same baseline at the bottom of the cell, and clear empty space between the frames.
Frame 1: right front leg lifted and stepping, the other legs straight.
Frame 2: passing pose, all legs straight and close together, body slightly higher.
Frame 3: left front leg lifted and stepping, the other legs straight.
Frame 4: passing pose again, legs straight and together, body slightly higher.
Only the legs change between frames, with a tiny bob of the head; body, head, ears, tail, colors and cracks stay the same. Wide image, 4:1 ratio.
```

# Batch 2: the healed deer (optional)

The healed stills use two references: the healed side picture for the colors, and the matching poisoned view for the pose.

## Prompt 7 — deer_healed_front.png
Attach deer_healed_side.png and deer_poisoned_front.png as reference images, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same deer as the reference images, identical design, colors and proportions: warm reddish brown fur, cream belly and throat, small white tail, no cracks, clear dark shining eyes, no antlers. Calm, gentle, head up.
Front view facing the viewer, standing on all four legs, head up. Square image.
```

## Prompt 8 — deer_healed_front_side.png
Attach deer_healed_side.png and deer_poisoned_front_side.png as reference images, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same deer as the reference images, identical design, colors and proportions: warm reddish brown fur, cream belly and throat, small white tail, no cracks, clear dark shining eyes, no antlers. Calm, gentle, head up.
Three-quarter front view: the body turned halfway between the front view and the side view, facing right and toward the viewer, standing on all four legs. Square image.
```

## Prompt 9 — deer_healed_back_side.png
Attach deer_healed_side.png and deer_poisoned_back_side.png as reference images, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same deer as the reference images, identical design, colors and proportions: warm reddish brown fur, cream belly and throat, small white tail, no cracks, clear dark shining eyes, no antlers. Calm, gentle, head up.
Three-quarter back view: the body turned halfway between the back view and the side view, facing right and away from the viewer, standing on all four legs; we see the rump, the tail and one side of the face from behind. Square image.
```

## Prompt 10 — deer_healed_back.png
Attach deer_healed_side.png and deer_poisoned_back.png as reference images, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same deer as the reference images, identical design, colors and proportions: warm reddish brown fur, cream belly and throat, small white tail, no cracks, clear dark shining eyes, no antlers. Calm, gentle, head up.
Back view, walking straight away from the viewer: we see its rump, small tail and the backs of its ears; the face is not visible. Square image.
```

## Prompt 11 — deer_walk_healed_front.png (sprite sheet)
Attach deer_healed_front.png as the reference image, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same deer as the reference image, with identical design, colors and proportions: warm reddish brown fur, cream belly and throat, small white tail, no cracks, clear dark shining eyes, no antlers. A 4-frame walk cycle, front view walking straight toward the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers. In every frame the deer is exactly the same size, centered in its cell, with its hooves on the same baseline at the bottom of the cell, and clear empty space between the frames.
Frame 1: right front leg lifted and stepping, the other legs straight.
Frame 2: passing pose, all legs straight and close together, body slightly higher.
Frame 3: left front leg lifted and stepping, the other legs straight.
Frame 4: passing pose again, legs straight and together, body slightly higher.
Only the legs change between frames, with a tiny bob of the head; body, head, ears, tail and colors stay the same. Wide image, 4:1 ratio.
```

## Prompt 12 — deer_walk_healed_front_side.png (sprite sheet)
Attach deer_healed_front_side.png as the reference image, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same deer as the reference image, with identical design, colors and proportions: warm reddish brown fur, cream belly and throat, small white tail, no cracks, clear dark shining eyes, no antlers. A 4-frame walk cycle, three-quarter front view, the body turned halfway between front and side, facing right and toward the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers. In every frame the deer is exactly the same size, centered in its cell, with its hooves on the same baseline at the bottom of the cell, and clear empty space between the frames.
Frame 1: right front leg and left back leg reaching forward, the other two pushing back.
Frame 2: passing pose, all four legs close together under the body, body slightly higher.
Frame 3: left front leg and right back leg reaching forward, the other two pushing back.
Frame 4: passing pose again, legs together under the body, body slightly higher.
Only the legs change between frames, with a tiny bob of the head; body, head, ears, tail and colors stay the same. Wide image, 4:1 ratio.
```

## Prompt 13 — deer_walk_healed_back_side.png (sprite sheet)
Attach deer_healed_back_side.png as the reference image, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same deer as the reference image, with identical design, colors and proportions: warm reddish brown fur, cream belly and throat, small white tail, no cracks, clear dark shining eyes, no antlers. A 4-frame walk cycle, three-quarter back view, the body turned halfway between back and side, facing right and away from the viewer, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers. In every frame the deer is exactly the same size, centered in its cell, with its hooves on the same baseline at the bottom of the cell, and clear empty space between the frames.
Frame 1: right front leg and left back leg reaching forward, the other two pushing back.
Frame 2: passing pose, all four legs close together under the body, body slightly higher.
Frame 3: left front leg and right back leg reaching forward, the other two pushing back.
Frame 4: passing pose again, legs together under the body, body slightly higher.
Only the legs change between frames, with a tiny bob of the head; body, head, ears, tail and colors stay the same. Wide image, 4:1 ratio.
```

## Prompt 14 — deer_walk_healed_back.png (sprite sheet)
Attach deer_healed_back.png as the reference image, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Sprite sheet of the same deer as the reference image, with identical design, colors and proportions: warm reddish brown fur, cream belly and throat, small white tail, no cracks, clear dark shining eyes, no antlers. A 4-frame walk cycle, back view walking straight away from the viewer, rump and tail toward us, face not visible, laid out in a single horizontal row of 4 equal square cells, with no dividing lines and no frame numbers. In every frame the deer is exactly the same size, centered in its cell, with its hooves on the same baseline at the bottom of the cell, and clear empty space between the frames.
Frame 1: right front leg lifted and stepping, the other legs straight.
Frame 2: passing pose, all legs straight and close together, body slightly higher.
Frame 3: left front leg lifted and stepping, the other legs straight.
Frame 4: passing pose again, legs straight and together, body slightly higher.
Only the legs change between frames, with a tiny bob of the head; body, head, ears, tail and colors stay the same. Wide image, 4:1 ratio.
```

## Tips
- Do each still before its walk sheet, and check the still first: if the pose or proportions drift from the reference, run it again.
- The diagonal views are the hardest. If the tool keeps drawing a plain side or front view, say "turned halfway, a three-quarter view, both eyes visible" (front) or "turned halfway, seen from behind at an angle" (back).
- Legs of a four-legged walk are easy to scramble. If a frame shows three legs or five, regenerate that sheet rather than fixing one frame.
- If the background isn't transparent, a flat solid magenta is fine.
