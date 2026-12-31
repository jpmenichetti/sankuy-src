# Sankuy — Siltikalun dialog (M5, reworked in M5b) · v2

*Last updated: 2026-12-27 · Status: **reviewed scene by scene with Juan Pablo** (2026-12-23; first rest added 2026-12-27; v2: M5b changes from `docs/m5b-first-dungeon-fixes.md` section 2, approved 2026-12-27). This file is the reference for the chapter's dialog.*

**How to read this file**
- Same format as `dialog-intro.md`: the icon comes before every name. In the real `dialog/` files, speaker labels are plain IDs (`ULUN:`) and names in the text are tags (`{Nilpauyki}`). Icons here are emoji stand-ins.
- Lines starting with `#` are stage directions (events), never shown as text.
- Cone color: **warm gold** throughout, until the last image, when it fades to **pale white**.
- Only Ulun hears 👁️ Kalunuyki.
- Fight, puzzle and lighting details are in the spec (sections 3 and 9).

Icons: 🌱 Ulun · 👁️ Kalunuyki · 🗡️ Nilpauyki · 🐍 Sanki · 🌧️ Yalan · 🌸 Ñay · 🪣 Kalnal · 🏡 Sankan · ☀️ Nilpaumpa · 🏛️ Siltikalun · 💠 scale

---

## 1. The river (morning)
```
[river_kalnal]
🪣 KALNAL: This is as far as I go.
🌱 ULUN: You've never crossed?
🪣 KALNAL: Once. As a boy. Got as far as the door.
🌱 ULUN: What happened?
🪣 KALNAL: Nothing. But something was watching me. I ran all the way home.
# across the water, the far bank is grey
🪣 KALNAL: It wasn't grey then.
🪣 KALNAL: If it goes bad in there, drop that thing and run.
🌱 ULUN: I can't. Its light burns the grey away.
🪣 KALNAL: Who says?
🌱 ULUN: ...The sword.
# Kalnal looks at the sword for a long moment
🪣 KALNAL: And does it say you'll come back?
🌱 ULUN: ...No.
🪣 KALNAL: Then I'm saying it. Come back.
```

## 2. The grey wood (overcast; first combat)
```
[wood_first_deer]
# grey trees, no wind; a grey stream runs through the wood; hooves scrape somewhere outside the cone
🌱 ULUN: Something's out there.
👁️ KALUNUYKI: I see only what you see. Listen. Then look.
# he finds it: a stag, its fur grey and cracked, its eyes clouded
🌱 ULUN: It's only a deer. They always run.
# it lowers its antlers toward his voice
👁️ KALUNUYKI: Not this one. Move!

[wood_deer_healed]
# the last strike flashes gold; the grey burns off; its eyes clear
# it looks at Ulun; then it sees the sword, and bolts
🌱 ULUN: It's alive. The light healed it.
🌱 ULUN: Then I could heal the fields. The whole valley.
👁️ KALUNUYKI: And tomorrow the grey returns. The poison flows from the 💠 scale. End it there.
🌱 ULUN: It was scared.
👁️ KALUNUYKI: Blind things often are.

[wood_chest]
# the cone finds a stone chest behind the trees, just off the path; plays once
🌱 ULUN: Something's behind those trees. A chest.
🌱 ULUN: It's old. Let's see if it still opens.

[wood_chest_opened]
# the heart has flown to the hearts row, and every heart is full; plays once
🌱 ULUN: It's warm. I feel stronger.

[wood_herd]
# no dialog
# a clearing with a few thick trees; three deer stand apart, grey and still, heads low
# one hears Ulun and charges; the crash of its antlers against a tree wakes the second
# the third stays outside the cone, circling: hooves, breathing, a faint shape in the fog
# when the last one is healed, the three gather, look back once, and run off together
# silence; then the serpent's face of the door appears between the trees
```

## 2b. The first rest
The first resting place, outside the shrine's door. Plays only the first time Ulun rests anywhere. Rules in the spec, section 5.
```
[first_rest]
# Ulun sits; the cone closes
👁️ KALUNUYKI: Why have you closed your eyes?
🌱 ULUN: I'm tired.
👁️ KALUNUYKI: ...Do not be long.
```
*First hint that he hates the dark, before he admits it after the first scale.*

## 3. The door: both eyes at once
```
[shrine_arrival]
# grey grass; the door is a stone serpent's face with both eyes closed
🌱 ULUN: Even the moss is grey here.
👁️ KALUNUYKI: The poison is close.
🌱 ULUN: That door has a face. Its eyes are shut.
👁️ KALUNUYKI: The old priests closed them. You know what opens them.

[shrine_door_one_eye]
# one eye opens in the gold light, then shuts when the cone moves away
🌱 ULUN: It closed again.
👁️ KALUNUYKI: It will not wake by halves, farmer.

[shrine_door_hint]
# only if the player is stuck for a while
👁️ KALUNUYKI: You stand too close. Step back.

[shrine_door_opens]
# both eyes open together; the serpent's mouth opens into the dark
🌱 ULUN: I had to step back to see all of it.
👁️ KALUNUYKI: It is so with many things.
```

