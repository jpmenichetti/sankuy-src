# Sankuy — Story draft: Siltikalun, the later shrines and the ending

*Draft 10 · 2026-12-24 · **Not canon yet, except where marked approved.** The approved story is in `story-bible.md`. Parts Juan Pablo approves move there, and then to the repo.*

Agreed starting points: three more shrines after 🏛️ Siltikalun, and 👁️ Kalunuyki was going blind. Approved 2026-12-23: 🐍 Sanki is the hills around the village, and the shape and tone of the 🏛️ Siltikalun chapter (section 2). Everything else here is a proposal.

---

## 1. Why 👁️ Kalunuyki did it

He was the priest who read the carvings aloud at every shrine. Then his sight began to fail. He hid it: he memorized the walls and the number of steps between them, and let a young novice lead him by the hand, calling it teaching. The novice knew, and wrote it down (approved 2026-12-24; see the third shrine).

He served a being that saw everything, and he was losing the little he saw. He never asked 🐍 Sanki for help. He was ashamed, and afraid the answer would be no. Instead he took 🗡️ Nilpauyki, the eye of the sun, and reached for the serpent's sight. He meant to take only enough to see again. But once he saw everything, he couldn't let go, and his grip poisoned it.

**The price:** his eyes turned to stone. And part of him stayed stuck in the serpent's sight (approved 2026-12-23): when 🐍 Sanki tore its sight apart, he was torn with it, so each 💠 scale holds a piece of him.

What this gives the story:
- His fear of the dark is real, so his sorrow in Acts 1 and 2 isn't an act. Only the reason he gives for it is.
- "Light. After so long... light" in the approved intro gains a second meaning.
- He and Ulun mirror each other. Both see only a little; Ulun accepts it.

---

## 2. 🏛️ Siltikalun (M5): scenes and dialog

Same format as `dialog-intro.md`. Gold cone throughout, except the last image.

**Chapter shape (approved 2026-12-23):** river → grey wood (first combat) → door → inscription → offering room → watching hall → guardian → 💠 scale, vision and memory → home.

**Review status:** the whole chapter was reviewed scene by scene with Juan Pablo (2026-12-23). **The final dialog now lives in `dialog-siltikalun.md`; make changes there.** The copy below stays only for its design notes.

**Time of day:** river in the morning; grey wood overcast; shrine interior dark; way home and village at dusk; Ulun's house at night (see the spec, section 3).

**Rules for this chapter**
- Only Ulun hears 👁️ Kalunuyki.
- The priests' sacred writing shows only in the gold light. Everything else, such as the children's drawings, is visible normally.
- The sword heals corrupted animals; it does not kill them.
- The poison travels in water and corrupts what the water touches. It runs from the cracked seal, through a channel under the shrine, out to the wood and the river. The watching hall is dry, so its statues are not corrupted.
- Memories come from 👁️ Kalunuyki and are seen through his eyes, blurred. The vision is 🐍 Sanki's: clear, from above.

**Tone (approved 2026-12-23):** Ulun ends the chapter trusting 👁️ Kalunuyki, with one small doubt. He does not work out that the hills are 🐍 Sanki; 👁️ Kalunuyki knows and stays vague.

### The river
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
*What watched him were the stone guardians. This is also where Kalnal learns that the sword talks.*

### The grey wood (first combat)
The enemies are deer: shy when healthy, dangerous when poisoned. Their eyes are clouded, so they are blind, hunt by sound and charge at noise. Ulun steps aside, the deer crashes into a tree, and he strikes while it is dazed. Standing still makes them lose him.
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

