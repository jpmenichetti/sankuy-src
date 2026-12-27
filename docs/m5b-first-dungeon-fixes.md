# Sankuy — First dungeon fixes (M5b) · v1

*Last updated: 2026-12-27 · Status: **approved by Juan Pablo** (2026-12-27). This file is the reference for M5b: his observations from the M5 playtest. Built after M5 and before M6, in three rounds, with a playtest after each.*

**For Claude Code**
- Where this file and `story-draft.md` or an older plan disagree, this file wins.
- The dialog in section 2 is approved word for word. `dialog-intro.md` and `dialog-siltikalun.md` already have it, but `dialog/` doesn't. Until round 1 updates `dialog/`, `tests/test_dialog_matches_approved.gd` fails for `ruins_entrance`, `ruins_statues_after` and `village_kalnal_after`. That is expected; fix it first.
- "Now" describes the code at the end of M5 (commit `ef3cf7a`). It comes from reading the code, not from measuring the running game.
- New numbers go in `config/`. New scene and flag names are suggestions.
- Items marked *(detail)* are Claude's suggestions that Juan Pablo hasn't tested yet. They can be tuned.
- Read `docs/solutions/` first, above all the notes on new surfaces and on custom shaders.

---

## 1. The points

### Round 1 — Fixes and dialog

**1. The game freezes when the stairs open.**
Now: setting `stairs_open` changes the map's exits, so `_refresh_exits` in `game.gd` rebuilds the whole farm in one frame. This is the likely cause, not a measured one.
- Measure the worst frame first, in a windowed run, and note the number.
- Then change only what the stairs need, or prepare the new map before the tremor. The shake must run without a pause.
- The shrine door, and any other flag that changes an exit during play, goes through the same rebuild. Measure and fix those too.

**2. The entrance talks about things that can't be seen.**
Now: the sun carving is more than 20 tiles from the entrance and the cone reaches 8. The serpent panels are small (0.7 × 0.5 tiles) and placed at random.
- Put one large serpent carving on the wall beside the entrance, always there, inside the cone when Ulun arrives. Use the existing `serpent_carving.png`.
- The entrance line mentions only serpents.
- Ulun mentions the sun in a new scene, `ruins_sun_seen`, the first time his cone finds it. It plays only **before** he has the sword; otherwise it would collide with the carving opening.

**3. The broken statues scene plays too soon after the secret door.**
Now: its trigger is right beside the door the carving has just opened, so two conversations run together.
- Move `ruins_statues_after` to about halfway along the hidden corridor, well before `ruins_call_to_shrine`. There must be a clear stretch of silent walking before and after it.
- He no longer turns back to look at the statues; the first line changes to match.

**4. It isn't clear that Ulun should follow 🪣 Kalnal.**
Now: he walks off after a warning, and the goal says "Take 🗡️ Nilpauyki to 🏛️ Siltikalun".
- He gets a new last line in `village_kalnal_after`.
- New goal, **"Follow 🪣 Kalnal"**, from the end of that scene until `river_kalnal` has played. Its marker is on Kalnal while he is on the map, then on the exit he took. After that, the current goal returns.

**5. Resting places are hard to use, and Ulun slides while sitting.**
Now: they use the same reach as talking to a villager (1.6 tiles from the middle, and facing it). When the cone opens again, he moves back to where he stood while still drawn sitting.
- Give resting places a larger area of their own, measured from the edge of the stone, bench or bed. The prompt shows from every side Ulun can reach.
- New order at the end: the cone opens, **he stands up on the spot**, and only then steps away. The sitting picture never moves sideways, when sitting down or getting up.

