# Sankuy — Dialog: the mountain and Yampumpa, the fourth shrine

*Started 2026-12-24 · Last updated 2026-12-26 · Status: complete first draft, reviewed scene by scene with Juan Pablo (2026-12-26).*

Same format as `dialog-siltikalun.md`. Room order, puzzles, moths and guardian are in `story-draft.md`, section 3.

**Route:** village → goat path (🐐 Tilli) → pass → shrine → straight to the hills. Ulun doesn't stop at the village on the way back.

**The rule of this mountain:** light is seen. Covering the sword's eye hides Ulun.

---

## Rules (agreed 2026-12-26)
- **Staging.** Characters are flat cutouts, so everyday actions never need new drawings of hands. Show them with the object, a sound and a small movement made in code. A big moment can have one special full pose. In this chapter that is only Ulun's open hand (section 8).
- **Hints.** Ulun talks to himself, about himself, and never gives orders.

---

## 1. The village (morning)
```
[mountain_morning_kalnal]
# early; Kalnal at the well, two cups on the rim, one full and one empty
🪣 KALNAL: My father poured the first cup for whoever was up early.
🪣 KALNAL: I stopped when it went grey.
# the player drinks the full cup (see staging)
🌱 ULUN: So you're starting again.
🪣 KALNAL: Looks like it.
# the second cup fills; it stays on the rim
🌱 ULUN: Who's that one for?
🪣 KALNAL: You. Tonight.
🌱 ULUN: It's a long way up, 🪣 Kalnal. I may not make it by tonight.
🪣 KALNAL: Then it'll be warm. I'm not pouring it out.
```
**Staging**
- The cups are tiny 3D shapes on the well's rim, built in code. The water is a small blue disc that shows or hides.
- *Drinking:* the player presses Interact at the cup. Ulun leans toward the well, a swallow is heard, and the cup is empty.
- *Pouring:* water sound; the second cup's water appears. Kalnal only leans a little.

```
[mountain_morning_yalan]
# Yalan at her door; the papers are in a pile beside her
🌱 ULUN: It can hear you.
🌧️ YALAN: Let it. The boy's a man in these pages. He's stopped drawing in the margins.
🌧️ YALAN: He writes one line over and over. "I should have told him."
🌱 ULUN: Told who?
🌧️ YALAN: He doesn't say. Someone he loved, I think.
# the gold light trembles; nobody speaks
```
*Answers the forest: "...Then no one told me."*

## 2. The goat path
```
[goat_path_tilli]
# the path climbs into shadow; a woman sits beside a white goat, her back to Ulun
🐐 TILLI: That's a loud light you've got.
🌱 ULUN: You can see it?
🐐 TILLI: I can't see a thing. I can hear every moth on the mountain talking about it.
🌱 ULUN: How long have you...
🐐 TILLI: Years. It went a little at a time. First the stars, then the goats, then my own feet.
🌱 ULUN: What did you do?
🐐 TILLI: Asked for help. They gave me a goat.

[goat_path_favor]
# a small bell, far up the slope; the gold cone reaches only bare rock
🐐 TILLI: That's my youngest. Can you see him?
🌱 ULUN: No. He's too far.
🐐 TILLI: Not with that thing shouting. Put your hand over it.
👁️ KALUNUYKI: Farmer, do not.
# the player covers the eye; almost everything goes black
🌱 ULUN: Now I can't see anything.
🐐 TILLI: Give it a moment. People never give it a moment.
# slowly the pale cone grows: rocks, stars, a small goat on a ledge
🌱 ULUN: ...There he is.

[goat_path_goodbye]
🐐 TILLI: The dark isn't empty. It's just slow.

[goat_path_after]
# further up; the eye is open again
👁️ KALUNUYKI: Do not do that again.
🌱 ULUN: It was only a moment.
👁️ KALUNUYKI: Not for me.
```
**Staging**
- *Covering the eye:* the sword in Ulun's hand changes to its dormant picture (`nilpauyki_dormant`, already made) and the cone turns pale. No drawing of the hand.

## 3. The pass
```
[pass_first_moth]
# bare rock; nothing beyond the cone; one grey moth lands on the sword and the cone narrows a little
🌱 ULUN: It's only a moth.
# one swing; it turns silver and rises like a spark
🌱 ULUN: That was easy.
# a sound like dry leaves; ten moths, then hundreds
🌱 ULUN: ...That's not one moth.

[pass_hint]
# only if the player is stuck
🌱 ULUN: They want the light. So I'll put it out.

[pass_covered]
# the first time he covers the eye in the swarm; black; the wings lose interest and drift off
👁️ KALUNUYKI: Farmer? What is happening? Tell me!
🌱 ULUN: They're leaving.
👁️ KALUNUYKI: What else? What is there?
# the pale cone grows slowly
🌱 ULUN: Rock. A ledge. There's moss on it, and it's glowing. Blue, I think.
👁️ KALUNUYKI: ...Someone used to do that for me.
🌱 ULUN: Do what?
👁️ KALUNUYKI: Tell me the colors.
```
*The glowing moss marks heart chest 1. Their roles are reversed: he is the blind one, and Ulun tells him what is there.*

