---
title: A sound that repeats all the time sits far below the one-off sounds, whatever the loudness measurement says
date: 2026-12-31
category: developer-experience
module: audio (config/sound.tres, scripts/player/ulun.gd footsteps)
problem_type: developer_experience
component: tooling
severity: medium
applies_when:
  - "Adding a sound that plays again and again while the player does something ordinary: footsteps, breathing, a tick, a creak, rowing, climbing"
  - "Setting a volume in config/sound.tres by comparing it with another sound's measured loudness"
  - "Choosing volumes for new recordings before a playtest"
symptoms:
  - "Playtest: the footsteps are too loud"
  - "Playtest: still too loud, after a first reduction"
tags: [audio, volume, footsteps, sound-levels, playtest, m6b]
---

# A sound that repeats all the time sits far below the one-off sounds, whatever the loudness measurement says

## Context

In M6b Ulun got footsteps, one every `footstep_noise_interval` (0.4 s, `config/deer.tres`) while walking. Their volumes were first set by measuring the loudest moment of each recording and placing the steps a little under the deer's hoof, a sound of the same kind. Every test passed. Juan Pablo played it and said the footsteps were too loud, then, after one reduction, still too loud.

The volumes in `config/sound.tres`, in dB, in order:

| Ground | First (measured) | Second | Approved |
|--------|------------------|--------|----------|
| grass  | -16   | -22   | -30   |
| earth  | -11.5 | -17.5 | -25.5 |
| stone  | -9    | -15   | -23   |
| wood   | -11   | -17   | -25   |

The approved level is 14 dB under the measured one.

## Guidance

- Treat a sound that repeats constantly as background, not as an event. Start it far under the one-off sounds. `tools/sounds.py` peak-levels every one-off recording to the same height (`PEAK_DB`), so the numbers in `config/sound.tres` compare roughly: the approved footsteps sit around -23 to -30, while a sword swing, a hoof or a guardian's step sit between +2 and -9.
- A loudness measurement is good for matching the takes of one sound, or the four grounds with each other. It does not say how loud a repeating sound should be next to the rest of the game, because it measures one hit and the player hears hundreds.
- When a playtest says a repeating sound is too loud, take a large step (8 dB worked, 6 dB did not).
- Put it on the list of things to listen for in the playtest. Tests cannot judge it.

## Why This Matters

The measured level looked reasonable on paper and cost two playtest rounds. The same method would give the same answer for the next repeating sound.

## When to Apply

To any new repeating sound, such as those a later chapter adds. It does not apply to one-off cues, which should be heard clearly, or to loops of ambience, which `tools/sounds.py` levels by their average (`LOOP_RMS_DB`).

## Examples

Before: "a footstep should be a bit quieter than a hoof", so `step_stone_volume_db = -9.0`.

After: "a footstep is heard all the time, so it should barely be noticed", so `step_stone_volume_db = -23.0`.