**6. The shrine door: a floor button instead of pushing the pillar.**
Now: walking against the fallen block for 0.3 s slides it.
- The pillar still hides the right eye. Touching or pushing it does nothing.
- A **round stone button in the floor**, just off the path, about four tiles in front of the door. From there both eyes fit inside the 90° cone. Suggested tile in `wood`: line 13, column 49, right beside the path. By the map's measurements, the eyes are about 67° apart from that spot, and both are within 8 tiles.
- When Ulun steps on it, the button sinks, stone scrapes, and the pillar slides down into the ground. The view shows the pillar while it moves, so the link is clear.
- **It works once.** The button stays down and the pillar stays lowered for good, also after falling, leaving or coming back. The player can't get stuck.
- The lowered pillar blocks neither walking nor sight.
- The button must be easy to spot, even dimmed, and must not look like the resting stone nearby. Give it a worn carved ring and a ragged edge in the soil *(detail)*.
- The door's own rule doesn't change: both eyes lit at the same time. `shrine_door_hint` stays as it is and now also leads the player toward the button.
- The levels' legend already has `S` for a floor switch. Use it if it fits.

**7. The mark of the eye on the inscription is hard to find.**
Now: the middle of the cone must stay within 16° of the third line for 1.5 s, and any slip starts the count again.
- Start with 28° and 0.8 s *(detail)*.
- Looking away makes the progress drain slowly instead of starting over.
- The mark glows a little more as it fills, so the player knows something is happening.
- Interact in front of the third line also plays the scene, with a prompt, once the first two lines have been read.
- It stays optional.

**8. Talking to the villagers twice repeats the whole scene.**
Now: `river_kalnal_return` plays again in full, and the bucket goes into the water every time. 🌸 Ñay and 🌧️ Yalan have the same problem after the first scale.
- After the first time, each one has a short line instead (section 2). 🪣 Kalnal's bucket stays beside him.

**9. The sword flaps while Ulun walks (for now).**
Now: its tilt follows how far his hand moves (`walk_roll_per_tile = 100`), so from the side it jumps up to about 38° between one picture and the next.
- Lower that number until the sword sways only a little. This is a temporary fix until round 3.

### Round 2 — Art and staging

**10. The guardian stands up and kneels too abruptly.**
Now: the kneeling pictures arrived at the end of M5, but the game switches from one picture to the other in a single frame. It also draws every pose at the same height, so the guardian on its knees is as tall as on its feet.
- Give each whole pose its own height. Start kneeling at about 85% *(detail)*, judged next to the standing guardian.
- **Getting up (about 1.5–2 s):** the head trembles and dust falls; it pushes itself up (new picture `guardian_rise.png`); it stands. A short pause, a low stone sound and a small shake go with each step.
- **Kneeling at the end** is the same in reverse, slower and calmer, in the healed colors. The hand opens last.
- Between pictures, use a quick squash and settle, never a slide through the floor and never two pictures at once.
- When Ulun falls or leaves, it can go back to its knees at once, out of sight.

**11. The guardian looks thin when it walks sideways.**
Now: at playtest time the front picture was squeezed to 66%. The real side and diagonal pictures arrived afterwards.
- Compare all five views side by side. The side view should look as heavy as the front. If it is still too thin, widen it a little with one number per view, as M4e did.
- Remove the old squeezing if nothing uses it any more.

**12. The vision and the memory appear with no explanation.**
Now: both are pictures that fade in over 1.6 s, hold and fade out. They need to look like two different things.
- **The vision is 🐍 Sanki's sight.** The scale's green light grows until it fills the screen. A slit, like a serpent's pupil, opens in the green and widens onto the valley. The picture is sharp. It ends the same way: the slit closes and the green light sinks back into the scale.
- **The memory is 👁️ Kalunuyki's.** The sword's eye flares gold and the gold covers the screen. The children's laughter comes first, over the gold. Then the picture comes slowly into focus, except for the faces, which stay blurred. It ends by losing focus into pale light.
- Sounds are placeholders until M6. The pieces `cue_vision` and `cue_memory` (18 s each) join then.
- Skipping still works at any moment.

**13. In the vision, the river stays blue under the grey streams.**
Now: the grey is a thin line drawn over blue water.
- From the point where a grey stream touches the river, the **whole width** of the river turns grey, and the grey spreads downstream to the edge of the picture.
- Water above the first point of contact stays blue, and the banks don't change color.
- It happens as the streams arrive, so the player sees cause and effect.
- No new image: mark the river's shape in data, or make a mask from the picture once.

**14. Ulun takes the scale.**
Now: after the vision there is a 2.5 s pause and then the memory. He never touches the scale, it stays in the basin, and the cone widens when `shrine_scale` ends.

