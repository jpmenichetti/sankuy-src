# The music score

`compose.py` builds every piece of music in the game. What each piece is for: `docs/music.md`.

Needs Python 3 with numpy and scipy, and ffmpeg with libvorbis.

```
cd tools/music
python3 compose.py ../../assets/audio/music                      # every piece
python3 compose.py ../../assets/audio/music siltikalun dawn      # only these
python3 compose.py /tmp/music --listen /tmp/listen siltikalun    # also an MP3 with all layers mixed
```

- `flute/`: single notes cut from Stable Audio samples. `tuning.txt` lists each note's MIDI number, its measured pitch in Hz, and the second where the pitch becomes steady.
- The same score always gives the same music. Exact files can differ between versions of ffmpeg.
- `.gdignore` keeps Godot from importing this folder.
