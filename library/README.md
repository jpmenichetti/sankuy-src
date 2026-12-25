# The library and the valley map

Two files feed the pause menu. The game reads them again each time the menu opens, so you can edit and look straight away (no rebuild needed when running the app next to this repo).

## library.txt: the character library

Each character is an entry:

```
[Ulun]                       a name from dialog/terms.json
picture: library_ulun        the picture in assets/illustrations/ (no .png)
meaning: earth-hand          what the name means
@always                      a paragraph shown from the start
text lines, with {Name} tags
@when has_sword | seen:river_kalnal    shown once ANY of these is true
more text
```

An entry appears once its first paragraph shows. Later paragraphs are added below it as their conditions come true. Lines starting with `#` are ignored.

Conditions:
- `has_sword`: Ulun has the sword.
- `seen:<scene>`: the player has watched that dialog scene to the end.
- The M5 ones used now: `seen:village_nay_first_scale`, `seen:village_yalan_first_scale`, `seen:river_kalnal`, `seen:shrine_first_memory`, `seen:shrine_scale`. They stay quiet until M5 adds those scenes.

Write names as `{Name}` tags. Never add words to the Ulmanuyla dictionary here.

## valley.json: the map

`picture` is the map picture. Each area has an `id`, a `lifts_when` list (the fog over it clears once any condition is true), and a shape as fractions of the picture (0 to 1, left to right and top to bottom): an `outline` (3+ points) or `lines` (paths with `line_width`). `places` put a name and icon on the map.

Everything outside a lifted outline stays fogged. The marsh, the forest and the mountains are left out on purpose: they have no area yet, so they stay fogged until they get one.

If a file has a mistake, the game says which file and line on screen and keeps going with the rest.