## 4. The inscription (interior dark from here)
```
[shrine_inscription]
# a smooth, worn wall; where the gold cone falls, carved letters fill with light
🌱 ULUN: There's writing. It wasn't there a moment ago.
👁️ KALUNUYKI: It was. It waits for the right light.
# first line lights up
👁️ KALUNUYKI: "Here rests a scale of the serpent."
# second line lights up
👁️ KALUNUYKI: "Let no hand wake it."
# the third line stays dark: deep chisel marks

[shrine_inscription_scratched]
# optional: if the cone rests on the third line, one mark glows faintly under the scratches
🌱 ULUN: Someone took a chisel to this one. But there's a mark left. An eye.
👁️ KALUNUYKI: ...The serpent's, no doubt.
🌱 ULUN: You don't sound sure.
👁️ KALUNUYKI: It is one mark, farmer. Come.
```

## 5. The offering room
Three things to examine; the layout leads to the drawings last.
```
[shrine_offerings_toys]
# one side is untouched: clay bowls in neat rows, a small clay lamb
🌱 ULUN: Toys. Someone left toys here.
👁️ KALUNUYKI: Children brought them. For 🐍 Sanki to watch over.

[shrine_offerings_struggle]
# the other side is wrecked: smashed bowls, blade cuts in the wall, long scrapes across the floor to the door
🌱 ULUN: Someone fought here.
👁️ KALUNUYKI: The tremor, farmer.
🌱 ULUN: The dust is thick on the pieces. This is old. And something was dragged out.
# half-buried in the dust: a torn piece of bronze armor
👁️ KALUNUYKI: ...Leave it where it lies.

[shrine_offerings_drawings]
# scratched low on the wall, at a child's height: a smiling serpent; then empty houses and lambs lying on their sides; then the serpent, its eyes scribbled out, and a tall figure beside it
🌱 ULUN: They drew it smiling. Then they stopped.
🌱 ULUN: You remember them? The children?
👁️ KALUNUYKI: I remember the noise they made. And then the quiet.
```

## 6. The watching hall
```
[shrine_watching_hall_1]
# two rows of stone statues, heads bowed, on a dry raised floor; water runs somewhere below
# Ulun walks between them; he looks away and back: every head is raised, facing the sword
🌱 ULUN: They moved.
👁️ KALUNUYKI: I saw nothing move.
🌱 ULUN: You only see what I see.
👁️ KALUNUYKI: Then neither of us saw it. Walk on.

[shrine_watching_hall_2]
# near the far door, a scrape of stone behind him; he turns: every blade is lifted, pointing at the sword
🌱 ULUN: Like the ones under my field. Blades pointing in.
👁️ KALUNUYKI: They honor 🗡️ Nilpauyki.
🌱 ULUN: That isn't what it looks like.
👁️ KALUNUYKI: Do not turn your back on them, farmer.
```

## 7. The guardian and the seal
```
[shrine_guardian_wakes]
# a great round seal in the far wall, cracked down the middle; grey water runs from it into a channel in the floor
# a stone guardian kneels in the water, its back to the seal; pale light runs through its cracks
🌱 ULUN: The water. It's coming from in there.
🌱 ULUN: It goes under the floor. To the wood. To the river. To our well.
👁️ KALUNUYKI: The seal is failing. And its guardian knelt too close, too long.
# it lifts its head, turns past Ulun's face, and looks straight at the sword
🌱 ULUN: It isn't looking at me.
👁️ KALUNUYKI: Raise the blade! And do not look away from it!

[shrine_guardian_hint]
# only if the player is stuck; a strike glances off the shield
🌱 ULUN: It follows the light. Not me. The light.
👁️ KALUNUYKI: Keep your eyes on it, farmer!
🌱 ULUN: No. I don't think I will.

[shrine_guardian_falls]
# the grey burns off; the cracks go dark; the guardian lowers its blade, calm
🌱 ULUN: It's stopped. It's awake.
# it looks at Ulun, then at the sword; slowly, it reaches out an open hand
🌱 ULUN: What does it want?
👁️ KALUNUYKI: Nothing. Its work is done. Leave it.
# the hand stays open; the stone goes still
🌱 ULUN: It was only doing its job.
👁️ KALUNUYKI: Yes. They were always faithful.

[shrine_seal_opens]
# the healed guardian is still, its hand held out; behind it, the cracked seal carries a sun carving
👁️ KALUNUYKI: Now the seal. Open it.
🌱 ULUN: The wall said to let no hand wake it.
👁️ KALUNUYKI: It is already waking, farmer. Would you leave it to rot?
# the gold cone rests on the carving; the seal breaks open
```

