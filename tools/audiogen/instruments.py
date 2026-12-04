"""Modal / additive instrument and material voices. All return mono float arrays at SR."""
import numpy as np
from dsp import *


def partials(freqs, amps, t60s, n=None, detune=0.0, rg=None, phases=True):
    """Sum of exponentially decaying sinusoids (modal synthesis)."""
    freqs = np.atleast_1d(freqs).astype(float)
    amps = np.broadcast_to(np.atleast_1d(amps), freqs.shape).astype(float)
    t60s = np.broadcast_to(np.atleast_1d(t60s), freqs.shape).astype(float)
    if n is None:
        n = int(min(t60s.max() * 0.85, 6.0) * SR)
    t = np.arange(n) / SR
    out = np.zeros(n)
    for i, (f, a, T) in enumerate(zip(freqs, amps, t60s)):
        if f >= SR * 0.47:
            continue
        ph = rg.uniform(0, TWO_PI) if (rg is not None and phases) else 0.0
        env = np.exp(-6.9078 * t / T)
        if detune:
            f2 = f * (1 + detune)
            out += 0.5 * a * env * (np.sin(TWO_PI * f * t + ph) + np.sin(TWO_PI * f2 * t + ph * 0.7))
        else:
            out += a * env * np.sin(TWO_PI * f * t + ph)
    return out


def noise_burst(n, rg, fc=3000, order=2, kind="low", decay=0.01):
    x = rg.standard_normal(n)
    x = lp(x, fc, order) if kind == "low" else (hp(x, fc, order) if kind == "high" else x)
    return x * decay_env(n, decay)


# ------------------------------------------------------------------ materials (impact modal models)
# ratios, relative amps, t60 scale
MATERIALS = {
    "wood":    dict(f0=(520, 760), ratios=[1, 2.45, 4.1, 6.3], amps=[1, .55, .3, .12], t60=[.07, .045, .03, .02], click=(1800, .004), body=(140, .05)),
    "metal":   dict(f0=(1500, 2300), ratios=[1, 2.76, 5.40, 8.93, 13.34, 18.64], amps=[1, .7, .55, .4, .28, .15], t60=[.7, .5, .38, .26, .18, .12], click=(7000, .003), body=None),
    "glass":   dict(f0=(2900, 3700), ratios=[1, 2.32, 4.25, 6.63], amps=[1, .5, .35, .2], t60=[.75, .5, .35, .22], click=(9000, .002), body=None),
    "rubber":  dict(f0=(150, 210), ratios=[1, 1.9], amps=[1, .25], t60=[.07, .04], click=(500, .006), body=(90, .06)),
    "ceramic": dict(f0=(1750, 2250), ratios=[1, 2.0, 3.35, 5.15], amps=[1, .55, .4, .22], t60=[.16, .1, .07, .045], click=(5500, .003), body=None),
}


def strike(material, strength=0.6, rg=None, f0=None, dur=None, pitch=1.0):
    """Struck-object sound for a material. strength 0..1 -> louder/brighter/longer."""
    rg = rg or rng(0)
    m = MATERIALS[material]
    if f0 is None:
        f0 = rg.uniform(*m["f0"])
    f0 *= pitch
    tscale = 0.7 + 0.8 * strength
    n = int(min(max(m["t60"]) * tscale * 1.0, 1.5) * SR) + 200
    if m["body"]:
        n = max(n, int(m["body"][1] * 6 * SR) + 10)
    ratios = np.array(m["ratios"], float) * (1 + rg.normal(0, 0.004, len(m["ratios"])))
    # harder hit -> more upper-partial energy
    k = np.arange(len(ratios))
    amps = np.array(m["amps"]) * (0.45 + 0.9 * strength) ** (k * 0.8 + 0.0)
    amps[0] = 1.0
    x = partials(f0 * ratios, amps, np.array(m["t60"]) * tscale, n, detune=0.0015, rg=rg)
    # contact click transient
    cf, cd = m["click"]
    cn = int(0.02 * SR)
    c = noise_burst(cn, rg, cf * (0.8 + 0.6 * strength), 2, "high" if material in ("metal", "glass", "ceramic") else "low", cd)
    x[:cn] += c * (0.25 + 0.9 * strength) * (0.6 if material in ("wood", "rubber") else 0.3)
    if m["body"]:
        bf, bt = m["body"]
        bn = int(bt * 6 * SR)
        t = np.arange(bn) / SR
        # pitch-dropping thump
        ph = TWO_PI * np.cumsum(bf * (1 + 0.6 * np.exp(-t / 0.012))) / SR
        x[:bn] += (0.9 if material == "rubber" else 0.5) * np.sin(ph) * np.exp(-6.9 * t / (bt * 1.3))
    return fade(x, 0.0005, 0.0)


