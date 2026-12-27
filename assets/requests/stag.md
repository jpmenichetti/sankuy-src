# Asset request: stag
Status: requested            # requested / received / done
Kind: character              # character / texture / ui / illustration
Used in: M5, round 1 (the first deer and the leader of the herd in the grey wood)
Files to save in assets/incoming/:
  - stag_poisoned_side.png
  - stag_poisoned_front.png
  - stag_poisoned_front_side.png
  - stag_poisoned_back_side.png
  - stag_poisoned_back.png
  - stag_healed_side.png
  - stag_healed_front.png
  - stag_healed_front_side.png
  - stag_healed_back_side.png
  - stag_healed_back.png

Why: the first animal Ulun fights is an antlered stag, and the crash of its antlers wakes the herd. Do the five poisoned images first. The healed ones are seen for a few seconds.

Received 2026-12-27: the five poisoned images and the healed side and front, imported and in the game. Still missing: `stag_healed_front_side.png`, `stag_healed_back_side.png` and `stag_healed_back.png`.

Notes for Claude Code:

- File names follow `deer_*`, with the same eight directions. Left-facing views are mirrored in code.
- A missing picture falls back to the deer's picture of the same view.
- No walking sheets: the existing hop stands in. They can be requested later.
- Suggested height: ears level with Ulun's head, antlers above. Size it by the ears, not by the antlers.

## Prompt 1 — stag_poisoned_side.png
Attach `deer_poisoned_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, hooves touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Use the attached deer as the reference for style, face, colors and cracks. Draw a grown stag of the same family: a bit bigger and sturdier, with a thick neck and two short, chunky, rounded antlers with three points each, in dull grey bone. Its fur is dull ash grey with a few darker cracks across the back and flanks, like dry cracked clay. Its eyes are clouded, pale milky white with no pupils. No glow, no smoke, no blood.
Side view in full profile, facing right, standing on all four legs, head low and forward, antlers pointing ahead, about to charge. Square image.
```

## Prompt 2 — stag_poisoned_front.png
Attach `stag_poisoned_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, hooves touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stag as the reference image, identical design, antlers, colors, cracks, size and proportions. Its fur is dull ash grey with a few darker cracks across the back and flanks, like dry cracked clay. Its eyes are clouded, pale milky white with no pupils. No glow, no smoke, no blood.
Front view facing the viewer, standing on all four legs, head low, the two antlers spread evenly to both sides. Square image.
```

## Prompt 3 — stag_poisoned_front_side.png
Attach `stag_poisoned_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, hooves touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stag as the reference image, identical design, antlers, colors, cracks, size and proportions. Its fur is dull ash grey with a few darker cracks across the back and flanks, like dry cracked clay. Its eyes are clouded, pale milky white with no pupils. No glow, no smoke, no blood.
Three-quarter front view: body and head turned halfway between facing the viewer and facing right. Standing on all four legs, head low. Square image.
```

## Prompt 4 — stag_poisoned_back_side.png
Attach `stag_poisoned_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, hooves touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stag as the reference image, identical design, antlers, colors, cracks, size and proportions. Its fur is dull ash grey with a few darker cracks across the back and flanks, like dry cracked clay. Its eyes are clouded, pale milky white with no pupils. No glow, no smoke, no blood.
Three-quarter back view: turned away from the viewer and to the right. Standing on all four legs. Square image.
```

## Prompt 5 — stag_poisoned_back.png
Attach `stag_poisoned_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, hooves touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stag as the reference image, identical design, antlers, colors, cracks, size and proportions. Its fur is dull ash grey with a few darker cracks across the back and flanks, like dry cracked clay. Its eyes are clouded, pale milky white with no pupils. No glow, no smoke, no blood.
Back view, facing away from the viewer. Standing on all four legs, both antlers visible above the head. Square image.
```

## Prompt 6 — stag_healed_side.png
Attach `stag_poisoned_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, hooves touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stag as the reference image. Exactly the same pose, body, antlers and proportions as the reference. Only the colors and the face change: healthy warm reddish brown fur, a cream belly and throat, a small white tail, light brown antlers, no cracks, and clear dark shining eyes. Calm, gentle expression.
Same view as the reference, standing with all four hooves on the ground. Not jumping, not running. Square image.
```

## Prompt 7 — stag_healed_front.png
Attach `stag_poisoned_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, hooves touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stag as the reference image. Exactly the same pose, body, antlers and proportions as the reference. Only the colors and the face change: healthy warm reddish brown fur, a cream belly and throat, a small white tail, light brown antlers, no cracks, and clear dark shining eyes. Calm, gentle expression.
Same view as the reference, standing with all four hooves on the ground. Not jumping, not running. Square image.
```

## Prompt 8 — stag_healed_front_side.png
Attach `stag_poisoned_front_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, hooves touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stag as the reference image. Exactly the same pose, body, antlers and proportions as the reference. Only the colors and the face change: healthy warm reddish brown fur, a cream belly and throat, a small white tail, light brown antlers, no cracks, and clear dark shining eyes. Calm, gentle expression.
Same view as the reference, standing with all four hooves on the ground. Not jumping, not running. Square image.
```

## Prompt 9 — stag_healed_back_side.png
Attach `stag_poisoned_back_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, hooves touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stag as the reference image. Exactly the same pose, body, antlers and proportions as the reference. Only the colors and the face change: healthy warm reddish brown fur, a cream belly and throat, a small white tail, light brown antlers, no cracks, and clear dark shining eyes. Calm, gentle expression.
Same view as the reference, standing with all four hooves on the ground. Not jumping, not running. Square image.
```

## Prompt 10 — stag_healed_back.png
Attach `stag_poisoned_back.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, hooves touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same stag as the reference image. Exactly the same pose, body, antlers and proportions as the reference. Only the colors and the face change: healthy warm reddish brown fur, a cream belly and throat, a small white tail, light brown antlers, no cracks, and clear dark shining eyes. Calm, gentle expression.
Same view as the reference, standing with all four hooves on the ground. Not jumping, not running. Square image.
```

## Tips
- The antlers must keep the same shape in all views. If one view changes them, run it again.
- If the cracks glow or turn red, run it again. The poison is grey and dull.
