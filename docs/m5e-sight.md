# Sankuy — M5e: the cone is what Ulun sees · v1

*Last updated: 2026-12-30 · Status: the four changes were **chosen by Juan Pablo** (2026-12-30) after small playtests with friends. The dialog is the one already approved for M7. No images needed. Built after M5d and before M6.*

**For Claude Code**
- New numbers go in `config/`.
- Items marked *(detail)* are Claude's suggestions that Juan Pablo hasn't tested yet. They can be tuned.
- Notes about today's behavior come from reading the code, not from running the game.

---

## Why

New players read the cone as **light coming from the sword**, not as **what Ulun sees**. They misread it from the start of the game, when it is still pale and he has no sword.

Today the game does look like a lamp:
- Outside the cone, the world only gets darker and greyer. Nothing is out of focus.
- Only enemies disappear. Villagers are always visible, just dimmed.
- The game never shows, before the sword, that he sees only where he looks.

**The rule to get across:** the cone is Ulun's sight. The sword turns it gold and gives it power.

## 1. People outside the cone: blurry nearby, hidden far away

This replaces the decision of 2026-12-21 that characters outside the view are only dimmed.

| Where the person is | What the player sees |
|---|---|
| In the cone, or right next to Ulun | Clear, as today |
| Outside the cone, nearby | A **blurry shape**: no face, no details |
| Outside the cone, far away | **Nothing** |

- It applies to everyone alive who isn't an enemy: 🌸 Ñay, 🌧️ Yalan, 🪣 Kalnal, the unnamed villagers, and the healed and drinking deer.
- Walls count, as for the deer: someone behind a house isn't seen, even with the cone pointing that way.
- *(detail)* "Nearby" is up to about 10 tiles, fading to nothing by 12. It must be more than the cone's reach (8), so someone straight ahead goes from hidden to blurry to clear.
- *(detail)* The shape keeps its clothes' colors, paler, and shows even when the person stands still. Enemies stay dark shapes that show only when they move, so friends and enemies aren't confused.
- *(detail)* Every change is a short fade (about 0.2 s), never a pop. When the cone touches only part of someone, that part is clear and the rest is blurry.
- `enemy_reveal.gd` already does most of this for enemies. Share its logic, but keep villagers out of the `enemies` group.

**What doesn't change**
- Enemies, the stone guardian and the watching statues follow their own rules.
- 👁️ Kalunuyki's spirit is never affected by the cone.
- Chests, resting places and other things aren't hidden. They only get the look of section 2.
- The red marker always shows its target, even when the person is hidden.
- Whoever is talking in a scene stays clear, except Ñay's first shout (section 3).
- 🪣 Kalnal never disappears completely while the player has to follow him.

## 2. The world outside the cone: out of focus, not dark

- Outside the cone, the world is **out of focus and paler**. By day it is darkened much less than now.
- It must say "he isn't looking there", not "there is no light there".
- **Paler, not grey.** Grey is the story's sickness, so a healthy field must still look green outside the cone. *(detail)* Lower `desaturation` from 0.6 to about 0.35.
- *(detail)* Starting point for the darkening by day (`dimming` in `config/time_of_day/`): morning from 0.6 to about 0.25, overcast and dusk from 0.65 to about 0.35.
- **Night and dark rooms stay dark,** with the blur added. There the darkness is real.
- *(detail)* The blur is gentle near Ulun and grows with distance. Paths, doors, water and walls must be recognizable, so the player can walk without looking at everything.
- *(detail)* The cone's edge is soft: focus is lost gradually, with no bright line.
- 🌱 Ulun, the red marker, the prompts and the text are always sharp.
- Watch for clear things leaving a halo in the blurry area, above all around Ulun and at the edges of walls.
- The cone's shape, reach and colors don't change.

**Compare while playing.** With the dev tools on, one key switches between three strengths: soft, medium and strong. Juan Pablo chooses one. Strong blur can tire the eyes, so it needs at least 10 minutes of play.

**Speed.** The game must stay as smooth as now on his Mac. Also check the Windows version.

## 3. The first minute: Ulun leaves his house

This moves **section 3 of `m7-opening.md`** forward to M5e. The lines were approved on 2026-12-25 for that scene and don't change. M7 keeps the landing screen and the comic, whose last frame will open onto this same scene.

**How it plays**
1. The screen is black. The pale cone **opens like an eye** and shows Ulun at the door of his house (`levels/farm.txt`, the `>` at line 9, column 9). Reuse the opening the cone already does after resting (`openness`).
2. He steps outside and looks at his field, **away from 🌸 Ñay**. Everything else is out of focus.
3. `farm_ulun_morning` plays:

```
[farm_ulun_morning]
ULUN: I washed my hands twice last night. Still grey under the nails.
ULUN: It's only a patch. Things grow back.
# Ñay calls from the fence, out of view
ÑAY: {Ulun}! Over here, by the fence. You need to see this.
ULUN: {Ñay} never calls anyone for help.
```

