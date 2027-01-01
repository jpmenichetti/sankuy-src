# Asset request: intro_comic
Status: done            # requested / received / done
Kind: illustration          # character / texture / ui / illustration
Used in: M7 (the comic intro, docs/m7-opening.md, section 2)
Files to save in assets/incoming/:
  - intro_01_stones.png
  - intro_02_hand.png
  - intro_03_home.png
  - intro_05_well.png
  - intro_06_bucket.png
  - intro_07_story.png
  - intro_08_eyes.png
  - intro_09_beans.png
  - intro_10_leaf.png
  - intro_11_ash.png
Import:
  - intro_01_stones.png: layer
  - intro_09_beans.png: layer

Why: the 10 painted frames of the wordless comic "The night the grey came". Frames 4 (the drip) and 12 (the morning) are made by the game.

Notes for Claude Code:

- Every picture fills its whole image, with nothing transparent and no drawn border. The game adds the frames.
- The two very wide pictures (2172 x 724) are marked `layer` so they keep their full size. The others are capped by `illustration_max_size` in `config/import.tres`.
- `intro_09_beans.png` is 3:1 and its frame is 3.5:1. Crop a little from the top and bottom.
- `intro_10_leaf.png` and `intro_11_ash.png` have the same size and the leaf in the same place, so they line up.
- In `intro_09_beans.png` the lamp is painted lit and the plants green. The game darkens the window and drains the color.

Made with ChatGPT on 2027-01-01. The prompts below are the ones used, with the corrections sent afterwards in the same chat.

## Prompt 1 — intro_01_stones.png
Attach `farmer_front.png` and `farmer_side.png`, then paste:
```
Create an image.
Use the attached images only as a reference for the character's design, outfit and colors.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Characters have chunky toy-like proportions, with a big head about one third of body height, short sturdy limbs and small simple facial features (dot eyes, tiny mouth). Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no speech bubbles, no logo, no watermark.
Scene: dusk on a small farm, violet and soft pink light, no orange. Wide view at eye level. On the left third, the young farmer from the reference, small in the picture, kneels on one knee at the edge of a ploughed field with low green plants. He looks down at a small patch of ash-grey soil and withered grey plants in front of him. On the right, a few steps away from the grey patch, stands a loose ring of about ten old, weathered, rounded standing stones of different heights, plain, with no carvings. The ground around the stones is still green. Low trees and plain violet sky behind. The grey patch is the only thing without color. No other people, no animals, no buildings. Very wide image, 3:1 ratio, with empty space at the top and bottom.
```
Correction:
```
Keep the same picture, style, colors, sky, trees and stones, with the same very wide 3:1 framing. Change only two things. 1: the patch of soil in front of the farmer and its two withered plants must be pale, neutral ash-grey, like cold ashes, with no violet, no brown and no pink tint at all, clearly the only colorless thing in the picture. The ploughed soil around it stays brown and the patch has a clear irregular edge. 2: make the farmer about 30% smaller, still kneeling in the same pose on the left third, at the edge of the grey patch, with the field continuing around him.
```

## Prompt 2 — intro_02_hand.png
Attach `intro_01_stones.png` and `farmer_front.png`, then paste:
```
Create an image.
Same art style, colors and light as the first reference image, and the same farmer.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: close-up of the farmer's open hand, palm up, small and chunky with short rounded fingers and sun-tanned skin, with the cuff of his undyed linen sleeve. Dry, pale, neutral ash-grey powdery soil covers his fingertips and trickles between his fingers. Behind it, out of focus, the ploughed field in violet dusk light. The face is not visible. One hand only, four fingers and a thumb. The grey soil is the only thing without color: no violet and no brown tint in it. Wide image, 2:1 ratio.
```

