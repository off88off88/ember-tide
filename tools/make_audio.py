#!/usr/bin/env python3
"""合成《燼潮戰記》全部音樂與音效（原創，無外部素材）。需要 numpy 與 ffmpeg。"""
import subprocess, sys, wave
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np

SR = 32000
OUT = Path(__file__).resolve().parent.parent / "assets" / "audio"
rng = np.random.default_rng(5)


def T(d): return np.arange(int(SR * d)) / SR
def noise(n): return rng.uniform(-1, 1, n)


def lp(x, fc):
    """頻域低通"""
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(X / (1 + (f / fc) ** 4), len(x))


def bp(x, lo, hi):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    g = 1 / (1 + (f / hi) ** 4) * (1 - 1 / (1 + (f / lo) ** 4))
    return np.fft.irfft(X * g, len(x))


def env(t, a, d): return np.minimum(1, t / max(a, 1e-4)) * np.exp(-t / d)
def sweep(t, f0, f1, k): return np.sin(2 * np.pi * np.cumsum(f1 + (f0 - f1) * np.exp(-t / k)) / SR)


def save(name, x, peak=0.85):
    x = np.asarray(x); x = x / (np.abs(x).max() + 1e-9) * peak
    f = min(400, len(x) // 4); x[-f:] *= np.linspace(1, 0, f)
    with wave.open(str(OUT / f"{name}.wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())


def sfx():
    t = T(.22); save("swing", bp(noise(len(t)), 900, 4200) * np.sin(np.pi * t / .22) ** 2, .5)
    t = T(.34); save("swing2", bp(noise(len(t)), 500, 3000) * np.sin(np.pi * t / .34) ** 2 + .2 * sweep(t, 500, 140, .1) * env(t, .02, .1), .6)
    t = T(.2); save("hit", sweep(t, 420, 70, .03) * env(t, .001, .06) + .7 * bp(noise(len(t)), 700, 5000) * env(t, .001, .03))
    t = T(.2); save("hit2", sweep(t, 300, 90, .04) * env(t, .001, .05) + .8 * bp(noise(len(t)), 1500, 7000) * env(t, .001, .025))
    t = T(.45); save("heavy", sweep(t, 210, 38, .07) * env(t, .001, .16) + .6 * lp(noise(len(t)), 2600) * env(t, .001, .07), .95)
    t = T(.28); save("bow", sweep(t, 900, 200, .03) * env(t, .001, .05) * .6 + bp(noise(len(t)), 1800, 6500) * env(t, .012, .07), .55)
    t = T(.5); save("fire", lp(noise(len(t)), 1500) * env(t, .03, .16) + .4 * sweep(t, 260, 80, .15) * env(t, .02, .15), .7)
    t = T(.9); x = sum(np.sin(2 * np.pi * f * t) * env(t, .001, d) for f, d in [(2093, .25), (2794, .2), (3520, .3), (4186, .16)])
    save("ice", x + 1.6 * bp(noise(len(t)), 3000, 9000) * env(t, .001, .12), .6)
    t = T(.9); c = noise(len(t)) * (rng.random(len(t)) < .15 + .8 * np.exp(-t / .08)); save("thunder", lp(c, 5000) * env(t, .001, .2) + .8 * lp(noise(len(t)), 240) * 6 * env(t, .02, .3), .9)
    t = T(1.0); save("boom", sweep(t, 130, 28, .12) * env(t, .002, .3) * 1.2 + lp(noise(len(t)), 900) * 1.5 * env(t, .002, .2), .95)
    t = T(.3); save("dash", bp(noise(len(t)), 400 , 2600) * np.sin(np.pi * np.sqrt(t / .3)) ** 2, .55)
    t = T(.3); save("hurt", sweep(t, 240, 90, .08) * env(t, .002, .1) + .5 * lp(noise(len(t)), 1300) * env(t, .001, .05), .8)
    def chime(ns, gap, d, h=(1, .5, .25)):
        t = T(gap * len(ns) + d * 3); x = np.zeros(len(t))
        for i, m in enumerate(ns):
            f = 440 * 2 ** ((m - 69) / 12); s = int(i * gap * SR); u = t[:len(t) - s]
            x[s:] += sum(a * np.sin(2 * np.pi * f * (k + 1) * u) for k, a in enumerate(h)) * env(u, .004, d)
        return x
    save("level", chime([67, 71, 74, 79, 83], .07, .3), .65)
    save("capture", chime([62, 69, 74], .09, .35), .65)
    save("ui", chime([79, 84], .035, .06), .4)
    save("victory", chime([62, 66, 69, 74, 73, 74], .13, .5, (1, .7, .5, .3)), .75)
    save("defeat", chime([62, 60, 57, 50], .28, .6, (1, .6, .4)), .7)
    save("warn", chime([57, 57], .09, .08, (1, .8, .6, .5)), .5)
    t = T(1.4); f = 70 + 30 * np.sin(2 * np.pi * 3 * t) + 60 * np.exp(-t / .3); g = np.sign(np.sin(2 * np.pi * np.cumsum(f) / SR)) * (1 + .5 * noise(len(t)))
    save("roar", lp(g, 900) * np.minimum(1, t / .08) * np.exp(-t / .5), .95)
    t = T(1.2); save("ult", sweep(t, 90, 900, .5)[::-1] * .4 * (t / 1.2) + bp(noise(len(t)), 300, 5000) * (t / 1.2) ** 2 * np.minimum(1, (1.2 - t) / .06) + sweep(t, 180, 40, .1) * env(t, .002, .25), .85)
    t = T(.7); save("wind", bp(noise(len(t)), 300, 1800) * np.sin(np.pi * t / .7) ** 2 * (1 + .5 * np.sin(2 * np.pi * 9 * t)), .6)
    t = T(1.3); x = sum(np.sin(2 * np.pi * 146.8 * k * t * 1.0 + .3 * np.sin(2 * np.pi * 5 * t)) / k for k in range(1, 9)); save("horn", lp(x, 1500) * np.minimum(1, t / .09) * np.minimum(1, (1.3 - t) / .4), .75)


# ---------- 音樂 ----------
def hz(m): return 440 * 2 ** ((m - 69) / 12)


def saw(f, t, det=0.0): return 2 * ((f * (1 + det) * t) % 1) - 1


class Song:
    def __init__(s, bpm, bars, beats=4):
        s.b = 60 / bpm; s.len = s.b * beats * bars; s.n = int(s.len * SR); s.x = np.zeros((2, s.n))

    def put(s, at, y, v=1., pan=0.):
        i = int(at * s.b * SR) % s.n; k = (np.arange(len(y)) + i) % s.n   # 尾音繞回開頭，循環無縫
        np.add.at(s.x[0], k, y * v * (1 - max(0, pan))); np.add.at(s.x[1], k, y * v * (1 + min(0, pan)))

    def strings(s, at, ns, beats, v=.1, cut=1700, atk=.12):
        d = beats * s.b; t = T(d + .35); e = np.minimum(1, t / atk) * np.minimum(1, np.maximum(0, (d + .35 - t)) / .35)
        for i, m in enumerate(ns):
            y = lp(saw(hz(m), t, .003) + saw(hz(m), t, -.003) + saw(hz(m), t + .3 * i), cut) * e
            s.put(at, y, v / 3, (i / max(1, len(ns) - 1) - .5) * .8)

    def pluck(s, at, m, v=.2, d=.35, pan=0., bright=5):
        t = T(d * 4); y = sum(np.sin(2 * np.pi * hz(m) * k * t) * np.exp(-t / (d / k ** .7)) / k ** 1.2 for k in range(1, bright)); s.put(at, y * np.minimum(1, t / .003), v, pan)

    def lead(s, at, m, beats, v=.2, pan=.1, cut=2800):
        d = beats * s.b; t = T(d + .15); vib = .004 * np.sin(2 * np.pi * 5.2 * t) * np.minimum(1, t / .35)
        ph = np.cumsum(hz(m) * (1 + vib)) / SR; y = lp(2 * (ph % 1) - 1 + .6 * np.sin(2 * np.pi * ph), cut)
        s.put(at, y * np.minimum(1, t / .03) * np.minimum(1, np.maximum(0, d + .15 - t) / .15), v, pan)

    def bass(s, at, m, beats, v=.3):
        d = beats * s.b; t = T(d); s.put(at, lp(saw(hz(m), t) + np.sin(2 * np.pi * hz(m) * t), 500) * np.minimum(1, t / .006) * np.exp(-t / (d * .8 + .1)), v)

    def drum(s, at, kind, v=1.):
        if kind == "k": t = T(.4); y = sweep(t, 160, 42, .04) * env(t, .001, .13)
        elif kind == "t": t = T(.6); y = sweep(t, 130, 70, .08) * env(t, .001, .2) + .2 * lp(noise(len(t)), 900) * env(t, .001, .05)
        elif kind == "s": t = T(.3); y = .7 * bp(noise(len(t)), 900, 7000) * env(t, .001, .08) + .5 * sweep(t, 260, 170, .03) * env(t, .001, .06)
        else: t = T(.09); y = bp(noise(len(t)), 6000, 14000) * env(t, .001, .02)
        s.put(at, y, v)

    def write(s, name):
        x = s.x
        for d, g in [(.11, .22), (.19, .16), (.31, .12), (.47, .07)]:   # 簡易殘響
            x = x + g * np.roll(s.x[::-1], int(d * SR), axis=1)
        x = np.tanh(x / np.percentile(np.abs(x), 99.7) * .9) * .8
        p = subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "3", str(OUT / f"bgm_{name}.ogg")], input=(x.T * 32767).astype("<i2").tobytes())
        p.check_returncode()


CH = {"Dm": [50, 57, 62, 65], "Bb": [46, 53, 58, 62], "F": [53, 57, 60, 65], "C": [48, 55, 60, 64], "Gm": [43, 55, 58, 62], "A": [45, 57, 61, 64], "Am": [45, 57, 60, 64], "Em": [52, 55, 59, 64], "G": [43, 55, 59, 62], "D": [50, 57, 62, 66], "Eb": [51, 55, 58, 63], "Cm": [48, 55, 60, 63]}


def battle(name, bpm, prog, mel, boss=False):
    s = Song(bpm, len(prog))
    for b, c in enumerate(prog):
        o = b * 4; ch = CH[c]; root = ch[0] - 12
        s.strings(o, ch, 4, .5, 1500, .06)
        for i in range(8):
            s.bass(o + i * .5, root + (12 if i in (3, 6) else 0), .5, .34)
            s.pluck(o + i * .5, ch[[1, 2, 3, 2, 1, 3, 2, 3][i]] + 12, .1, .16, .5 if i % 2 else -.5)
        if boss:
            for i in range(16): s.pluck(o + i * .25, ch[[3, 2, 1, 2][i % 4]] + 12, .07, .1, -.3)
        for i in ([0, 1.5, 2, 3.5] if boss else [0, 2, 2.5]): s.drum(o + i, "k", .85)
        for i in (1, 3): s.drum(o + i, "s", .5)
        for i in range(8): s.drum(o + i * .5, "h", .14 if i % 2 else .2)
        if b % 4 == 3:
            for i in range(6): s.drum(o + 2.5 + i * .25, "t", .35 + i * .07)
        if b % 8 == 0: s.drum(o, "t", .9)
    at = 0
    for m, d in mel:
        if m: s.lead(at, m, d * .95, .3 if not boss else .26); s.lead(at, m - 12, d * .95, .12, -.3)
        at += d
    s.write(name)


def song(k):
    if k == "sfx": sfx()
    elif k == "battle0":
        a = [(69, 1.5), (74, .5), (77, 1), (76, 1), (74, 1.5), (72, .5), (70, 1), (74, 1), (72, 1.5), (69, .5), (65, 1), (69, 1), (67, 3), (0, 1)]
        b = [(74, 1), (76, .5), (77, .5), (81, 1.5), (79, .5), (77, 1), (76, 1), (74, 2), (70, 1), (72, 1), (74, 1), (77, 1), (76, 2), (73, 1), (69, 1)]
        battle(k, 138, ["Dm", "Bb", "F", "C", "Dm", "Bb", "Gm", "A"] * 2, a + b + [(m + 0 if m else 0, d) for m, d in a] + b)
    elif k == "battle1":
        a = [(76, 1), (71, .5), (72, .5), (74, 1), (72, .5), (71, .5), (69, 1.5), (72, .5), (76, 2), (74, 1), (79, .5), (77, .5), (76, 1), (74, 1), (72, 1.5), (74, .5), (76, 2)]
        b = [(81, 1.5), (79, .5), (77, 1), (76, 1), (74, 1), (76, 1), (77, 2), (76, 1.5), (74, .5), (72, 1), (71, 1), (69, 2), (68, 1), (71, 1)]
        battle(k, 144, ["Am", "F", "C", "G", "Am", "F", "Dm", "Em"] * 2, a + b + a + b)
    elif k == "boss":
        a = [(74, .5), (75, .5), (74, .5), (70, .5), (67, 2), (0, .5), (70, .5), (74, .5), (75, .5), (79, 2), (77, .5), (75, .5), (74, 1), (72, 1), (75, 1), (74, 2), (66, 1), (69, 1)]
        b = [(79, 1.5), (82, .5), (81, 1), (79, 1), (75, 1.5), (79, .5), (77, 2), (74, 1), (75, .5), (77, .5), (75, 1), (74, 1), (74, 2), (78, 2)]
        battle(k, 156, ["Gm", "Eb", "Cm", "D", "Gm", "Eb", "Cm", "D"] * 2, a + b + a + b, True)
    else:
        rest = k == "rest"; s = Song(74 if rest else 84, 16)
        prog = ["F", "C", "Dm", "Bb", "F", "C", "Bb", "C"] * 2 if rest else ["Dm", "F", "C", "Gm", "Dm", "Bb", "Gm", "A"] * 2
        for b, c in enumerate(prog):
            o = b * 4; ch = CH[c]
            s.strings(o, ch, 4, .28 if rest else .42, 1000, .5)
            s.bass(o, ch[0] - 12, 4, .2)
            for i, q in enumerate([0, 1, 2, 3, 2, 1, 2, 3]): s.pluck(o + i * .5, ch[q] + 12, .16, .5, .4 if i % 2 else -.4)
            if not rest and b % 2 == 0: s.drum(o, "t", .55); s.drum(o + 3, "t", .3)
        mel = [(72, 2), (69, 1), (72, 1), (67, 3), (0, 1), (69, 1.5), (65, .5), (69, 1), (74, 1), (70, 3), (0, 1), (77, 2), (76, 1), (72, 1), (74, 1), (72, 1), (67, 2), (70, 1.5), (74, .5), (72, 1), (70, 1), (67, 4)] if rest else \
              [(69, 3), (74, 1), (72, 2), (69, 2), (67, 3), (64, 1), (62, 4), (69, 2), (74, 1), (77, 1), (76, 1.5), (74, .5), (70, 2), (74, 1), (72, 1), (70, 1), (67, 1), (69, 4)]
        at = 0
        for r in range(2):
            for m, d in mel:
                if m and rest: s.pluck(at, m + 12 * r, .3, .9, .1, 4)
                elif m: s.lead(at, m, d * .95, .22, .1, 1600)
                at += d
        s.write(k)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    with ProcessPoolExecutor(4) as p: list(p.map(song, ["battle0", "battle1", "boss", "rest", "title", "sfx"]))
