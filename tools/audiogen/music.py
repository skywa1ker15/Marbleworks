"""Algorithmic composition + rendering of the four seamless music loops.

Each track: chord progression -> layers (pad / bass / arpeggio / melody motifs / percussion),
humanised timing+velocity, one shared reverb send, tail folded onto the head so the loop is seamless."""
import numpy as np
from dsp import *
import instruments as I

QUAL = {
    "maj": [0, 4, 7], "m": [0, 3, 7], "maj7": [0, 4, 7, 11], "m7": [0, 3, 7, 10], "6": [0, 4, 7, 9], "add9": [0, 4, 7, 14],
    "m9": [0, 3, 7, 10, 14], "maj9": [0, 4, 7, 11, 14], "7": [0, 4, 7, 10], "maj7#11": [0, 4, 7, 11, 18],
    "madd9": [0, 3, 7, 14], "sus": [0, 5, 7], "sus7": [0, 5, 7, 10], "m6": [0, 3, 7, 9],
}
NOTE = {"C": 0, "C#": 1, "Db": 1, "D": 2, "Eb": 3, "E": 4, "F": 5, "F#": 6, "G": 7, "Ab": 8, "A": 9, "Bb": 10, "B": 11}


class Chord:
    def __init__(self, name, qual):
        self.root = NOTE[name]
        self.ivs = QUAL[qual]
        self.pcs = {(self.root + i) % 12 for i in self.ivs}

    def tones(self, lo, hi):
        return [m for m in range(lo, hi + 1) if m % 12 in self.pcs]

    def pad_notes(self, lo=52, hi=72):
        out = []
        for iv in self.ivs:
            m = self.root + iv
            while m < lo:
                m += 12
            while m > hi:
                m -= 12
            if m not in out:
                out.append(m)
        return sorted(out)

    def bass(self, lo=33, hi=46):
        m = self.root
        while m < lo:
            m += 12
        while m > hi:
            m -= 12
        return m


def C(s):
    n, q = s.split(":")
    return Chord(n, q)


