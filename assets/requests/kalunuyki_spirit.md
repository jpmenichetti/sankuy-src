# Asset request: kalunuyki_spirit
Status: requested            # requested / received / done
Kind: character              # character / texture / ui
Used in: M4e (the figure the player sees while the spirit speaks)
Files to save in assets/incoming/:
  - kalunuyki_spirit_front.png
  - kalunuyki_spirit_front_side.png
  - kalunuyki_spirit_side.png
  - kalunuyki_spirit_back_side.png
  - kalunuyki_spirit_back.png

Generate them in order. The first one sets the design, and the others use it as reference.

- Ask for a transparent background first.
- If a view comes back with metal, armor or spiral patterns, run it again.
- `kalunuyki_front.png`, attached to the first prompt, is already in `assets/incoming/`.

Notes for Claude Code:

Drawn solid on purpose: the game adds the transparency, the mist and the floating. Until these arrive, a plain pale-blue shape stands in.

The prompts already include the style block, adapted for a figure with no feet and stone eyes, so nothing needs to be pasted from `_style.md`.

## Prompt 1 — kalunuyki_spirit_front.png
Attach `kalunuyki_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference image, with the same face, hair, long thin beard, proportions, pose and pale blue colors, but in plain clothes. Remove all the bronze: no headband, no shoulder armor, no collar, no brooch, no metal of any kind. Remove all the spiral and geometric patterns. He wears a simple long robe with wide sleeves in soft blue-grey, with a plain pale hem on the sleeves and a plain cloth sash. Nothing on his head.
His eyes are smooth, blank grey stones with no pupils. He has no legs or feet: the robe narrows below the waist into a few solid curling wisps that touch the bottom edge. Solemn, sorrowful expression. Draw him fully solid and opaque, with no glow, no mist and no transparency.
Front view facing the viewer, upright floating pose, hands folded together in front. Square image.
```

## Prompt 2 — kalunuyki_spirit_front_side.png
Attach `kalunuyki_spirit_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference image, with identical design, clothes, colors and proportions, including the head size and the total height. No metal, no armor, no patterns, nothing on his head.
Three-quarter front view: the body and head turned halfway between facing the viewer and facing right. Upright floating pose, hands folded together in front, solemn, sorrowful expression. Both eyes are smooth, blank grey stones with no pupils. He has no legs or feet: the robe narrows into the same solid curling wisps, touching the bottom edge. Fully solid and opaque, with no glow, no mist and no transparency. Square image.
```

## Prompt 3 — kalunuyki_spirit_side.png
Attach `kalunuyki_spirit_front.png` and `kalunuyki_spirit_front_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, with identical design, clothes, colors and proportions, including the head size and the total height. No metal, no armor, no patterns, nothing on his head.
Side view in full profile, facing right, upright floating pose, hands folded together in front, solemn, sorrowful expression. The visible eye is a smooth, blank grey stone with no pupil. He has no legs or feet: the robe narrows into the same solid curling wisps, trailing slightly to the left and touching the bottom edge. Fully solid and opaque, with no glow, no mist and no transparency. Square image.
```

## Prompt 4 — kalunuyki_spirit_back_side.png
Attach `kalunuyki_spirit_front.png` and `kalunuyki_spirit_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, with identical design, clothes, colors and proportions, including the head size and the total height. No metal, no armor, no patterns, nothing on his head.
Three-quarter back view: seen from behind, turned halfway between facing away from the viewer and facing right. The long hair covers the back of the head, and only the edge of the cheek and the tip of the beard show on the right side. No eyes visible. Upright floating pose, arms folded in front, so mostly the sleeves are visible. He has no legs or feet: the robe narrows into the same solid curling wisps, touching the bottom edge. Fully solid and opaque, with no glow, no mist and no transparency. Square image.
```

## Prompt 5 — kalunuyki_spirit_back.png
Attach `kalunuyki_spirit_front.png` and `kalunuyki_spirit_back_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, with identical design, clothes, colors and proportions, including the head size and the total height. No metal, no armor, no patterns, nothing on his head.
Back view, seen directly from behind, upright floating pose. The long wavy hair falls over the shoulders. No face, no beard and no hands visible, only the backs of the wide sleeves. He has no legs or feet: the robe narrows into the same solid curling wisps, touching the bottom edge. Fully solid and opaque, with no glow, no mist and no transparency. Square image.
```