def bounce_tail(material, strength, rg):
    return strike(material, strength, rg)


# ------------------------------------------------------------------ musical voices
def music_box(f, vel=0.8, rg=None, t60=1.6):
    rg = rg or rng(1)
    r = np.array([1, 2.0, 3.0, 4.02, 6.1])
    a = np.array([1, .28, .16, .12, .04]) * vel
    T = np.array([1, .7, .5, .35, .2]) * t60 * (440 / max(f, 100)) ** 0.25
    x = partials(f * r, a, T, detune=0.0006, rg=rg)
    n = int(0.012 * SR)
    x[:n] += 0.12 * vel * noise_burst(n, rg, 6000, 2, "high", 0.002)
    return fade(x, 0.0015, 0.01)


def marimba(f, vel=0.8, rg=None, t60=0.9):
    rg = rg or rng(2)
    T0 = t60 * (261 / max(f, 80)) ** 0.5
    r = np.array([1, 3.97, 9.2])
    a = np.array([1, .35 * vel, .12 * vel]) * vel
    T = np.array([1, .22, .06]) * T0
    x = partials(f * r, a, T, rg=rg, detune=0.001)
    n = int(0.02 * SR)
    x[:n] += 0.4 * vel * noise_burst(n, rg, 900 + 800 * vel, 2, "low", 0.004)
    return fade(x, 0.001, 0.01)


def kalimba(f, vel=0.8, rg=None):
    rg = rg or rng(3)
    r = np.array([1, 2.0, 5.4, 8.8])
    a = np.array([1, .22, .12 * vel, .05]) * vel
    T = np.array([1.3, .6, .25, .1]) * (330 / max(f, 100)) ** 0.3
    x = partials(f * r, a, T, rg=rg, detune=0.0012)
    n = int(0.008 * SR)
    x[:n] += 0.3 * vel * noise_burst(n, rg, 2500, 2, "low", 0.0025)
    return fade(x, 0.001, 0.01)


def glock(f, vel=0.8, rg=None, t60=1.4):
    rg = rg or rng(4)
    r = np.array([1, 2.76, 5.4, 8.9])
    a = np.array([1, .35, .18, .08]) * vel
    T = np.array([1, .55, .3, .15]) * t60
    x = partials(f * r, a, T, rg=rg, detune=0.0008)
    n = int(0.006 * SR)
    x[:n] += 0.2 * vel * noise_burst(n, rg, 7000, 2, "high", 0.0015)
    return fade(x, 0.0008, 0.01)


def celesta(f, vel=0.8, rg=None, t60=1.5):
    rg = rg or rng(5)
    r = np.array([1, 2.0, 3.99, 6.6])
    a = np.array([1, .3, .25, .06]) * vel
    T = np.array([1, .55, .3, .12]) * t60
    x = partials(f * r, a, T, rg=rg, detune=0.0007)
    n = int(0.008 * SR)
    x[:n] += 0.15 * vel * noise_burst(n, rg, 4500, 2, "high", 0.002)
    return fade(x, 0.001, 0.01)


def pizz(f, vel=0.8, rg=None, t60=0.7, bright=0.5, harm=7):
    """Plucked string (upright-bass pizzicato / pizz strings), additive with fast-decaying highs."""
    rg = rg or rng(6)
    k = np.arange(1, harm + 1)
    inh = np.sqrt(1 + 0.0004 * k * k)
    r = k * inh
    a = (1.0 / k ** (1.4 - bright)) * (1 if True else 0)
    T = t60 / (1 + 0.9 * (k - 1))
    x = partials(f * r, a * vel, T, rg=rg, phases=False)
    n = int(0.015 * SR)
    x[:n] += 0.2 * vel * noise_burst(n, rg, 1500 + 3000 * bright, 2, "low", 0.003)
    return fade(x, 0.001, 0.01)


def harpsi(f, vel=0.8, rg=None, t60=0.55):
    rg = rg or rng(7)
    return pizz(f, vel, rg, t60, bright=0.95, harm=12)


def ep_muted(f, vel=0.7, rg=None, t60=0.7):
    """Muted electric piano: FM with decaying index plus a tine."""
    rg = rg or rng(8)
    n = int(t60 * SR)
    t = np.arange(n) / SR
    idx = (1.2 + 1.8 * vel) * np.exp(-t / 0.09)
    env = np.exp(-6.9 * t / t60)
    mod = np.sin(TWO_PI * f * t)
    x = np.sin(TWO_PI * f * t + idx * mod) * env
    tine = 0.15 * np.sin(TWO_PI * f * 7.0 * t) * np.exp(-t / 0.03)
    return fade((x + tine) * vel, 0.002, 0.02)