[wood_herd]
# no dialog
# a clearing with a few thick trees; three deer stand apart, grey and still, heads low
# one hears Ulun and charges; the crash of its antlers against a tree wakes the second
# the third stays outside the cone, circling: hooves, breathing, a faint shape in the fog
# when the last one is healed, the three gather, look back once, and run off together
# silence; then the serpent's face of the door appears between the trees
```
*Design notes for the herd: every crash and swing gives away Ulun's position; a charging deer can knock down another; it escalates from one to two to three; dying restarts at the edge of the clearing. Hearing range, charge speed and dazed time are tunable in `config/`.*

*Heart chest 1 (approved 2026-12-24): just off the path, between the first deer and the herd. Easy to spot, and it helps before the harder fight.*

### The door: both eyes at once
The door is a huge stone serpent face with two closed eyes, set far apart. Each eye is a sun carving. An eye shuts again when the cone leaves it, so both must be lit together. Up close the cone reaches only one; the player has to step back. A fallen push block hides one eye from further back and must be moved first.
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
*Hint: the hills are the serpent, and nobody notices because they live too close.*

### The inscription he won't read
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
*The eye is his: the third shrine shows the line intact.*

### The offering room
No puzzles or enemies. Three things to examine; the layout should lead to the drawings last. This is where the priests caught 👁️ Kalunuyki: he hid among the toys and they dragged him out. No blood, no bodies.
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
*Hints: the tall figure is him; he remembers noise, not faces, because he was going blind; the bronze is missing from his own armor when he appears in Act 3.*

### The watching hall
A hint only, with no required puzzle: the third shrine turns "moves when unseen" into a mechanic. The statues move only while unseen and never attack: the poison hasn't reached them, and they recognize the prisoner.
```
[shrine_watching_hall_1]
# two rows of stone statues, heads bowed, on a dry raised floor; water runs somewhere below
# Ulun walks between them
# he looks away and back: every head is raised, facing the sword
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
*Heart chest 2 (approved 2026-12-24): in a niche closed by a sun carving, on the wall Ulun has already walked past. When the scrape of stone makes him turn around, his gold cone can find it. It is optional and rewards looking back, right before the guardian.*

### The guardian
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
*The fight: the guardian follows the gold light. While Ulun looks at it, it faces him behind a stone shield and can't be hurt. When he shines the cone on a wall, it turns toward the lit spot and shows the glowing crack in its back; he has to hear it turn, look back and strike before it turns again. Three strikes, faster each time. It rehearses the ending: Ulun wins by looking away.*

*The open hand asks for the sword. Ulun doesn't understand it until Act 3.*

### The first scale
```
[shrine_scale]
# the sealed chamber; the scale lies in a stone basin, clouded; grey water spills over the edge
👁️ KALUNUYKI: Hold your gaze on it. Do not look away.
🌱 ULUN: You said that about the guardian. Looking away is what beat it.
👁️ KALUNUYKI: I was afraid, farmer. When you look away, I am in the dark.
👁️ KALUNUYKI: This time, I am sure. Look.
# the grey burns off; the scale shines like jade; the water runs clear
# VISION: the valley from high above; three grey threads of water run down into it, from a marsh, a forest and a mountain; the hills form a long, curved line; something breathes slowly
🌱 ULUN: I saw the valley. All of it. The hills were... breathing.
👁️ KALUNUYKI: You saw as 🐍 Sanki sees. For a moment.
🌱 ULUN: Is that where it sleeps?
👁️ KALUNUYKI: Somewhere near. One 💠 scale shows only so much.
🌱 ULUN: And there's more grey water. Three streams of it.
👁️ KALUNUYKI: Three more 💠 scales.
# the cone widens

[shrine_first_memory]
# MEMORY, through his eyes: a crowd of children, their laughter loud and clear, their faces only blurs; a young man's hands trace carved letters as he reads aloud
🌱 ULUN: Those weren't my hands.
👁️ KALUNUYKI: ...No. They were mine. The 💠 scale kept them.
🌱 ULUN: You were reading to children. You said you were a guardian.
👁️ KALUNUYKI: We were priests first, farmer. All of us. Some were given a blade to keep.
🌱 ULUN: Why would a scale of 🐍 Sanki keep your memory?
👁️ KALUNUYKI: It saw everything, once. Even me.
```
*Hints: the blurred faces and the fingers on the letters show he was already losing his sight. The guardian answer is a half-truth. The last answer is a lie: the scale holds a piece of him because he seized the serpent's sight.*

### Back in 🏡 Sankan
```
[river_kalnal_return]
# the healed deer drink at the river; Kalnal sits on the bank with his bucket
🪣 KALNAL: You came back.
🌱 ULUN: You waited.
🪣 KALNAL: I was checking the water.
# he fills the bucket and tastes it
🪣 KALNAL: Tastes like water. ...Mostly. There's still grey coming down from the marsh.

[village_nay_first_scale]
🌸 ÑAY: Shoots. Green ones. Two whole rows.
🌱 ULUN: Then it's working.
🌸 ÑAY: It's two rows, 🌱 Ulun. I have forty.
🌸 ÑAY: ...Thank you. Now go and get the rest.

[village_yalan_first_scale]
🌱 ULUN: I saw the valley from above. The hills were breathing.
🌧️ YALAN: My grandmother never let us dig up there. "Let it lie," she said.
🌱 ULUN: Let what lie?
🌧️ YALAN: I asked her that too. She gave me bread and changed the subject.
🌱 ULUN: And I saw 👁️ Kalunuyki. He was a priest. He read to children.
🌧️ YALAN: A priest. ...Was he.
# she looks at the sword and says nothing more
```