## 8. The scale and the memory
```
[shrine_scale]
# the sealed chamber; the scale lies in a stone basin, clouded; grey water spills over the edge
👁️ KALUNUYKI: Hold your gaze on it. Do not look away.
🌱 ULUN: You said that about the guardian. Looking away is what beat it.
👁️ KALUNUYKI: I was afraid, farmer. When you look away, I am in the dark.
👁️ KALUNUYKI: This time, I am sure. Look.
# the grey burns off; the scale shines like jade; the water runs clear
# VISION (clear, from above): the valley; three grey threads of water run down into it, from a marsh, a forest and a mountain; the hills form a long, curved line; something breathes slowly
🌱 ULUN: I saw the valley. All of it. The hills were... breathing.
👁️ KALUNUYKI: You saw as 🐍 Sanki sees. For a moment.
🌱 ULUN: Is that where it sleeps?
👁️ KALUNUYKI: Somewhere near. One 💠 scale shows only so much.
🌱 ULUN: And there's more grey water. Three streams of it.
👁️ KALUNUYKI: Three more 💠 scales.

[shrine_scale_taken]
# Ulun walks to the basin; the scale rises from the water and floats to his hand; the cone widens slowly
🌱 ULUN: The light is wider. I can see more of the room.
👁️ KALUNUYKI: So can I, farmer. So can I.
# the sword's eye flares gold; the memory begins

[shrine_first_memory]
# MEMORY (through his eyes): a crowd of children, their laughter loud and clear, their faces only blurs; a young man's hands trace carved letters as he reads aloud
🌱 ULUN: Those weren't my hands.
👁️ KALUNUYKI: ...No. They were mine. The 💠 scale kept them.
🌱 ULUN: You were reading to children. You said you were a guardian.
👁️ KALUNUYKI: We were priests first, farmer. All of us. Some were given a blade to keep.
🌱 ULUN: Why would a scale of 🐍 Sanki keep your memory?
👁️ KALUNUYKI: It saw everything, once. Even me.
```

## 9. The way home (dusk)
```
[river_kalnal_return]
# the healed deer drink at the river; Kalnal sits on the bank with his bucket
🪣 KALNAL: You came back.
🌱 ULUN: You waited.
🪣 KALNAL: I was checking the water.
# he fills the bucket and tastes it
🪣 KALNAL: Tastes like water. ...Mostly. There's still grey coming down from the marsh.

[river_kalnal_again]
# every talk after that one; the bucket stays beside him
🪣 KALNAL: Go on home, 🌱 Ulun. I'll sit here a while.

[village_nay_first_scale]
🌸 ÑAY: Shoots. Green ones. Two whole rows.
🌱 ULUN: Then it's working.
🌸 ÑAY: It's two rows, 🌱 Ulun. I have forty.
🌸 ÑAY: ...Thank you. Now go and get the rest.

[village_nay_again]
# every talk after that one
🌸 ÑAY: Still two rows. I counted again. Go and sleep, 🌱 Ulun.

[village_yalan_first_scale]
🌱 ULUN: I saw the valley from above. The hills were breathing.
🌧️ YALAN: My grandmother never let us dig up there. "Let it lie," she said.
🌱 ULUN: Let what lie?
🌧️ YALAN: I asked her that too. She gave me bread and changed the subject.
🌱 ULUN: And I saw 👁️ Kalunuyki. He was a priest. He read to children.
🌧️ YALAN: A priest. ...Was he.
# she looks at the sword and says nothing more

[village_yalan_again]
# every talk after that one
🌧️ YALAN: A priest who read to children. ...Let me think about that, child.
```

## 10. Last image: the eye to the wall (night)
```
[house_sword_to_wall]
# Ulun's house; he leans the sword by the door, its eye facing the room
👁️ KALUNUYKI: The marsh is next. We should not rest, farmer.
🌱 ULUN: I'm going to sleep.
# he lies down; the gold light falls across the bed; a pause
👁️ KALUNUYKI: Sleep, farmer. I'll watch.
# he gets up
🌱 ULUN: No. You won't.
# he turns the sword until its eye faces the wall
# the cone fades from gold to pale white; the room goes dark
# he walks back to the bed and lies down to sleep; a short silence
👁️ KALUNUYKI: ...Farmer? I can't see. Farmer?
```

---

## Hints planted in this chapter
- **The hills are 🐍 Sanki:** "I had to step back to see all of it"; the breathing hills; 🌧️ Yalan's grandmother.
- **👁️ Kalunuyki is the priest:** the eye under the chisel marks; the tall figure in the drawings; the bronze missing from his armor; the statues' blades; "We were priests first"; 🌧️ Yalan can't let it go.
- **He was going blind:** he remembers noise, not faces; the blurred children; his fingers on the letters.
- **He wants the sight for himself:** "So can I, farmer. So can I."
- **The guardian's open hand** asks for the sword.
- **How he can be beaten:** "When you look away, I am in the dark"; the guardian fight; the sword turned to the wall.
