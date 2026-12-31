# Sankuy — Intro dialog (M4, reworked in M4c and M5b) · v5

*Last updated: 2026-12-27 (v5: M5b changes from `docs/m5b-first-dungeon-fixes.md` section 2; v4: M4c changes from `docs/m4c-first-scenes.md` section 2; v3: collapse in both branches, hidden exit to the well) · Status: **approved by Juan Pablo** (2026-12-21).*

**How to read this draft**
- Lines are shown as they will look in the game: the icon comes before every name, both as speaker and inside the text. In the real `dialog/` files, speaker labels are plain IDs (`ULUN:`) and names in the text are tags (`{Nilpauyki}`); `dialog/terms.json` adds the icons. Icons here are emoji stand-ins.
- Lines starting with `#` are stage directions (events), never shown as text.
- A line may end with `@when flag` or `@unless flag`: it plays only then. The suffix is not part of the text.
- Each name has one form only (see story bible, section 7).
- Cone color: **pale white** in scenes 1–5, **warm gold** from scene 6 on.

Icons: 🌱 Ulun · 👁️ Kalunuyki · 🗡️ Nilpauyki · 🐍 Sanki · 🌧️ Yalan · 🌸 Ñay · 🪣 Kalnal · 🏡 Sankan · ☀️ Nilpaumpa · 🏛️ Siltikalun · 💠 scale

---

## 1. Morning at the farm (pale cone)
Opens the game. 🌱 Ulun steps out of his house and looks at his field. 🌸 Ñay is at the fence between the two farms, too far to be seen.
```
[farm_ulun_morning]
🌱 ULUN: I washed my hands twice last night. Still grey under the nails.
🌱 ULUN: It's only a patch. Things grow back.
🌸 ÑAY: 🌱 Ulun! Over here, by the fence. You need to see this.
🌱 ULUN: 🌸 Ñay never calls anyone for help.
```
If he heads for the village or the old stones before talking to her, she calls again.
```
[farm_nay_call]
🌸 ÑAY: 🌱 Ulun! Over here, by the fence. You need to see this.
```
When he talks to her:
```
[farm_nay_intro]
🌱 ULUN: Morning, 🌸 Ñay. What happened?
🌸 ÑAY: Look at my beans. Yesterday they were green. This morning, grey.
🌸 ÑAY: Touch a leaf. Go on.
🌱 ULUN: ...It crumbles. Like ash.
🌸 ÑAY: Half my rows, overnight. And it isn't rot. Rot is wet and smells. This is dry, and it smells of nothing.
🌱 ULUN: I saw grey on the edge of my field too. Near the old stones.
🌸 ÑAY: Then it's moving. If it takes the harvest, 🏡 Sankan goes hungry this winter.
🌸 ÑAY: 🌧️ Yalan keeps saying the valley is "losing its sight." Old stories. Stories won't feed us.
🌸 ÑAY: But go and ask her. Ask 🪣 Kalnal too, his well's gone strange. Somebody in 🏡 Sankan must know something.
```

