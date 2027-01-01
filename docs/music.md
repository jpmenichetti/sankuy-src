# Sankuy — Music and sound

*Started 2026-12-27 · Status: the palette, the 🏡 Sankan theme and the flute sound are approved by Juan Pablo (2026-12-26 and 27). He listened to the first version on 2026-12-27: the sounds are good, but the strings' short arpeggios still felt oriental, so they are now strummed (rule 4), which he approved the same day. The Act 3 music is a proposal.*

**For Claude Code**
- This file is the reference for music and sound. M6b builds the music system, the first chapter's music and the sound effects. M6d adds the landing screen's piece and M7 the comic's. Act 2 and Act 3 pieces wait for their milestones.
- The music is ready in `assets/audio/music/`. Don't compose or replace pieces: ask for changes, or change the score (section 6).
- Volumes, fade times and which piece plays where live in `config/` or a data file, never in code.

---

## 1. Rules

1. **Silence comes first.** The player hears enemies before seeing them, so music never fills the whole space. There is no battle music against animals.
2. **Andean-inspired, and restrained.** One or two instruments at a time, a dry and close sound, no festive strumming. No copied traditional tunes and no ceremonial music.
3. **The music says what the story hides, and never explains it.** Nothing in the game comments on these ideas.
4. **The strings never play arpeggios or lone notes.** A few single notes in a row sound like a *koto*. They strum whole chords in one stroke, as a *charango* does, or play two strings together.

| Sound | Belongs to |
|---|---|
| Panpipe | 🌱 Ulun |
| A second panpipe | 👁️ Kalunuyki |
| Small plucked strings | 🏡 Sankan and its people |
| Large, soft drum, in pairs of beats | The hills breathing: 🐍 Sanki |
| Clay flute (real notes, made with Stable Audio) | The shrines, and 🐍 Sanki at the end |
| Struck stones, drips, rattles | Shrines and guardians |

## 2. The ideas behind it

- **Two pipes, one melody.** In the Andes, two players often share one melody, each with half the notes. With the pale cone, 🌱 Ulun plays alone, with gaps. With the gold cone, 👁️ Kalunuyki fills them. When the sword's eye is covered or turned to the wall, the gaps come back.
- **The missing line.** Every shrine carries the same three written lines, and the shrine melody has one phrase for each. The third starts and is broken off, like the chiselled line. It is heard whole only in 🌲 Yawalumpa.
- **He is the missing line.** The tune 👁️ Kalunuyki plays in ☀️ Nilpaumpa is that third phrase. In the shrines he answers the first two and goes quiet before the third.
- **The note that hangs.** His part never comes to rest. It does once, when he lets go (`let_go`).
- **The grey takes notes away.** The grey wood keeps only three notes of 🏡 Sankan's melody.

## 3. Pieces

"Second" is a separate layer with the same length as the main one. Both always play together, and the game fades the second in and out.

### First chapter (M6b)
| Piece | Where | Second layer |
|---|---|---|
| `sankan` | Farm, 🏡 Sankan, the river, the way home | 👁️ Kalunuyki's pipe: gold cone only |
| `nilpaumpa` | ☀️ Nilpaumpa | His own tune: once he wakes |
| `grey_wood` | The grey wood, almost bare | — |
| `siltikalun` | 🏛️ Siltikalun, with the third phrase broken | His answers |
| `guardian` | The guardian fight | More drums and rattles: from the second strike |
| `house_night` | 🌱 Ulun's house at night | His pipe: fades out as the sword turns to the wall |

| Short cue | When | Length |
|---|---|---|
| `cue_sword_wakes` | The sword's eye opens and the cone turns gold | 8 s |
| `cue_healed` | An animal is healed | 2 s |
| `cue_heart_chest` | A heart chest. Starts with Interact: the heart rises at 0.7 s and lands at 2.2 s | 3 s |
| `cue_rest` | Resting: the cone closes, then opens | 4 s |
| `cue_vision` | 🐍 Sanki's visions, with the breathing drum | 18 s |
| `cue_memory` | 👁️ Kalunuyki's memories, blurred | 18 s |

