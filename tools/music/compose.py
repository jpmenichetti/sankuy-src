#!/usr/bin/env python3
"""Composes all of Sankuy's music. See docs/music.md.

    python3 compose.py OUT_DIR [--listen DIR] [names...]

Needs numpy, scipy and ffmpeg. Notes are (beat, length in beats, MIDI note).
A3=57 C4=60 D4=62 E4=64 G4=67 A4=69 C5=72 D5=74 E5=76 G5=79.
Loops have no seam: tails and echoes wrap around to the start.
Layers of one piece have the same length, so the game can play them together.
"""
import os, subprocess, sys
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, lfilter, sosfilt

SR = 44100
HERE = os.path.dirname(os.path.abspath(__file__))
rng = np.random.default_rng(7)


def hz(m): return 440 * 2 ** ((m - 69) / 12)
def band(x, lo, hi): return sosfilt(butter(2, [lo, hi], "band", fs=SR, output="sos"), x)
def low(x, f): return sosfilt(butter(2, f, fs=SR, output="sos"), x)


# ---------- instruments ----------
def pipe(m, sec, breath=1.0, cut=False):
    """Panpipe: Ulun's pipe, and Kalunuyki's with less breath."""
    f = hz(m); n = int((sec + .18) * SR); t = np.arange(n) / SR
    env = np.minimum(1, t / .07) * np.where(t > sec - .05, np.exp(-(t - sec + .05) / (.012 if cut else .055)), 1)
    env *= 1 - .22 * np.clip(t / max(sec, .1), 0, 1)
    vib = 1 + .0035 * np.clip((t - .45) / .5, 0, 1) * np.sin(2 * np.pi * 4.6 * t)
    ph = 2 * np.pi * np.cumsum(f * vib * (1 - .012 * np.exp(-t / .035))) / SR
    s = np.sin(ph) + .16 * np.sin(3 * ph) * env + .04 * np.sin(5 * ph) * env + .05 * np.sin(2 * ph)
    nz = rng.standard_normal(n)
    air = band(nz, f * .85, f * 1.18) * .55 + band(nz, 2000, 6000) * .10
    chiff = band(rng.standard_normal(n), f * 1.6, min(f * 4.5, 9000)) * np.exp(-t / .03) * .5
    return (s * env + breath * (air * env + chiff * np.minimum(1, t / .004))) * .30


FLUTE = []
for line in open(os.path.join(HERE, "flute", "tuning.txt")):
    name, m, f0, steady = line.split()
    FLUTE.append((name, int(m), float(f0), wavfile.read(os.path.join(HERE, "flute", name + ".wav"))[1] / 32768, float(steady)))


def flute(m, sec, cents=0, cut=False, slide=False):
    """Clay flute: real notes from Stable Audio, retuned by a few semitones at most.
    They start where the pitch is steady, unless `slide` asks for the one that rises from below."""
    want = hz(m + cents / 100)
    pick = [x for x in FLUTE if ("slide" in x[0]) == slide]
    near = min(abs(x[1] - m) for x in pick)
    pick = [x for x in pick if abs(x[1] - m) == near]
    name, _, f0, x, steady = max(pick, key=lambda c: len(c[3])) if sec > 4 else pick[int(rng.integers(len(pick)))]
    r = want / f0
    if not slide:
        x = x[int(steady * SR):].copy(); a = int(.07 * SR); x[:a] *= np.sin(np.linspace(0, np.pi / 2, a)) ** 2
    y = np.interp(np.arange(0, len(x) - 1, r), np.arange(len(x)), x)
    n = int(sec * SR); rel = int((.02 if cut else .35) * SR)
    if len(y) > n + rel:
        y = y[:n + rel].copy(); y[-rel:] *= np.cos(np.linspace(0, np.pi / 2, rel)) ** 2
    if not slide:                                    # the breath that starts the note
        t = np.arange(int(.12 * SR)) / SR
        y[:len(t)] += band(rng.standard_normal(len(t)), want * 1.5, want * 5) * np.exp(-t / .03) * np.minimum(1, t / .005) * .05
    return y * 1.5