New order:
1. The scale is cleaned, the vision plays, and they talk (`shrine_scale`, same text).
2. Ulun walks to the basin by himself.
3. The scale rises from the water in its green light and floats to his hand.
4. **The cone widens**, slowly enough to notice.
5. New short scene, `shrine_scale_taken` (section 2).
6. The sword's eye flares gold and the memory plays (`shrine_first_memory`, same text).
7. He is outside at dusk, as today.

- **The basin stays empty for good**, with clear water and without the green light, also after leaving and coming back.
- The wider cone now depends on taking the scale, not on `seen:shrine_scale`. The hills and grey streams on the map, the library and the clear water still follow the vision (`seen:shrine_scale`).
- `config/chapter_parts.json` needs the new flag, so that jumping past this point gives the wider cone and the empty basin.
- Skipping any of these scenes must leave the same result: scale taken, cone wide, basin empty.
- No new image: use `scale_bright.png` and move it in code, like the heart from a chest.

*Why it matters: the inscription says "Let no hand wake it", and now his hand does. The ending also depends on Ulun carrying the scales.*

**15. Ulun in bed looks flat.**
Now: his head is cut from the sitting picture and laid flat on the pillow, with a rounded shape for the blanket.
- New picture `farmer_sleep.png`: asleep on his side, under the blanket. It stands on the bed facing the camera, so it doesn't get flattened.
- It replaces the cut-out head and the rounded shape. The blanket in the picture and the one on the bed must match in color.
- An ordinary rest on the bed doesn't change: he sits.

**16. The turned sword still shows its eye.**
Now: its back is the front picture mirrored, so it isn't clear why the eye can't see.
- New picture `nilpauyki_back.png`, with no eye. Swap it in at the middle of the turn, when the sword is seen edge-on.
- As the eye turns away, the gold light shrinks to a thin glow on the wall behind the sword. Then it goes out and the cone turns pale.

### Round 3 — 🌱 Ulun with the sword

**17. The sword doesn't move with Ulun.**
Now: his pictures show an empty fist, and the sword is a separate picture laid over or behind it. He has no swing pictures: his body only leans and squashes.
- **New pictures with the sword drawn in his hand**, for each of his 5 views: standing, walking (4 frames) and swinging (4 frames). That is 15 images.
- **Test first.** Build it with the three side images only (`farmer_sword_side.md`). **Stop for approval** before Juan Pablo makes the other 12 (`farmer_sword.md`). If the test fails, go back to the separate sword from point 9.
- The swing follows the pictures: drawn back, across, fully reached, and back to rest. The gold trail stays.
- **Combat doesn't change.** The hit still lands the moment the button is pressed, with the same range, arc and timing.
- The sword arm stays still while he walks, so the blade never flaps.
- **The eye still glows** when 👁️ Kalunuyki speaks. Mark where the eye is in each picture, in a data file like `config/sword_hands.tres`. In the two back views the sword shows its back, so only a soft glow shows around the edge *(detail)*.
- **The import step needs a change.** Today it scales a picture to fill the canvas and centers it by its full width, so a sword sticking out would shift Ulun or make him smaller. Size and center him by his body, exactly as in his current pictures, and allow a wider canvas for the swing.
- The current pictures stay for every scene without the sword: before he finds it, and in the house once it leans by the door. Resting doesn't change.
- Left-facing views are mirrored, as today.
- The fourth shrine needs the sword's eye covered (`dialog-mountain.md`). Keep that possible, for example with a dull eye drawn over the marked spot.

---

## 2. Dialog (approved 2026-12-27)

**`ruins_entrance`**: the first line becomes:
> 🌱 ULUN: Carvings on every wall. Serpents, all of them.

**`ruins_sun_seen`** (new): the first time his cone finds the sun carving, only before he has the sword:
> 🌱 ULUN: A sun, with an eye. It's the only one.

**`ruins_statues_after`**: now in the hidden corridor. The first line becomes:
> 🌱 ULUN: Those statues back there. Their blades all point inward. At the altar. At the sword.

