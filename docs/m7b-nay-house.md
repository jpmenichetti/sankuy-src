# Sankuy — Ñay's house (M7b) · v1

*Last updated: 2027-01-01 · Status: **idea approved by Juan Pablo** (2027-01-01). A small milestone, built after M7.*

**For Claude Code**
- M7 comes first. Nothing here changes the comic or its pictures.
- New numbers go in `config/`. Places go in the level files.
- Items marked *(detail)* are Claude's suggestions that Juan Pablo hasn't tested yet. They can be tuned.
- The layout comes from reading the level files, not from running the game. Confirm it in the game first.
- No new images and no dialog changes.

---

## 1. Why

Frame 9 of the comic shows 🌸 Ñay's bean rows with her house behind them, and her lamp goes out. In the game, the farm has only 🌱 Ulun's house: she stands at the fence and lives nowhere. The comic opens onto that same farm, so a player would look for the house and not find it.

---

## 2. What to build

**A house for 🌸 Ñay on the farm map**, at the far end of her bean rows, as in `assets/incoming/intro_09_beans.png`.

### Place
- The top right corner of `levels/farm.txt`, which is the far side of her field on screen.
- Suggested block: lines 2 to 5, columns 41 to 46 *(detail)*. This replaces the green ends of the bean rows on lines 3 and 5, and the tree at line 4, column 45. The tree at line 6, column 41 is removed too: it stood in front of the window.
- The green ends on lines 7 and 9 stay, so some of her beans are still green, as in the comic.
- Add it to `buildings` in `levels/farm.json`.

### Look
It must be recognizable as the house in frame 9, and different from Ulun's at a glance:
- Long and low, with the straw roof sloping on all four sides and no chimney. Variant 3 of `house.gd` is the closest.
- Plain ochre walls, a little warmer than the other houses *(detail)*.
- Firewood against the right wall, which variant 3 already has. The trees along the map's edge hide that wall, so the two baskets stand in front, to the right of the door, as in the comic.
- **One window to the left of the door**, on the side the camera sees. Variant 3 tries to place a single window in the middle of the front and skips it when it is too close to the door, so this house would probably have none there.
- The houses in 🏡 Sankan and Ulun's farmhouse don't change.

### Behavior
- Like the other houses: it blocks walking and sight, and the door stays closed. No interior and no scene.
- In the morning the window is dark.
- At dusk, when her rows are green again (`seen:shrine_first_memory`), the window is lit: the lamp that went out in the comic is back *(detail)*. Nobody comments on it.

### Check while building
- `farm_nay_intro`, `farm_nay_call`, the red marker and the walk to 🌸 Ñay work as before. She doesn't move.
- The first view of the farm, when the cone opens, isn't blocked by the house.
- `tests/blocking.json` records what blocks walking and sight on each map. Only the farm's entry should change, and only at the new house and the removed tree.
- A game saved before this change still opens on the farm, and Ulun never appears inside the house.

---

## 3. Done when

- [ ] 🌸 Ñay's house stands at the far end of her bean rows.
- [ ] Someone who has just seen the comic recognizes it as the house in frame 9, and doesn't confuse it with Ulun's.
- [ ] Its front window can be seen, dark in the morning and lit at dusk.
- [ ] Some of her beans are still green in the morning.
- [ ] The first scene, the walk to 🌸 Ñay and the tremor work as before.
- [ ] A save made before M7b still works.

**Juan Pablo's part:** playtest. Watch the comic, then walk to 🌸 Ñay and look for the house.

**Start with:** `/ce-plan M7b — Ñay's house (docs/m7b-nay-house.md)`