def euclid(pulses, steps, rot=0):
    return sorted(((i * steps) // pulses + rot) % steps for i in range(pulses))


class Song:
    def __init__(self, bpm, bars, seed, tail=7.0):
        self.bpm, self.bars = bpm, bars
        self.beat = 60.0 / bpm
        self.N = int(round(bars * 4 * self.beat * SR))
        self.TN = int(tail * SR)
        self.dry = np.zeros((self.N + self.TN, 2))
        self.send = np.zeros(self.N + self.TN)
        self.rg = rng(seed)
        self.len_sec = self.N / SR

    def note(self, beat, x, gain=1.0, pan=0.0, send=0.3, jitter=0.006, haas=0.0):
        t = beat * self.beat + self.rg.normal(0, jitter)
        t %= self.len_sec
        s = int(round(t * SR))
        e = min(len(self.send), s + len(x))
        if e <= s:
            return
        seg = x[:e - s]
        gl, gr = pan_gains(pan)
        self.dry[s:e, 0] += gain * gl * seg
        if haas > 0:
            h = int(haas * SR)
            e2 = min(len(self.send), s + h + len(seg))
            self.dry[s + h:e2, 1] += gain * gr * seg[:e2 - s - h]
        else:
            self.dry[s:e, 1] += gain * gr * seg
        self.send[s:e] += send * gain * seg

    def render(self, rt60=2.0, wet=0.55, damp=0.4, lufs_target=-20.5, lowcut=40, hi_cut=11000, predelay=0.02, size=1.0):
        w = reverb(self.send, rt60, size, damp, predelay, True, 200)
        mix = self.dry + wet * w
        out = mix[:self.N].copy()
        out[:self.TN] += mix[self.N:self.N + self.TN]   # fold tail -> seamless
        out = circ(lambda y: lp(hp(y, lowcut, 1), hi_cut, 1), out)   # circular filtering keeps the seam exact
        out = remove_dc(out)
        g = db(lufs_target - lufs(out))
        out = out * g
        out = limiter(out, 0.9, 0.006, 0.12, circular=True)
        # re-trim loudness after limiting (tiny)
        out = out * db(lufs_target - lufs(out))
        out = np.clip(out, -0.97, 0.97)
        return out


# ------------------------------------------------------------------ melody generation
def nearest(lst, v):
    return min(lst, key=lambda i: abs(i - v))


def play_motif(rg, motif, chords_by_bar, scale_notes, prev_idx, start_beat, cadence=False):
    """motif: list of (beat, dur, step). Returns (events [(abs_beat, midi, dur)], last_idx)."""
    n = len(scale_notes)
    out = []
    idx = prev_idx
    for k, (b, d, st) in enumerate(motif):
        bar = int((start_beat + b) // 4) % len(chords_by_bar)
        ch = chords_by_bar[bar]
        ct = [i for i, m in enumerate(scale_notes) if m % 12 in ch.pcs] or list(range(n))
        idx = idx + st
        if idx < 0:
            idx = -idx
        if idx >= n:
            idx = 2 * (n - 1) - idx
        idx = max(0, min(n - 1, idx))
        if (b % 2 == 0 and d >= 1) or k == 0:
            idx = nearest(ct, idx)
        if cadence and k == len(motif) - 1:
            roots = [i for i, m in enumerate(scale_notes) if m % 12 == ch.root] or ct
            idx = nearest(roots, idx)
        out.append((start_beat + b, scale_notes[idx], d))
    return out, idx


def vary(motif, rg, kind):
    m = list(motif)
    if kind == "inv":
        m = [(b, d, (-s if i else s)) for i, (b, d, s) in enumerate(m)]
    elif kind == "tail":
        b, d, s = m[-1]
        m[-1] = (b, d, s + int(rg.choice([-2, -1, 1, 2])))
    elif kind == "thin":
        m = [x for i, x in enumerate(m) if i == 0 or x[0] % 1 == 0 and x[0] % 2 == 0 or rg.random() > 0.35]
    elif kind == "orn":
        o = []
        for b, d, s in m:
            if d >= 1 and b % 1 == 0 and b >= 0.25 and rg.random() < 0.4:
                o.append((b - 0.25, 0.25, int(rg.choice([-1, 1]))))
                o.append((b, d - 0.25, 0))
            else:
                o.append((b, d, s))
        m = o
    elif kind == "shift":
        b, d, s = m[0]
        m[0] = (b, d, s + int(rg.choice([-2, 2])))
    return m


def scale_list(pcs, lo, hi):
    return [m for m in range(lo, hi + 1) if m % 12 in pcs]


def lead_line(rg, motifA, motifB, plan, chords8, scale_notes, start_bar, start_idx, play):
    """Fill an 8-bar section with a call/response melody. plan: 4 kinds for 2-bar slots, each tuple (motif_key, variation)."""
    idx = start_idx
    for slot, (key, var) in enumerate(plan):
        m = motifA if key == "A" else motifB
        m = vary(m, rg, var) if var else m
        cad = (slot == len(plan) - 1)
        evs, idx = play_motif(rg, m, chords8[slot * 2:] + chords8[:slot * 2], scale_notes, idx, 0, cad)
        for b, midi_n, d in evs:
            play(start_bar * 4 + slot * 8 + b, midi_n, d)
    return idx


def vel(rg, base, spread=0.12):
    return float(np.clip(base * (1 + rg.normal(0, spread)), 0.05, 1.0))


# ------------------------------------------------------------------ TRACK: menu
def song_menu():
    s = Song(66, 24, 11)
    rg = s.rg
    prog = [C("D:maj7"), C("B:m7"), C("G:maj7"), C("A:6"), C("D:maj9"), C("F#:m7"), C("G:maj7"), C("A:add9")]
    pent = {2, 4, 6, 9, 11}
    sc = scale_list(pent, 67, 91)
    sc_low = scale_list(pent, 55, 79)
    A = [(0, 1.5, 0), (1.5, 0.5, 1), (2, 1, 1), (3, 1, -2), (4, 2, 2), (6, 1, -1), (7, 1, -1)]
    Bm = [(0, 1, 0), (1, 1, 2), (2, 1.5, -1), (3.5, 0.5, -1), (4, 1, 1), (5, 1, 1), (6, 2, -3)]
    plan1 = [("A", None), ("A", "tail"), ("B", None), ("A", "tail")]
    plan2 = [("A", "orn"), ("A", "inv"), ("B", "orn"), ("A", "tail")]
    idx = 6
    for cyc in range(3):
        b0 = cyc * 32
        for bar in range(8):
            ch = prog[bar]
            bb = b0 + bar * 4
            # pad
            for k, m in enumerate(ch.pad_notes(55, 74)):
                p = pad_voice_cached(rg, midi(m), 4 * s.beat * 1.0, 0.42, 1500, 1.4, 2.2)
                s.note(bb + rg.uniform(0, .05), p, 0.55, (-0.4 + 0.27 * k), 0.5, haas=0.012)
            # bass
            s.note(bb, I.sine_bass(midi(ch.bass(36, 47)), 3.0 * s.beat, 0.7, 1.6), 0.55, 0, 0.15)
            if cyc >= 1:
                s.note(bb + 2, I.sine_bass(midi(ch.bass(36, 47) + 7), 1.5 * s.beat, 0.5, 0.9), 0.35, 0, 0.15)
            # music-box arpeggio on 8ths (sparser in cycle 0)
            tn = [m for m in range(62, 90) if m % 12 in ch.pcs and m % 12 in pent | ch.pcs]
            tn = [m for m in tn if m % 12 in pent] or tn
            patt = [0, 2, 1, 3, 2, 4, 3, 1]
            mask = [1, 0, 1, 0, 1, 1, 0, 1] if cyc == 0 else [1] * 8
            for i in range(8):
                if not mask[i]:
                    continue
                m = tn[(patt[i] + (bar % 2)) % len(tn)]
                s.note(bb + i * 0.5, I.music_box(midi(m), vel(rg, 0.38 if cyc == 0 else 0.3), rg, 1.4), 0.5,
                       -0.3 if i % 2 == 0 else 0.3, 0.45)
        # melody (cycle 1: simple, cycle 2: ornamented)
        if cyc >= 1:
            def play(beat, m, d):
                s.note(beat, I.music_box(midi(m), vel(rg, 0.75), rg, 1.8), 0.62, 0.12, 0.55, jitter=0.012)
            idx = lead_line(rg, A, Bm, plan1 if cyc == 1 else plan2, prog, sc, b0 // 4, idx, play)
        # sparkles
        if cyc == 2:
            for bar in range(8):
                for _ in range(2):
                    m = int(rg.choice(scale_list(pent, 84, 100)))
                    s.note(b0 + bar * 4 + rg.choice([0.5, 1.5, 2.5, 3.5]) + rg.uniform(0, .1), I.glock(midi(m), vel(rg, 0.25), rg, 1.0), 0.4,
                           float(rg.uniform(-.7, .7)), 0.7)
    return s, dict(rt60=3.0, wet=0.6, lufs_target=-21.0, hi_cut=9500)


_PAD_CACHE = {}


def pad_voice_cached(rg, f, dur, vel_, cutoff, att, rel):
    key = (round(f, 2), round(dur, 2), vel_, cutoff, att, rel)
    if key not in _PAD_CACHE:
        _PAD_CACHE[key] = I.pad_voice(f, dur, vel_, rng(int(f * 10) % 9973), cutoff, att, rel, 2, 6)
    return _PAD_CACHE[key]


# ------------------------------------------------------------------ TRACK: world1 (Wooden Wonders)
def song_world1():
    s = Song(84, 32, 21)
    rg = s.rg
    prog = [C("G:maj9"), C("C:maj7#11"), C("E:m7"), C("D:6"), C("G:maj9"), C("A:m7"), C("C:maj7#11"), C("D:sus7")]
    scale = {7, 9, 11, 0, 2, 4, 6}   # G major / lydian-ish colour via the C#?? (kept diatonic + chord F#)
    sc = scale_list(scale, 62, 88)
    sc_k = scale_list(scale, 67, 93)
    A = [(0, 1, 0), (1, 0.5, 1), (1.5, 0.5, 1), (2, 1.5, 1), (3.5, 0.5, -1), (4, 1, -2), (5, 1, 1), (6, 2, 1)]
    Bm = [(0.5, 0.5, 2), (1, 1, -1), (2, 0.5, -1), (2.5, 0.5, 2), (3, 1, -1), (4, 1.5, -2), (5.5, 0.5, 1), (6, 2, -1)]
    plan = [[("A", None), ("A", "tail"), ("A", "orn"), ("A", "inv")],
            [("A", None), ("A", "tail"), ("B", None), ("A", "tail")],
            [("B", "orn"), ("A", "orn"), ("B", "tail"), ("A", "tail")]]
    idx = 7
    sw = 0.08
    for sec in range(4):
        b0 = sec * 32
        for bar in range(8):
            ch = prog[bar]
            bb = b0 + bar * 4
            # airy pad
            for k, m in enumerate(ch.pad_notes(55, 76)):
                s.note(bb + rg.uniform(0, .04), pad_voice_cached(rg, midi(m), 4 * s.beat, 0.3, 1100, 0.9, 1.6), 0.5, -0.5 + 0.3 * k, 0.45, haas=0.014)
            # upright bass pizzicato
            r = ch.bass(31, 43)
            bass_pat = [(0, 0, 1.0), (1.5, 7, .6), (2, 0, .8), (3, 5 if bar % 2 else 7, .6), (3.5, 12 if bar % 4 == 3 else 0, .55)]
            if sec == 0 and bar < 2:
                bass_pat = bass_pat[:3]
            for b, off, v in bass_pat:
                m = r + off
                s.note(bb + b + (sw * 0.5 if (b % 1) else 0), I.pizz(midi(m), vel(rg, v * 0.85), rg, 0.8, 0.35, 5), 0.6, -0.05, 0.12)
            # kalimba arpeggio (euclid 5/8 rotating) 16ths subdivided as 8ths
            tn = [m for m in range(60, 87) if m % 12 in ch.pcs]
            hits = euclid(5 if sec < 2 else 7, 16, bar % 4)
            for j, h in enumerate(hits):
                m = tn[(j * 2 + bar) % len(tn)]
                s.note(bb + h * 0.25, I.kalimba(midi(m), vel(rg, 0.5), rg), 0.38, -0.45 if j % 2 else 0.45, 0.4)
            # wooden percussion (sections 2,3)
            if sec >= 1:
                s.note(bb, I.soft_kick(0.5, rg), 0.45, 0, 0.1)
                s.note(bb + 2, I.soft_kick(0.35, rg), 0.4, 0, 0.1)
                for b in (1, 3):
                    s.note(bb + b, I.woodblock(950 if b == 1 else 780, vel(rg, 0.35), rg), 0.4, 0.3 if b == 1 else -0.3, 0.3)
                for i in range(8):
                    s.note(bb + i * 0.5 + (sw if i % 2 else 0) * 0.5, I.shaker(vel(rg, 0.25 if i % 2 == 0 else 0.4), rg), 0.35, 0.5, 0.15, jitter=0.004)
            if sec == 3 and bar % 2 == 1:
                s.note(bb + 3.5, I.glock(midi(int(rg.choice([91, 93, 95, 98]))), vel(rg, 0.35), rg, 1.0), 0.4, float(rg.uniform(-.6, .6)), 0.7)
        if sec >= 1:
            def play(beat, m, d, sec=sec):
                s.note(beat, I.marimba(midi(m), vel(rg, 0.8), rg, 0.9), 0.7, 0.1, 0.35, jitter=0.01)
            idx = lead_line(rg, A, Bm, plan[min(sec - 1, 2)], prog, sc, b0 // 4, idx, play)
        if sec >= 2:
            # kalimba counter melody an octave up, offset by 2 beats (answer)
            def play2(beat, m, d):
                s.note(beat + 2.0, I.kalimba(midi(m + 0), vel(rg, 0.4), rg), 0.35, -0.35, 0.5, jitter=0.01)
            lead_line(rg, vary(A, rg, "thin"), vary(Bm, rg, "thin"), [("B", None), ("A", "thin"), ("B", "tail"), ("A", "thin")], prog, sc_k, b0 // 4, 10, play2)
    return s, dict(rt60=2.0, wet=0.5, lufs_target=-21.0, hi_cut=10500)


# ------------------------------------------------------------------ TRACK: world2 (Sweet Factory)
def song_world2():
    s = Song(100, 32, 31)
    rg = s.rg
    prog = [C("F:maj7"), C("D:m7"), C("Bb:maj7"), C("C:6"), C("F:maj9"), C("A:m7"), C("Bb:maj7"), C("G:m7")]
    prog[7] = C("C:7")
    scale = {5, 7, 9, 10, 0, 2, 4}
    sc = scale_list(scale, 72, 96)
    A = [(0, 0.5, 0), (0.5, 0.5, 1), (1, 0.5, 1), (2, 0.5, -1), (2.5, 1, -1), (4, 0.5, 2), (4.5, 0.5, -1), (5, 0.5, -1), (6, 1, 1), (7, 0.5, -3)]
    Bm = [(0.5, 0.5, 0), (1, 0.5, 2), (1.5, 0.5, -1), (2, 1, -1), (3, 0.5, 2), (3.5, 0.5, -1), (4.5, 0.5, 1), (5, 1, 1), (6, 0.5, -2), (7, 0.5, -1)]
    plan = [[("A", None), ("A", "tail"), ("A", "shift"), ("A", "tail")],
            [("A", None), ("B", None), ("A", "orn"), ("B", "tail")],
            [("B", "orn"), ("A", "orn"), ("B", None), ("A", "tail")]]
    idx = 8
    for sec in range(4):
        b0 = sec * 32
        for bar in range(8):
            ch = prog[bar]
            bb = b0 + bar * 4
            # warm low pad (light)
            for k, m in enumerate(ch.pad_notes(53, 70)):
                s.note(bb, pad_voice_cached(rg, midi(m), 4 * s.beat, 0.22, 900, 0.5, 0.9), 0.45, -0.4 + 0.3 * k, 0.35, haas=0.01)
            # bouncy synth/sine bass (quirky syncopation)
            r = ch.bass(34, 46)
            for st in euclid(5, 16, (bar // 2) % 3):
                m = r + (12 if st in (6, 14) else (7 if st in (10,) else 0))
                s.note(bb + st * 0.25, I.sine_bass(midi(m), 0.3 * s.beat * 2, 0.7, 0.2), 0.5, 0, 0.1)
            # muted EP chord stabs, off-beat euclid(3,8) rotated each section
            if sec >= 1 or bar >= 4:
                for st in euclid(3, 8, (sec + bar) % 3 + 1):
                    for m in ch.pad_notes(58, 72)[:4]:
                        s.note(bb + st * 0.5 + (0.02 if m % 2 else 0), I.ep_muted(midi(m), vel(rg, 0.4), rg, 0.45), 0.28, -0.25, 0.3, jitter=0.004)
            # toy bubbles (euclid 7/16) high
            if sec >= 1:
                tn = [m for m in range(72, 100) if m % 12 in ch.pcs]
                for j, h in enumerate(euclid(7 if sec < 3 else 9, 16, bar % 5)):
                    s.note(bb + h * 0.25, I.bubble(midi(tn[(j * 3 + bar) % len(tn)]), vel(rg, 0.4), rg), 0.3, float(0.6 * np.sin(j + bar)), 0.35)
            # percussion: tick/tock woodblock + soft kick + shaker 16ths (mechanical)
            s.note(bb, I.soft_kick(0.5, rg), 0.4, 0, 0.1)
            if sec >= 1:
                s.note(bb + 2.5, I.soft_kick(0.35, rg), 0.35, 0, 0.1)
            for i in range(16):
                accent = 1.0 if i % 4 == 2 else (0.6 if i % 2 == 0 else 0.35)
                if sec == 0 and i % 2 == 1:
                    continue
                s.note(bb + i * 0.25, I.shaker(vel(rg, 0.28 * accent), rg, 0.045), 0.3, 0.45, 0.1, jitter=0.002)
            for st in (euclid(7, 16, 2) if sec >= 2 else euclid(5, 16, 0)):
                tock = (st // 2) % 2 == 1
                s.note(bb + st * 0.25, I.clock_tick(0.35, rg, tock), 0.28, -0.5 if tock else 0.5, 0.2)
        # celesta/glock melody
        def play(beat, m, d, sec=sec):
            s.note(beat, I.celesta(midi(m), vel(rg, 0.75), rg, 0.9), 0.55, 0.15, 0.4, jitter=0.008)
            if sec >= 2:
                s.note(beat, I.glock(midi(m + 12), vel(rg, 0.3), rg, 0.7), 0.25, 0.3, 0.5, jitter=0.008)
        if sec >= 0:
            idx = lead_line(rg, A, Bm, plan[min(sec, 2)], prog, sc, b0 // 4, idx, play)
    return s, dict(rt60=1.5, wet=0.45, lufs_target=-21.0, hi_cut=11500, damp=0.3)


# ------------------------------------------------------------------ TRACK: world3 (Clockwork Lab)
def song_world3():
    s = Song(92, 32, 41)
    rg = s.rg
    prog = [C("A:m9"), C("F:maj7"), C("D:m7"), C("E:7"), C("A:m9"), C("F:maj7"), C("C:add9"), C("G:sus7")]
    scale = {9, 11, 0, 2, 4, 5, 7, 8}   # A natural minor + G# for the E7 colour
    sc = scale_list({9, 0, 2, 4, 5, 7, 11}, 64, 88)
    A = [(0, 1.5, 0), (1.5, 0.5, 1), (2, 1, -1), (3, 1, 2), (4, 1.5, -1), (5.5, 0.5, -1), (6, 2, 1)]
    Bm = [(0, 1, 0), (1, 0.5, 1), (1.5, 0.5, 1), (2, 1.5, 1), (3.5, 0.5, -2), (4, 1, -1), (5, 1, 2), (6, 2, -2)]
    plan = [[("A", None), ("A", "tail"), ("A", "inv"), ("A", "tail")],
            [("A", None), ("B", None), ("A", "orn"), ("B", "tail")],
            [("B", "orn"), ("A", None), ("B", "tail"), ("A", "tail")]]
    idx = 5
    for sec in range(4):
        b0 = sec * 32
        for bar in range(8):
            ch = prog[bar]
            bb = b0 + bar * 4
            # deep pad: low fifth + chord
            for k, m in enumerate(ch.pad_notes(45, 64)):
                s.note(bb, pad_voice_cached(rg, midi(m), 4 * s.beat, 0.28, 700, 1.0, 1.4), 0.5, -0.5 + 0.25 * k, 0.5, haas=0.015)
            # sub bass
            s.note(bb, I.sine_bass(midi(ch.bass(28, 40)), 3.4 * s.beat, 0.8, 2.0), 0.55, 0, 0.1)
            # ticking clock percussion: tick on every beat (8ths from section 1), tock offset pitch
            for i in range(8):
                if sec == 0 and i % 2 == 1:
                    continue
                tock = (i % 2 == 1)
                s.note(bb + i * 0.5, I.clock_tick(0.28 if not tock else 0.2, rg, tock), 0.26, 0.55 if not tock else -0.55, 0.25, jitter=0.002)
            # pizzicato string pattern (16th broken arpeggio with accents)
            tn = [m for m in range(55, 80) if m % 12 in ch.pcs]
            pat = [0, 2, 3, 2, 1, 3, 4, 3] if sec % 2 == 0 else [0, 1, 2, 4, 3, 2, 1, 0]
            for i, hit in enumerate(euclid(6 if sec < 2 else 8, 8, 0)):
                m = tn[(pat[i % 8] + bar) % len(tn)]
                s.note(bb + hit * 0.5 + (0.25 if sec >= 2 and hit % 2 else 0), I.pizz(midi(m), vel(rg, 0.55), rg, 0.5, 0.6, 8), 0.45, -0.3 if i % 2 else 0.3, 0.3)
            # brass-y bell tones on chord changes
            if sec >= 1 and bar % 2 == 0:
                rt = [m for m in ch.tones(57, 69)]
                s.note(bb, I.brass_bell(midi(rt[0]), 0.5, rg, 2.0), 0.3, 0.2, 0.55)
                s.note(bb + 2, I.brass_bell(midi(rt[-1] - 12 if rt[-1] > 66 else rt[-1]), 0.4, rg, 1.6), 0.25, -0.2, 0.55)
            if sec >= 2:
                s.note(bb, I.soft_kick(0.4, rg), 0.3, 0, 0.1)
            if sec == 3 and bar % 2 == 0:
                s.note(bb + 3.5, I.glock(midi(int(rg.choice([81, 84, 88, 91]))), vel(rg, 0.3), rg, 1.2), 0.4, float(rg.uniform(-.6, .6)), 0.7)
        def play(beat, m, d, sec=sec):
            s.note(beat, I.harpsi(midi(m), vel(rg, 0.8), rg, 0.55 + 0.25 * min(d, 2)), 0.6, 0.15, 0.4, jitter=0.01)
            if sec >= 2 and d >= 1:
                s.note(beat, I.celesta(midi(m + 12), vel(rg, 0.3), rg, 0.8), 0.3, 0.3, 0.5)
        if sec >= 1 or True:
            if sec == 0:
                lead_line(rg, A, Bm, [("A", "thin"), ("A", "thin"), ("A", "thin"), ("A", "thin")], prog, sc, b0 // 4, idx, play)
            else:
                idx = lead_line(rg, A, Bm, plan[min(sec - 1, 2)], prog, sc, b0 // 4, idx, play)
    return s, dict(rt60=2.6, wet=0.55, lufs_target=-21.0, hi_cut=9800, damp=0.45)


TRACKS = {"menu": song_menu, "world1": song_world1, "world2": song_world2, "world3": song_world3}


def render(name):
    s, params = TRACKS[name]()
    return s.render(**params)