### Last image: the eye to the wall
```
[house_sword_to_wall]
# night, Ulun's house; he leans the sword by the door, its eye facing the room
👁️ KALUNUYKI: The marsh is next. We should not rest, farmer.
🌱 ULUN: I'm going to sleep.
# he lies down; the gold light falls across the bed
# a pause; he gets up and turns the sword until its eye faces the wall
# the cone fades from gold to pale white; the room goes dark
```
*Once the sword turns, 👁️ Kalunuyki's silence is the point: he has told Ulun that he is in the dark when Ulun looks away. This is Ulun's small doubt, and it prepares the ending (winning by not looking, and the cone turning pale again). The cone fade is a suggestion to confirm in playtest.*

---

## 3. The three later shrines (Act 2)

**Heart chests (approved 2026-12-24).** Every shrine's chapter has exactly two, outside or inside the shrine, and both are optional. Rules are in the spec, section 5.

Each shrine has its own region, uses sight in a new way, and returns a memory. The player *sees* the memory, through his failing eyes; 👁️ Kalunuyki then explains it, and each explanation fits a little worse.

| | Second | Third | Fourth |
|---|---|---|---|
| **Name** (all approved) | Nalliuyki (na-lli-UY-ki) | Yawalumpa (ya-wa-LUM-pa) | Yampumpa (yam-PUM-pa) |
| **Meaning** | ojo de agua | casa del bosque | casa de la noche |
| **Region** | flooded marsh, very still water | old, dense forest | high mountain pass, always dark |
| **Sight idea** | **Reflection.** Clear, still water shows what is really there; grey water shows nothing (approved 2026-12-23, details below) | **Unseen movement.** What is seen stays still; the rest drifts (approved 2026-12-24, details below) | **Darkness.** Outside the cone there is nothing at all, not even dimmed ground. Light is seen: the gold draws everything to Ulun (approved 2026-12-24, details below) |
| **Guardian** | can't be seen directly, only in its reflection; its steps make ripples that hide it | moves only when you look away; turn too early and it is guarded, too late and it hits | carries no light and hunts the sword; cover the eye, slip behind it, uncover and strike |
| **Memory shown** | he washes his eyes in the water, again and again | a novice leads him by the hand along a forest path | he kneels before 🐍 Sanki, one hand on the sword |
| **What he says** | "A rite of cleansing." | "I was teaching the boy." | nothing |
| **What it really is** | he was trying to cure his blindness | he could no longer walk alone | the moment before the theft |

All three names came from the Ulmanuyla tool. Nalliuyki was approved 2026-12-23 and the other two 2026-12-24. Nothing was added to the dictionary.

### Second shrine: water is an eye (main idea approved 2026-12-23)

**The rule.** Clear water sees; grey water is blind. Water is how 🐍 Sanki watches the valley, which is why the poison travels in it. It is the same rule as the deer: grey eyes are blind, clear eyes see. Only this shrine's sacred pools show the truth, and only when the gold cone rests on them.

**Cleaning a pool.** The grey returns as long as it flows from the 💠 scale, so running water can't be cleaned. A pool that has been cut off can:
1. Close the gate, or push a block, so no more grey flows in.
2. Hold the gold cone on the pool until the grey burns off.
3. The water is now clear and still, and shows the truth.

**Puzzle ideas**
- *First room (teaches the rule):* a grey pool shows nothing; once cleaned, a door appears in its reflection.
- *Hidden path:* a gap looks empty; the reflection shows stepping stones. Watch the water, not your feet.
- *The true one:* four identical sun carvings, only one has a reflection. A false one wakes an enemy.
- *Still water:* walking and running streams make ripples that break the reflection.
- *Gates as trade-offs:* opening a gate raises the water to reach new places, but lets the grey back in. Order matters: fill, close, clean.

**Room order (approved 2026-12-23)**
1. **Marsh.** Everything is grey. 👁️ Kalunuyki warns Ulun off the water.
2. **First pool.** Block the inflow, clean the pool; a door appears in its reflection.
3. **Hidden path.** Cross the gap by watching the water.
4. **The true one.** Four sun carvings, one reflection.
5. **Gate room.** Fill, close, clean, then stand still to read the reflection.
6. **Guardian.**
7. **💠 Scale and memory.** He washes his eyes, again and again.
8. **Way out.** All the water clears; Ulun sees the hands.

