# Sankuy — M5c fixes · v1

*Last updated: 2026-12-27 · Status: all seven points **asked or approved by Juan Pablo** (2026-12-27). The new library text (point 3) and dialog lines (point 5) are approved word for word. Built after M5b.*

**For Claude Code**
- New numbers go in `config/`.
- Items marked *(detail)* are Claude's suggestions that Juan Pablo hasn't tested yet. They can be tuned.

---

## 1. The sword stays beside Ulun while he rests

Now: the separate sword is hidden while he sits (`_show_resting` in `ulun.gd`), so 🗡️ Nilpauyki vanishes and comes back when he stands. `farmer_rest.png` shows no sword.

- While Ulun sits, the sword **leans beside him**, against the stone, the bench or the bed.
- It appears as he sits down and is back in his hand as he stands up. It is never seen in both places at once.
- No new image. `farmer_rest.png` doesn't change. Reuse how the sword is drawn leaning by the door (`scripts/props/leaning_sword.gd`).
- Only when he is carrying it: not before he finds it, and not in the house once it leans by the door (there is only one sword).
- A resting sword doesn't take over the cone. The cone closes, stays closed and opens exactly as today.
- *(detail)* Same size as in his hand, eye toward the player, not covering his face or body.
- *(detail)* The eye glows as usual if 👁️ Kalunuyki speaks while he rests.

## 2. The dialog bubble doesn't always point at the speaker

Seen: in the shrine, 🌱 Ulun says "It goes under the floor…". The bubble covers him, and its pointer points up, away from him, toward the guardian.

Causes, from reading the code (not reproduced in the running game):

- **Guardian scenes** (`_point_bubble` in `game.gd`): the area the bubble avoids is built from the guardian only. The speaker is added only while the spirit shows. So the bubble can land on top of whoever is talking, with its pointer turned away. This matches the screenshot.
- **Unnamed villagers:** a `VILLAGER:` line has no speaker ID, and the crowd villagers have no ID either. `_speaker_node` then picks the first of them in the list, not the one Ulun is talking to.

What it should do:

- The bubble never covers the speaker, and its pointer always points at the speaker. This holds in every scene, with or without the guardian or the spirit on screen.
- *(detail)* If the speaker and the guardian can't both stay uncovered, keep the speaker uncovered.
- An unnamed villager's line points at the villager Ulun is talking to.

## 3. The library: Kalunuyki shows as the spirit, and the sword gets its own entry

Now: the 👁️ Kalunuyki entry uses a picture of the sword (`library_kalunuyki.png`), and 🗡️ Nilpauyki has no entry.

- **This replaces the old rule** that the library never shows Kalunuyki's figure. Update it in `library.md`, the spec (section 5b), `m4e-spirit-and-widths.md` and `library_portraits.md`.
- 👁️ Kalunuyki shows as the spirit the player sees, in **plain robes**. Never use `kalunuyki_front.png` or `kalunuyki_side.png`: their armor belongs to Act 3. His text and when it appears don't change.
- *(detail)* No new image: use `kalunuyki_spirit_front.png`, placed like the other portraits.
- 🗡️ Nilpauyki gets an entry with the current sword picture (copy it to `library_nilpauyki.png`). It needs `Nilpauyki` in `dialog/terms.json`, which already exists with `speaks: false`.
- *(detail)* It comes just before Kalunuyki in the list.

**Text for the sword (approved by Juan Pablo, 2026-12-27).** Meaning: "eye of the sun".

After the sword wakes (`ruins_sword_wakes`):
> It was waiting under my own field. There's a yellow stone in it like an eye. When I hold it, what I look at turns gold.

After the first scale (`shrine_scale`):
> Its light burned the grey off the scale. I didn't do anything but look.

## 4. Kalnal looks sunk into the ground by the river

Seen: after the guardian is healed, 🪣 Kalnal is at the river bank and appears to stand below floor level.

Cause, from reading the code: he is meant to **sit** on the bank with his legs over the edge, but there is no sitting picture. `_sit_by_the_water` in `game.gd` lowers his standing picture by `sit_lowered_tiles` (0.34) and moves it toward the water.

- He clearly **sits on the edge** of the bank: hips on the ground, legs hanging over the water side. Nothing of him looks buried. His bucket stays beside him.
- *(detail)* New picture `kalnal_sit.png`, in the same style and design as `kalnal_front.png`: sitting, legs dangling, hands resting. Add an asset request for it.
- *(detail)* Until the picture arrives, he stands on the bank at floor level and isn't lowered.
- The talk prompt and the dialog bubble sit just above his head while he is seated.

## 5. Turning the sword to the wall can read as "the light bothers him"

Seen: in the last image, players may think Ulun turns the sword only so its light lets him sleep. The point is that it is **watching him**, and he shuts its eye.

