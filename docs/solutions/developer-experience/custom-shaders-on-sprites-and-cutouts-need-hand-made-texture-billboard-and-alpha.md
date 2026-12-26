---
title: A custom shader on a sprite or cutout needs its texture, its billboard and its transparency done by hand
date: 2026-12-25
category: developer-experience
module: scripts/npc/villager_recolor.gdshader, scripts/props/sun_carving.gdshader, scripts/props/tree_crown.gdshader
problem_type: developer_experience
component: tooling
severity: medium
applies_when:
  - Giving an AnimatedSprite3D or Sprite3D a ShaderMaterial (recolor, tint, fade)
  - Writing a spatial shader for a flat picture that stands in or lies on the world (carving, plant, leaf, ghost)
  - A shader's picture shows up white, invisible, or squashed at 45 degrees
symptoms:
  - Villagers drew as white rectangles after being given a recolor shader
  - Villagers looked narrow and front-on, as if seen from the side, even though the right walking picture was chosen
  - A carving and tree crowns that wrote a blended ALPHA were not drawn over opaque geometry at all
  - A recolor left green blotches on some walk frames
root_cause: wrong_api
tags: [godot, shader, sprite3d, billboard, alpha-scissor, alpha-hash, recolor, m4c]
---

# A custom shader on a sprite or cutout needs its texture, its billboard and its transparency done by hand

## Context

During M4c three separate things looked like art or logic bugs and were really the same trap: the engine does several jobs for a plain sprite that it stops doing once `material_override` is a `ShaderMaterial`. Each cost a playtest round to find. Observed on Godot 4.8, with the Forward+ renderer and the fixed orthographic camera this game uses. (The alpha finding is what we saw here, not a documented engine rule.)

## Guidance

1. **The sprite does not hand its picture to your shader.** Declare `uniform sampler2D texture_albedo` and set it yourself from `_sprite.sprite_frames.get_frame_texture(animation, frame)` on both `frame_changed` and `animation_changed` (`villager.gd`, `_sync_recolor_picture`). Skip this and the quad is white.
2. **The sprite stops billboarding.** `billboard = BILLBOARD_FIXED_Y` only works through the built-in material. Put the equivalent in the shader's `vertex()` (see `villager_recolor.gdshader`). Without it the picture is a flat card in the world: against this game's 45 degree camera it looks about 30 percent too narrow and shows its front picture "on the diagonal". Compare against Ulun in a screenshot; he is the reference.
3. **Do not rely on blended `ALPHA`.** A spatial shader that only writes `ALPHA = something` was not drawn over opaque geometry here (the sun carving and tree crowns vanished). Use a cutout: `ALPHA_SCISSOR_THRESHOLD = 0.5` (carving, villagers, crop plants), or for a fade `ALPHA = 1.0 - fade; ALPHA_HASH_SCALE = 1.0;` which dithers (tree crowns). `StandardMaterial3D.transparency` on the geometry still fades normally (house roofs, before they were switched off).
4. **Recolor by hue, never by distance from one key color.** Artists shade a flat key color with darker folds and olive edges. A distance test missed them, and they flashed on some walk frames only. Compare hue (about 50 degrees either side) with a minimum saturation (`crowd_recolor.gd`, mirrored in the shader). Scan every frame of every picture with the real function when widening the band; the worst frames are not the standing ones.

## Why This Matters

All four look like art problems ("the villager picture is wrong") but live in the shader. Several playtest rounds went into guessing at pictures and animation choice before a screenshot beside Ulun showed the cause.

## When to Apply

- Any new shader on a sprite or quad
- Before blaming a picture, check the picture is bound, the quad faces the camera, and the alpha is a cutout
