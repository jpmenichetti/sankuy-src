# Asset request: vision_eye
Status: requested           # requested / received / done
Kind: illustration          # character / texture / ui / illustration
Used in: M5d (the serpent's eye that opens onto the valley in the vision)
Files to save in assets/incoming/:
  - vision_eye.png

Why: in the vision, a slit opens in flat green light. This picture replaces the green: the painted eye fills the screen and its pupil opens onto the valley.

Notes for Claude Code:

- The opening must start exactly on the painted pupil. If the pupil isn't in the exact center, put its position in `config/pictures.tres`.
- The screen can be wider or narrower than the picture, so it is cropped, never stretched.
- Until it arrives, the green light stays.

## Prompt 1 — vision_eye.png
Attach `assets/ui/scale_bright.png` as a color reference, then paste:
```
Cute stylized hand-painted storybook illustration: chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, clean dark outlines, soft light from the top left. No text, no letters, no logo, no watermark, no border, no frame. The picture fills the whole image to all four edges.
Use the attached image only as a reference for the jade green color.
An extreme close-up of one single eye of a huge, ancient, gentle serpent, looking straight at the viewer. The large round iris is exactly in the center of the image and nearly as tall as the image. It is bright jade green, with soft painted rays running outward from the pupil, a lighter ring near the pupil and a darker green ring at its outer edge.
The pupil is exactly in the center: one narrow, perfectly vertical black slit, pointed at the top and the bottom, a little shorter than the iris, plain black inside, with no reflection crossing it.
Around the iris, the smooth edges of the eyelids, and then large rounded jade and deep green scales that fill the rest of the picture to the edges. One small soft highlight at the upper left of the iris.
Calm, wise and very old, not angry and not scary. No fangs, no mouth, no second eye, no blood, no grey, no gold. Symmetrical composition. Wide image, 16:9 ratio.
```

## Tips
- Check the pupil first: in the exact center, vertical and narrow.
- Reject versions that look angry (a heavy brow over the eye) or show more of the head.
