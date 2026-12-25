# Asset request: valley_map
Status: done                # requested / received / done
Kind: illustration           # character / texture / ui / illustration
Used in: M4b (the map in the menu)
Files to save in assets/incoming/:
  - valley_map.png

Notes for Claude Code:

- The import tool keeps this picture whole (the `illustration` kind): same shape, long side capped by `illustration_max_size` in `config/import.tres`, nothing made transparent. The result is `assets/illustrations/valley_map.png`.
- The picture shows the whole valley, including the hills and the streams. The game covers it with fog and lifts it area by area (spec, section 5b). The hills and the streams must stay fully hidden until the first scale's vision.
- The game draws the place icons, names and Ulun's marker on top. Positions go in the map's data file, once the final picture is chosen.
- The layout is an illustration. The story gives no compass directions, so the picture decides them.

## Prompt 1 — valley_map.png
No reference image needed. Paste:
```
Illustrated map of a small farming valley for a video game menu, seen from high above at a slight angle, like a hand-painted storybook map. Cute stylized look: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, clean dark outlines, soft light from the top left. Muted greens, ochres and warm browns.
Layout, with clear empty space between the places:
- Left of center: a small farm with ploughed fields, and a few old standing stones in one field.
- Center: a tiny village of about six houses around a round stone well. A path joins the farm and the village.
- Around the farm and the village, at a distance: one single, long, smooth ridge of low grassy hills that curves almost all the way around them, thick in the middle and thinner toward one end. It has one opening, on the right. It is only hills: no face, no eyes, no scales, no animal.
- Right of center: a river running from top to bottom. The path leaves the village through the opening in the hills and crosses the river at a shallow ford.
- Right side, beyond the river: a small wood of grey trees, and behind it an old stone shrine half covered in moss.
- Top right corner: a misty marsh with reeds. Top center: a dense, dark old forest. Top left corner: a high, dark mountain pass.
- Three thin grey streams: one from the marsh, one from the forest and one from the mountain. They stay outside the ring of hills and all join the river.
No people, no animals, no text, no letters, no labels, no icons, no compass, no legend, no border, no frame, no logo, no watermark. The picture fills the whole image to all four edges. Wide image, 3:2 ratio.
```

## Tips
- The most important part is the long curved ridge: it should look like ordinary hills at first, and only later make the player wonder.
- Reject versions where the ridge clearly looks like a snake, or where the places are too close together to be fogged one by one.
