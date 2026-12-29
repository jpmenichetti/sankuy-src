# Sankuy — Spirit and widths (M4e) · v1

*Last updated: 2026-12-26 · Status: **plan approved by Juan Pablo** (2026-12-26). This file is the reference for M4e. A short round, built after all of M4d and before M5.*

**For Claude Code**
- Start only when M4d is finished: point 2 uses the hand positions from M4d point 11.
- No dialog text, story order or map changes. 👁️ Kalunuyki's lines stay exactly as approved.
- New numbers go in `config/`. Until the images arrive, a plain pale-blue shape stands in for the spirit.
- Items marked *(detail)* are Claude's suggestions that Juan Pablo hasn't tested yet. They can be tuned.

---

## 1. The two points

### 1. 👁️ Kalunuyki appears when he speaks

Now: he is only a name and text in the dialog box. **The player sees him; Ulun doesn't.** Nobody ever reacts to him.

**How he looks**
- A semi-transparent spirit, so the ground and objects always show through him. Start at about 50% opacity, as an adjustable number.
- Soft mist at the bottom, and a slow float up and down *(detail)*.
- **The cone doesn't affect him.** It never lights, dims, cuts or tints him, pale or gold. The partial light from M4d point 8 must not apply to him.
- He casts no shadow and blocks nothing: not walking, not sight, not the sword. Enemies ignore him.

**Where he is**
- He rises like mist from the sword and floats behind Ulun's shoulder, about 15% taller than Ulun.
- He turns the same way as Ulun, using five views: front, side, back and both diagonals, mirrored for the left.
- He never covers Ulun, the person Ulun is talking to, or the dialog box. If there is no room on one side, he uses the other.

**When he appears**
- He fades in on his first line in a scene and fades out when the scene ends.
- **The first time is special.** In `ruins_sword_wakes`, his first lines are only the voice and the glowing eye. The figure appears just **after** "You cannot see me. I am in the blade you hold.", with the line where he gives his name.
- He never appears outside dialog. When Ulun has no sword in hand, or the sword's eye is covered or turned away, he doesn't appear either.

**The sword's eye** glows softly while he is speaking, and only on his lines.

**Moods** *(detail)*
- **Avoiding a question:** the figure and the glow get fainter. In `ruins_sword_wakes`, on "...Old stories grow strange in the telling."
- **Afraid:** both flicker. For M5 and later, when he admits he fears the dark.
- Mark the moods so that the approved dialog text doesn't change and `tests/test_dialog_matches_approved.gd` still passes.

**The switch.** One setting in `config/`, with three choices:

| Choice | What the player gets |
|---|---|
| `figure` (default) | The figure and the glowing eye |
| `glow` | Only the glowing eye |
| `off` | Only the voice in the dialog box, as today |

**Plain robes now, armor in Act 3.** 🏛️ Siltikalun hides a torn piece of his bronze armor as a clue, so this figure has no armor, no metal and no carved patterns.
- Keep `kalunuyki_front.png` and `kalunuyki_side.png` (with armor) as reference for Act 3, and don't show them before then. That version will need its armor broken, with a piece missing.
- In Act 3 he becomes solid and is visible **only inside** the cone: the opposite of how he looks here.
- His library picture shows this spirit (changed 2026-12-27 by `m5c-fixes.md`; it was the sword before).

### 2. Front view width, for all characters

Now: every picture is scaled to the same height, but the front pictures were drawn wider than the diagonals, so characters seem to grow when they turn. Shoulders should look wider from the front; heads should barely change.

- Narrow the front pictures with **one adjustable number per character**. Height doesn't change. No new images.

| Character | Pictures to narrow | Starting correction |
|---|---|---|
| 🌱 Ulun | Front and back, standing and walking | 6% |
| 🌸 Ñay | Front | 5% |
| 🌧️ Yalan | Front | 7% |
| 🪣 Kalnal | Front | 3.5% |
| Adult villager | Front | 3.5% |
| Child villager | Front | 4% |
| Deer | None: narrow from the front and long from the side is right for a deer | – |

- These are starting values. For 🌧️ Yalan and 🪣 Kalnal they are estimates by eye, because the staff, the bucket and the rope distort the measurement.
- 🌱 Ulun's sword hand moves with the narrower picture, so the sword stays in his grip.
- The walking hop and the swing squash still work on top of the correction.
- Keep corrections small, so faces don't look squeezed.
- **Stop for approval:** make a sheet with every character, before and after, front next to diagonal, and wait for Juan Pablo's approval.
- If someone still looks too wide, redraw that front picture instead of narrowing it more. The likeliest are 🪣 Kalnal and the child.
- Check the five new 👁️ Kalunuyki pictures the same way.

---

## 2. Done when