## Prompt 3 — intro_03_home.png
Attach `intro_01_stones.png` and `farmer_back_side.png`, then paste:
```
Create an image.
Same art style, colors and light as the first reference image, and the same farmer as the second one.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Characters have chunky toy-like proportions, with a big head about one third of body height, short sturdy limbs and small simple facial features (dot eyes, tiny mouth). Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: late dusk, deep violet light. The farmer walks away from us along a dirt path toward his small farmhouse on the right: stone base, pale clay plaster walls, wooden beams, sloped thatched straw roof, one small warm lit window. He has turned his head to look back over his shoulder, with a calm, uneasy expression. The dark field lies on the left. No other people, no animals. Wide image, 2:1 ratio.
```
Correction:
```
Keep the same picture: the same sky, field, path, house, trees, colors, style and 2:1 framing. Redraw only the farmer, because his head looks twisted unnaturally on his body. He is the same character, with the same size, place, hair and clothes, in a natural, anatomically believable pose. We see him from behind, in a three-quarter back view: his back, the back of his tunic and the heels of his boots face us, and he is in the middle of a slow step along the path, up and to the right, toward the house. He glances back over his left shoulder toward the field on the left. His left shoulder and upper body turn a little with the glance, and his head turns only about a quarter turn from the direction he is walking, so we see mostly the back and side of his hair, his left ear, and his face in profile facing left: one eye, one eyebrow, a small nose bump and a small closed mouth. Only one eye is visible. Never a front view of the face on a back view of the body. Calm, uneasy mood.
```

## Prompt 4 — intro_05_well.png
Attach `intro_01_stones.png`, `kalnal_front.png` and `library_kalnal.png`, then paste:
```
Create an image.
Same art style as the first reference image, and the same old man as in the other two, with identical design, outfit and colors.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Characters have chunky toy-like proportions, with a big head about one third of body height, short sturdy limbs and small simple facial features (dot eyes, tiny mouth). Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: night in a small village, deep blue light. The old man stands beside a round stone well with a small wooden roof. He holds a wooden bucket against his chest with one arm. He has just tasted the water from his other hand and wipes his mouth with the back of it, frowning down at the bucket under heavy brows. A small lantern on the well's rim gives a warm, soft light. Dark thatched houses behind. No other people, no animals. Wide image, 3:2 ratio.
```

## Prompt 5 — intro_06_bucket.png
Attach `intro_05_well.png`, then paste:
```
Create an image.
Same art style, colors and light as the reference image, and the same wooden bucket.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: close-up looking down into the round wooden bucket, half full of dark blue water at night, with a small warm lantern reflection on one side. A cloud of pale, neutral ash-grey silt has settled at the bottom, clearly visible through the water, with one thin grey swirl rising from it. The swirl is a loose, soft wisp, not a neat spiral. No people, no hands, no face in the reflection. Square image.
```
Correction:
```
Keep the same picture, style, bucket, framing and night colors. Change only two things. 1: the settled silt at the bottom must be much paler and more solid, a clear light neutral ash-grey like cold ashes, with no blue, violet or brown tint, covering most of the bottom of the bucket, and the thin loose wisp rising from it is the same pale grey and easy to see. It must be the first thing the viewer notices. 2: the warm reflection on the water is a small soft round lantern glow broken by ripples, not a window with panes. Square image.
```

## Prompt 6 — intro_07_story.png
Attach `intro_01_stones.png`, `yalan_front.png`, `library_yalan.png` and `villager_child_front.png`, then paste:
```
Create an image.
Same art style as the first reference image. The old woman is the same as in the second and third images, with identical design, outfit and colors. The children follow the design of the last image.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Characters have chunky toy-like proportions, with a big head about one third of body height, short sturdy limbs and small simple facial features (dot eyes, tiny mouth). Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: night outside a village house, deep blue light and one warm lantern on the ground. The old woman sits on a low wooden stool on the right, her staff across her lap, one hand raised in the middle of a story. Three children sit on the ground on the left, seen partly from behind, looking up at her. They wear knitted caps with ear flaps and simple wool tunics, each in different muted colors: green and blue, ochre and brown, dull red and grey-green. She is no longer looking at them: her head is turned to the side, toward the dark. Wide image, 3:2 ratio.
```

