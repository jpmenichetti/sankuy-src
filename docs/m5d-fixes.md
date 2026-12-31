# Sankuy — M5d fixes · v1

*Last updated: 2026-12-29 · Status: every point comes from Juan Pablo's M5c playtest (2026-12-29). He chose how the guardian behaves (point 4) and the clouds on the map (point 2). Built after M5c and before M6.*

**For Claude Code**
- New numbers go in `config/`.
- Items marked *(detail)* are Claude's suggestions that Juan Pablo hasn't tested yet. They can be tuned.
- Causes come from reading the code and his screenshots. None was reproduced in the running game, so confirm each one first.
- No dialog changes.

---

## 1. The roof of the well disappears when Ulun is close

Cause, from reading the code: the well's roof is still registered to fade (`Fade.register` at the end of `well.gd`), while house roofs stopped fading (`house_roofs_fade = false`). It should only turn see-through, but see-through objects are probably painted over by the dimming, so it vanishes completely.

- The roof stays solid at all times, like the houses' roofs.
- *(detail)* If Ulun gets lost behind it, move or raise the roof a little. Don't bring the fading back.
- Check tree crowns too. They fade in another way (`fade_material`) and should be fine.

## 2. The map looks unfinished

Seen: plain icons (a red pin, a house, a sun, a temple), flat grey over the hidden areas, and straight, stepped edges around the visible ones.

**Clouds (chosen by Juan Pablo)**
- Hidden areas are covered by **painted clouds** in the style of the map, moving very slowly. New picture `map_clouds.png`, a texture that repeats.
- *(detail)* Two layers of the same picture at different sizes and speeds, so the repetition doesn't show. The menu pauses the game, so the clouds need to keep moving while it is paused.
- **The clouds hide everything.** The hills, the streams and any place not yet found must never show through, not even faintly or at the edges.

**Edges**
- Edges are puffy and irregular, like clouds pulled back. No straight lines, corners or steps.
- Causes: each area in `library/valley.json` is a polygon with few points, and the mask is only 192 pixels wide (`fog_mask_size`).
- *(detail)* Bend the edge with noise in the shader and use a finer mask. The noise may only add cloud, never take it away, so nothing hidden is uncovered.
- Neighbouring areas that are both open join without a strip between them: farm and village, village and river, river and wood.
- 🏛️ Siltikalun, while it is only named, no longer leaves a square hole in the wood.

**Icons**
- Four painted icons replace the plain ones: Ulun's farm, 🏡 Sankan, ☀️ Nilpaumpa and 🏛️ Siltikalun (`map_icons.md`).
- The three place names already look for `icon_<name>.png`, so their new icons will **also appear in the dialog**, as planned for all name icons. The farm has no name tag, so it needs a way to give its icon in `valley.json`.
- *(detail)* Icons and names don't cover the painted houses or each other. Today Sankan's icon sits on a house, and Nilpaumpa's name runs over the edge of the farm.
- *(detail)* Names stay inside the picture. "Siltikalun" now runs past its right edge.
- Until the pictures arrive, the current icons stay, and clouds drawn in code stand in.

## 3. Light comes from the great seal

Seen: in the first shrine, the seal lights the room outside Ulun's cone.

Cause, from reading the code: the seal has a lamp of its own (`_light` in `great_seal.gd`, `seal_light_energy` 2.5, 9 tiles). It casts no shadows, so it also goes through walls.

- **The seal no longer lights anything:** remove that lamp and its numbers.
- *(detail)* The crack itself stays visible as a thin, faint line, with no halo on the stone around it. This narrows the landmark rule in `m5c-fixes.md`, section 7.
- After the change, take a screenshot from the same spot as Juan Pablo's (the healed guardian on its knees, Ulun looking away). In that one the seal seems to be open already, which turns its lamp off. The grey that remains would then come from the small light Ulun carries, which also goes through walls.
- **Show him that screenshot before changing the carried light.** It is what makes dark rooms readable.
- The 💠 scale's light when it is cleaned doesn't change: it is a story moment.

## 4. The guardian keeps turning while Ulun walks around it

Cause, from reading the code: this is the approved rule, not an error. The guardian faces the spot the cone lights, and that spot moves with Ulun. In `guardian_brain.gd`, a move of more than `spot_moved_degrees` (18) shuts the crack and makes it turn again.

**New rule (chosen by Juan Pablo):** it **turns once, then stays**.

- When the light leaves it, it turns to the spot where the light landed, its crack opens, and it holds that direction. Ulun can walk around it, and the light can move along the walls, and it doesn't turn.
- It reacts again only when the cone touches it. If the light leaves again, it turns once to the new spot.
- *(detail)* Choose the spot about 0.3 s after the light leaves, so a quick turn of the cone doesn't fix it halfway.
- The sounds, the reaction time, the three strikes and the need to hit from behind don't change.
- This makes the fight easier. Don't adjust the difficulty before he plays it.
- The hint "It follows the light. Not me. The light." is still true.
- Update the spec (M5, mini-boss), the fight note in `story-draft.md`, and `test_moving_the_lit_spot_shuts_the_crack_and_makes_it_turn`, which checks the old rule.