_plucks = {}
def pluck(m, vel=1.0, ring=.5):
    """Small paired strings, like a charango."""
    if (m, ring) not in _plucks:
        n = int(1.8 * SR); out = np.zeros(n)
        for det, g in ((-.05, 1), (.05, .9)):
            p = SR / hz(m + det) - .5; L = int(p); fr = p - L
            e = rng.uniform(-1, 1, L); e = np.convolve(np.r_[e, e, e], np.hanning(11) / 5, "same")[L:2 * L]
            e = e - np.roll(e, int(L * .28)); x = np.zeros(n); x[:L] = e - e.mean()
            a = np.zeros(L + 3); a[0] = 1; k = .994 * .5
            a[L] -= k * (1 - fr); a[L + 1] -= k; a[L + 2] -= k * fr
            y = lfilter([1], a, x); d = int(.006 * SR) if det > 0 else 0
            out[d:] += g * y[:n - d]
        out += .5 * band(out, 350, 900)
        out *= np.minimum(1, np.arange(n) / 90) * np.exp(-np.arange(n) / SR / ring)
        _plucks[m, ring] = out / np.abs(out).max() * .15
    return _plucks[m, ring] * vel


def drum(v=1.0, f=55.0):
    """Large soft drum, tuned to A: the hills breathing."""
    n = int(1.5 * SR); t = np.arange(n) / SR
    ph = 2 * np.pi * np.cumsum(f + 24 * np.exp(-t / .04)) / SR
    s = (np.sin(ph) + .35 * np.sin(1.5 * ph) * np.exp(-t / .12)) * np.exp(-t / .38)
    s += band(rng.standard_normal(n), 120, 600) * np.exp(-t / .03) * .35
    return s * np.minimum(1, t / .008) * .34 * v


def stone(v=1.0, f=820.0):
    n = int(.7 * SR); t = np.arange(n) / SR
    s = sum(a * np.sin(2 * np.pi * f * r * t) * np.exp(-t / d) for r, a, d in ((1, 1, .06), (1.83, .6, .045), (2.71, .4, .03), (4.1, .2, .015)))
    return (s + band(rng.standard_normal(n), 900, 5000) * np.exp(-t / .006)) * .10 * v


def drip(v=1.0, f=1050.0):
    n = int(.25 * SR); t = np.arange(n) / SR
    return np.sin(2 * np.pi * np.cumsum(f * (1 + .55 * t / .06 * (t < .06) + .55 * (t >= .06))) / SR) * np.exp(-t / .035) * np.minimum(1, t / .003) * .10 * v


def rattle(v=1.0):
    n = int(.4 * SR); out = np.zeros(n)
    for _ in range(26):
        i = int(abs(rng.normal(.05, .05)) * SR) % (n - 900); g = np.exp(-np.arange(900) / 130)
        out[i:i + 900] += rng.standard_normal(900) * g * rng.uniform(.2, 1)
    return band(out, 1500, 7000) * .10 * v


def bell(v=1.0, f=1318.5):
    n = int(2.2 * SR); t = np.arange(n) / SR
    return sum(a * np.sin(2 * np.pi * f * r * t) * np.exp(-t / d) for r, a, d in ((1, 1, .7), (2.41, .5, .3), (3.9, .25, .12))) * .05 * v


def wind(sec, v=1.0):
    n = int(sec * SR); t = np.arange(n) / SR
    s = band(rng.standard_normal(n), 220, 900)
    return s * (.55 + .45 * np.sin(2 * np.pi * t / 11.3 + 1)) * np.sin(np.pi * t / sec) ** .5 * .05 * v