def bubble(f, vel=0.7, rg=None):
    """Toy synth bubble: rising sine blip."""
    n = int(0.16 * SR)
    t = np.arange(n) / SR
    ph = TWO_PI * np.cumsum(f * (1 + 0.55 * (1 - np.exp(-t / 0.025)))) / SR
    x = np.sin(ph) + 0.25 * np.sin(2 * ph)
    return fade(x * np.exp(-t / 0.045) * vel * 0.6, 0.002, 0.02)


def brass_bell(f, vel=0.7, rg=None, t60=1.6):
    """Brass-y bell: slow-attack FM-ish harmonic partials with a bright bloom."""
    rg = rg or rng(9)
    n = int(t60 * SR)
    t = np.arange(n) / SR
    env = np.minimum(1, t / 0.03) * np.exp(-6.9 * t / t60)
    idx = 2.5 * vel * np.exp(-t / 0.35) + 0.4
    x = np.sin(TWO_PI * f * t + idx * np.sin(TWO_PI * f * t)) * env
    x += 0.3 * np.sin(TWO_PI * f * 2.0 * t) * np.exp(-t / 0.5)
    x += 0.15 * np.sin(TWO_PI * f * 3.01 * t) * np.exp(-t / 0.3)
    return fade(x * vel * 0.7, 0.004, 0.03)


def pad_voice(f, dur, vel=0.5, rg=None, cutoff=1400, att=0.8, rel=1.0, voices=3, harm=9):
    """Soft additive pad (detuned stacked harmonics, lowpassed)."""
    rg = rg or rng(10)
    n = int((dur + rel) * SR)
    t = np.arange(n) / SR
    x = np.zeros(n)
    for v in range(voices):
        cents = (v - (voices - 1) / 2) * 7 + rg.normal(0, 1.5)
        ff = f * 2 ** (cents / 1200)
        ph = rg.uniform(0, TWO_PI)
        for k in range(1, harm + 1):
            if ff * k > 9000:
                break
            x += np.sin(TWO_PI * ff * k * t + ph * k) / (k ** 1.6)
    env = np.minimum(1, t / att) ** 1.5
    r = np.clip((dur + rel - t) / rel, 0, 1)
    env *= np.where(t < dur, 1.0, r ** 1.5)
    x = lp(x, cutoff, 2) * env * vel / voices
    return x


def sine_bass(f, dur, vel=0.7, t60=None):
    n = int(dur * SR)
    t = np.arange(n) / SR
    env = np.minimum(1, t / 0.01) * np.exp(-t / (t60 or dur * 0.9))
    x = np.sin(TWO_PI * f * t) + 0.25 * np.sin(TWO_PI * 2 * f * t) * np.exp(-t / 0.2)
    return fade(x * env * vel, 0.004, 0.04)


def shaker(vel=0.6, rg=None, length=0.07):
    rg = rg or rng(11)
    n = int(length * SR)
    x = hp(rg.standard_normal(n), 5000, 2)
    env = np.minimum(1, np.arange(n) / (0.006 * SR)) * decay_env(n, length * 1.2)
    return x * env * vel * 0.5


def clock_tick(vel=0.6, rg=None, tock=False):
    rg = rg or rng(12)
    n = int(0.09 * SR)
    f = 1500 if tock else 2100
    x = partials([f, f * 2.3, f * 3.9], [1, .4, .2], [.035, .025, .015], n, rg=rg)
    c = noise_burst(int(0.006 * SR), rg, 5000, 2, "high", 0.0012)
    x[:len(c)] += 0.8 * c
    x += 0.5 * partials([f * 0.33], [1], [.05], n, rg=rg) * (1.0 if tock else 0.0)
    return fade(x * vel, 0.0005, 0.01)


def soft_kick(vel=0.6, rg=None):
    n = int(0.3 * SR)
    t = np.arange(n) / SR
    ph = TWO_PI * np.cumsum(55 * (1 + 1.6 * np.exp(-t / 0.03))) / SR
    return fade(np.sin(ph) * np.exp(-t / 0.09) * vel, 0.002, 0.03)


def woodblock(f, vel=0.6, rg=None):
    rg = rg or rng(13)
    x = partials([f, f * 2.3, f * 4.1], [1, .5, .2], [.06, .04, .02], rg=rg)
    c = noise_burst(int(0.008 * SR), rg, 2500, 2, "low", 0.002)
    x[:len(c)] += 0.5 * c
    return fade(x * vel, 0.0008, 0.01)