4. Ñay is **heard but not seen**: she is about 20 tiles away, so she is hidden. Her line appears at the edge of the screen, on her side.
5. The player takes control. A small hint teaches **looking** first (right stick / mouse), then a second one teaches **moving** (left stick / WASD). Each fades once done. *(detail: M7 had them in the other order. Looking comes first because it is what players missed.)*
6. On the way, Ñay goes from hidden, to blurry, to clear. That is the lesson, with no explanation.
7. `farm_nay_intro` plays when he talks to her, no longer by itself. It loses its first line, which is now the shout, and starts with:
> 🌱 ULUN: Morning, 🌸 Ñay. What happened?

**Don't let him skip her.** Today that talk is automatic. Once it isn't, he could reach the village first, where he tells 🌧️ Yalan "Ñay says you know what it is".
- He can't leave the farm for the village until he has talked to Ñay.
- `field_too_early`, which sends him to the village, also waits for that talk.
- *(detail)* If he heads for the exit or the old stones before that, Ñay repeats her shout. No new line is needed.

## 4. Icons above people

A player said it wasn't clear that each icon belongs to one character. Chosen by Juan Pablo (2026-12-30): the first meeting teaches the link, and looking at the person reminds you of it.

**When Ulun looks at someone**
- The person's icon and name appear above their head when they are **close and inside the cone**. They fade when he looks away or walks off.
- *(detail)* Close means about 4 tiles, with a fade of about 0.2 s.
- **Never above a blurry or hidden person.** An icon must not reveal someone Ulun can't see.
- When he is close enough to talk, it becomes one label with the talk prompt, such as "🌸 Ñay · Talk" plus the button. The two never overlap.
- If the red marker is on that person, it moves up, above the label.
- It isn't shown during dialog, where the bubble already has the icon and the name.

**The first time someone speaks**
- Their icon pops up above their head, a little larger, and moves into the bubble, next to their name. *(detail: about 0.8 s. The line can start meanwhile, and pressing the button skips it.)*
- Once per character. The game remembers it like the rest of the story, so M6a will save it.
- 🌸 Ñay: not on her first shout, because she can't be seen. It plays when `farm_nay_intro` starts.
- 🌱 Ulun: his sprout pops up on his first line. He never has an icon above him again.
- 👁️ Kalunuyki: his icon comes out of the sword's eye, not out of a person. After that it shows only in the bubble.

**Who has none**
- The unnamed villagers. They keep the plain talk prompt, which also shows who matters in the story.
- Animals, guardians and things.

**In the bubble**
- *(detail)* The speaker's icon is larger than now, about one and a half times. The icons inside the text stay the same size.

No new images: the painted icons were added during M5d.

## 5. Documents to update when it is built

- `spec.md`: section 3 (people and the look outside the cone), section 6 (the icons above people), any other place that says characters are only dimmed, the table of times of day, and a new M5e entry before M6.
- `m7-opening.md`: section 3 is built in M5e; frame 12 opens onto it.
- `dialog-intro.md` and `dialog/farm.txt`, together: the new scene, and the line that moves.
- `levels/README.md`, if the map files get new fields.

## 6. Done when

- [ ] Outside the cone, a villager nearby is a blurry shape and one far away can't be seen.
- [ ] Turning toward a villager makes them clear, and turning away blurs them again, with no pop.
- [ ] Nobody can be seen through a house.
- [ ] Friends and enemies can be told apart when blurry.
- [ ] 🪣 Kalnal can always be followed to the river.
- [ ] By day, the area outside the cone looks out of focus, not unlit.
- [ ] A healthy field and a grey one can be told apart outside the cone.
- [ ] A player can cross the village and the grey wood without getting lost or bumping into things.
- [ ] Dark rooms are as dark as before, and the shrine's puzzles still work.
- [ ] A new game starts at Ulun's door, with the cone opening like an eye.
- [ ] Ñay's shout is heard before she is seen.
- [ ] He can't reach the village before talking to her.
- [ ] Looking at a named person nearby shows their icon and name, and looking away hides them.
- [ ] No icon ever appears above a blurry or hidden person, or an unnamed villager.
- [ ] The first time each character speaks, their icon goes from them to the bubble, once only.
- [ ] The label, the talk prompt and the red marker never overlap.
- [ ] The game runs as smoothly as before.
- [ ] All tests pass.

## 7. Juan Pablo's part

1. Choose the blur strength.
2. **Repeat the playtest with someone who hasn't seen the game.** Explain nothing. After talking to Ñay, and again after finding the sword, ask: *"What is that shape in front of him?"* It worked if they say it is what he sees or where he is looking.

3. In the same playtest, show the icons and ask *"Who is this?"*. It worked if they can match 🌸 Ñay, 🌧️ Yalan and 🪣 Kalnal.

**If they still say it is a light:** the next thing to try is the color inside the cone, which is strongly tinted (blue-white before the sword, gold after it). More natural colors inside were discussed and left out of M5e for now. Don't change them without asking him.

**Start with:** `/ce-plan M5e — The cone is what Ulun sees (docs/m5e-sight.md)`