# ---------- score ----------
class Piece:
    """One piece: named layers over the same length."""
    def __init__(self, name, bpm, beats, loop=True, room=.16, wet=.16, lufs=-24, tail=2.5):
        self.name, self.b, self.loop, self.lufs, self.wet, self.room = name, 60 / bpm, loop, lufs, wet, room
        self.n = int(round((beats * self.b + (0 if loop else tail)) * SR)); self.layers = {}

    def put(self, layer, s, beat, pan=0.0, g=1.0, late=.02):
        x = self.layers.setdefault(layer, np.zeros((self.n, 2)))
        i = int((beat + rng.uniform(0, late)) * self.b * SR)
        idx = np.arange(i, i + len(s))
        if self.loop: idx %= self.n
        else: s = s[idx < self.n]; idx = idx[idx < self.n]
        a = (pan + 1) * np.pi / 4
        x[idx, 0] += s * g * np.cos(a); x[idx, 1] += s * g * np.sin(a)

    def ulun(self, notes, layer="base", at=0, g=1.0, **k):
        for b, d, m in notes: self.put(layer, pipe(m, d * self.b, **k), at + b, -.3, g)

    def priest(self, notes, layer="second", at=0, g=.85, **k):
        for b, d, m in notes: self.put(layer, pipe(m, d * self.b, .7, **k), at + b, .35, g)

    def clay(self, notes, layer="base", at=0, g=1.0, pan=0.0, **k):
        for b, d, m in notes: self.put(layer, flute(m, d * self.b, **k), at + b, pan, g)

    def strum(self, b, chord, v=.8, layer="base", up=False):
        """Whole chord in one quick stroke. Never an arpeggio: that sounded like a koto."""
        notes = chord[::-1] if up else chord
        for q, m in enumerate(notes): self.put(layer, pluck(m, v * rng.uniform(.62, .72)), b + q * .011 / self.b, .1, late=0)

    def roll(self, b, chord, v=.8, layer="base"):
        self.strum(b + rng.uniform(0, .015), chord, v, layer)

    def cell(self, b, chord, v=.5, layer="base"):
        """Long-short-short, borrowed from the huayno: down, down, up."""
        self.strum(b, chord, v, layer); self.strum(b + .5, chord[1:], v * .6, layer); self.strum(b + .75, chord[1:], v * .7, layer, up=True)

    def pair(self, b, m, v=.7, layer="base", ring=.5, pan=.1):
        """Two strings together, a third or so apart, in place of a lone note."""
        for x in (m, BELOW[m % 12] + m): self.put(layer, pluck(x, v * .75, ring), b, pan, late=0)

    def breathe(self, beats, v=1.0, gap=1.5, layer="base"):
        for b in beats: self.put(layer, drum(v), b); self.put(layer, drum(v * .55), b + gap)

    def render(self):
        t = np.arange(int(min(5 * self.room, self.n / SR) * SR)) / SR
        ir = np.stack([low(rng.standard_normal(len(t)) * np.exp(-t / self.room), 3500) for _ in (0, 1)], 1)
        ir /= np.sqrt((ir ** 2).sum(0))
        n = self.n if self.loop else self.n + len(t)
        out = {}
        for k, x in self.layers.items():
            wet = np.stack([np.fft.irfft(np.fft.rfft(x[:, c], n) * np.fft.rfft(ir[:, c], n), n)[:self.n] for c in (0, 1)], 1)
            out[k] = x + self.wet * wet
            if not self.loop:
                f = int(.8 * SR); out[k][-f:] *= np.linspace(1, 0, f)[:, None]
        return out


