# Asset request: deer
Status: requested            # requested / received / done
Kind: character              # character / texture / ui
Used in: M3 (the poisoned deer, first enemy); M5 (the grey wood and the herd)
Files to save in assets/incoming/:
  - deer_poisoned_side.png
  - deer_poisoned_front.png
  - deer_healed_side.png

Why: the poisoned deer is the first enemy. Until these images arrive, the game shows it as a simple grey block shape. When an image arrives it is used automatically. Left-facing versions are mirrored by the code. The healed picture is shown for the few seconds the deer runs away after the grey burns off.

Notes for Claude Code:

Suggested height in the game: about the same as Ulun, measured to the top of the head (ears included).
The side view is the one the player sees most (wandering and charging), so do it first and use it as the reference for the other two.
A 4-frame run sheet and the antlered stag (for the M5 herd) come later; add them here when M5 is planned.

## Prompt 1 — deer_poisoned_side.png
Attach farmer_side.png as a reference image, then paste:
```
Use the attached image only as a reference for art style and outline thickness. Draw a completely different character: a deer, not a person.
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, hooves touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Subject: a young slender deer, sick and poisoned. Its fur is dull ash grey with a few darker cracks running across the back and flanks, like dry cracked clay. Its eyes are clouded, pale milky white with no pupils, so it is clearly blind. Ears up and alert, listening. No antlers. Head held low and forward, tense, as if it is about to charge. No glow, no smoke, no blood.
Side view in full profile, facing right, standing on all four legs. Square image.
```

## Prompt 2 — deer_poisoned_front.png
Attach deer_poisoned_side.png as a reference image, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, hooves touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same deer as the reference image, identical design, colors, cracks and proportions: ash grey cracked fur, clouded milky white eyes, no antlers.
Front view facing the viewer, standing on all four legs, head held low, ears up and turned toward a sound. Square image.
```

## Prompt 3 — deer_healed_side.png
Attach deer_poisoned_side.png as a reference image, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head, short sturdy legs, small hooves. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, hooves touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same deer as the reference image, identical shape and proportions, but healthy again: warm reddish brown fur with a cream belly and a small white tail, no cracks at all, clear dark shining eyes. No antlers. Head up, light and shy, as if about to leap away.
Side view in full profile, facing right, mid-leap or springing forward. Square image.
```

## Tips
- Check that the eyes in prompts 1 and 2 look blind (milky, no pupils). That is the main thing that tells the player this deer can't see.
- If the cracks come out glowing or red, run it again; the poison in this world is grey and dull.
- If the background isn't transparent, a flat solid magenta is fine.