## 2. 🌧️ Yalan, the storyteller (in the village; one of the three talks before the tremor)
```
[village_yalan_legend]
🌧️ YALAN: 🌱 Ulun. Sit, sit. You have the face of someone who has touched a grey leaf.
🌱 ULUN: 🌸 Ñay says you know what it is.
🌧️ YALAN: I know a story. Whether it's the same thing, you decide.
🌧️ YALAN: Long ago, before 🏡 Sankan had a name, the serpent 🐍 Sanki coiled around this valley.
🌧️ YALAN: It did not rule. It watched. Every field, every stream, every newborn lamb. And nothing withered while 🐍 Sanki watched.
🌧️ YALAN: It had priests who tended its shrines. 🏛️ Siltikalun, beyond the river, was one of them.
🌧️ YALAN: But one priest wanted more than to serve. He wanted to see what 🐍 Sanki saw. Everything, all at once.
🌧️ YALAN: He reached for the serpent's sight... and his touch poisoned it.
🌧️ YALAN: To save the valley, 🐍 Sanki tore its sight into 💠 scales, and the priests sealed each one away in a shrine, where the poison could do no harm.
🌧️ YALAN: Then 🐍 Sanki slept. And the valley stayed green for longer than anyone can count.
🌱 ULUN: And the priest? What happened to him?
🌧️ YALAN: The story doesn't say. It doesn't even keep his name. That's what happens to such names.
🌧️ YALAN: But my grandmother used to say: seals are like fences. Nothing holds forever.
🌱 ULUN: And when they break?
🌧️ YALAN: Then the grey comes. Field by field.
🌱 ULUN: You think that's what's happening?
🌧️ YALAN: I think I'm an old woman who tells stories. Mostly.
🌧️ YALAN: Ask 🪣 Kalnal about his water. The well knows things before we do. @unless seen:village_kalnal_before
```

## 3. 🪣 Kalnal, the well-keeper (before the sword)
```
[village_kalnal_before]
🪣 KALNAL: Water's low. Lower every day.
🌱 ULUN: Is the well drying up?
🪣 KALNAL: Not drying. Turning. Tastes of stone now. Grey at the bottom of the bucket.
🪣 KALNAL: You live by the old stones, don't you? The ones in your field.
🌱 ULUN: They've always been there.
🪣 KALNAL: Yes. Buried. Leave them that way.
🪣 KALNAL: Nothing good was ever buried for no reason.
```

## 4. The tremor (when 🌱 Ulun reaches his field, only after all three village talks: 🌸 Ñay, then 🌧️ Yalan and 🪣 Kalnal in either order)
```
[field_tremor]
🌱 ULUN: The grey's reached the old stones. It's worse than 🌸 Ñay's...
# the ground shakes; Ulun stumbles; camera shake
🌱 ULUN: The ground!
# the field cracks open between the old stones, revealing steps leading down
🌱 ULUN: Stairs? Under my field?
🌱 ULUN: There's a cold draft coming up. And... a faint light, far down.
```

```
[field_too_early]
# plays when Ulun reaches the old stones before the village talks are done; no tremor
🌱 ULUN: The grey's thick here. I should ask in the village before I go poking at it.

[village_both_done]
# plays right after the second of the two village talks (🌧️ Yalan and 🪣 Kalnal, either order)
🌱 ULUN: The old stones. I'd better go and look.

[field_collapsed]
# plays once, with the sword, when Ulun walks up to the collapsed hole in the field
🌱 ULUN: Buried again. Twice as deep.
👁️ KALUNUYKI: Good. Let it stay buried.
```

## 5. Inside ☀️ Nilpaumpa (pale cone; dark ruins, so the narrow cone matters)
```
[ruins_entrance]
🌱 ULUN: Carvings on every wall. Serpents, all of them.
🌱 ULUN: Someone built this place to be found. Or to never be found.

[ruins_sun_seen]
# plays once, the first time his cone finds the sun carving, and only before he has the sword
🌱 ULUN: A sun, with an eye. It's the only one.

[ruins_statues]
# broken stone guardians line the hall; all of them face the altar
🌱 ULUN: Statues. Guards, maybe. All broken. The tremor must have done this.
🌱 ULUN: Strange. They're all facing the same way. Toward the far end.

[ruins_find_sword]
# a sword rests on a stone altar; the stone in its hilt is dull, like a closed eye
🌱 ULUN: A sword. The stone in the hilt looks like a closed eye.
🌱 ULUN: 🪣 Kalnal said to leave buried things alone.
> choice: Take it | Leave it

[ruins_find_sword_leave]
🌱 ULUN: Not mine to take.
# rubble falls near the stairs; dust pours from the ceiling; the altar's light flickers
🌱 ULUN: The whole place is coming down.
# continues to [ruins_collapse]: the one tremor of this path comes there, before the sword
```