**👁️ Kalunuyki**
- [ ] He appears on his first line in a scene and is gone when it ends.
- [ ] In `ruins_sword_wakes`, he appears only after "You cannot see me."
- [ ] The background always shows through him.
- [ ] He looks the same inside and outside the cone, pale or gold, in the dark ruins and in the morning light.
- [ ] He never hides Ulun, the other speaker or the text.
- [ ] All three choices of the switch work, and `off` looks exactly like today.
- [ ] Walking, sight and enemies behave the same with him on screen.

**Widths**
- [ ] Turning from front to diagonal, no character seems to grow or shrink.
- [ ] No face looks squeezed.
- [ ] Ulun's sword stays in his hand in the front and back views.

**All**
- [ ] All existing tests pass, and the game still runs smoothly.

**Juan Pablo's part:** generate the 5 images below, approve the before-and-after sheet, and playtest.

**Start with:** `/ce-plan M4e — Spirit and widths (docs/m4e-spirit-and-widths.md)`

---

## 3. Image prompts (5)

Save each image in `assets/incoming/` with the exact name shown. `/ce-plan` turns these into a request file in `assets/requests/` (kind: `character`).

- **Generate them in order.** The first one sets the design, and the others use it as reference.
- He is drawn solid on purpose: the game adds the transparency and the mist.
- Ask for a transparent background first.
- If a view comes back with metal, armor or spiral patterns, run it again.

#### 1. `kalunuyki_spirit_front.png`
Attach `kalunuyki_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference image, with the same face, hair, long thin beard, proportions, pose and pale blue colors, but in plain clothes. Remove all the bronze: no headband, no shoulder armor, no collar, no brooch, no metal of any kind. Remove all the spiral and geometric patterns. He wears a simple long robe with wide sleeves in soft blue-grey, with a plain pale hem on the sleeves and a plain cloth sash. Nothing on his head.
His eyes are smooth, blank grey stones with no pupils. He has no legs or feet: the robe narrows below the waist into a few solid curling wisps that touch the bottom edge. Solemn, sorrowful expression. Draw him fully solid and opaque, with no glow, no mist and no transparency.
Front view facing the viewer, upright floating pose, hands folded together in front. Square image.
```

#### 2. `kalunuyki_spirit_front_side.png`
Attach `kalunuyki_spirit_front.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference image, with identical design, clothes, colors and proportions, including the head size and the total height. No metal, no armor, no patterns, nothing on his head.
Three-quarter front view: the body and head turned halfway between facing the viewer and facing right. Upright floating pose, hands folded together in front, solemn, sorrowful expression. Both eyes are smooth, blank grey stones with no pupils. He has no legs or feet: the robe narrows into the same solid curling wisps, touching the bottom edge. Fully solid and opaque, with no glow, no mist and no transparency. Square image.
```

#### 3. `kalunuyki_spirit_side.png`
Attach `kalunuyki_spirit_front.png` and `kalunuyki_spirit_front_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture, small simple facial features (tiny mouth, no nose detail). Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, with identical design, clothes, colors and proportions, including the head size and the total height. No metal, no armor, no patterns, nothing on his head.
Side view in full profile, facing right, upright floating pose, hands folded together in front, solemn, sorrowful expression. The visible eye is a smooth, blank grey stone with no pupil. He has no legs or feet: the robe narrows into the same solid curling wisps, trailing slightly to the left and touching the bottom edge. Fully solid and opaque, with no glow, no mist and no transparency. Square image.
```

#### 4. `kalunuyki_spirit_back_side.png`
Attach `kalunuyki_spirit_front.png` and `kalunuyki_spirit_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, with identical design, clothes, colors and proportions, including the head size and the total height. No metal, no armor, no patterns, nothing on his head.
Three-quarter back view: seen from behind, turned halfway between facing away from the viewer and facing right. The long hair covers the back of the head, and only the edge of the cheek and the tip of the beard show on the right side. No eyes visible. Upright floating pose, arms folded in front, so mostly the sleeves are visible. He has no legs or feet: the robe narrows into the same solid curling wisps, touching the bottom edge. Fully solid and opaque, with no glow, no mist and no transparency. Square image.
```

#### 5. `kalunuyki_spirit_back.png`
Attach `kalunuyki_spirit_front.png` and `kalunuyki_spirit_back_side.png`, then paste:
```
Cute stylized 2D game character art, chunky toy-like proportions: big head about one third of body height, short sturdy limbs, small hands and feet. Simple rounded shapes, clean flat colors with soft two-tone cel shading, very little texture. Thick clean dark outline, soft light from the top left, no cast shadow. Full body, centered, nothing cropped. Plain flat background in pure magenta (#FF00FF) or transparent. No text, no logo, no watermark, no border.
Same character as the reference images, with identical design, clothes, colors and proportions, including the head size and the total height. No metal, no armor, no patterns, nothing on his head.
Back view, seen directly from behind, upright floating pose. The long wavy hair falls over the shoulders. No face, no beard and no hands visible, only the backs of the wide sleeves. He has no legs or feet: the robe narrows into the same solid curling wisps, touching the bottom edge. Fully solid and opaque, with no glow, no mist and no transparency. Square image.
```