### The opening (M6d and M7)
| Piece | Where | Notes |
|---|---|---|
| `landing` | Landing screen (M6d, `m6d-title-screen.md`) | Second layer: after `has_sword`. Third layer, `landing_hills` (the breathing drum): **only after the first scale is taken** (`took:siltikalun:scale`), together with the hills |
| `intro_1_dusk` | Comic, page 1 | 🌱 Ulun's melody, slower |
| `intro_2_night` | Comic, page 2 | Clay flute. Long gaps for the drip on each frame |
| `intro_3_grey` | Comic, page 3 | 🌱 Ulun's melody loses its notes and breaks off as the leaf turns to ash. Then nothing |

- The comic pieces play once and never loop. If the player moves on early, fade in about half a second.
- The morning after the comic is silent, with only birds. `sankan` starts when the player takes control.

### Act 2 (backlog)
| Piece | Where | Notes |
|---|---|---|
| `nalliuyki` | The marsh and 💧 Nalliuyki | Each phrase is answered by its reflection, backwards and higher. The water still remembers a faint third phrase |
| `yawalumpa_forest` | The forest and 🌲 Yawalumpa | The flute has a double that is never quite in the same place |
| `yawalumpa_whole` | From the drifting wall to the end of the shrine | The three phrases complete, and steady |
| `yampumpa` | The pass and 🌙 Yampumpa | Main layer: the dark, almost empty, with stars and a far goat bell. Second layer (gold): silent while the sword's eye is covered |

The later guardians reuse `guardian` until their own milestones.

### Act 3 (proposal)
| Piece | Where | Notes |
|---|---|---|
| `ending_comic` | "The night the hills woke" | Timed to about 4 seconds per frame |
| `final_fight` | The fight and the dark | Main layer: 🌱 Ulun alone. Second layer: 👁️ Kalunuyki, only while the cone is on him, louder each time |
| `let_go` | He lets go of the sword | His tune one last time. The last note comes to rest |
| `dawn` | From the dawn to the last image | 🏡 Sankan's theme whole again: 🐍 Sanki fills the gaps |

The colors scene, up to "Now the stair", has no music.

## 4. How the game plays it (M6b)

- Layers of one piece start together and stay in step (in Godot, `AudioStreamSynchronized`). Only their volume changes.
- The second layer fades with the cone's color, over the same time.
- Loops have no gap: turn looping on. Changing place fades from one piece to the next in about 2 seconds *(detail)*.
- Pieces are already balanced with each other, on purpose: the grey wood is quieter and the guardian louder. Start with all of them at the same volume.
- While an enemy hunts 🌱 Ulun, the music drops a little, so its steps are clear *(detail: 6 dB)*.
- The guardian's own stone sounds tell the player when to strike. `guardian` has no stone sounds, so they can't be confused.
- During dialog the music drops slightly. In the pause menu it keeps playing, muffled or lower *(detail)*.
- Settings has two volumes: **Music** and **Sounds**.

**Done when**
- [ ] Each place has its music, with no gap or click when it repeats.
- [ ] 👁️ Kalunuyki's pipe comes and goes with the gold cone, always in step.
- [ ] Turning the sword to the wall leaves the melody with gaps, and a player notices it.
- [ ] A deer behind the player can be located by ear with music on.
- [ ] Music and sounds have separate volumes, and the settings are remembered.

## 5. Sound effects to generate (M6b and M7)

**Juan Pablo's part.** Paste each prompt into Stable Audio and save the best result in the `audio` folder next to the repo, with the exact name. Stable Audio has no length setting: files come out at 3 or 30 s, and the lengths below are only a guide for cutting. The best parts are cut into `audio/ready/` (several takes: `name_1.wav`, `name_2.wav`), and the originals stay untouched. If the content filter blocks a prompt, describe the sound with a tool instead of a weapon. Claude Code trims it, evens the volume and copies it to `assets/audio/`. The game already prefers a file there over its built-in sound.

`text_tick` and `ulun_hurt` stay as they are, unless they bother you in the playtest.

### For M6b (31 sounds)
All 31 are recorded and in the game (2026-12-31). The sun carvings use `eye_open` when they wake. Files in `audio/ready/` win over the originals in `audio/`.

