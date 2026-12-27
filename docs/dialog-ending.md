# Sankuy — The ending (Act 3): comic, final sequence and dialog

*Started 2026-12-26 · Status: complete first draft, structure and dialog approved by Juan Pablo (2026-12-26).*

Same format as `dialog-siltikalun.md`. It starts right after `[house_empty]` in `dialog-mountain.md`. The staging and hint rules in that file apply here too.

**Shape:** a wordless comic with nothing to press, then one continuous playable sequence to the end. No shrine, no heart chests, no other scenes that take control away. The dialog plays while the player moves.

**What 👁️ Kalunuyki can see:** the pieces of him in the 💠 scales are awake while Ulun carries them, so he can see without the cone. When the scales go back to 🐍 Sanki, he loses that sight. From then on he sees only through the cone, and he is visible only inside it. **If Ulun can see him, he can see Ulun.**

---

## 1. The comic: "The night the hills woke"
Same look and rules as the intro comic (`m7-opening.md`, section 2): three pages, 12 frames, no words.

**Page 1 — The climb**
1. Very wide: Ulun, tiny, climbs the dark hills. The deer walk ahead, and silver moths light the grass.
2. A healed fox waits at a turn, looking back at him.
3. Close-up: his boot has scraped the grass away. Underneath, a jade scale.
4. The hillside slowly rises and falls. *(made by the game)*

**Page 2 — The waking**
5. Very wide: the hills tear open and 🐍 Sanki lifts its head, its eyes clouded. It doesn't fit: its body crosses the gaps into the other frames.
6. The four 💠 scales leave Ulun's hands and float up.
7. The gold light on both great eyes.

**Page 3 — The hands**
8. One eye clears. The other stops halfway.
9. Close-up: Ulun's hands on the sword, with the pale hands from the marsh's reflection closing over them.
10. 👁️ Kalunuyki's stone eyes, terrified.
11. He pulls himself out of the sword, over the edge of the frame, solid, in the bronze armor with a piece missing.
12. Black. The gold cone opens and he is standing in it. The frame grows and becomes the game. *(made by the game)*

---

## 2. The fight
**Place for sections 2 to 5:** 🐍 Sanki's head, between its two eyes. One eye is clear, the other half grey. If Ulun falls, he restarts at section 2 or 3, never at the comic.

Hitting 👁️ Kalunuyki works at first, but every time Ulun looks at him he grows stronger.
```
[final_enter]
# the gold cone opens on Kalunuyki: solid, in bronze armor with a piece missing
👁️ KALUNUYKI: No. Not the dark. Not again.
🌱 ULUN: You said you guarded the sword.
👁️ KALUNUYKI: I did. From everyone but me.

[final_hit_1]
👁️ KALUNUYKI: Strike, then. But look at me while you do it.

[final_hit_2]
# he is bigger and brighter than before
👁️ KALUNUYKI: I never wanted the valley, farmer. I only wanted to see it.

[final_hint]
# only if the player keeps attacking
🌱 ULUN: He only has the light I give him.
```

## 3. The dark
The player wins by covering the sword's eye and not looking, even when he begs.

**Test early:** a player used to fighting may not realize that the answer is to stop looking. 👁️ Kalunuyki should weaken visibly whenever the light leaves him.
```
[final_covered]
# the player covers the eye; steps and armor in the dark, searching
👁️ KALUNUYKI: Farmer? Uncover it.
👁️ KALUNUYKI: Where are you? Farmer!
👁️ KALUNUYKI: Only a little longer. Only enough to see.

[final_uncovered]
# only if the player uncovers the eye; he is right there, and stronger
👁️ KALUNUYKI: There you are.
```

## 4. The colors
```
[final_colors]
# still covered; the steps have stopped; the pale cone grows with the first light
👁️ KALUNUYKI: ...What is there?
🌱 ULUN: The sky. It's pink at the edge.
👁️ KALUNUYKI: And below?
🌱 ULUN: The fields. They're green.
# a pause
🌱 ULUN: The boy knew. That you couldn't see.
👁️ KALUNUYKI: ...He knew?
🌱 ULUN: The whole time. He held your hand anyway.
# a long silence
👁️ KALUNUYKI: Nine. Ten. Eleven.
🌱 ULUN: Now the stair.
# the pale hands open and let go of the sword
```
*The last two lines are the boy's, from the forest memory. Ulun says his part, and the priest finally does the one thing he never could: he lets go.*

## 5. Both eyes, and the dawn
The player uncovers the sword and lights the last grey eye, but it won't open alone. He has to step back until both fit in the cone, like 🏛️ Siltikalun's door.
```
[final_both_eyes]
# only if the player is stuck
🌱 ULUN: It won't wake by halves. I have to see all of it.

[final_dawn]
# both eyes open; the cone is gone; for the first time, the whole screen is clear
# the player can walk and look for as long as he likes
🌱 ULUN: ...So this is what you see.
# slowly, Ulun's own pale cone returns, as wide as the scales made it
```

## 6. The guardians
```
[final_guardians]
# the foot of the hills; four stone giants in the morning light; the first still holds out its hand
# the player presses Interact: Ulun lays the sword in it, and the sword's eye closes
🌱 ULUN: You asked first.
# he walks on; when he looks back, there is only grass
```
*Nobody saw them walk there. Like the statues in 🏛️ Siltikalun, they move only when no one is looking.*

## 7. The way home
```
[final_yalan]
# Yalan, halfway up the path with her staff, out of breath
🌧️ YALAN: 🌱 Ulun! The sword! It's him, he's the...
# she sees his empty hands
🌱 ULUN: I know. He let go.
🌧️ YALAN: ...I climbed half a hill to tell you that.
🌧️ YALAN: The boy signed the last page. ✋ Tawlun.
🌱 ULUN: Put him in the story.
🌧️ YALAN: And the priest? How does his end?
🌱 ULUN: Say he was afraid of the dark.
🌱 ULUN: And that he wasn't alone.

[final_nay]
# all forty rows are green
🌸 ÑAY: Forty rows. That's a lot of beans. I could use some help.
🌱 ULUN: You never ask for help.
🌸 ÑAY: I'm asking.

[final_kalnal]
# the well; the cup is still on the rim, full
🪣 KALNAL: Said it'd be warm.
# the player presses Interact: Ulun drinks
# last image: the two of them at the well; behind them, very slowly, the hills breathe
```
*✋ Tawlun, "light-hand", is a sister name to 🌱 Ulun, "earth-hand". The legend in the intro ended with "The story doesn't say." Now it does.*