**Heart chests (approved 2026-12-24).** One in the marsh, on a small island guarded by a frog. One inside, in an alcove whose door shows only in the reflection of a cleaned pool; the camera rule below applies. Its room is still to be chosen.

**Camera rule (approved 2026-12-23).** From the fixed camera, a pool can only reflect what stands behind it. Every hidden door, carving or path needs its pool in front of it, on the camera side.

**The guardian (approved 2026-12-23).** It can't be seen directly, only in its reflection, and its steps make ripples that hide it.
- The sword swings where Ulun looks, so he can't watch the water and strike at once. He finds the guardian in the pool, turns, and strikes from memory.
- The room is fed by the cracked seal, so he must close a gate before he can clean the pool.
- After each hit, the guardian smashes the gate open and the grey returns. Three rounds, each with a different gate.

**The way out.** When the 💠 scale is purified, all the water clears at once. Ulun passes a pool and sees himself holding the sword, with a second pair of hands closed over his.
```
👁️ KALUNUYKI: Do not look at the water, farmer.
```
He says the same line in the marsh, with an excuse: "The poison looks back." On the way out the poison is gone, so only the bare line is left, and the player learns why he said it (approved 2026-12-23).

**Fallback.** If playtests show the rule is confusing, use polished bronze mirrors for the reflections and let water only carry the grey.

### Third shrine: what is seen stays still (main idea approved 2026-12-24)

**The rule.** 🐍 Sanki's gaze held this forest in place. With its sight gone, the trees, doors and walls here drift whenever nobody is looking. The gold cone holds them still, like a small piece of that gaze. The rule belongs to this forest and its shrine only. The statues in 🏛️ Siltikalun's watching hall are different: they move by their own will.

**What it means.** Looking is a way of holding on, and some paths open only when Ulun lets go. That is what 👁️ Kalunuyki never could do, and it prepares the ending.
- The wider cone now has a cost: looking away is harder.
- 👁️ Kalunuyki sees only what the cone holds still, so he never sees anything move. In the marsh his counted steps were right; here they are wrong.

**The guardian (approved 2026-12-24).** While Ulun watches it, it is frozen and can't be hurt. He turns his back, listens to it come, and turns while it is mid-swing, when its crack is open. Too early and it is still guarded; too late and it hits him.

**The inscription (approved 2026-12-24).** Every shrine carries the same three lines. The priests chiselled the third one out when they erased the traitor. They never found this copy, because its wall drifts. In 🏛️ Siltikalun only its eye mark is left.

> *Here rests a scale of the serpent.*
> *Let no hand wake it.*
> *A second eye sleeps inside.*

- **The truth:** each 💠 scale holds a piece of 👁️ Kalunuyki. Ulun has been waking him, one scale at a time.
- **The innocent answer:** a serpent has two eyes, and the second vision showed two hollows.
- If the player found the eye mark in 🏛️ Siltikalun, Ulun adds: "That eye again."

In the shrine, 👁️ Kalunuyki reads the first two lines and stops at the third (short version; the full scene is in `dialog-forest.md`):
```
👁️ KALUNUYKI: The rest is worn. I cannot read it.
🌱 ULUN: It looks sharper than the others.
👁️ KALUNUYKI: ...I cannot read it, farmer.
# Ulun copies the marks: he rubs his bread cloth with Suntun's charcoal
```
That night 🌧️ Yalan reads it with help from the old papers, while the sword is at home. Ulun goes back to the house, and the chapter ends:
```
🌱 ULUN: 🌧️ Yalan read me the last line.
👁️ KALUNUYKI: A serpent has two eyes, farmer. It means nothing more.
🌱 ULUN: ...I didn't tell you what it said.
# no answer; the cone fades to pale white
```
*He gives himself away as a liar, but not as the priest.*

**The novice's papers (approved 2026-12-24).** The boy who led him by the hand wrote the papers in 🌧️ Yalan's grandmother's chest. He knew the priest was going blind. His family passed the papers down, along with the saying "Let it lie." The line that names the traitor, *"the priest whose eyes are stone"*, is in them, not on any wall. 🌧️ Yalan reads slowly and reaches that page only after the fourth shrine, when Ulun has already left for the hills. The player learns the truth just before he does, and she can't warn him in time. It has to stay hidden until then, because 👁️ Kalunuyki told Ulun in the intro: "My eyes are stone."