# ---------- themes ----------
# Chords in the order a charango's strings are strummed, an octave lower: the order goes up and down,
# so a stroke never sounds like a rising scale.
Am, F, C, G, Dm = (57, 60, 52, 57, 64), (57, 60, 53, 60, 65), (55, 60, 52, 60, 64), (55, 59, 50, 59, 62), (57, 62, 53, 57, 65)
BELOW = {9: -4, 0: -3, 2: -3, 4: -4, 5: -3, 7: -3, 11: -4}    # the lower note of each pair, inside A minor
# Sankan, first half: approved 2026-12-26. U is Ulun's pipe, K is Kalunuyki's.
U = [(0,1,76),(2,1.5,69),(4,2,69),(8,1,74),(10,1.5,76),(12,2,72),(16,1,79),(18,1.5,76),(20,2,76),(24,1,76),(26,1,74),(28,3,69)]
K = [(1,.5,74),(1.5,.5,72),(3.5,.5,67),(6,1,72),(9,.5,76),(9.5,.5,79),(11.5,.5,74),(14,1,74),(17,.5,81),(17.5,.5,79),(19.5,.5,74),(22,.5,72),(22.5,.5,74),(25,.5,74),(25.5,.5,72),(27,.5,72),(27.5,.5,67),(30,1.5,76)]
ROLLS = ((0,Am),(4,Am),(6,F),(8,G),(10,C),(12,F),(14,G),(16,C),(20,Am),(24,C),(26,G),(28,Am))
CELLS = ((2,Am),(7,F),(15,G),(18,C),(22,Am),(27,G),(30,Am))
# The shrine melody: one phrase per line of the inscription.
P1 = [(0,1.4,57),(1.5,1.4,60),(3,1.4,62),(4.5,4,64)]
P2 = [(0,1.4,67),(1.5,1.4,64),(3,1.4,62),(4.5,4,57)]
P3 = [(0,1.4,69),(1.5,1.4,67),(3,.9,64),(4,1.4,62),(5.5,4.5,64)]
up = lambda ph, s: [(b, d, m + s) for b, d, m in ph]
def mirror(ph):
    end = max(b + d for b, d, _ in ph); return [(end - b - d, d, m) for b, d, m in ph]


def cut_line(p, at, layer="base"):
    """The third phrase, chiselled out: it starts and is broken off."""
    p.clay([(0, .5, 69)], layer, at, cut=True); p.put(layer, stone(1.1, 640), at + .52, late=0)


# ---------- places ----------
def sankan():
    p = Piece("sankan", 64, 64)
    p.ulun(U); p.priest(K)
    for b, c in ROLLS: p.roll(b, c)
    for b, c in CELLS: p.cell(b, c)
    p.breathe(range(0, 64, 4))
    # second half: mostly strings and air
    p.ulun([(34,1.5,72),(36,2.5,69),(44,1,74),(46,1.5,71),(52,1.5,72),(54,2.5,69)])
    p.priest([(35.5,.5,74),(42,1,76),(43,.5,79),(45,.5,72),(50,1.5,72),(56,.5,74),(56.5,.5,71),(58,1,67),(62,1.5,76)])
    for b, c in ((32,Am),(36,F),(40,C),(44,G),(48,Am),(52,F),(56,G),(60,Am)): p.roll(b, c, .7)
    for b, c in ((38,F),(47,G),(50,Am),(58,G)): p.cell(b, c, .4)
    return p


def nilpaumpa():
    p = Piece("nilpaumpa", 50, 64, room=.55, wet=.45, lufs=-26)
    p.clay([(1,5,57),(13,3.5,58),(17,4,57),(38,4,64),(43,4,62)])
    for b, v, f in ((9,.7,820),(22,.9,640),(23.3,.5,900),(35,.6,760),(49.5,.8,690),(61,.5,860)): p.put("base", stone(v, f), b, rng.uniform(-.6,.6))
    for b in (7.2, 20.4, 31, 33.7, 47.6, 58.8): p.put("base", drip(.7, rng.uniform(850, 1250)), b, rng.uniform(-.7,.7))
    p.roll(32, Am, .5); p.breathe((0, 48), .6)
    p.priest(P3, at=24, g=.6); p.priest(P3[:2], at=54, g=.45)   # his own tune: the missing line
    return p


