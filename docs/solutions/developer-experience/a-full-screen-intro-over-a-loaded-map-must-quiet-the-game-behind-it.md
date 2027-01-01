---
title: A full-screen intro over a loaded map must tell the game behind it to stop, and to start again
date: 2027-01-01
category: developer-experience
module: scripts/game.gd, scripts/ui/comic.gd
problem_type: developer_experience
component: tooling
severity: medium
applies_when:
  - Playing the comic again, such as for an ending (M11)
  - Adding any full-screen sequence that covers a map already loaded and running
symptoms:
  - The map's background sounds play under the intro
  - Music from the intro lingers after skipping it
  - The screen can stay black after the intro ends
root_cause: logic_error
tags: [godot, comic, intro, cutscene, overlay, handover, skip, ambience, fade, pause]
---

# A full-screen intro over a loaded map must tell the game behind it to stop, and to start again

## Context

The comic (M7) plays over the farm, which is loaded first so that its last frame can open onto it with no pause. Covering the screen stops nothing: `comic.gd` draws and swallows input, and the game underneath carries on until it is told not to.

## Guidance

The host owns all of this. Reusing `comic.gd` brings none of it along, and the tests in `tests/test_comic_flow.gd` cover only the New game path onto the farm.

- **Sound:** empty the map's `Ambience` while the intro is up, and give it back at the end.
- **Input and movement:** gate Pause, walk and scene skipping, Ulun's physics, the menu, quiet-time checks and the HUD. In `game.gd` these ask `comic != null` or `_comic_covers()`.
- **The skip ends everything in one call.** `comic.gd` emits `morning` and then `finished` before returning, so on the next frame `comic` is already null. Anything needed after that (the short music fade) has to be kept in the host when the intro starts.
- **Anything the intro sets, something must unset on every path.** The host turns `Hud/Fade` black and only the farm's opening lifts it. A farm file without a start look has no opening, so the host lifts it itself.

## How to find this kind of problem

Skip the intro as well as letting it run, and listen during it. Headless tests cannot see the shaders, so look at screenshots too (`tools/dev.sh screenshot <png> --new-game --comic=<seconds>`; the capture happens a few seconds after the time asked for).
