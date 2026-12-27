---
title: A new surface in the world needs texture, variety and an irregular edge before it goes to playtest
date: 2026-12-27
category: developer-experience
module: scripts/props (ground, resting places, shrine door and rooms)
problem_type: developer_experience
component: tooling
severity: medium
applies_when:
  - "Adding ground, a floor patch, a platform, a wall feature or a prop built from shapes in code"
  - "Painting a zone on the ground: dead ground, a green patch, worn earth, a marsh, snow"
  - "Putting a mark or a picture on a wall or floor: writing, drawings, scratches, cracks"
  - "Planning or screenshotting a new map before asking for a playtest"
symptoms:
  - "Playtest: a surface is solid or has patches with no texture"
  - "Playtest: a zone is a perfect circle, or marks are straight lines"
  - "Playtest: the texture is there but too uniform and does not look old"
  - "Playtest: a drawing looks like a poster stuck on the wall"
tags: [godot, art-direction, texture, ground-shader, playtest, props, screenshots, m5]
---

# A new surface in the world needs texture, variety and an irregular edge before it goes to playtest

## Context

In M5 this was the most repeated kind of playtest note. Surfaces built in code passed every test, then came back from Juan Pablo: the grey soil, the green patch round the resting stone, the top of that stone, the shrine's serpent, the chiseled writing, the children's drawings and the traces of the fight. Several needed two or three rounds, because the first fix answered the literal note (add a texture) and left the next one (it is the same everywhere) to be found.

## Guidance

Judge a new surface against all of these before showing it:

1. **Every face has a picture or drawn detail, the top included.** Patches and side faces count too. A flat colour reads as unfinished.
2. **A large area is never one surface.** Mix several materials that fade into each other, at more than one size. The grey ground in `scripts/props/ground.gdshader` mixes cracked earth, silt and dead grass, with blotches and strokes over them.
3. **No clean geometry on natural things.** A patch gets a ragged edge (`green_distance` in the same shader bends the circle with noise). Scratches start, stop and wander (`scripts/props/scrapes.gdshader`).
4. **Old things show age.** Moss, stains, cracks and broken pieces, not only a stone picture (`scripts/props/serpent_scales.gdshader`).
5. **A mark belongs to its wall.** Draw only the mark and let the wall's own stones show through (`scripts/props/chalk.gdshader`). Cut writing needs depth and chisel blows (`scripts/props/hidden_writing.gdshader`, with the helpers in `scripts/props/stone_relief.gdshaderinc`).

Then **look at a close screenshot of the thing**, not only the whole room: `tools/dev.sh screenshot <path.png>`. In this dim game a flat face can pass unnoticed in a small full-screen picture.

## Why This Matters

No test can see that something looks flat, so the only check is a person looking. Each miss costs a full round: change, export, playtest, note.

## When to Apply

Any new ground, zone, platform, wall feature or code-built prop. The forest, marsh and mountain chapters will add many.

For how to give a custom shader its picture and transparency, see [the shader learning](custom-shaders-on-sprites-and-cutouts-need-hand-made-texture-billboard-and-alpha.md). Blended see-through marks are painted over by the dimming, so draw marks as cutouts.

## Examples

| Playtest note | First state | What passed |
|---|---|---|
| Grey soil is solid | one grey colour | several dead materials mixed at different sizes |
| The zone round the resting place is a perfect circle | a round disc of flat green | painted grass with a ragged edge and plants |
| The stone has no texture on top | a plain slab | the stone picture, drawn much larger (`slab_texture_scale` in `config/rest.tres`) |
| The drawings look like a poster | a whole picture on the wall | only the chalk, on the wall's stones |
| The traces are straight lines | straight marks | uneven scratches with rubbed-off dust |