def grey_wood():
    p = Piece("grey_wood", 50, 70, room=.4, wet=.3, lufs=-29)
    p.clay([(3,5,62),(24,5.5,62),(59,5,62)], g=.9, slide=True); p.clay([(44,3,58)], g=.9)
    p.ulun([(14,1,76),(35,1.5,69),(53,1,74)], g=.28)       # what is left of Sankan's melody
    p.put("base", wind(38), 0, -.4); p.put("base", wind(40), 38, .4)
    p.breathe((40,), .45)
    return p


def siltikalun():
    p = Piece("siltikalun", 55, 72, room=.5, wet=.38, lufs=-26)
    p.clay(P1, at=4); p.clay(P2, at=20); cut_line(p, 36)
    p.clay([(0,4,57)], at=58, g=.7)
    for b, c, v in ((13,Am,.6),(29.5,Dm,.55),(48,Am,.5)): p.roll(b, c, v)
    p.cell(50, Am, .3)
    for b, v, f in ((17,.6,780),(33,.5,880),(53.5,.7,690),(67,.5,820)): p.put("base", stone(v, f), b, rng.uniform(-.6,.6))
    for b in (2.3, 15.4, 18.8, 31.7, 41.2, 44.6, 55.1, 64.2, 69.5): p.put("base", drip(.8, rng.uniform(850,1250)), b, rng.uniform(-.7,.7))
    p.breathe((0, 40), .7)
    # he answers the first two lines and says nothing after the third is cut
    p.priest([(10,1,64),(11,1,67),(12,3,64),(26.5,1,62),(27.5,1,60),(28.5,3,64)], g=.55)
    return p


def guardian():
    p = Piece("guardian", 84, 96, room=.3, wet=.25, lufs=-22)
    for bar in range(24):
        b = bar * 4
        p.put("base", drum(1), b); p.put("base", drum(.6), b + 1.5)
        if bar % 2: p.put("base", drum(.7), b + 3)
        if bar % 4 == 3: p.put("base", rattle(.8), b + 2.5, .4)
        for o, v in ((.75,.5),(2,.9),(2.5,.6),(3.5,.7)): p.put("second", drum(v, 82.5), b + o, .25)
        for o in (1, 3): p.put("second", rattle(.7), b + o, -.4)
    p.clay([(4,5,57),(20,4,58),(36,5,57),(52,4,62),(57,4,58),(76,5,57)], g=.7)
    p.clay([(12,3,64),(44,3,65),(68,3,64),(84,4,65)], "second", g=.6)
    return p


def house_night():
    p = Piece("house_night", 56, 48, room=.12, wet=.12, lufs=-28)
    for b, m in ((0,60),(6,64),(8,62),(16,64),(24,60),(30,72),(32,65),(40,60)): p.pair(b, m, .7, ring=.8)
    p.ulun([(3,2,69),(12,1.5,72),(20,1,76),(22,2,69),(36,3,69)], g=.5)
    p.breathe((0, 16, 32), .4)
    p.priest([(5,.7,67),(10.5,1,74),(14,1.5,74),(26,1,74),(27,1,72),(44,2.5,76)], g=.4)
    return p


def landing():
    p = Piece("landing", 56, 56, lufs=-24, room=.25, wet=.22)
    p.ulun([(2,1,76),(4,2.5,69),(12,1,74),(14,2.5,72),(24,1,79),(26,2.5,76),(36,1,76),(38,1,74),(40,4,69)], g=.8)
    for b, c in ((0,Am),(8,F),(12,G),(16,C),(24,C),(30,Am),(36,F),(38,G),(40,Am),(48,F),(52,G)): p.roll(b, c, .7)
    p.cell(20, C, .4); p.cell(46, Am, .4)
    p.priest([(3,.7,72),(7,.7,72),(13,.7,76),(17,1,74),(25,.7,81),(29,1,74),(37,.7,72),(39,.7,72),(45,3,76)])
    p.breathe(range(0, 56, 8), .9, 2.5, "hills")
    return p


