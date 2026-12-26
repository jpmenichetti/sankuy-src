---
title: The first sound after a quiet moment freezes the game on macOS, and a looped clip with loop_end set to its length clicks
date: 2026-12-26
category: developer-experience
module: scripts/audio/placeholder_sounds.gd, scripts/game.gd
problem_type: developer_experience
component: tooling
severity: medium
applies_when:
  - A playtester reports a short freeze or stutter that only happens sometimes
  - Adding a looped sound built in code (ambience, music, a keep-alive)
  - Removing or replacing the SoundKeepAwake player
symptoms:
  - "A line of dialog starts typing, stops for a moment, then carries on"
  - A click once a second from a loop that is meant to be silent
root_cause: wrong_api
tags: [godot, audio, stall, hitch, macos, audiostreamwav, loop-end, click, dialog]
---

# The first sound after a quiet moment freezes the game on macOS, and a looped clip with loop_end set to its length clicks

## Context

A playtest found some dialog lines pausing about half a second just after they started. It looked like a text or font problem. It was the typing tick: after a few seconds with no sound, `AudioStreamPlayer.play()` blocked the main thread while the output woke up. Measured on Godot 4.8 with MacBook Air built-in speakers: usually 225 to 260 ms, about 30 ms in some runs. Other output devices were not measured.

The first fix, a looping silent clip, removed the stall and added a click.

## Guidance

1. **Keep one silent loop playing** (`SoundKeepAwake` in `game.gd`). With it, `play()` took 0 ms in the same test.
2. **`AudioStreamWAV.loop_end` is the last sample the loop plays, so use `samples - 1`.** With `loop_end = samples`, the mixer played a short burst of junk at every restart (53 non-silent samples in 6 seconds, peak 0.37). A clip being all zeros does not prove the output is silent.

## How to find this kind of problem

- A pause in typed text: log the worst frame time per line and the character it happens at. The stall always came at character 3, which is the first tick (`tick_every_characters = 3`), not at a name's emoji. Wait several seconds between lines: lines 2 seconds apart did not stall, lines 6 seconds apart did.
- Whether a sound is really silent: add an `AudioEffectCapture` to the master bus in a windowed run and count samples above zero.

## What guards it

`tests/test_game_scene.gd` checks that the silent loop is playing, and `tests/test_placeholder_sounds.gd` checks that it ends inside its samples. A new looped clip is not covered by either, and no headless test can hear a stall or a click.