## 6. The sword wakes (the cone turns warm gold here)
```
[ruins_sword_wakes]
# Ulun draws the sword; the eye stone opens and glows; the cone shifts from pale white to warm gold
🌱 ULUN: It's warm. And everything I look at... it's brighter.
👁️ KALUNUYKI: Light. After so long... light.
🌱 ULUN: Who's there? Show yourself!
👁️ KALUNUYKI: Peace, farmer. You cannot see me. I am in the blade you hold.
👁️ KALUNUYKI: I am 👁️ Kalunuyki. I was guardian of 🗡️ Nilpauyki, the eye of the sun, when this valley was young.
👁️ KALUNUYKI: I was laid here with it, to keep it until it was needed.
🌱 ULUN: You're... a ghost?
👁️ KALUNUYKI: A memory, mostly. And a poor one. My eyes are stone. I see only what 🗡️ Nilpauyki's light shows me.
👁️ KALUNUYKI: Turn your head. Yes. What you look at, I see.
👁️ KALUNUYKI: Tell me, farmer. Does the valley wither?
🌱 ULUN: Grey. In the fields, in the well. It's spreading.
👁️ KALUNUYKI: Then the seals are failing, and 🐍 Sanki's sight is going dark. It begins again.
🌱 ULUN: 🌧️ Yalan told a story about that. A priest who wanted the serpent's sight.
👁️ KALUNUYKI: ...Old stories grow strange in the telling. What matters is what comes next.
# on the Leave path the collapse already happened: continues to [ruins_guide]; on the Take path, to [ruins_collapse]
```

## 7. Escaping ☀️ Nilpaumpa: the collapse, the hidden passage and the call
Both choices lead here, but never with two tremors. The stairs collapse, and the only way out is a hidden passage opened by looking at a sun carving with the gold cone (first use of the mechanic). The passage climbs up into the village well.
```
[ruins_collapse]
# a final tremor: the seal on Nilpaumpa breaks completely; the stairs collapse. Take it: after the sword wakes. Leave it: before the sword is drawn, and this is the only tremor on that path.
🌱 ULUN: The stairs! We're trapped. @unless left_it
🌱 ULUN: The stairs are gone. We're trapped. @when left_it
🌱 ULUN: ...Fine. If I'm going to be buried down here, I'm not going empty-handed. @when left_it
# on the Leave path Ulun turns back to the altar and draws the sword; continues to [ruins_sword_wakes], which ends in [ruins_guide]

[ruins_guide]
👁️ KALUNUYKI: No. There is another way. Look at the walls, farmer. Find the sun.

[ruins_sun_carving]
# a faint sun carving on the wall; when the gold cone falls on it, it glows and the wall slides open
🌱 ULUN: It opened... because I looked at it?
👁️ KALUNUYKI: 🗡️ Nilpauyki's light opens what the old priests closed. Remember that.
🌱 ULUN: You know this place well, for a guardian.
👁️ KALUNUYKI: I had a long time to learn it.

[ruins_statues_after]
# plays about halfway along the hidden corridor, well after the secret door; the statues are out of sight behind him
🌱 ULUN: Those statues back there. Their blades all point inward. At the altar. At the sword.
👁️ KALUNUYKI: They guarded 🗡️ Nilpauyki for an age. The tremor was cruel to them.
🌱 ULUN: Guarded it... facing it?
👁️ KALUNUYKI: Toward what they protected, farmer. Come. We have little time.

[ruins_call_to_shrine]
👁️ KALUNUYKI: 🐍 Sanki's sight lies in its 💠 scales, sealed in shrines across the land. The poison leaks from them now.
👁️ KALUNUYKI: The first rests in 🏛️ Siltikalun, the old shrine beyond the river.
🌱 ULUN: The one in 🌧️ Yalan's story.
👁️ KALUNUYKI: 🗡️ Nilpauyki's light can burn the poison from a 💠 scale. Each one you recover will return a little of 🐍 Sanki's sight. And of mine.
🌱 ULUN: And then the grey stops?
👁️ KALUNUYKI: Then the serpent sees again, and the valley heals.
👁️ KALUNUYKI: A stone guardian watches each shrine. If the poison has reached it, it will not know friend from foe.
👁️ KALUNUYKI: Go quickly. We have waited long enough.
🌱 ULUN: "We"?
👁️ KALUNUYKI: The valley and I, farmer. The valley and I.

[ruins_passage_end]
# the passage narrows and climbs; damp stone, the sound of dripping water; a circle of daylight above
🌱 ULUN: Water. And light, up there. A shaft...
🌱 ULUN: This is the village well.
# Ulun climbs out of the well in Sankan; continues to [village_kalnal_after]
```