# ---------- comic intro: one short piece per page, never looped ----------
def intro_1_dusk():
    p = Piece("intro_1_dusk", 60, 12, False, .3, .25, -27)
    p.roll(0, Am, .6); p.ulun([(1,1.3,76),(3.5,2,69),(7.5,.9,74),(9,2.5,72)], g=.6); p.roll(8.8, F, .5)
    return p


def intro_2_night():
    p = Piece("intro_2_night", 60, 19, False, .6, .5, -28)
    p.clay([(1,4.5,62)], g=.8, slide=True); p.clay([(7.5,3.4,58),(13.5,4,57)], g=.8); p.breathe((11.8,), .4)
    return p


def intro_3_grey():
    p = Piece("intro_3_grey", 60, 8, False, .35, .3, -28)
    p.ulun([(.5,1.2,76),(3,1.4,69)], g=.55); p.ulun([(6.3,.35,72)], g=.5, cut=True)   # breaks as the leaf turns to ash
    return p


# ---------- Act 2 ----------
def nalliuyki():
    p = Piece("nalliuyki", 52, 76, room=.6, wet=.5, lufs=-26)
    p.clay(P1, at=3, pan=-.3); p.clay(up(mirror(P1), 7), at=13, g=.35, pan=.4)
    p.clay(P2, at=27, pan=-.3); p.clay(up(mirror(P2), 7), at=37, g=.35, pan=.4)
    cut_line(p, 51); p.clay(mirror(P3), at=56, g=.28, pan=.4)   # the water still remembers the missing line
    for b in np.cumsum(rng.uniform(1.6, 4.2, 25)): p.put("base", drip(rng.uniform(.4,.9), rng.uniform(800,1500)), b % 76, rng.uniform(-.8,.8))
    p.roll(23.5, Am, .45); p.roll(48, Dm, .4); p.breathe((0, 70), .6)
    p.priest([(24.5,1.5,64),(48.8,1,62),(49.8,1,60)], g=.4)
    return p


def yawalumpa_forest():
    p = Piece("yawalumpa_forest", 50, 66, room=.45, wet=.35, lufs=-27)
    for at, ph in ((3, P1), (24, P2)):
        p.clay(ph, at=at, pan=-.4); p.clay(ph, at=at + 2.1, g=.3, pan=.6, cents=-28)   # it is never quite where you left it
    cut_line(p, 45); p.clay([(0,4,62)], at=54, g=.5, cents=20, pan=.5)
    for b, v, f in ((14,.4,520),(36,.4,560),(51,.4,500)): p.put("base", stone(v, f), b, rng.uniform(-.7,.7))
    p.put("base", wind(38, .8), 0, .5); p.put("base", wind(38, .8), 33, -.5)
    p.priest([(14.5,1,64),(15.5,2.5,67),(35.5,1,62),(36.5,2,64)], g=.4)
    return p


def yawalumpa_whole():
    p = Piece("yawalumpa_whole", 50, 60, room=.55, wet=.42, lufs=-25)
    p.clay(P1, at=3); p.clay(P2, at=16); p.clay(P3, at=29)      # steady, and complete
    for b, c in ((1,Am),(14,C),(27.5,Am),(38,Am),(48,Dm)): p.roll(b, c, .5)
    p.breathe((0, 13, 26, 41), .7)
    p.clay([(0,5,57)], at=49, g=.7)
    p.priest([(11.5,1,67),(12.5,2,64)], g=.4)                   # he goes quiet before the third line
    return p


def yampumpa():
    p = Piece("yampumpa", 48, 64, room=.7, wet=.5, lufs=-28)
    for b, m in ((2,76),(9,81),(17,79),(29,76),(37,84),(46,81),(55,79)): p.pair(b, m, .5, ring=.9, pan=rng.uniform(-.7,.7))
    for b in (13, 13.8, 42): p.put("base", bell(.5), b, .6)
    p.clay([(20,5,57),(50,5,57)], g=.45); p.breathe((0, 32), .5)
    p.clay(P1, "second", 4); p.clay(P2, "second", 24); cut_line(p, 40, "second")
    p.priest([(14,1,64),(15,3,67),(34,1,62),(35,3,64)], g=.55)
    p.roll(12.5, Am, .6, "second"); p.roll(33, Dm, .6, "second"); p.roll(52, Am, .5, "second")
    return p