**Lines approved by Juan Pablo (2026-12-27), word for word**, added to `house_sword_to_wall`. The existing two lines don't change.

> *(he lies down; the gold light falls across the bed; a pause)*
> 👁️ KALUNUYKI: Sleep, farmer. I'll watch.
> *(he gets up)*
> 🌱 ULUN: No. You won't.
> *(he turns the sword until its eye faces the wall; the room goes dark)*
> 👁️ KALUNUYKI: ...Farmer? I can't see. Farmer?

- *(detail)* The last line is voice only, with no figure, in the dark. Then the chapter ends.
- Update `dialog-siltikalun.md`, `story-draft.md` and `dialog/house.txt`.

## 6. The guardian has no walking pictures

Now: it walks by sliding its still picture with a small rocking motion (`walk_rock_degrees`, 2.5).

- It takes **slow, heavy steps**, in the fight and when it walks back to the seal.
- Five walk sheets of 4 frames each: front, front-side, side, back-side, back. Left-facing views are mirrored in code. Add an asset request for them.
- Body and legs only: the sword arm and the shield stay separate pictures and must still line up in every frame.
- No sheets for the healed guardian: make them from the grey ones, by extending `tools/make_guardian_healed.gd`.
- **Side view first.** Put it in the game and **stop for Juan Pablo's approval** (the stone armor must stay the same from frame to frame) before the other four sheets are made.
- *(detail)* Each step is timed with `guardian_step` and a small shake. The rocking is removed or lowered for views that have frames.
- *(detail)* Its walking speed and the fight's timing don't change.
- Until a sheet arrives, that view moves as it does today.

## 7. Flat pictures shine in dark rooms

Seen: the stone guardian and the sun plates always look lit, even when the cone is far away.

Cause, from reading the code (not reproduced in the running game): in the `interior_dark` preset, walls and floor are lit only by the small light Ulun carries (`carried_light` in `game.gd`), so they are almost black far away. These pictures are unshaded and ignore that light; the dimming alone leaves them much brighter than the room. The watching statues had the same problem and got their own rule (`_light_statues` in `shrine_rooms.gd`).

- **One shared rule for every flat picture in a dark room**, the same as the statues': almost black far from Ulun, clear when the cone touches it, with a short fade. Move the statues to it instead of keeping two.
- It covers the stone guardian (with its arm and shield), the sun plates, the broken statues, the chests and the sword on the altar.
- **Sun plates:** a closed one is as dark as the wall around it. An opened one keeps a faint gold glow in its eye, so the player can see which ones are done.
- **Guardian:** dark while it kneels, before and after the fight. In the fight, the faint shape in the fog and the glowing crack in its back stay as they are, because the player needs them.
- **The great seal:** its cracked glow stays visible across the room, as a landmark. Only the sun plate on it goes dark.
- Only in dark rooms. Outdoors nothing changes, including the two eyes of the shrine's door.
- *(detail)* Start with the statues' numbers (`statue_dark` 0.06, `statue_seen` 0.8, `statue_light_seconds` 0.25).
- *(detail)* Check any other unshaded picture in ☀️ Nilpaumpa and 🏛️ Siltikalun, such as the scale before it is cleaned.

## Observations from playtests

- **The laughter doesn't sound like laughter** (M5b round 2, 2026-12-27). The memory's stand-in sound, `laughter` in `scripts/audio/placeholder_sounds.gd`, doesn't recall children laughing. A recording named `assets/audio/laughter.wav` or `.ogg` replaces it with no code change.

## 8. Done when

- [ ] At the stone, the bench and the bed, the sword leans beside him while he sits.
- [ ] It returns to his hand when he stands, also when a scene played while he rested.
- [ ] No sword appears beside him before he has found it, and there are never two swords.
- [ ] In both guardian scenes, every line's pointer points at its speaker and the bubble doesn't cover them.
- [ ] Each crowd villager's line appears over that villager.
- [ ] The library shows Kalunuyki as the spirit, with no armor, and the sword in its own entry.
- [ ] The sword's text in the game is the approved one.
- [ ] After the guardian, Kalnal visibly sits on the bank, and no part of him looks under the floor.
- [ ] A new player can say that Ulun turns the sword so it can't watch him.
- [ ] The side walk is approved before the other four sheets are made.
- [ ] The guardian steps instead of sliding, keeps the same size, and its arm and shield stay in place.
- [ ] In ☀️ Nilpaumpa and 🏛️ Siltikalun, nothing far from the cone looks brighter than the wall around it, except what glows on purpose.
- [ ] The guardian and a closed sun plate become clear when the cone touches them, and dark again when it leaves.
- [ ] An opened sun plate can still be told apart from a closed one in the dark.
- [ ] In the fight, the guardian's shape in the fog and its glowing crack look as before.
- [ ] All tests pass.
