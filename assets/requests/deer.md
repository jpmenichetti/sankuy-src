# Asset request: deer
Status: done                # requested / received / done
Kind: character              # character / texture / ui
Used in: M3 (the poisoned deer, first enemy); M5 (the grey wood and the herd)
Files to save in assets/incoming/:
  - deer_poisoned_side.png
  - deer_poisoned_front.png
  - deer_healed_side.png

Images generated and checked on 2026-12-24; the originals are in `assets/incoming/` and the processed copies in `assets/characters/`. The first healed image (mid-leap, slimmer) was replaced because the pose didn't stand on the baseline and the style drifted; prompt 3 now asks for the poisoned side pose, recolored. M3 shows them in the game (sized by the figure, hooves to ear tips).

Why: the poisoned deer is the first enemy. Until these images arrive, the game shows it as a simple grey block shape. When an image arrives it is used automatically. Left-facing versions are mirrored by the code. The healed picture is shown for the few seconds the deer runs away after the grey burns off.

Notes for Claude Code:

Suggested height in the game: about the same as Ulun, measured to the top of the head (ears included).
The side view is the one the player sees most (wandering and charging), so do it first and use it as the reference for the other two.
The walk sheets are requested in `deer_moves.md`. The antlered stag (for the M5 herd) comes later; add it here when M5 is planned.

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
Same deer as the reference image, with exactly the same pose, body shape, head size, leg length and proportions. Only the colors and the face change: it is healthy again, with warm reddish brown fur, a cream belly and throat, a small white tail, no cracks at all, and clear dark shining eyes. Calm, gentle expression, head held up, ears up. No antlers.
Side view in full profile, facing right, standing with all four hooves on the ground at the bottom edge, exactly like the reference. Not jumping, not running. Square image.
```

If the result changes the pose or makes the deer slimmer and more realistic than the reference, run it again, or ask the tool to "recolor the attached image" instead of drawing a new one.

## Tips
- Check that the eyes in prompts 1 and 2 look blind (milky, no pupils). That is the main thing that tells the player this deer can't see.
- If the cracks come out glowing or red, run it again; the poison in this world is grey and dull.
- If the background isn't transparent, a flat solid magenta is fine.