**`village_kalnal_after`**: new last line:
> 🪣 KALNAL: Come on. I'll walk you to the river.

**`shrine_scale_taken`** (new): Ulun holds the scale and the cone has just widened:
> 🌱 ULUN: The light is wider. I can see more of the room.
> 👁️ KALUNUYKI: So can I, farmer. So can I.

**`river_kalnal_again`** (new): every talk after `river_kalnal_return`:
> 🪣 KALNAL: Go on home, 🌱 Ulun. I'll sit here a while.

**`village_nay_again`** (new): every talk after `village_nay_first_scale`:
> 🌸 ÑAY: Still two rows. I counted again. Go and sleep, 🌱 Ulun.

**`village_yalan_again`** (new): every talk after `village_yalan_first_scale`:
> 🌧️ YALAN: A priest who read to children. ...Let me think about that, child.

New goal text: **"Follow 🪣 Kalnal"**.

---

## 3. Done when

**Round 1**
- [ ] The stairs and the shrine door open with no visible pause, and the measured worst frame is written down before and after.
- [ ] Everything Ulun mentions at the entrance of ☀️ Nilpaumpa is on screen, inside the cone.
- [ ] His line about the sun plays when he sees it, once, and never at the same time as the carving opening.
- [ ] There is a clear silent walk between the secret door scene and the broken statues scene.
- [ ] A new player follows 🪣 Kalnal to the river without being told to.
- [ ] The rest prompt shows from every reachable side of the stone, the bench and the bed.
- [ ] Ulun never moves sideways while drawn sitting.
- [ ] Pushing the pillar does nothing; the button lowers it, and the player sees it happen.
- [ ] From the button, both eyes can be lit without moving, and the door opens.
- [ ] The button and the pillar stay down after falling, and after leaving and coming back.
- [ ] The eye on the inscription can be found without aiming carefully.
- [ ] Talking again to 🪣 Kalnal, 🌸 Ñay and 🌧️ Yalan gives the short line, and the bucket stays still.
- [ ] The sword no longer flaps while he walks.
- [ ] All tests pass, including the one that compares the dialog with the approved text.

**Round 2**
- [ ] The guardian gets up and kneels in clear, heavy steps, and is shorter on its knees than on its feet.
- [ ] The guardian looks equally heavy in all five views.
- [ ] A new player can say that the vision comes from the scale and the memory from the voice in the sword.
- [ ] In the vision, the river turns grey across its whole width, downstream from the streams and nowhere else.
- [ ] Ulun takes the scale, the cone widens, they talk about it, and only then the memory plays.
- [ ] The basin is empty whenever the player returns, also after skipping the scenes.
- [ ] Ulun looks asleep in his bed, not flat.
- [ ] Once turned, the sword shows no eye, and it is clear why the light goes out.

**Round 3**
- [ ] The side view test is approved before the other 12 images are made.
- [ ] Ulun is exactly the same size with and without the sword, in every view.
- [ ] Standing, walking and swinging, the sword is always in his fist.
- [ ] His body moves with every swing.
- [ ] The hit lands at the same moment and reaches as far as before.
- [ ] The sword's eye glows in the right place when 👁️ Kalunuyki speaks.

**All**
- [ ] The chapter can be played from the farm to the last image with no errors.
- [ ] The game still runs smoothly.

---

## 4. Juan Pablo's part

- **Round 2:** 3 images.
- **Round 3:** 3 test images, then 12 more once the test is approved.
- A playtest after each round.

| Request file (`assets/requests/`) | Images | Round |
|---|---|---|
| `guardian_rise.md` | `guardian_rise.png` | 2 |
| `farmer_sleep.md` | `farmer_sleep.png` | 2 |
| `nilpauyki_back.md` | `nilpauyki_back.png` | 2 |
| `farmer_sword_side.md` | 3 side views: the test | 3 |
| `farmer_sword.md` | the other 12 | 3, only after the test |

Round 1 needs no images, so it can start right away. `nilpauyki_back.png` is also the reference for the back views in round 3, so make it first.

**Start with:** `/ce-plan M5b — First dungeon fixes (docs/m5b-first-dungeon-fixes.md), in three rounds`