## 8. After the sword (villager reactions)
```
[village_nay_after]
🌸 ÑAY: 🌱 Ulun, what is that glow? Where did you find a sword?
🌱 ULUN: Under my field. There were stairs.
🌸 ÑAY: Stairs. Under your field. Of course there were.
🌱 ULUN: It says the grey will stop if I take it to 🏛️ Siltikalun.
🌸 ÑAY: "It says"? ...You know what, I don't care. If it saves the beans, go.

[village_yalan_after]
🌧️ YALAN: Let me see. Oh... 🗡️ Nilpauyki. The eye of the sun.
🌧️ YALAN: I never thought I'd see it outside a story.
🌱 ULUN: There's a voice in it. 👁️ Kalunuyki. He says he was its guardian.
🌧️ YALAN: A guardian. Hm. Stories have those too.
🌧️ YALAN: Be careful whose eyes you lend it to, child.

[village_kalnal_after]
# plays right as Ulun climbs out of the well
🪣 KALNAL: ...You came up out of my well.
🌱 ULUN: There's a passage down there. It goes all the way under my field. To the old ruins.
🪣 KALNAL: Under the village. All this time. No wonder the water tastes of stone.
🪣 KALNAL: I told you. Nothing good is buried for no reason.
🌱 ULUN: This might fix the well.
🪣 KALNAL: Might. That thing looks at you when you're not looking at it. I don't like it.
🪣 KALNAL: Go if you must. But watch it as closely as it watches you.
🪣 KALNAL: Come on. I'll walk you to the river.
# he sets off toward the river; the goal becomes "Follow Kalnal"
```

## 9. Villagers of 🏡 Sankan (unnamed; the same before and after the sword)
Spoken by `VILLAGER`: no name and no icon over the bubble.
```
[villager_adult_1]
VILLAGER: My beans are fine. I check them every hour, but they're fine.

[villager_adult_2]
VILLAGER: We boil the water now. It still tastes of stone.

[villager_adult_3]
VILLAGER: Good morning, 🌱 Ulun. Well. Morning, anyway.

[villager_adult_4]
VILLAGER: If the harvest fails, my brother says we should leave. Leave for where?

[villager_adult_5]
VILLAGER: 🌧️ Yalan told me that story when I was small. I slept badly for a week.

[villager_child_1]
VILLAGER: I touched a grey leaf and it fell apart. Don't tell my mother.

[villager_child_2]
VILLAGER: The birds don't come to the fields anymore. Did you notice?

[villager_child_3]
VILLAGER: I'm not scared of the grey. I'm only walking fast.
```

---

## Hints planted for the twist
- 👁️ Kalunuyki dodges 🌧️ Yalan's legend ("Old stories grow strange in the telling").
- The statues face inward, and his explanation doesn't quite fit.
- "It begins again": a slip, since he was there the first time.
- "And of mine": the 💠 scales restore him too.
- "We have waited long enough."
- "You know this place well, for a guardian." / "I had a long time to learn it."
- 🌧️ Yalan: "Be careful whose eyes you lend it to." 🪣 Kalnal: "Watch it as closely as it watches you."