# ---------- Act 3 (proposal) ----------
def ending_comic():
    p = Piece("ending_comic", 60, 51, False, .55, .42, -24, 3)
    p.breathe((0, 5, 9.5, 13.5), .8, 1.8); p.clay(P1, at=2, g=.8)
    p.breathe((17, 20.5, 24, 27), 1.2, 1.4)
    p.clay(P2, at=17); p.clay(P3, at=26);
    for b, c in ((17,C),(21.5,Am),(26,Am),(31.5,Dm)): p.roll(b, c, .8)
    p.priest(P3[:4], "base", 36.5, .9); p.priest([(0,.6,69),(.7,.6,67),(1.4,.4,64)], "base", 43, 1.1, cut=True)
    for b in (43, 43.7, 44.4): p.put("base", drum(1.2), b)
    return p


def final_fight():
    p = Piece("final_fight", 72, 64, room=.4, wet=.3, lufs=-23)
    p.ulun([(b * 1.0, d, m) for b, d, m in U], g=.45)
    p.ulun([(36,2,69),(46,2,72),(54,3,69)], g=.4); p.breathe(range(0, 64, 8), .8)
    p.priest(K); p.priest(P3, at=34, g=1.0); p.priest(P3, at=48, g=1.0)
    for bar in range(16):
        for o, v in ((0,1),(1.5,.7),(2,.8),(3,.9)): p.put("second", drum(v, 82.5), bar * 4 + o, .2)
        p.put("second", rattle(.8), bar * 4 + 2.5, -.4)
    return p


def let_go():
    p = Piece("let_go", 50, 14, False, .5, .4, -26, 3)
    p.priest([(0,1.4,69),(1.5,1.4,67),(3,.9,64),(4,1.4,62),(5.5,1.8,64)], "base", g=.6)
    p.priest([(8.3,4.5,57)], "base", g=.6); p.roll(8.3, Am, .5)   # the hanging note finally comes to rest
    return p


def dawn():
    p = Piece("dawn", 60, 72, room=.35, wet=.28, lufs=-23)
    p.ulun(U, at=4); p.clay([(b, d * 1.3, m - 12) for b, d, m in K[:-1]], at=4, g=.8, pan=.3)   # Sanki fills the gaps
    p.clay([(34.2,4,57)], g=.9)
    for b, c in ROLLS: p.roll(b + 4, c, .9)
    for b, c in CELLS: p.cell(b + 4, c)
    p.breathe(range(0, 72, 4), 1.1)
    p.clay(P1, at=38, g=.8); p.clay(P2, at=48, g=.8); p.clay(P3[:4], at=58, g=.8); p.clay([(63.5,5,57)], g=.9)
    for b, c in ((38,Am),(42.5,C),(48,C),(52.5,Am),(58,Am),(63.5,Am)): p.roll(b, c, .8)
    return p


# ---------- short cues ----------
def cue_sword_wakes():
    p = Piece("cue_sword_wakes", 64, 7, False, .5, .4, -23, 1.5)
    p.ulun([(0,1,76)], g=.8); p.priest([(1.4,.6,74),(2,.6,72),(3.2,3,76)], "base"); p.ulun([(3.2,3,69)]); p.roll(3.2, Am, 1.1); p.put("base", drum(1), 3.2)
    return p


def cue_healed():
    p = Piece("cue_healed", 60, 1.6, False, .4, .35, -25, .8)
    p.strum(0, F, .9); p.strum(.35, [m + 12 for m in C], 1.1)
    return p


