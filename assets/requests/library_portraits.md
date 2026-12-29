# Asset request: library_portraits
Status: done                # requested / received / done
Kind: illustration           # character / texture / ui / illustration
Used in: M4b (pictures in the character library)
Files to save in assets/incoming/:
  - library_ulun.png
  - library_nay.png
  - library_yalan.png
  - library_kalnal.png
  - library_kalunuyki.png
  - library_sanki.png

One special-pose picture per library entry. Each pose shows what the character's name means.

Notes for Claude Code:

- These appear only in the library, on the menu's own background. They are not used in the world and have no other views.
- Until one arrives, use the character's front view (`nilpauyki_awake` for the sword, a plain shape for Sanki).
- The Kalunuyki entry shows the spirit in plain robes (`library_kalunuyki_spirit.png`, a trimmed copy of `kalunuyki_spirit_front.png`), never his armored portrait. The sword picture, `library_kalunuyki.png`, is also copied to `library_nilpauyki.png` for the sword's own entry: copy it again if it is re-imported.

## Prompt 1 — library_ulun.png
Attach farmer_front.png as a reference image, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference image, identical design, outfit, colors and proportions. Only the pose changes, plus the props described below.
Pose: kneeling on one knee in a small patch of ploughed brown earth, seen from the front, slightly turned to the right. He looks down at his open hand and lets a handful of dark soil run through his fingers. The other hand rests on his knee. Calm, thoughtful expression. The earth is a small solid mound under him, with a clean outline. Square image.
```

## Prompt 2 — library_nay.png
Attach nay_front.png as a reference image, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference image, identical design, outfit, colors and proportions. Only the pose changes, plus the props described below.
Pose: crouching beside a single bean plant growing from a small mound of brown earth, seen from the front, slightly turned to the left. She cups one small yellow flower on the plant with both hands, to protect it. The flower and its stem are healthy; the lower leaves are grey and crumbling. Tired but determined expression. No pink or purple anywhere. Square image.
```

## Prompt 3 — library_yalan.png
Attach yalan_front.png as a reference image, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference image, identical design, outfit, colors and proportions. Only the pose changes, plus the props described below.
Pose: sitting on a low wooden stool in the middle of telling a story, seen from the front. Her carved staff with its charms lies across her lap. One hand is raised in front of her, palm up, as if catching rain; the other rests on the staff. She leans forward a little, eyebrows raised, with a warm, mischievous smile. No rain and no water drops in the picture. Square image.
```

## Prompt 4 — library_kalnal.png
Attach kalnal_front.png as a reference image, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference image, identical design, outfit, colors and proportions. Only the pose changes, plus the props described below.
Pose: standing behind a low, round stone well that hides his legs, seen from the front. He leans over it with one forearm on the rim and holds his wooden bucket on the edge with the other hand, as if guarding it. The coil of rope is still on his shoulder. He looks straight at the viewer from under his heavy brows, gruff and suspicious. The bottom of the well touches the bottom edge of the image. Square image.
```

## Prompt 5 — library_kalunuyki.png
Attach nilpauyki_awake.png as a reference image, then paste:
```
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One group of objects, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same sword as the reference image, with identical design, proportions, colors and engravings: the blade, the sun crossguard, the round golden eye stone and the leather grip. Only its position changes, plus the stone block described here.
Pose: the sword leans against a broken block of weathered grey stone with a simple square spiral carved on it. The blade points up and tilts slightly to the right; the pommel rests on the ground. The whole sword is one rigid object, so the eye tilts with it. The eye is wide open and its slit pupil is turned to one side, as if watching something next to the viewer. No person, no ghost, no glow or light rays outside the outline. Square image.
```
If the eye comes out level while the sword tilts, attach the sword already rotated (the same problem appeared with the app icon).

## Prompt 6 — library_sanki.png
Attach guardian_broken.png as a reference image, then paste:
```
Use the attached image only as a reference for art style, outline thickness and the look of the weathered grey stone. Do not draw the statue.
Cute stylized 2D game item art, chunky toy-like proportions, simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. One group of objects, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Subject: a thick, broken slab of very old weathered grey stone standing upright, with a serpent carved into it in low relief. The serpent is coiled in a wide ring, with large simple scales and one big, calm, open eye. Traces of faded jade green paint remain in the grooves. The edges of the slab are chipped and one corner is missing. Square spirals decorate its border. No letters, no people, no landscape, no glow outside the outline. Square image.
```

## Tips
- Generate each picture with its reference attached, and compare face, clothes and proportions with it.
- The figure and its props should fill most of the square, with nothing cropped.
- If the background isn't transparent, a flat solid magenta is fine.
