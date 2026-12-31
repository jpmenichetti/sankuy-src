# Asset request: app_icon
Status: done               # requested / received / done
Kind: ui                     # character / texture / ui
Used in: M6 (icon of the final Mac .app)
Files to save in assets/incoming/:
  - app_icon.png

Chosen by Juan Pablo on 2026-12-23, over a close-up of the serpent's eye and a portrait of Ulun. The image is already in `assets/incoming/`.

Notes for Claude Code:

- Don't use the import tool's output for the icon. `Kind: ui` is only there because the tool has no icon kind: it shrinks images to 256 px and adds padding, which is right for UI icons but not for this one. Work from a copy of `assets/incoming/app_icon.png`.
- The image is a full square, 1254×1254, with square corners. The Mac icon needs the rounded shape: on a 1024×1024 transparent canvas, center the art at 824×824 with rounded corners (radius about 185).
- `tools/make_icon.gd` does this and writes `assets/ui/app_icon.png`. Run it again if the art changes.
- Then set it as `application/icon` in `export_presets.cfg` (macOS) and as `config/icon` in `project.godot`.
- The background was brightened from dark green to jade after generating, so the icon keeps its shape on a dark Dock. The prompt below already asks for the brighter color.

## Prompt 1 — app_icon.png
Attach the approved sword (`nilpauyki_awake.png`) rotated 45° clockwise as one piece, enlarged, with the eye stone in the center, on a flat green background. Don't attach the upright sword: the image tool then tilts the blade but leaves the eye and crossguard level.
```
Redraw the sword in the attached image as finished app icon artwork. Keep the same design, colors, outline style, position and angle. The whole sword is one rigid object rotated 45 degrees, exactly as in the attached image.
Important: the eye is tilted together with the sword. The slit pupil is parallel to the blade and points to the top right corner. The two corners of the eye point to the top left and the bottom right. The crossguard also runs from the top left to the bottom right, at a right angle to the blade. Do not straighten or level the eye or the crossguard.
Cute stylized 2D game art, chunky simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left. Readable at 32 pixels.
Make the round eye stone a little larger than in the attached image, exactly in the center, and the brightest point. The end of the grip runs off the bottom left corner, so the round pommel is not visible. The blade runs off the top right corner. Background: simple medium jade green (#167A48) with a soft warm golden glow around the eye stone.
Square 1:1 image. The artwork fills the whole square to all four edges, with square corners. No rounded corners, no frame, no border, no device mockup, no text, no letters, no logo, no watermark.
```
