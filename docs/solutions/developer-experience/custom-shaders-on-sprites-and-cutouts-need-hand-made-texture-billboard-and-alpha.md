---
title: A custom shader on a sprite or cutout needs its texture, its billboard and its transparency done by hand
date: 2026-12-25
last_updated: 2026-12-31
category: developer-experience
module: scripts/npc/villager_recolor.gdshader, scripts/props/sun_carving.gdshader, scripts/props/tree_crown.gdshader, scripts/spirit/spirit.gdshader, systems/vision/person.gdshaderinc, systems/vision/person_soft.gdshader, systems/vision/person_picture.gd
problem_type: developer_experience
component: tooling
severity: medium
applies_when:
  - Giving an AnimatedSprite3D or Sprite3D a ShaderMaterial (recolor, tint, fade)
  - Writing a spatial shader for a flat picture that stands in or lies on the world (carving, plant, leaf, ghost)
  - A shader's picture shows up white, invisible, or squashed at 45 degrees
  - Adding any see-through material or effect to the world, with or without a custom shader
  - Blurring a picture, or changing what draws a villager or deer
symptoms:
  - Villagers drew as white rectangles after being given a recolor shader
  - Villagers looked narrow and front-on, as if seen from the side, even though the right walking picture was chosen
  - A carving and tree crowns that wrote a blended ALPHA were not drawn over opaque geometry at all
  - A recolor left green blotches on some walk frames
  - "Particles or a flat mark with a blended material are invisible in the game, with no error"
  - "Changing a sprite's scale.x does nothing on characters that use a custom shader"
  - A see-through figure set to 0.5 looks about 70 percent solid over dark ground
  - A blurred person looked pixelated rather than blurred
  - A blurred recolored villager had a green fringe
root_cause: wrong_api
tags: [godot, shader, blur, sprite3d, billboard, alpha-scissor, alpha-hash, render-priority, post-process, particles, recolor, m4c, m4d, m4e]
---

# A custom shader on a sprite or cutout needs its texture, its billboard and its transparency done by hand

## Context

During M4c three separate things looked like art or logic bugs and were really the same trap: the engine does several jobs for a plain sprite that it stops doing once `material_override` is a `ShaderMaterial`. Each cost a playtest round to find. Observed on Godot 4.8, with the Forward+ renderer and the fixed orthographic camera this game uses. (The alpha finding is what we saw here, not a documented engine rule.)

## Guidance

1. **The sprite does not hand its picture to your shader.** Declare `uniform sampler2D texture_albedo` and set it yourself from the sprite's current frame. Skip this and the quad is white. For people, `PersonPicture.update` in `person_picture.gd` does it every frame.
2. **The sprite stops billboarding.** `billboard = BILLBOARD_FIXED_Y` only works through the built-in material. Put the equivalent in the shader's `vertex()` (for people, `person.gdshaderinc`; `villager_recolor.gdshader` has the same line). Without it the picture is a flat card in the world: against this game's 45 degree camera it looks about 30 percent too narrow and shows its front picture "on the diagonal". Compare against Ulun in a screenshot; he is the reference.
   **Copy the scale too.** `INV_VIEW_MATRIX[0]` has length 1, so a billboard built from it ignores the node's `scale.x`. The crowd silently lost its bob's widening this way until M4e needed `scale.x` to narrow pictures. Multiply that column by `length(MODEL_MATRIX[0].xyz)`. A test that reads `sprite.scale` passes either way; only a picture shows it, so measure one (`tools/dev.sh widths <path.png>` prints drawn widths; it draws villagers without `PeopleReveal`, so check the person shaders with a game screenshot).
3. **Blended materials are painted over by the dimming.** This applies to shaders and to `StandardMaterial3D` with `TRANSPARENCY_ALPHA`. The vision effect (`systems/vision/vision_post.gdshader`) is a quad over the whole picture, at draw priority 0, that redraws it from `screen_texture`; a blended material drawn before it disappears. Pick by what the thing should look like:
   - **Part of the world, so dimmed with it** (plants, carvings, dust, flakes, soil marks): a cutout. `ALPHA_SCISSOR_THRESHOLD = 0.5`, or for soft fading `ALPHA_HASH_SCALE = 1.0` in a shader and `TRANSPARENCY_ALPHA_HASH` on a material, which dithers.
   - **A signal that stays on top, not dimmed** (deer fog, daze stars, the sword's arc): keep it blended and set `render_priority` above 0, as `FOG_RENDER_PRIORITY` does.

   An earlier version of this note said blended `ALPHA` "was not drawn over opaque geometry", without the cause, and the same mistake came back in M4d with the ash and dust effects.
4. **Recolor by hue, never by distance from one key color.** Artists shade a flat key color with darker folds and olive edges. A distance test missed them, and they flashed on some walk frames only. Compare hue (about 50 degrees either side) with a minimum saturation (`crowd_recolor.gd`, mirrored in `villager_palette.gdshaderinc`, which both the villager and the person shaders include). Scan every frame of every picture with the real function when widening the band; the worst frames are not the standing ones.

5. **Half see-through is not `ALPHA = 0.5`.** Blending happens in linear light, so a pale figure over dark ground looks far more solid than its number. `spirit.gdshader` uses `pow(opacity, 1.5)`, chosen by eye in the dark ruins and the daylit village, so that 0.5 in `config/spirit.tres` looks like about half. Check any see-through thing against both.

6. **A person's material is replaced at run time.** `villager.gd` still gives a recolored villager `villager_recolor.gdshader`, but `PeopleReveal` then has `PersonPicture` replace it with `person_sharp.gdshader` and add a blended soft copy as a child sprite. Editing the villager shader alone changes nothing in the game once that runs. `PersonPicture` takes any `ShaderMaterial` it finds on a person's sprite to be the recolor one, so another custom material there would be lost.

7. **A blur is many taps in the shader, not a shrunken picture.** Shrinking a picture and letting the filter stretch it back looked pixelated in playtest. `person_soft.gdshader` takes a round, bell-weighted spread of taps over a moderately small copy, weighting colors by alpha so the empty canvas adds no dark edge. A recolored picture is recolored **tap by tap**, reading a nearest-sampled copy: blurring first mixes the key color with its surroundings and leaves a fringe the hue test misses. Shrinking is still right where no detail is wanted at all (the shape left where someone was last seen).

## Why This Matters

These look like art problems ("the villager picture is wrong") but live in the shader. Several playtest rounds went into guessing at pictures and animation choice before a screenshot beside Ulun showed the cause.

## When to Apply

- Any new shader on a sprite or quad
- Before blaming a picture, check the picture is bound, the quad faces the camera, and the alpha is a cutout
