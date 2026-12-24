extends Node
## Decides, every frame, how each enemy is drawn from what Ulun can see.

## Drawn normally.
const SHOWN := 0
## Drawn as a faint, detail-less shape in the fog.
const FOG := 1
## Not drawn at all.
const HIDDEN := 2