**Room order (approved 2026-12-24)**
1. **Forest edge.** The path closes behind Ulun. 👁️ Kalunuyki counts his steps: "Eleven steps, then the stair." There is no stair.
2. **The fox trail.** A small maze with several fox encounters (layout below). *Heart chest 1:* in a hollow tree that is only there after Ulun looks away and back.
3. **The shy door.** It opens only while Ulun's back is turned. This teaches the shrine's rule.
4. **The two statues.** Hold one still with the cone while the other walks onto a floor plate.
5. **The backwards room.** The bridge builds itself only behind him, so he crosses without looking. *Heart chest 2:* on a side ledge, for players who stop halfway.
6. **The drifting wall.** The inscription, in a quiet room before the fight.
7. **Guardian.** Healed, it gently covers the sword's eye. The cone goes pale, and Ulun can still see. 👁️ Kalunuyki panics.
8. **💠 Scale, vision and memory.** The vision shows the hills again, but they have moved since last time. The memory: the novice's hand.
9. **Way out.** The forest holds still again, and the path is where it should be.
10. **Night in the village.** 🌧️ Yalan reads the line, then the last scene with the sword.

**Grey foxes (approved 2026-12-24).** They track Ulun's scent, so standing still doesn't hide him. They creep up from behind and freeze in the light. A frozen fox can be struck and healed; the danger is that looking at one frees the others.

**The maze (approved 2026-12-24).** Four clearings in a row. A wrong path only leads back to the same clearing, and healed foxes stay healed.
- *What never moves:* each clearing has one old standing stone, like the stepping stones in the marsh. Small handprints are scratched on it at a child's height: one on the first, two on the second, and so on. They tell the player how far he has come. The novice made them for himself, so he wouldn't get lost while leading the priest, and never told him, to spare his pride. The memory explains them later.
- *Clearing 1, one fox:* a single path. Teaches the fox.
- *Clearing 2, two foxes:* three paths. The right one is where the running water sounds loudest, because the grey stream comes from the shrine.
- *Clearing 3, one fox:* no way on. Look away and back, and a path opens. Doing it again shows the hollow tree with heart chest 1.
- *Clearing 4, three foxes:* the path is there, but it closes if Ulun stops watching it. Heal the foxes first, then walk with his eyes on the path.

**The villager (approved 2026-12-24).** 🪓 Suntun, the woodcutter at the forest's edge, watches his hut so it won't move. He teaches the rule and says the theme aloud: "Sometimes you have to let a thing move."

**Dialog:** in `dialog-forest.md`. All scenes were reviewed 2026-12-24, and that file is the reference.

### Fourth shrine: light is seen (approved 2026-12-24)

**The rule.** On the mountain there is nothing outside the cone. The gold light shows Ulun the way, but it also shows everything else where he is. He can **cover the sword's eye with his hand**, as the third guardian did.

| | Gold (eye open) | Pale (eye covered) |
|---|---|---|
| **Sight** | far and clear | short at first; it slowly grows as his eyes adjust |
| **Danger** | draws everything toward him | nothing notices him |
| **Can do** | heal, open carvings, read | see faint things the gold drowns out: stars, glowing moss, old marks |
| **👁️ Kalunuyki** | sees | blind and afraid |

**What it means.** Wait in the dark and you'll see more. 👁️ Kalunuyki never waited; he reached for the serpent's sight instead. The main skill here is choosing when to be seen. Sound only helps with the guardian.

**Control.** Hold the left trigger, or right-click with the mouse. Ulun can't swing the sword while he covers the eye.

**The villager.** 🐐 Tilli, a blind goatherd below the pass. She lost her sight years ago, asked for help, and got a goat with a bell. She is what 👁️ Kalunuyki could have been.

**Grey moths.** There are a lot of them: they come in big swarms, and every moth is healed by a single hit. One swing clears every moth it touches. They are drawn to the light, and each one that lands on the sword narrows the cone. When Ulun covers the eye, they lose him.

