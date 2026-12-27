# Asset request: farmer_sleep
Status: requested            # requested / received / done
Kind: ui                     # character / texture / ui / illustration
Used in: M5b, round 2 (the last image of the chapter: Ulun in his bed)
Files to save in assets/incoming/:
  - farmer_sleep.png

Why: in bed, Ulun is a head laid flat on a pillow. This picture shows him asleep on his side, seen from the game's own angle.

Notes for Claude Code:

- Kind is `ui` so the picture is only cut out from its background. `character` would stretch a lying figure to the height of a standing one. If the result is too small for the bed, give it a size of its own.
- The camera looks at the bed diagonally from above, so on screen the bed runs from the upper left (headboard) to the lower right. The picture is drawn at that angle: stand it up facing the camera, never flat on the mattress.
- The bed and the pillow are still built in code. The blanket's color must match `blanket_color` in `config/rest.tres`.

## Prompt 1 — farmer_sleep.png
Attach `farmer_rest.png` and `farmer_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy limbs, small hands. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Whole figure visible, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, identical face, hair, outfit, colors and proportions. Only the pose changes.
He is asleep, lying on his side, seen from above at an angle, as in an isometric game. His body runs diagonally across the image: his head is at the upper left and his feet are at the lower right, at about 30 degrees below horizontal. He faces the viewer, with his eyes closed, his knees slightly bent and one hand tucked under his cheek. Calm and tired.
A plain, thick, dusty red-brown wool blanket covers him from the shoulders to the feet and follows the shape of his body, with a few soft folds. Only his head, one hand and a bit of his cream shirt show.
Draw only him and the blanket. No bed, no pillow, no mattress, no floor and no sickle. Square image.
```

## Tips
- Check the angle first: the head must be higher in the image than the feet.
- He should have real volume, like someone under a heavy blanket, not a flat shape.
