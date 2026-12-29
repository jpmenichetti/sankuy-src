# Sankuy — Library texts (M4b) · v1

*Last updated: 2026-12-26 · Status: **approved by Juan Pablo** (2026-12-24). This file is the reference for the library's text. How the library and the map work is in the spec, section 5b.*

**How to read this file**
- Each entry is what 🌱 Ulun **believes** at that moment, in his own words. It is not the truth: nothing here may reveal who 👁️ Kalunuyki is, or that the hills are 🐍 Sanki.
- An entry appears when its first condition is met. Later paragraphs are **added below** the earlier ones; nothing is replaced.
- "After" conditions are scenes the player has seen (`seen:<scene>`), or a story flag.
- If a villager is first met late, all the paragraphs whose conditions are met show together, in order.
- Names here are plain. In the game file they are `{Name}` tags, like in dialog, so each shows its icon.
- Pictures are in `assets/requests/library_portraits.md`. Each character has one picture, which doesn't change.

---

## 🌱 Ulun
Name: "earth-hand"

**From the start**
> I farm the field with the old stones in it. My father ploughed around them, and so did his. Nobody ever told me why.

**After the sword** (`has_sword`)
> Now I know what we were ploughing around. I'd still rather be ploughing.

## 🌸 Ñay
Name: "flower"

**First met** (`farm_nay_intro`)
> Her farm is next to mine, and her rows are straighter. She took it over young and never asked anyone for help. When she called me to the fence, I knew it was bad.

**After the first scale** (`village_nay_first_scale`, M5)
> Two of her forty rows came up green. She thanked me, then sent me to get the rest.

## 🌧️ Yalan
Name: "rain"

**First met** (`village_yalan_legend` or `village_yalan_after`)
> She keeps the old stories, and half believes them. When I was small she told them by the well, until Kalnal chased us off.

**After she sees the sword** (`village_yalan_after`)
> She knew the sword's name before I said it. She told me to be careful whose eyes I lend it to.

**After the first scale** (`village_yalan_first_scale`, M5)
> Her grandmother never let anyone dig in the hills. When I said Kalunuyki was a priest, she went quiet.

## 🪣 Kalnal
Name: "stone-water"

**First met** (`village_kalnal_before` or `village_kalnal_after`)
> He keeps the well, as his father did. He tastes the water every morning. Now it tastes of stone.

**After the sword** (`village_kalnal_after`)
> I climbed out of his well with a sword. He told me to watch it as closely as it watches me.

**At the river** (`river_kalnal`, M5)
> He crossed once, as a boy. He got as far as the shrine's door and ran home. He told me to come back.

## 🗡️ Nilpauyki
Name: "eye of the sun"

**After the sword wakes** (`ruins_sword_wakes`)
> It was waiting under my own field. There's a yellow stone in it like an eye. When I hold it, what I look at turns gold.

**After the first scale** (`shrine_scale`, M5)
> Its light burned the grey off the scale. I didn't do anything but look.

*Added 2026-12-27 (M5c).*

## 👁️ Kalunuyki
Name: "eye of stone"

**After the sword wakes** (`ruins_sword_wakes`)
> A voice in the sword. He says he was its guardian when the valley was young. His eyes are stone, so he sees only what I look at.

**After the first scale** (`shrine_first_memory`, M5)
> He was a priest. He read to children. He hadn't told me that.

*Picture: the spirit the player sees, in plain robes (changed 2026-12-27; before that it was the sword). Never his portrait in bronze armor: the armor would give away the torn piece in 🏛️ Siltikalun, so it isn't shown anywhere before Act 3. The meaning of his name is a deliberate clue to "the priest whose eyes are stone" (Act 3).*

## 🐍 Sanki
Name: "serpent"

**After the legend** (`village_yalan_legend`) **or, if skipped, after the sword wakes** (`ruins_sword_wakes`)
> It coiled around the valley and watched over everything, until a priest's touch poisoned its sight. It tore that sight into scales, and slept.

**After the first scale** (`shrine_scale`, M5)
> I saw the valley as it does. The hills were breathing.

*Picture: an old stone carving, since nobody alive has seen it.*
