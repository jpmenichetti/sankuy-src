# Asset request: scale_visions
Status: requested            # requested / received / done
Kind: illustration              # character / texture / ui / illustration
Used in: M5, round 3 (the vision and the memory inside the first scale)
Files to save in assets/incoming/:
  - vision_valley.png
  - memory_children.png

Why: these two pictures fill the screen after the first scale is healed. The game adds the movement: the hills breathe, grey streams flow, and the faces drift out of focus.

Notes for Claude Code:

- No streams in the vision picture. The game draws the three grey threads on top and makes them flow. Their lines and the ridge that breathes are set in `config/pictures.tres`.
- The hills must look like hills. Nobody in the game says what they are.
- The memory never shows the young man's face, body or clothes above the wrists. The library and the game must not reveal who 👁️ Kalunuyki is.
- The screen can be wider than the picture, so nothing important may be near the top or bottom edge.
- Until these arrive, the valley map and soft blurred shapes stand in.

## Prompt 1 — vision_valley.png
Attach `valley_map.png`, then paste:
```
Cute stylized hand-painted storybook illustration: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines, soft light from the top left. No text, no letters, no logo, no watermark, no border, no frame. The picture fills the whole image to all four edges.
Use the attached map as the reference for the places and where they are. This is not a map: it is the real valley, seen by someone floating very high above it at dawn.
A tiny farm and a tiny village lie in the center left. Around them curves one single, long, smooth ridge of low green hills, thick in the middle and thinner toward one end, with one opening on the right. It is the most noticeable shape in the picture. It is only hills covered in grass: no face, no eyes, no scales, no animal.
On the right, a river runs from top to bottom, with a small grey wood beyond it. Far away at the top left, top center and top right are a dark mountain, a dark forest and a misty marsh. No grey streams.
Very clear air, soft jade green light, long gentle shadows, thin mist at the edges. Quiet and huge. No people, no animals. Wide image, 16:9 ratio.
```

## Prompt 2 — memory_children.png
No reference image needed. Paste:
```
Cute stylized hand-painted storybook illustration: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines, soft light from the top left. No text, no letters, no logo, no watermark, no border, no frame. The picture fills the whole image to all four edges.
A warm old memory, seen through the eyes of a man who is reading aloud. The viewer is the reader.
At the bottom, close to the viewer: two young adult hands with light brown skin and the ends of plain, wide blue-grey sleeves. The fingertips of one hand follow a row of simple abstract carved marks on a flat stone tablet, as if reading by touch. The marks are plain lines and spirals, not letters of any real alphabet. Show nothing else of the reader: no face, no body, no reflection.
Behind the tablet, about ten small children sit close together on a stone floor, leaning forward and laughing, in simple earth-colored clothes. Their faces are completely blurred, soft smudges of skin color with no eyes, nose or mouth. Their bodies are only a little soft.
Warm sunlight from one side, the edges of the picture fading into pale light. Happy, and a little sad. Wide image, 16:9 ratio.
```

## Tips
- In the vision, reject versions where the ridge clearly looks like a snake.
- In the memory, the hands and the tablet must be sharp and the faces blurred. If a face has eyes, run it again.