def cue_heart_chest():
    p = Piece("cue_heart_chest", 60, 2.6, False, .35, .3, -24, .8)   # timed to the chest: the heart rises at 0.7 s, lands at 2.2 s
    p.strum(.7, F, .9); p.strum(1.15, G, .9)
    p.put("base", drum(.6), 1.65, late=0)
    p.strum(2.2, [m + 12 for m in C], 1.1)
    p.ulun([(2.2,.7,76)], g=.5)
    return p


def cue_rest():
    p = Piece("cue_rest", 60, 3, False, .4, .35, -28, 1.2)   # the cone closes, then opens
    p.ulun([(0,1.1,72),(1.2,1,69)], g=.6); p.ulun([(2.4,.8,76)], g=.5); p.roll(2.4, Am, .6)
    return p


def cue_vision():
    p = Piece("cue_vision", 60, 15, False, .8, .6, -25, 3)
    p.breathe((0, 5, 10), 1.2, 2); p.clay([(1,6,57),(7.5,6,64)], g=.6)
    for i, b in enumerate((3,3.6,4.3,8.5,9.1,9.9,12.5,13)): p.put("base", bell(.35, hz((88,91,93,96)[i % 4])), b, rng.uniform(-.7,.7))
    return p


def cue_memory():
    p = Piece("cue_memory", 50, 13, False, .9, .8, -27, 3)
    p.priest(P3, "base", .5, .5); p.priest(P3[:3], "base", 9, .25)
    return p


PIECES = [sankan, nilpaumpa, grey_wood, siltikalun, guardian, house_night, landing, intro_1_dusk, intro_2_night, intro_3_grey,
          nalliuyki, yawalumpa_forest, yawalumpa_whole, yampumpa, ending_comic, final_fight, let_go, dawn,
          cue_sword_wakes, cue_healed, cue_heart_chest, cue_rest, cue_vision, cue_memory]


def loudness(x):
    raw = (np.clip(x / 4, -1, 1) * 32767).astype("<i2").tobytes()
    e = subprocess.run(["ffmpeg", "-hide_banner", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-af", "ebur128", "-f", "null", "-"], input=raw, capture_output=True).stderr.decode()
    return float(e.rsplit("I:", 1)[1].split("LUFS")[0]) + 12.04


def write(x, path, *codec):
    raw = (np.clip(x, -1, 1) * 32767).astype("<i2").tobytes()
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", *codec, "-fflags", "+bitexact", "-flags:a", "+bitexact", path], input=raw, check=True)


def main():
    global rng
    args = sys.argv[1:]; listen = None
    if "--listen" in args: i = args.index("--listen"); listen = args[i + 1]; del args[i:i + 2]
    out, names = args[0], args[1:]
    os.makedirs(out, exist_ok=True)
    if listen: os.makedirs(listen, exist_ok=True)
    for num, make in enumerate(PIECES, 1):
        rng = np.random.default_rng(100 + num); _plucks.clear()       # each piece always comes out the same
        if names and make.__name__ not in names: continue
        p = make(); layers = p.render(); mix = sum(layers.values())
        padded = mix if p.n > 3 * SR else np.tile(mix, (3, 1))
        gain = 10 ** ((p.lufs - loudness(padded)) / 20)
        gain = min(gain, 10 ** (-1.5 / 20) / np.abs(mix).max())
        for k, x in layers.items():
            assert np.abs(x * gain).max() < 1
            write(x * gain, os.path.join(out, p.name + ("" if k == "base" else "_" + k) + ".ogg"), "-c:a", "libvorbis", "-q:a", "3")
        if listen: write(mix * gain, os.path.join(listen, f"{num:02d}_{p.name}.mp3"), "-b:a", "192k")
        print(f"{p.name:18s} {p.n / SR:6.1f}s {'loop' if p.loop else 'once'} layers={','.join(layers)} peak={20*np.log10(np.abs(mix*gain).max()):.1f} lufs={loudness(padded*gain):.1f}")


if __name__ == "__main__":
    main()