**Room order**
1. **Morning in the village.** 🪣 Kalnal is back. 🌧️ Yalan reads faster now, and the boy's pages are getting sadder.
2. **The goat path.** 🐐 Tilli asks Ulun to find a goat that has wandered off. Its bell is too far for the gold cone to reach, so he covers the eye, waits and lets his sight grow. It teaches the new move with no danger.
3. **The pass.** One moth, then a swarm. *Heart chest 1:* on a side ledge marked by glowing moss, which the gold light drowns out.
4. **The lamp hall.** Old lamp stones keep glowing for a few seconds after the gold light touches them. Ulun lights one to draw the moths away, then opens a sun carving on the other side.
5. **The star room.** The floor is full of holes. Painted stars on the ceiling show the safe path, but only in the pale light. *Heart chest 2:* one star is out of line with the others and leads to a hidden corner.
6. **The last handprint.** A quiet room before the fight. Beside the seal's door, visible only in the pale light, is a hand like those in the forest, but grown up. The novice came back as a man to help seal the last scale.
7. **The guardian.** It ignores Ulun and hunts the sword. He covers the eye, listens for its steps, slips behind it, then uncovers the light and strikes.
8. **It takes the sword.** Healed, it lifts the sword out of his hands and turns toward a deep chasm. Ulun crosses the dark with only his own sight and holds out an open hand, as the first guardian did to him. It gives the sword back, slowly. He asks for it because one 💠 scale is still poisoned and nothing else can heal it. It is his choice, made with open eyes, and it makes him partly responsible for what follows.
9. **💠 Scale, vision and memory.** The vision: the valley from the hills, and one tiny gold light on the mountain. It is Ulun, seen by something looking straight at him. He understands what the hills are. The memory: 👁️ Kalunuyki kneels before 🐍 Sanki, one hand on the sword. For once, he explains nothing.
10. **The way down.** 👁️ Kalunuyki warns Ulun about a loose stone outside the cone. He shouldn't be able to see it: the second eye is awake.
11. **The empty house.** Ulun goes straight to the hills without stopping at the village. That night 🌧️ Yalan finds the page and hurries to his door. Nobody is there.

Dialog is still to be written.

### Rising suspicion
- After the second shrine, he starts to hurry Ulun and dislikes stops in the village.
- In the third, he says he can't read the intact line, then shows that he knows what it says (see the third shrine above).
- In the fourth, the guardian ignores Ulun completely and goes for the sword.

The scene where Ulun loses the sword is now part of the fourth shrine (room 8 above).

---

## 4. Act 3: where the serpent sleeps, and the ending

**The place (approved 2026-12-23, now in the story bible).** 🐍 Sanki never left. The hills around 🏡 Sankan *are* the serpent, asleep under earth and grass for so long that people forgot. The first vision shows it; the player can work it out early. The name Sankan, "serpent valley", was literal all along.

**The restoration.** Ulun climbs the hills at night with four 💠 scales. Meanwhile, 🌧️ Yalan reaches the page in the novice's papers that names the priest, too late to warn him (approved 2026-12-24). The serpent stirs, blind and in pain. The fight is about reaching its eyes and holding the gold cone on them.

**The betrayal.** As the last of the grey burns off, Kalunuyki speaks through the sword: this is the moment he waited for. He takes hold of the sight again. The approved idea stays: **he is visible only inside Ulun's cone.**

**The turn.** He can see only through Ulun's eyes. In the last phase Ulun wins by choosing *not* to look: he turns the cone away, the light leaves the priest, and he is alone in the dark he always feared.

**The mercy.** Ulun looks back at him, once, not to fight. He lets the priest see the valley turning green. Then the stone eye of the sword closes.

**Last image.** Ulun puts 🗡️ Nilpauyki down. The cone turns pale white again, as at the start, but it stays as wide as the scales made it. The sight is his own.

---

## 5. Decisions for Juan Pablo

1. ~~The serpent is the hills around the village.~~ **Approved 2026-12-23.**
2. **Shrine names:** ~~Nalliuyki~~ (**approved 2026-12-23**), ~~Yawalumpa~~ and ~~Yampumpa~~ (**approved 2026-12-24**).
3. **The ending:** winning by looking away, then one act of mercy. Does this fit the tone you want?
4. ~~The 🏛️ Siltikalun dialog in section 2.~~ **Reviewed 2026-12-23**, now in `dialog-siltikalun.md`.
5. ~~Key and switch puzzles in 🏛️ Siltikalun.~~ **Dropped from M5 (2026-12-23).** They wait for a later shrine.

The rules agreed on 2026-12-23 are now in the story bible (v1.3) and the spec (v0.5). The third and fourth shrines' approved parts are in the story bible (v1.9).

**Needs testing before it's promised:** the truthful reflections (second shrine). Claude Code should prototype one room, the hidden path, to check that the reflection is easy to read from the fixed camera. Test the camera rule in section 3 first. Bouncing the cone around corners was dropped (2026-12-23): flat water can't do it, and it is harder to build.