## Prompt 7 — intro_08_eyes.png
Attach `intro_07_story.png` and `yalan_front.png`, then paste:
```
Create an image.
Same art style, colors and light as the first reference image, and the same old woman, with identical face, hair and shawls.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: close-up of the old woman's face at night, turned slightly to the side and looking past the viewer into the dark. Warm lantern light on one cheek, deep blue shadow on the other. Her small kind eyes are wide and attentive, her mouth just closed, as if she has stopped in the middle of a sentence. Worried, not terrified. Plain dark blue background. Square image.
```
Correction:
```
Keep the same woman, style, hair, braid, shawls and dark blue background. Change only three things. 1: her expression. She is worried and attentive, not angry and not annoyed: eyes wide open, simple tall dark ovals with one small warm highlight and no heavy eyelids, eyebrows raised with the inner ends up, small closed mouth, not a scowl. 2: closer framing. Her face fills most of the picture, cropped just below the clasp of the shawl. 3: light. Warm lantern light only on the cheek on the left, and the right side of her face and hair in clear deep blue night shadow. Square image.
```

## Prompt 8 — intro_09_beans.png
Attach `intro_01_stones.png` and `intro_03_home.png`, then paste:
```
Create an image.
Same art style as the reference images. Do not draw the farmer.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: a bean field at night under a deep blue sky with a few stars. Long, very straight, tidy rows of healthy green bean plants, about knee-high, run across the whole picture. The green is clearly visible in soft moonlight. On the far right, small in the distance, a village house with a thatched roof and one single warm lit window. A simple wooden fence on the left. No grey plants, no people, no animals. Very wide image, 3:1 ratio or wider, with empty space at the top and bottom.
```
Correction:
```
Keep the same picture: the same sky, stars, trees, fence, rows of bean plants, grass, colors, style and very wide 3:1 framing. Change only the house on the far right. It must be clearly a different house, with a different silhouette that is recognizable at a glance: one storey, long and low, about twice as wide as it is tall, with a plain, rounded straw thatched roof that comes down low on all sides, no gable, no visible roof beams and no chimney. Plain ochre clay walls. A small open lean-to shed on its right side with a few firewood logs and two baskets. One single small square window with warm light, to the left of a plain wooden door. It is the only light in the picture. The house stays small in the distance, in the same place on the right, whole and not touching the right edge. No people, no animals.
```

## Prompt 9 — intro_10_leaf.png
Attach `intro_09_beans.png`, then paste:
```
Create an image.
Same art style, colors and light as the reference image.
Storybook-style illustration for a video game. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines. Quiet, still mood. The picture fills the whole image to all four edges. No border, no frame, no text, no letters, no logo, no watermark.
Scene: close-up of one single healthy bean leaf on its stem, in the center of the picture, broad and heart-shaped, medium green, with simple veins and one small drop of water at its tip. Soft moonlight. Dark blue, out-of-focus bean plants behind. No grey, no people, no insects. Image in 4:3 ratio.
```

## Prompt 10 — intro_11_ash.png
In the chat that made `intro_10_leaf.png`, open that picture, then paste:
```
Same picture as this one, with identical leaf position, size, outline, stem, background, framing and style, so the two pictures can be swapped and line up exactly. Change only the leaf and its stem: they are now dry and completely pale, neutral ash-grey, with no green, blue or violet tint, with thin cracks, and the tip of the leaf is crumbling into fine grey flakes that drift down. There is no drop of water. The background stays dark blue and does not change. No border, no frame, no text, no logo, no watermark. Image in 4:3 ratio.
```
Correction:
```
Keep this exact picture, with the same leaf position, size, stem, background, colors and style. Change only the lower part of the leaf: the bottom fifth of the leaf is visibly breaking apart. The tip is gone, its edge is ragged and broken, and pieces of it, from small chips to fine dust, all pale neutral ash-grey, are falling straight down and drifting a little to the right toward the bottom edge. One small piece is also missing from the left edge of the leaf. The upper part of the leaf stays whole with its thin cracks. Image in 4:3 ratio.
```

## Tips
- Say "pale, neutral ash-grey, with no violet tint" for anything grey. In this dusk light the tool turns grey into purple.
- Count the fingers in `intro_02_hand.png`: four and a thumb.
- Ñay's house must not look like Ulun's farmhouse in `intro_03_home.png`.
