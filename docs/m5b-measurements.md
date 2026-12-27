# M5b measurements: the freeze when a map changes

Longest frame at the moment the map changes, in milliseconds, in a 1600 by 900 window with the screen's refresh wait off, on Juan Pablo's Mac. Measure again with `tools/dev.sh hitch`.

| Change | Before | After | Longest usual frame |
|---|---|---|---|
| Stairs open on the farm | 1431 | 27 | 17 |
| Shrine door opens in the wood | 382 | 69 | 15 |
| East road opens in the village | 392 | 25 | 14 |
| The ruins collapse | 49 | 21 | 11 |

The cause was rebuilding the whole map, and above all repainting the ground picture pixel by pixel (1.3 seconds of the farm's 1.4). Now the ground repaints only around the tiles that changed, and the changed map is built ahead of time, while the screen is black on arriving, and swapped in. Arriving on a map that can change does that extra build behind the black screen.

The shrine door's 69 ms is about four frames. It happens as the camera turns to the door.
