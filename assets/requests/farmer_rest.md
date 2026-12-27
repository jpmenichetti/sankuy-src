# Asset request: farmer_rest
Status: done                # requested / received / done
Kind: character              # character / texture / ui / illustration
Used in: M5, round 1 (Ulun at the resting places and in his bed)
Files to save in assets/incoming/:
  - farmer_rest.png

Why: to rest, Ulun sits down and closes his eyes. One picture is used everywhere.

Notes for Claude Code:

- The picture already exists in `assets/incoming/` as `Granjero sentado descansando.png`. Make a **copy** of it named `farmer_rest.png` and import the copy. Never rename or change the original.
- Every character picture is scaled to fill its canvas, so a sitting Ulun would come out as tall as a standing one. Set his sitting height in `config/rest.tres`.
- The prompt below is only for making it again.

## Prompt 1 — farmer_rest.png
Attach `farmer_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (dot eyes, tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, feet touching the bottom edge, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference image, identical design, outfit, colors and proportions. Only the pose changes.
He sits on the ground with his legs crossed, his hands resting on his knees and his eyes closed. Calm and tired. Front view facing the viewer. Square image.
```
