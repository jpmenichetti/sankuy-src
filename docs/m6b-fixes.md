# Sankuy — M6b fixes · v1

*Last updated: 2026-12-31 · Status: every point comes from Juan Pablo's M6b playtest (2026-12-31), and he approved the new sounds by ear. Part of M6b: finish it before M6c.*

**For Claude Code**
- New numbers go in `config/`.
- Items marked *(detail)* are Claude's suggestions that Juan Pablo hasn't tested yet. They can be tuned.
- Causes come from reading the code and measuring the files. None was reproduced in the running game, so confirm each one first.
- The approved sounds are in `../audio/ready/`. Run `tools/dev.sh sounds` after connecting the new names (point 4).
- No dialog changes.

---

## 1. Music starts at 5

Both volumes start at 10 (`MOST` in `settings_store.gd`).

- With no settings file, **Music starts at 5** and Sounds stays at 10.
- A settings file that already exists keeps its values. To check this point, delete it or use another file.

## 2. The river is too loud

`stream_loop_volume_db` went from -22 to -13 when the recording arrived.

- Lower it by about 6 dB, to about -19 *(detail)*. It is heard by the river, in the wood and in 🏛️ Siltikalun: check all three.

## 3. Two water sounds in the grey wood

Seen: two water sounds at the same time. The wood plays `stream_loop` and `wood_wind_loop`. The likely cause is the first wind, which was low noise almost as loud as the stream, so it sounded like a second river.

- `wood_wind_loop.wav` was replaced: now almost no air, and four distant branch creaks in 45 s. Import it again.
- Set `wood_wind_loop_volume_db` so that away from the water only the creaks are noticed *(detail)*.
- Confirm that only one `stream_loop` plays after walking from the river to the wood and back.

## 4. The shrine door: the discs and the pillar

Seen: no sound when a disc lights up or goes out, and none when the pillar goes down.

Cause: `door_puzzle.gd` does play `stone_scrape`, but at -13.5 dB, and that recording is very quiet during its first second.

Three new sounds. Add them to `NAMES` in `placeholder_sounds.gd`, to `ONCE` in `tools/sounds.py`, and give each one a volume in `sound_config.gd` and `config/sound.tres`:

| Sound | When | Length |
|---|---|---|
| `eye_open` | An eye of the door lights up | 1.6 s |
| `eye_shut` | An eye of the door goes out | 0.75 s |
| `pillar_sink` | The pillar goes down. Start it with the movement: its thud, at 1.55 s, matches `pillar_sink_seconds` (1.6) | 2.2 s |

- They must be clearly heard over the ☀️ Nilpaumpa music.
- The press of the floor button and the opening of the jaws keep `stone_scrape`. Check that it can be heard there, and in its other uses: the sealed walls, the shrine rooms and the sword leaning in the house at night. Its volume may need to go up.

## 5. The statues in the watching hall

Seen: the sound when they turn doesn't resemble rock.

- `statue_scrape.wav` was replaced: short, uneven drags of stone that stop with a thud (1.1 s). Import it again and set its volume, now -14.5 dB.

## 6. Hitting the guardian

Seen: the hits don't sound good. The first takes were only a thin clink.

- `guardian_hit_1.wav` and `guardian_hit_2.wav` were replaced: a heavier blow, a crack and falling bits. Import them again and check their volume.

## 7. The children's laughter

Seen: at first it wasn't heard. It plays now, but it is short and hard to recognize.

- The recording lasts about 2 s, and so does its phase (`memory_laughter_seconds`, 1.8). Its volume is still the old stand-in's (-9 dB).
- **Raise it** by about 5 dB *(detail)*. It must be heard clearly over `cue_memory`.
- **Give it more time:** `memory_laughter_seconds` to about 3 *(detail)*. The laughter may go on, fading, while the picture comes into focus.
- Juan Pablo will generate a longer recording with the prompt below. This point is finished when it arrives. The rest doesn't wait for it.

`laughter.wav`
```
Sound effect: a group of about ten happy young children giggling and laughing out loud together, bright clear voices, continuous laughter from start to end, playful, close, in a stone room with a short echo. No words, no adults, no crying, no music.
```

## 8. Ulun looks blurry when he goes back to sleep

*Not a sound problem.*

Seen: in the last scene, the second time he lies down, he looks blurry.

Likely cause: a side effect of M5e. At night the cone comes from the leaning sword (`game.vision.target = sword` in `home_night.gd`). The first time, the sword points at the bed, so he is inside the cone. The second time its eye faces the wall, so the bed is outside the cone, and everything outside it is blurred. His sleeping picture belongs to the bed (`Asleep` in `resting_place.gd`), so it is blurred with the room.

- **Ulun is always sharp**, inside or outside the cone, also while he sleeps.
- *(detail)* The rest of the room stays soft and pale: it shows that the sword no longer looks at him. If a sharp Ulun looks pasted onto a blurry bed, keep the bed sharp too.
- Check the first time he lies down as well.

## Waiting for Juan Pablo

- **The scale:** he heard the same sound when the guardian is hit and when the scale is cleansed. The code uses different ones there (`guardian_hit` and `water_clears`). The small bubbles of `water_clears` may sound like falling pebbles. Listen to it again with the new guardian hits before changing anything.
- **Music on the title screen:** he noticed there is none. The plan adds it in M6d, and it stays there unless he asks to move it forward.

## Done when

- [ ] With no settings file, Music starts at 5 and Sounds at 10.
- [ ] The river can be heard without covering the music or the enemies' steps.
- [ ] In the grey wood, only one sound is heard as water.
- [ ] Each disc is heard when it lights up and when it goes out, and the pillar when it goes down, landing with its thud.
- [ ] The statues and the guardian's hits sound like stone.
- [ ] Someone new recognizes children laughing in the memory.
- [ ] Ulun is sharp both times he lies down.
- [ ] `music.md`, section 5, lists the three new sounds and says which ones were replaced.

**Start with:** `/ce-plan M6b fixes (docs/m6b-fixes.md)`