## 5. The guardian only walks with pictures from the side

- **The side walk is approved** (2026-12-29), so the other four views can be made: front, front-side, back-side and back.
- The prompts are already in `assets/requests/guardian_walk_views.md`. The code accepts each sheet as it arrives.
- After importing, run `tools/make_guardian_healed.gd` for the healed walk.
- Until a sheet arrives, that view moves as it does today.

## 6. Sun plates are still visible from far away

Seen: in the screenshot, an opened plate shines about 11 tiles from Ulun, on the far side of a wall. Its stone gives about 10 times the light of the wall beside it, and its eye is a bright white spot.

Cause, from reading the code: the shared darkness number (`dark_picture_dim`, 0.06) doesn't mean the same everywhere. Ordinary pictures treat it as a screen color, which is about 0.005 of the light. The plate's own shader uses it as raw light, about 12 times brighter. The eye's glow (`dark_picture_eye_glow`, 0.35) has the same problem.

- Convert the number the same way in every shader that uses it: `sun_carving.gdshader` and `scale_clear.gdshader`.
- Far from Ulun, a plate is as dark as its wall, **open or closed**.
- *(detail)* An opened plate keeps a faint gold eye only within the reach of the light Ulun carries, fading to nothing beyond it. This replaces the rule in `m5c-fixes.md`, section 7, where it could be seen from anywhere in the dark.
- The two eyes of the shrine's door are outdoors and don't change.

## 7. The vision: a real serpent's eye

Juan Pablo likes the eye that opens. Now it is a slit in flat green.

- The green is replaced by a **painted serpent's eye** that fills the screen, with a jade iris and a vertical pupil. New picture `vision_eye.png`.
- It grows from the 💠 scale as today. Then **its pupil opens** and the valley appears inside it, wider and wider until it fills the screen. At the end the pupil closes over the valley and the eye sinks back into the scale.
- The opening in `vision_picture.gdshader` stays centered on the painted pupil at any window shape.
- *(detail)* Small signs of life: the iris tightens a little as the pupil opens, and a soft light moves across it. No blinking.
- *(detail)* The total time stays about the same. If the eye goes by too fast to be enjoyed, add up to 1 second before the pupil opens.
- The memory keeps its own gold look, so the two are never confused.
- Until the picture arrives, the green stays.

## 8. Ulun goes back to bed after turning the sword

Now: he turns the sword to the wall and stays standing beside it until the picture goes black.

- After the room goes dark, he **walks back to the bed and lies down to sleep**. The chapter ends on that image.
- The approved lines and their order don't change.
- *(detail)* He lies down **before** the last line. 👁️ Kalunuyki calls "...Farmer? I can't see. Farmer?" and nobody answers. Then a short silence, and black.
- *(detail)* The room is dark, but the bed and Ulun asleep can still be made out.
- It needs one more step in `home_night.gd`, using his walk to the bed and the sleeping picture that already exist. Skipping the scene also ends with him in bed and the sword turned.
- Update the stage directions in `dialog-siltikalun.md`, `story-draft.md` and `dialog/house.txt`.

## 9. Done when

- [ ] Walking all the way around the well, its roof never disappears.
- [ ] On the map, no edge between clouds and picture is straight or stepped.
- [ ] The clouds move slowly while the map is open.
- [ ] Before the vision, no part of the hills or the grey streams can be seen, at any moment of the clouds' movement.
- [ ] Every place has its painted icon, and no name leaves the picture or covers another.
- [ ] The great seal's crack can be seen, but the floor and walls around it are as dark as the rest of the room.
- [ ] Looking away from the guardian makes it turn once. Walking a full circle around it without lighting it doesn't make it turn again.
- [ ] A strike on its open back still counts, and one from the front or the side still doesn't.
- [ ] The guardian steps in every direction, keeps the same size, and its arm and shield stay in place.
- [ ] From the other side of the shrine, no sun plate can be seen, open or closed.
- [ ] Close to an opened plate, it can still be told apart from a closed one.
- [ ] In the vision, the valley appears through the pupil of a painted eye, with no jump between the two.
- [ ] The last image of the chapter is Ulun asleep, with the sword facing the wall.
- [ ] All tests pass.

## 10. Juan Pablo's part

| Request file (`assets/requests/`) | Images |
|---|---|
| `guardian_walk_views.md` | 4 walk sheets |
| `vision_eye.md` | `vision_eye.png` |
| `map_clouds.md` | `map_clouds.png` |
| `map_icons.md` | 4 icons |

Points 1, 3, 4, 6 and 8 need no images, so the work can start right away.

**Start with:** `/ce-plan M5d — Fixes (docs/m5d-fixes.md)`