| File | Length | Prompt |
|---|---|---|
| `deer_hoof.wav` | 2 s | `Sound effect: one single deer hoof step on dry forest soil and dead leaves. Close, dry, natural recording. No music, no voices.` |
| `deer_snort.wav` | 3 s | `Sound effect: one short, tense snort from a large deer, breathy and rough. Close, dry, natural recording. No music, no roar.` |
| `deer_crash.wav` | 3 s | `Sound effect: heavy antlers crash once into a thick tree trunk, wood crack, a few leaves fall. Close, dry, natural recording. No music.` |
| `deer_hit.wav` | 2 s | `Sound effect: one soft, dull impact on thick fur with a faint metallic ring. Short, not violent, no blood. No music, no voices.` |
| `deer_heal.wav` | 4 s | `Sound effect: dry ash blows away in a soft breath of air, with a faint warm shimmer. Gentle, short. No music, no melody.` |
| `sword_swing.wav` | 2 s | `Sound effect: one quick swing of an old bronze sword through the air, soft whoosh with a very faint ring. Dry, close. No impact, no music.` |
| `rumble.wav` | 6 s | `Sound effect: a deep, short earth tremor heard from the surface, low rumble, small stones rattle, then it settles into silence. No music, no explosion.` |
| `stone_scrape.wav` | 5 s | `Sound effect: a heavy stone slab slides slowly over stone and stops with a dull thud, then silence. Underground, dry, close. No music.` |
| `guardian_turn.wav` | 4 s | `Sound effect: a huge stone statue turning slowly, continuous stone grinding on stone with small grit falling, steady level from start to end, no pause, no stop, suitable for looping. Close, heavy. No music, no voice.` |
| `guardian_step.wav` | 3 s | `Sound effect: one very heavy stone footstep in shallow water, deep thud and a small splash. Large stone room. No music.` |
| `guardian_hit.wav` | 3 s | `Sound effect: a bronze chisel taps a cracked block of thick stone, sharp metallic clink and small pebbles falling. Single taps, repeated a few times with long silences between. Dry, close. No music.` |
| `shield_ring.wav` | 2 s | `Sound effect: a bronze bar taps hard solid stone and bounces off, dull metallic ring. Single taps, repeated a few times with long silences between. Dry, close. No music.` |
| `guardian_raise.wav` | 2 s | `Sound effect: one short, tense stone scrape rising quickly in pitch and loudness for one second, then a sudden stop. Repeated a few times with long silences between. Close, dry. No continuous grinding, no low rumble, no music, no voice.` |
| `guardian_blow.wav` | 2 s | `Sound effect: a huge heavy stone slab drops onto a stone floor, deep crack, small chips scattering. Single drops, repeated a few times with long silences between. Large stone room. No music.` |
| `seal_break.wav` | 6 s | `Sound effect: a large round stone seal cracks and breaks open, then water rushes out and calms down. Underground stone room. No music, no explosion.` |
| `water_clears.wav` | 2 s | Three rising notes of `heart_chime`, chosen by Juan Pablo after the first playtest. Use `audio/ready/water_clears.wav` (the earlier bubbles are kept as `audio/listen/scale_old_bubbles.wav`) |
| `bucket.wav` | 3 s | `Sound effect: a wooden bucket dips into a small river, fills, and is lifted out dripping. Outdoors, close. No music.` |
| `chest_open.wav` | 4 s | `Sound effect: an old wooden chest rattles twice, then the lid creaks open and lands softly. Dry, close. No music, no chime.` |
| `stream_loop.wav` | 30 s | Made with code: a lively brook. Use `audio/ready/stream_loop.wav`, chosen by Juan Pablo |
| `wood_wind_loop.wav` (its stand-in sounded like a second river; the wood plays the new one, listed in `ambience` in `levels/wood.json`) | 45 s | Made with code: very faint low air and three distant branch creaks. Use `audio/ready/wood_wind_loop.wav`, approved by Juan Pablo |
| `laughter.wav` (the longer take is in: 3.3 s, starting as the picture appears) | 5 s | `Sound effect: a group of about ten happy young children giggling and laughing out loud together, bright clear voices, continuous laughter from start to end, playful, close, in a stone room with a short echo. No words, no adults, no crying, no music.` |
| `statue_scrape.wav` | 3 s | `Sound effect: several stone statues move slightly at the same time, one short dry scrape of stone on stone, then silence. Large stone room, behind the listener. No music, no voices.` |
| `heart_chime.wav` | 3 s | `Sound effect: one small, warm, soft chime, like a tiny clay bell, with a gentle fade. Close and quiet. One single note, no melody, no music.` |
| `heart_tick.wav` | 1 s | `Sound effect: one very short, soft, warm wooden tap with a faint clay ring. Close, dry. One single tap, no music.` |
| `eye_open.wav` (new after the first playtest) | 1.6 s | Recorded, in `audio/ready/`: an eye of the shrine door lights up |
| `eye_shut.wav` (new) | 0.8 s | Recorded, in `audio/ready/`: an eye goes out |
| `pillar_sink.wav` (new) | 2.2 s | Recorded, in `audio/ready/`: the fallen pillar sinks, with its thud at 1.55 s |
| `step_grass.wav` (Ulun's steps on grass; three single steps cut into `audio/ready/step_grass_1.wav` to `_3` alternate) | 2 s | `Sound effect: one single soft footstep of a light young person in cloth shoes on short grass. Close, dry, very short. No music, no voices.` |
| `step_earth.wav` (Ulun's steps on paths, fields and grey ground; three single steps cut into `audio/ready/step_earth_1.wav` to `_3` alternate) | 2 s | `Sound effect: one single soft footstep of a light young person in cloth shoes on dry packed earth. Close, dry, very short. No music, no voices.` |
| `step_stone.wav` (Ulun's steps on the ruins, the shrine and stepping stones; three single steps cut into `audio/ready/step_stone_1.wav` to `_3` alternate) | 2 s | `Sound effect: one single soft footstep of a light young person in cloth shoes on a flat stone floor in a large stone room. Close, dry, very short. No music, no voices.` |
| `step_wood.wav` (Ulun's steps on the house floor; three single steps cut into `audio/ready/step_wood_1.wav` to `_3` alternate) | 2 s | `Sound effect: one single soft footstep of a light young person in cloth shoes on an old wooden floor, a slight hollow knock. Close, dry, very short. No music, no voices.` |

**Replaced after the first playtest** (the files in `audio/ready/` are the ones in the game, not the prompts above): `water_clears`, `statue_scrape`, `guardian_hit` (now two takes, `guardian_hit_1` and `guardian_hit_2`) and `wood_wind_loop` (almost no air, four distant branch creaks).

**Note for Claude Code:** `cue_heart_chest` and `cue_rest` cover the same moments as `heart_chime` and `heart_tick`. Don't play both on top of each other at full volume: try the cue with the quiet tick, and ask Juan Pablo. `heart_chime` is also heard when Ulun takes the 💠 scale.

**Notes for the M6b plan:**
- **Looping:** the game turns looping on only for its built-in sounds. The recorded `guardian_turn`, `stream_loop` and `wood_wind_loop` need it too, and so do the music pieces that repeat. `guardian_turn` repeats for as long as the guardian turns, and its silence tells the player when to strike, so the recording must have no pause.
- **Takes:** some sounds have several numbered takes in `audio/ready/`. The game alternates between them.
- **Volumes:** the levels in `config/sound.tres` were set for the built-in sounds. Adjust them as the recordings arrive.

### For M7
| File | Length | Prompt |
|---|---|---|
| `dusk_loop.wav` | 30 s | `Ambient recording: evening on a small farm, soft wind over fields, a few quiet crickets. No birds, no music, no people, constant level, suitable for looping.` |
| `drip.wav` | 3 s | `Sound effect: one single water drop falls into deep dark water, clear plop and a short echo. Inside a stone well. No music.` |
| `leaf_ash.wav` | 4 s | `Sound effect: one dry leaf slowly crumbles into ash, very quiet, close, delicate crackle that fades to nothing. No fire, no music.` |
| `morning_birds.wav` | 30 s | `Ambient recording: early morning in a small valley, a few birds far away, very light air. No insects, no music, no people, constant level.` |

## 6. The score

- `tools/music/compose.py` holds every note and builds all the files. `tools/music/README.md` explains how to run it.
- The clay flute uses single notes cut from two Stable Audio samples made by Juan Pablo (`stableaudio-3` and `stableaudio-4`, 2026-12-27), kept in `tools/music/flute/`.
- Stable Audio's [licensing page](https://kb.stability.ai/knowledge-base/stable-audio-commerical-and-usage-licensing), checked 2026-12-27, allows commercial use on every plan, use in video games, and distributing the audio. Check it again before publishing the game.
- The panpipes, strings and drum are made by the script. They can be replaced by better sounds later without changing the notes.
