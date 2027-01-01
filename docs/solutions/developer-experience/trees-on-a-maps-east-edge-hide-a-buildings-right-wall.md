---
title: Trees on a map's right edge hide a building's right wall
date: 2027-01-01
category: developer-experience
module: levels, scripts/props/house.gd
problem_type: developer_experience
component: tooling
severity: medium
applies_when:
  - "Placing a building or a prop against the right (east) edge of a map"
  - "Planning details that must be seen on a building's right wall"
  - "Screenshotting a map in a later story state, such as at dusk"
symptoms:
  - "A detail built on the right wall does not show in any screenshot"
  - "A --story screenshot keeps the morning light"
tags: [godot, camera, level-layout, buildings, screenshots, trees, m7b]
---

# Trees on a map's right edge hide a building's right wall

## Context

The camera sits toward +x and +z (yaw 45 in `config/camera.tres`), so a building normally shows two walls: the front and the right. In M7b (PR #57), Ñay's house was put at the right edge of the farm, one column inside the border trees. The spec note and the plan both put two baskets and the firewood against the right wall. Neither could be seen. The first fix, moving the baskets to the front-right corner, was still hidden.

## Guidance

- A building next to the border trees has one visible wall, the front. Put everything the player must see there: the door, the window, the props.
- Say this while planning, before promising a detail on the side wall. The other choice is to remove the trees beside the building, which is the user's call.
- Screenshot the real spot before settling where a detail goes. A test that the node exists passes while trees cover it.

The baskets ended up just right of the door. The firewood stayed on the right wall, hidden, and the playtest approved it that way.

## Screenshotting a later story state

`--story=` sets its flags after the map has loaded, so anything applied at load, such as the time of day, does not change. For a dusk picture, write a throwaway save and continue from it:

```json
{"version": 1, "map": "farm", "spot": [41, 6], "hearts": 3,
 "flags": ["visited:farm", "seen:shrine_first_memory"]}
```

```bash
tools/dev.sh screenshot <out.png> --save=<scratch>/dusk.json --continue
```

Pass no other game arguments: with `--look=` the run skipped the title screen instead of continuing. The game saves into that file, so rewrite it before each run.
