#!/usr/bin/env python3
"""Puts Juan Pablo's recorded sound effects into the game. See docs/music.md, section 5.

    python3 sounds.py [--from DIR] [--to DIR]

For each sound the game knows, it takes the trimmed file in <from>/ready/ when
there is one (or its numbered takes, name_1.wav, name_2.wav...), else
<from>/name.wav. Silence is trimmed, the file is made mono and the level evened.
A recording much longer than any sound asked for, with silences in it, holds
several tries: each becomes a numbered take. A one-shot still longer than 8 s is
left out and named. Sounds that repeat become .wav with the end blended into the
start. The originals are only read. Needs Python 3 and ffmpeg.
"""
import array, math, os, re, subprocess, sys

SR = 44100
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ONCE = """deer_hoof deer_snort deer_crash deer_hit deer_heal sword_swing rumble stone_scrape
    guardian_step guardian_hit shield_ring guardian_raise guardian_blow seal_break water_clears
    bucket chest_open laughter statue_scrape heart_chime heart_tick eye_open eye_shut pillar_sink step_grass step_earth step_stone step_wood drip leaf_ash""".split()
LOOPS = ["guardian_turn", "stream_loop", "wood_wind_loop", "dusk_loop", "morning_birds"]
PEAK_DB = -2.0      # the loudest moment of a one-shot
LOOP_RMS_DB = -23.0  # the average level of a repeating sound
FLOOR_DB = -45.0    # quieter than this, under the loudest moment, is silence
BLEND_SECONDS = 0.5
LONGEST_SECONDS = 8.0   # no one-shot is asked to be longer than 6 s
GAP_SECONDS = 0.8       # the silence that separates two tries
TAKE_DB = -12.0         # a try quieter than this, under the loudest, is noise


def read(path):
    raw = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", path, "-f", "f32le", "-ar", str(SR), "-ac", "1", "-"],
                         capture_output=True, check=True).stdout
    return array.array("f", raw).tolist()


def write(x, path, *codec):
    raw = array.array("h", (int(max(-1.0, min(1.0, v)) * 32767) for v in x)).tobytes()
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "1", "-i", "-", *codec,
                    "-fflags", "+bitexact", "-flags:a", "+bitexact", path], input=raw, check=True)


def peak(x):
    return max(map(abs, x))


def trim(x):
    floor = peak(x) * 10 ** (FLOOR_DB / 20)
    first = next(i for i, v in enumerate(x) if abs(v) > floor)
    last = next(i for i in range(len(x) - 1, -1, -1) if abs(x[i]) > floor)
    return x[max(first - SR // 200, 0):last + SR // 50]


def split(x):
    """The separate tries in a long recording, else the recording itself."""
    if len(trim(x)) <= LONGEST_SECONDS * SR:
        return [x]
    floor = peak(x) * 10 ** (FLOOR_DB / 20)
    spans = []
    for i, v in enumerate(x):
        if abs(v) > floor:
            if spans and i - spans[-1][1] < GAP_SECONDS * SR:
                spans[-1][1] = i + 1
            else:
                spans.append([i, i + 1])
    takes = [x[a:b] for a, b in spans]
    return [t for t in takes if peak(t) >= peak(x) * 10 ** (TAKE_DB / 20)]


def one_shot(x):
    x = trim(x)
    for i in range(min(SR // 200, len(x))):
        x[i] *= i / (SR // 200)
    for i in range(min(SR // 33, len(x))):
        x[-1 - i] *= i / (SR // 33)
    gain = 10 ** (PEAK_DB / 20) / peak(x)
    return [v * gain for v in x]


def loop(x):
    x = trim(x)
    n = min(int(BLEND_SECONDS * SR), len(x) // 4)
    out = x[:-n]
    for i in range(n):
        share = i / n
        out[i] = x[i] * math.sqrt(share) + x[len(x) - n + i] * math.sqrt(1 - share)
    gain = 10 ** (LOOP_RMS_DB / 20) / math.sqrt(sum(v * v for v in out) / len(out))
    gain = min(gain, 10 ** (PEAK_DB / 20) / peak(out))
    return [v * gain for v in out]


def sources(folder, name):
    """[(output name, source path)] for a sound, or [] when not recorded."""
    ready = os.path.join(folder, "ready")
    takes = []
    while os.path.isfile(os.path.join(ready, f"{name}_{len(takes) + 1}.wav")):
        takes.append((f"{name}_{len(takes) + 1}", os.path.join(ready, f"{name}_{len(takes) + 1}.wav")))
    if takes:
        return takes
    for path in (os.path.join(ready, name + ".wav"), os.path.join(folder, name + ".wav")):
        if os.path.isfile(path):
            return [(name, path)]
    return []


def main():
    args = sys.argv[1:]
    options = {"--from": os.path.join(os.path.dirname(ROOT), "audio"), "--to": os.path.join(ROOT, "assets", "audio")}
    while args:
        if args[0] not in options or len(args) < 2:
            sys.exit(__doc__)
        options[args[0]] = args[1]
        args = args[2:]
    folder, out = options["--from"], options["--to"]
    if not os.path.isdir(folder):
        sys.exit(f"sounds: no folder of recordings at {folder}")
    os.makedirs(out, exist_ok=True)
    missing, too_long = [], []
    for name in ONCE + LOOPS:
        found = sources(folder, name)
        made = []
        for target, path in found:
            if name in LOOPS:
                new = [(target, loop(read(path)))]
            else:
                takes = split(read(path))
                if any(len(trim(t)) > LONGEST_SECONDS * SR for t in takes):
                    too_long.append(os.path.relpath(path, folder))
                    continue
                new = [(target, one_shot(takes[0]))] if len(takes) == 1 else \
                    [(f"{target}_{i}", one_shot(t)) for i, t in enumerate(takes, 1)]
            for made_name, x in new:
                made.append(made_name)
                write(x, os.path.join(out, made_name + ".wav"), "-c:a", "pcm_s16le")
                print(f"added    {made_name:18s} {len(x) / SR:5.1f}s from {os.path.relpath(path, folder)}")
        # What an earlier run made of this sound and this one did not, so takes
        # and a single file never sit side by side.
        for old in os.listdir(out):
            match = re.fullmatch(rf"({name}(?:_\d+)?)\.wav(\.import)?", old)
            if match and match.group(1) not in made:
                os.remove(os.path.join(out, old))
        if not made:
            missing.append(name)
    known = set(ONCE + LOOPS)
    unknown = sorted(f for d in (folder, os.path.join(folder, "ready")) if os.path.isdir(d) for f in os.listdir(d)
                     if f.endswith(".wav") and re.sub(r"_\d+$", "", f[:-4]) not in known)
    if unknown:
        print("ignored (not a sound the game knows): " + ", ".join(unknown))
    if too_long:
        print(f"left out, longer than {LONGEST_SECONDS:g} s (trim one sound into ready/): " + ", ".join(too_long))
    print(f"still the built-in sound ({len(missing)}): " + (", ".join(missing) or "none"))


if __name__ == "__main__":
    main()