## 4. The lamp hall
```
[lamps_first]
# round stone lamps; the gold cone touches one; it keeps glowing after the cone moves on
🌱 ULUN: It's still lit.
👁️ KALUNUYKI: Lamp stones. They drink the light and give it back slowly.
# the moths leave the sword and gather on the lamp
🌱 ULUN: They like it better than us.
👁️ KALUNUYKI: Then be quick. It does not last.

[lamps_hint]
# only if the player is stuck
🌱 ULUN: One light for them. One for the door.
```

## 5. The star room
```
[stars_enter]
# in gold: a floor full of holes and a bare ceiling; he covers the eye; painted stars appear
🌱 ULUN: There are stars on the ceiling.
👁️ KALUNUYKI: There were never stars in this room.
🌱 ULUN: They're painted. They only show in the dark.
👁️ KALUNUYKI: ...I always brought a lamp.

[stars_odd]
# optional: he looks at the star that is out of line (heart chest 2)
🌱 ULUN: That one's in the wrong place.
```

## 6. The last handprint
```
[last_hand]
# a quiet room before the seal's door; in the pale light, a handprint on the wall, at Ulun's own height
🌱 ULUN: There's a hand here. Like the ones in the forest.
👁️ KALUNUYKI: The child's?
🌱 ULUN: It was. It's the size of mine now.
# a pause
👁️ KALUNUYKI: He came here? After?
🌱 ULUN: After what?
# no answer
```
*"After?" is a slip: the seals were made after the theft.*

## 7. The guardian
```
[guardian4_enter]
# heavy steps in the dark; a stone giant crosses the edge of the cone, coming straight for the sword
🌱 ULUN: The others looked at the sword. This one wants it.
👁️ KALUNUYKI: Cover the eye, farmer!
🌱 ULUN: You hate that.
👁️ KALUNUYKI: Cover it!

[guardian4_hint]
# only if the player is stuck; the eye is covered
🌱 ULUN: It can't find me in the dark. If I can get behind it...
```
*He is more afraid of being caught than of being blind.*

## 8. The open hand
```
[guardian4_takes_sword]
# healed, the giant stands, closes its hand on the blade and lifts it away; the cone goes pale
👁️ KALUNUYKI: Farmer! Do not let it take me!
# it walks to the edge of a chasm and holds the sword over the dark

[guardian4_open_hand]
# the player crosses the dark with the pale cone, and stops in front of it
🌱 ULUN: I know he lies. You've been trying to tell me, all four of you.
🌱 ULUN: But there's one scale left, and nothing else burns the grey.
# the player presses Interact: Ulun holds out an open hand
# a long pause; the giant lays the sword in it; the cone turns gold
👁️ KALUNUYKI: ...You asked for me back.
🌱 ULUN: I asked for the sword.
```

## 9. The last scale and the memory
```
[scale4]
# VISION: the valley at night, seen from the hills; one tiny gold light on the mountain
🌱 ULUN: That light. That's me.
# he lifts the sword; far away, the tiny light lifts too
🌱 ULUN: The hills are looking at me.
👁️ KALUNUYKI: Now you know where it sleeps.
🌱 ULUN: You always knew.
👁️ KALUNUYKI: Would you have believed me?
# the cone widens

[scale4_memory]
# MEMORY: he kneels before something vast that breathes slowly; his hand trembles on the sword
🌱 ULUN: You were kneeling to 🐍 Sanki.
# no answer
🌱 ULUN: Your hand was on the sword. What did you ask for?
👁️ KALUNUYKI: Nothing.
# a pause
👁️ KALUNUYKI: 🐍 Sanki is waiting, farmer. We should go.
```
*"Nothing" sounds like an evasion, but it is the exact truth: he never asked 🐍 Sanki for help, he just took. The player understands it in Act 3.*

## 10. The way down
```
[mountain_way_down]
# a narrow path; the gold cone points straight ahead
👁️ KALUNUYKI: Mind the loose stone on your left.
# Ulun steps over it, walks on, and stops; he turns the cone back to look at it
🌱 ULUN: I wasn't looking there.
👁️ KALUNUYKI: Were you not?
# Ulun covers the eye with his hand and walks on; for the first time, Kalunuyki doesn't protest
```
*The second eye is awake: he no longer needs Ulun's cone, so he no longer minds the dark.*

## 11. The empty house (night)
```
[house_empty]
# Yalan hurries past the well, where the cup is still full; Ulun's door is open, and the sword is gone
🌧️ YALAN: 🌱 Ulun?
# she holds the page to her lantern
🌧️ YALAN: "The priest whose eyes are stone."
🌧️ YALAN: Stone. Eyes. ...👁️ Kalunuyki.
🌧️ YALAN: He told us. He told us his name.
# far away on the dark hills, one small gold light is climbing
```
**Staging:** the camera rests on the full cup for about a second as she passes. No dialog about it.
