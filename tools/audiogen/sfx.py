"""One-shot SFX, motor loops, rolling loops and impact variants. All mono.
Each builder takes a numpy Generator and returns the *unmastered* signal."""
import numpy as np
from dsp import *
import instruments as I


def B(sec):
    return np.zeros(n_of(sec))


def sweep_noise(rg, dur, f_start, f_end, q=1.5, shape=1.0, peak=0.5):
    """Bell-shaped band-limited whoosh with a sweeping resonant centre."""
    n = n_of(dur)
    x = rg.standard_normal(n)
    # block-wise sweeping bandpass
    out = np.zeros(n)
    blk = 512
    zi = None
    for s in range(0, n, blk):
        u = s / n
        fc = f_start * (f_end / f_start) ** u
        w0 = TWO_PI * fc / SR
        al = np.sin(w0) / (2 * q)
        b = np.array([al, 0, -al]) / (1 + al)
        a = np.array([1, -2 * np.cos(w0) / (1 + al), (1 - al) / (1 + al)])
        if zi is None:
            zi = np.zeros(2)
        y, zi = signal.lfilter(b, a, x[s:s + blk], zi=zi)
        out[s:s + blk] = y
    t = np.linspace(0, 1, n)
    env = np.sin(np.pi * t ** peak) ** (1.5 * shape)
    return out * env


from scipy import signal  # noqa: E402


def click(rg, fc=3000, dur=0.01, kind="high", order=2):
    return I.noise_burst(n_of(dur * 3), rg, fc, order, kind, dur)


def thunk(f=90, dur=0.18, drop=1.5, amp=1.0):
    n = n_of(dur)
    t = np.arange(n) / SR
    ph = TWO_PI * np.cumsum(f * (1 + drop * np.exp(-t / 0.02))) / SR
    return amp * np.sin(ph) * np.exp(-6.9 * t / dur)


def arp(notes, step, inst, vel=0.8, rg=None, tail=1.0, gains=None):
    total = step * (len(notes) - 1) + tail
    out = B(total)
    for i, m in enumerate(notes):
        g = (gains[i] if gains else 1.0)
        place(out, inst(midi(m), vel, rg), i * step, g)
    return out


# ============================================================== UI
def ui_click(rg):
    x = B(0.16)
    place(x, I.woodblock(1150, 0.9, rg), 0)
    place(x, I.glock(midi(96), 0.12, rg, 0.12), 0.0, 0.4)
    return x


def ui_back(rg):
    x = B(0.18)
    place(x, I.woodblock(780, 0.9, rg), 0)
    place(x, I.woodblock(620, 0.5, rg), 0.03, 0.6)
    return x


def ui_toggle(rg):
    x = B(0.16)
    place(x, I.strike("ceramic", 0.5, rg, f0=2400), 0, 0.7)
    place(x, I.woodblock(1400, 0.8, rg), 0.002, 0.5)
    place(x, I.strike("ceramic", 0.7, rg, f0=3000), 0.045, 0.9)
    return x


def ui_open(rg):
    x = B(0.45)
    place(x, sweep_noise(rg, 0.3, 500, 2200, 1.2, 1.0), 0, 0.22)
    place(x, I.marimba(midi(79), 0.6, rg, 0.35), 0.03)
    place(x, I.marimba(midi(86), 0.7, rg, 0.35), 0.11)
    return x


def ui_close(rg):
    x = B(0.4)
    place(x, sweep_noise(rg, 0.26, 2200, 450, 1.2, 1.0), 0, 0.2)
    place(x, I.marimba(midi(86), 0.6, rg, 0.3), 0.0)
    place(x, I.marimba(midi(79), 0.6, rg, 0.3), 0.08)
    return x


def ui_star(rg):
    x = B(1.0)
    place(x, I.glock(midi(88), 0.9, rg, 1.0), 0)
    place(x, I.celesta(midi(100), 0.5, rg, 0.7), 0.0, 0.5)
    for i in range(7):
        place(x, I.glock(midi(rg.choice([100, 103, 105, 108])), rg.uniform(.15, .3), rg, 0.4), 0.05 + i * 0.045 + rg.uniform(0, .02), 0.7)
    return x


def ui_unlock(rg):
    x = B(1.5)
    place(x, I.strike("metal", 0.5, rg, f0=1800), 0, 0.5)
    place(x, I.woodblock(500, 0.9, rg), 0.01)
    for i, m in enumerate([72, 76, 79, 84]):
        place(x, I.music_box(midi(m), 0.85, rg, 1.2), 0.14 + i * 0.1)
    for i in range(6):
        place(x, I.glock(midi(rg.choice([96, 100, 103, 108])), 0.22, rg, 0.5), 0.5 + i * 0.07, 0.6)
    return x


def ui_error(rg):
    x = B(0.4)
    place(x, I.strike("rubber", 0.8, rg, f0=170), 0, 1.0)
    place(x, I.strike("rubber", 0.8, rg, f0=135), 0.11, 1.0)
    place(x, I.woodblock(300, 0.4, rg), 0.11, 0.4)
    return x


# ============================================================== FLOW
def whoosh(rg):
    return sweep_noise(rg, 0.55, 350, 3200, 1.0, 1.0, 0.8) + 0.5 * sweep_noise(rg, 0.55, 200, 1200, 0.8, 1.2, 0.9)


def level_start(rg):
    x = B(1.1)
    place(x, sweep_noise(rg, 0.4, 400, 2600, 1.2), 0, 0.18)
    for i, m in enumerate([67, 71, 74, 79]):
        place(x, I.marimba(midi(m), 0.75, rg, 0.6), 0.1 + i * 0.09)
    place(x, I.glock(midi(91), 0.5, rg, 0.9), 0.46, 0.7)
    return x


def level_complete(rg):
    """Music-box/marimba/bell arpeggio + soft chord + sparkle. ~3.6 s."""
    dur = 4.2
    x = B(dur)
    notes = [60, 64, 67, 72, 76, 79, 84]
    for i, m in enumerate(notes):
        t = 0.05 + i * 0.105
        place(x, I.music_box(midi(m), 0.85, rg, 1.6), t)
        place(x, I.marimba(midi(m - 12), 0.8, rg, 0.8), t, 0.7)
    # landing chord: C maj add9 (marimba + bells + soft pad)
    t0 = 0.05 + 7 * 0.105 + 0.02
    for m in [60, 67, 72, 76, 79, 83]:
        place(x, I.glock(midi(m + 12), 0.4, rg, 2.0), t0, 0.6)
        place(x, I.celesta(midi(m), 0.6, rg, 2.0), t0 + rg.uniform(0, .02), 0.7)
    for m in [48, 55, 60, 64, 67]:
        place(x, I.pad_voice(midi(m), 1.4, 0.35, rg, 1800, 0.12, 1.6, 2, 6), t0 - 0.02, 0.8)
    place(x, I.marimba(midi(48), 0.9, rg, 1.2), t0, 0.9)
    for i in range(18):
        place(x, I.glock(midi(rg.choice([91, 95, 98, 100, 103, 107, 110])), rg.uniform(.1, .32), rg, 0.5),
              t0 + 0.05 + i * 0.075 + rg.uniform(0, .04), 0.6 * (1 - i / 22))
    wet = reverb(x, 1.6, 0.9, 0.3, stereo=False)
    return x + 0.5 * wet


def level_fail(rg):
    x = B(1.3)
    for i, m in enumerate([67, 64, 60]):
        place(x, I.marimba(midi(m), 0.85, rg, 0.7), i * 0.2)
    place(x, I.marimba(midi(43), 0.9, rg, 0.8), 0.4)
    place(x, I.strike("rubber", 0.7, rg, f0=120), 0.6, 0.7)
    return x + 0.25 * reverb(x, 1.0, 0.7, stereo=False)


def hint(rg):
    x = B(0.9)
    place(x, I.glock(midi(88), 0.7, rg, 0.9), 0)
    place(x, I.glock(midi(95), 0.7, rg, 1.0), 0.08)
    for i in range(5):
        place(x, I.glock(midi(rg.choice([100, 103, 107])), 0.2, rg, 0.4), 0.14 + i * 0.05, 0.5)
    return x


def goal_reach(rg):
    x = B(2.2)
    place(x, I.strike("ceramic", 0.6, rg, f0=1500), 0, 0.6)
    place(x, thunk(110, 0.2, 1.0, 0.7), 0.0)
    for i, m in enumerate([72, 79, 84]):
        place(x, I.music_box(midi(m), 0.85, rg, 1.4), 0.12 + i * 0.12)
        place(x, I.marimba(midi(m - 12), 0.7, rg, 0.6), 0.12 + i * 0.12, 0.6)
    t0 = 0.12 + 3 * 0.12
    for m in [72, 76, 79, 84]:
        place(x, I.celesta(midi(m), 0.6, rg, 1.8), t0)
    for i in range(10):
        place(x, I.glock(midi(rg.choice([96, 100, 103, 108])), rg.uniform(.12, .25), rg, 0.5), t0 + i * 0.06 + rg.uniform(0, .03), 0.5)
    return x + 0.4 * reverb(x, 1.4, 0.9, stereo=False)


def gem_collect(rg):
    x = B(0.8)
    place(x, I.strike("glass", 0.6, rg, f0=3200), 0, 0.7)
    place(x, I.glock(midi(91), 0.7, rg, 0.7), 0.0)
    place(x, I.glock(midi(98), 0.7, rg, 0.8), 0.07)
    for i in range(6):
        place(x, I.glock(midi(rg.choice([103, 107, 110])), 0.2, rg, 0.35), 0.1 + i * 0.04, 0.5)
    return x


def release_click(rg):
    x = B(0.3)
    place(x, I.strike("metal", 0.5, rg, f0=2200), 0, 0.5)
    place(x, I.woodblock(420, 1.0, rg), 0.012, 1.0)
    place(x, I.strike("metal", 0.3, rg, f0=3400), 0.05, 0.3)
    return x


def camera_reset(rg):
    x = B(0.4)
    place(x, sweep_noise(rg, 0.28, 900, 1800, 1.0, 1.0), 0, 0.25)
    place(x, I.strike("ceramic", 0.4, rg, f0=2600), 0.2, 0.5)
    return x


# ============================================================== MECHANISMS
def switch_flip(rg):
    x = B(0.25)
    place(x, I.strike("metal", 0.4, rg, f0=2600), 0, 0.5)
    place(x, I.strike("wood", 0.7, rg, f0=900), 0.0, 0.8)
    place(x, I.strike("ceramic", 0.7, rg, f0=3000), 0.065, 0.8)
    place(x, I.woodblock(700, 0.7, rg), 0.065, 0.5)
    return x


def button_press(rg):
    x = B(0.25)
    place(x, I.strike("rubber", 0.7, rg, f0=180), 0, 0.9)
    place(x, I.woodblock(980, 0.9, rg), 0.0, 0.9)
    place(x, I.strike("ceramic", 0.4, rg, f0=3200), 0.0, 0.4)
    place(x, I.strike("ceramic", 0.4, rg, f0=2600), 0.09, 0.4)
    return x


def lever_clunk(rg):
    x = B(0.55)
    place(x, thunk(80, 0.3, 1.2, 1.0), 0)
    place(x, I.strike("wood", 1.0, rg, f0=300), 0, 1.0)
    place(x, I.strike("metal", 0.7, rg, f0=900), 0.01, 0.45)
    place(x, I.strike("metal", 0.5, rg, f0=1500), 0.14, 0.3)
    place(x, I.strike("wood", 0.6, rg, f0=420), 0.14, 0.5)
    return x


def ratchet(rg, n_clicks, t0, t1, f0, f1, level=0.5, length=0.4):
    out = B(length)
    for i in range(n_clicks):
        u = i / max(1, n_clicks - 1)
        t = t0 + (t1 - t0) * (u ** 1.3)
        place(out, I.strike("metal", 0.3, rg, f0=f0 + (f1 - f0) * u), t, level * (0.8 + 0.4 * rg.random()))
        place(out, I.strike("wood", 0.4, rg, f0=f0 * 0.4), t, level * 0.6)
    return out


def gate_open(rg):
    x = B(0.9)
    place(x, ratchet(rg, 14, 0.0, 0.5, 1700, 2300, 0.3, 0.9), 0)
    place(x, lp(rg.standard_normal(n_of(0.55)), 600, 2) * np.sin(np.linspace(0, np.pi, n_of(0.55))) * 0.25, 0.0)
    place(x, thunk(95, 0.25, 1.0, 0.8), 0.52)
    place(x, I.strike("wood", 0.9, rg, f0=380), 0.52, 0.9)
    place(x, I.strike("metal", 0.5, rg, f0=1300), 0.54, 0.4)
    return x


def gate_close(rg):
    x = B(0.8)
    place(x, ratchet(rg, 11, 0.0, 0.36, 2200, 1500, 0.3, 0.9), 0)
    place(x, lp(rg.standard_normal(n_of(0.4)), 550, 2) * np.sin(np.linspace(0, np.pi, n_of(0.4))) * 0.25, 0.0)
    place(x, thunk(70, 0.3, 1.2, 1.0), 0.38)
    place(x, I.strike("wood", 1.0, rg, f0=300), 0.38, 1.0)
    place(x, I.strike("metal", 0.6, rg, f0=1000), 0.39, 0.4)
    return x


def lift_arrive(rg):
    x = B(1.1)
    place(x, I.brass_bell(midi(79), 0.6, rg, 1.0), 0.0, 0.9)
    place(x, I.glock(midi(91), 0.4, rg, 0.8), 0.0, 0.5)
    place(x, thunk(100, 0.2, 1.0, 0.8), 0.0)
    place(x, I.strike("wood", 0.8, rg, f0=330), 0.0, 0.8)
    return x


def turntable_click(rg):
    x = B(0.12)
    place(x, I.strike("metal", 0.3, rg, f0=2000), 0, 0.7)
    place(x, I.strike("wood", 0.5, rg, f0=700), 0.0, 0.7)
    return x


def clack(material):
    def f(rg):
        x = B(1.1 if material in ("metal", "glass") else 0.45)
        place(x, I.strike(material, 0.8, rg), 0, 1.0)
        if material == "wood":
            place(x, I.strike("wood", 0.5, rg, f0=900), 0.018, 0.5)
        elif material == "metal":
            place(x, I.strike("metal", 0.5, rg, f0=2900), 0.02, 0.4)
        elif material == "glass":
            place(x, I.strike("glass", 0.5, rg, f0=4300), 0.025, 0.5)
        else:
            place(x, I.strike("rubber", 0.5, rg, f0=240), 0.04, 0.5)
        return x
    return f


def launcher_charge(rg):
    x = B(1.4)
    n = 22
    place(x, ratchet(rg, n, 0.0, 1.05, 1500, 3200, 0.3, 1.3), 0)
    # rising spring tension tone
    nn = n_of(1.2)
    t = np.arange(nn) / SR
    f = 180 * (1 + 2.2 * (t / 1.2) ** 1.5)
    tone = np.sin(TWO_PI * np.cumsum(f) / SR) * (t / 1.2) * 0.12
    tone += 0.05 * np.sin(TWO_PI * np.cumsum(f * 3.0) / SR) * (t / 1.2)
    place(x, tone * np.minimum(1, (1.3 - t) / 0.1), 0.05)
    return x


def launcher_fire(rg):
    x = B(0.8)
    place(x, thunk(120, 0.2, 1.3, 1.0), 0)
    place(x, I.strike("metal", 0.9, rg, f0=1000), 0.0, 0.7)
    # twanging spring (down-chirp resonant)
    n = n_of(0.45)
    t = np.arange(n) / SR
    f = 700 * (1 + 0.6 * np.exp(-t / 0.05))
    sp = np.sin(TWO_PI * np.cumsum(f) / SR + 2.2 * np.sin(TWO_PI * 38 * t)) * np.exp(-6.9 * t / 0.45)
    place(x, sp * 0.45, 0.01)
    place(x, sweep_noise(rg, 0.35, 3000, 600, 1.0, 1.0, 0.5), 0.0, 0.35)
    return x


def magnet_on(rg):
    n = n_of(0.5)
    t = np.arange(n) / SR
    f = 90 + 70 * (1 - np.exp(-t / 0.08))
    hum = np.sin(TWO_PI * np.cumsum(f) / SR) + 0.5 * np.sin(TWO_PI * np.cumsum(f * 2) / SR)
    env = np.minimum(1, t / 0.12) * np.exp(-t / 0.35)
    shimmer = np.sin(TWO_PI * 1400 * t + 4 * np.sin(TWO_PI * 11 * t)) * 0.12 * np.minimum(1, t / 0.15) * np.exp(-t / 0.2)
    x = hum * env * 0.5 + shimmer
    place(x, thunk(100, 0.15, 0.8, 0.8), 0.0)
    place(x, I.strike("metal", 0.5, rg, f0=1800), 0.0, 0.4)
    return x


def magnet_off(rg):
    n = n_of(0.5)
    t = np.arange(n) / SR
    f = 160 - 85 * (1 - np.exp(-t / 0.12))
    hum = np.sin(TWO_PI * np.cumsum(f) / SR) + 0.5 * np.sin(TWO_PI * np.cumsum(f * 2) / SR)
    env = np.exp(-t / 0.15)
    x = hum * env * 0.5
    x += np.sin(TWO_PI * np.cumsum(1500 * np.exp(-t / 0.2)) / SR) * 0.1 * np.exp(-t / 0.12)
    place(x, I.strike("ceramic", 0.4, rg, f0=1700), 0.0, 0.5)
    return x


def marble_drop(rg):
    x = B(0.5)
    place(x, I.strike("ceramic", 0.5, rg, f0=2000), 0, 0.5)
    # hollow cup thock
    hol = I.partials([420, 760, 1180], [1, .6, .3], [.12, .08, .05], rg=rg)
    place(x, hol, 0.0, 0.8)
    place(x, thunk(130, 0.15, 0.8, 0.7), 0.0)
    place(x, I.strike("wood", 0.5, rg, f0=600), 0.13, 0.35)
    return x


def tick(rg):
    return I.clock_tick(0.9, rg, tock=False)


def timed_warning(rg):
    x = B(0.55)
    for i in range(3):
        place(x, I.woodblock(1900, 0.9, rg), i * 0.12)
        place(x, I.glock(midi(93), 0.6, rg, 0.2), i * 0.12, 0.7)
    return x


def seq_correct(rg):
    x = B(0.6)
    place(x, I.marimba(midi(79), 0.8, rg, 0.5), 0)
    place(x, I.marimba(midi(86), 0.85, rg, 0.6), 0.09)
    place(x, I.glock(midi(98), 0.5, rg, 0.6), 0.09, 0.6)
    return x


def seq_wrong(rg):
    x = B(0.6)
    place(x, I.marimba(midi(58), 0.9, rg, 0.35), 0)
    place(x, I.marimba(midi(53), 0.9, rg, 0.45), 0.13)
    place(x, I.strike("rubber", 0.6, rg, f0=130), 0.13, 0.8)
    return x


# ============================================================== LOOPS (seamless; frequencies are multiples of 1/L)
LOOP_LEN = 2.0


def _cyc(f, L=LOOP_LEN):
    """Snap frequency so it has an integer number of cycles in the loop."""
    return max(1.0, round(f * L)) / L


def _tl(L=LOOP_LEN):
    n = n_of(L)
    return n, np.arange(n) / n * L


def lift_motor(rg):
    n, t = _tl()
    x = np.zeros(n)
    for k, a in zip([1, 2, 3, 4, 6], [1, .6, .35, .25, .12]):
        x += a * np.sin(TWO_PI * _cyc(52 * k) * t + rg.uniform(0, 6.28))
    gear = 0.25 * np.sin(TWO_PI * _cyc(310) * t + 1.5 * np.sin(TWO_PI * _cyc(6) * t))
    nz = circ(lambda y: bp(y, 300, 1800, 2), rg.standard_normal(n)) * 0.3
    nz *= 1 + 0.5 * np.sin(TWO_PI * _cyc(26) * t)
    x = x * (1 + 0.15 * np.sin(TWO_PI * _cyc(2) * t)) + gear + nz
    return circ(lambda y: lp(y, 2500, 2), x)


def conveyor(rg):
    n, t = _tl()
    x = np.zeros(n)
    rate = 8
    for i in range(int(LOOP_LEN * rate)):
        tt0 = i / rate + rng(i).uniform(-0.004, 0.004)
        c = I.strike("wood", 0.35, rg, f0=300 + (i % 4) * 40)
        k = np.roll(np.pad(c, (0, max(0, n - len(c))))[:n], int(tt0 * SR))
        x += k * (0.6 if i % 2 == 0 else 0.4)
        x += np.roll(np.pad(I.strike("ceramic", 0.2, rg, f0=2100)[:n], (0, max(0, n - 4000)))[:n] * 0.15, int(tt0 * SR))
    belt = circ(lambda y: bp(y, 120, 700, 2), rg.standard_normal(n)) * 0.45
    belt *= 1 + 0.4 * np.sin(TWO_PI * _cyc(rate) * t)
    hiss = circ(lambda y: hp(y, 3000, 1), rg.standard_normal(n)) * 0.05
    return x + belt + hiss


def slide_motor(rg):
    n, t = _tl()
    f = 190 + 12 * np.sin(TWO_PI * t / LOOP_LEN)
    ph = TWO_PI * (np.cumsum(f) - f[0]) / SR   # mean 190 Hz * 2 s = whole cycles -> closes
    x = np.sin(ph) * 0.8 + 0.4 * np.sin(2 * ph) + 0.2 * np.sin(3 * ph)
    x += 0.2 * np.sin(TWO_PI * _cyc(720) * t + 2 * np.sin(TWO_PI * _cyc(4) * t))
    x += circ(lambda y: bp(y, 600, 3500, 2), rg.standard_normal(n)) * 0.18
    x *= 1 + 0.12 * np.sin(TWO_PI * _cyc(9) * t)
    return circ(lambda y: lp(y, 3200, 2), x)


def magnet_hum(rg):
    n, t = _tl()
    base = _cyc(100)
    x = np.sin(TWO_PI * base * t) + 0.5 * np.sin(TWO_PI * 2 * base * t + 0.7) + 0.2 * np.sin(TWO_PI * 3 * base * t)
    x += 0.35 * np.sin(TWO_PI * _cyc(101.5) * t)    # slow beating
    sh = np.sin(TWO_PI * _cyc(1200) * t + 3 * np.sin(TWO_PI * _cyc(5) * t)) * 0.12
    sh += np.sin(TWO_PI * _cyc(1810) * t + 2 * np.sin(TWO_PI * _cyc(3) * t)) * 0.07
    x = x * (0.85 + 0.15 * np.sin(TWO_PI * _cyc(3) * t)) + sh
    x += circ(lambda y: bp(y, 800, 5000, 2), rg.standard_normal(n)) * 0.03
    return x


def gate_motor(rg):
    n, t = _tl()
    x = np.zeros(n)
    rate = 12
    for i in range(int(LOOP_LEN * rate)):
        c = I.strike("metal", 0.3, rg, f0=1700 + (i % 3) * 120)
        c = np.pad(c, (0, max(0, n - len(c))))[:n]
        x += np.roll(c, int(i / rate * SR)) * 0.4
    grind = circ(lambda y: bp(y, 90, 600, 2), rg.standard_normal(n)) * 0.7
    grind *= 1 + 0.5 * np.sin(TWO_PI * _cyc(rate) * t)
    drone = np.sin(TWO_PI * _cyc(70) * t) * 0.5 + 0.3 * np.sin(TWO_PI * _cyc(140) * t + 1)
    return x + grind + drone


# ============================================================== ROLLING LOOPS
ROLL_LEN = 2.0
ROLL = {
    # band (lo,hi), click rate, click material, click f0, click level, extra
    "wood":    dict(band=(70, 650), lp=900, rate=9, mat="wood", f0=280, click=0.5, hiss=0.0, whine=None, level=1.0),
    "metal":   dict(band=(1800, 9500), lp=11000, rate=14, mat="metal", f0=2600, click=0.14, hiss=0.0, whine=None, level=0.9, res=[(2400, 25), (3900, 30)]),
    "glass":   dict(band=(3500, 9000), lp=10500, rate=10, mat="glass", f0=4300, click=0.12, hiss=0.0, whine=5100, level=0.8),
    "rubber":  dict(band=(60, 380), lp=500, rate=6, mat="rubber", f0=120, click=0.25, hiss=0.0, whine=None, level=1.0),
    "ceramic": dict(band=(700, 4500), lp=5500, rate=12, mat="ceramic", f0=1900, click=0.35, hiss=0.0, whine=None, level=0.9),
}


def roll_loop(surface):
    p = ROLL[surface]

    def f(rg):
        n = n_of(ROLL_LEN)
        t = np.arange(n) / SR
        x = rg.standard_normal(n)
        x = circ(lambda y: bp(y, p["band"][0], p["band"][1], 2), x)
        x = circ(lambda y: lp(y, p["lp"], 2), x)
        # slow, periodic irregularity of the surface
        mod = 1 + 0.25 * np.sin(TWO_PI * (1 / ROLL_LEN) * 3 * t + 1.0) + 0.15 * np.sin(TWO_PI * (1 / ROLL_LEN) * 7 * t)
        if surface == "glass":
            mod = 1 + 0.12 * np.sin(TWO_PI * 3 / ROLL_LEN * t)
        x = x * mod / np.std(x)
        for fr, q in p.get("res", []):
            r = circ(lambda y: resonator(y, fr, q), rg.standard_normal(n))
            x += 0.9 * r / np.std(r)
        if p["whine"]:
            fw = _cyc(p["whine"], ROLL_LEN)
            w = np.sin(TWO_PI * fw * t + 2.0 * np.sin(TWO_PI * 3 / ROLL_LEN * t)) * (0.5 + 0.2 * np.sin(TWO_PI * 5 / ROLL_LEN * t))
            w += 0.5 * np.sin(TWO_PI * _cyc(p["whine"] * 1.51, ROLL_LEN) * t + 1.0) * 0.6
            x += 1.3 * w
        # periodic micro-clicks (ball surface + track texture)
        rate = p["rate"]
        cl = np.zeros(n)
        r2 = rng(100 + rate)
        for i in range(int(ROLL_LEN * rate)):
            tc = (i + r2.uniform(-0.12, 0.12)) / rate
            c = I.strike(p["mat"], 0.25, rg, f0=p["f0"] * r2.uniform(0.92, 1.08))[:int(0.05 * SR)]
            idx = (int(tc * SR) + np.arange(len(c))) % n
            cl[idx] += c * r2.uniform(0.6, 1.0)
        x += p["click"] * cl / max(np.std(cl), 1e-6) * 0.8
        return x * p["level"]
    return f


# ============================================================== IMPACTS
BOUNCE_STRENGTH = [0.25, 0.55, 0.95]


def bounce(material, k):
    def f(rg):
        s = BOUNCE_STRENGTH[k - 1]
        pitch = [1.0, 0.93, 1.07][k - 1] * rg.uniform(0.97, 1.03)
        x = B({"metal": 0.95, "glass": 1.0}.get(material, 0.5) * (0.6 + 0.5 * s))
        place(x, I.strike(material, s, rg, pitch=pitch), 0, 1.0)
        # secondary "tick" micro-bounce for harder hits
        if k >= 2:
            place(x, I.strike(material, s * 0.4, rg, pitch=pitch * 1.03), 0.05 + 0.01 * k, 0.28)
        if k == 3:
            place(x, I.strike(material, s * 0.3, rg, pitch=pitch * 0.98), 0.115, 0.18)
        return x
    return f


def registry():
    """name -> (builder, kind) with kind in sfx|loop."""
    r = {}
    for n in ["ui_click", "ui_back", "ui_toggle", "ui_open", "ui_close", "ui_star", "ui_unlock", "ui_error",
              "whoosh", "level_start", "level_complete", "level_fail", "hint", "goal_reach", "gem_collect",
              "release_click", "camera_reset", "switch_flip", "button_press", "lever_clunk", "gate_open", "gate_close",
              "lift_arrive", "turntable_click", "launcher_charge", "launcher_fire", "magnet_on", "magnet_off",
              "marble_drop", "tick", "timed_warning", "seq_correct", "seq_wrong"]:
        r[n] = (globals()[n], "sfx")
    for m in ["wood", "metal", "glass", "rubber"]:
        r["clack_" + m] = (clack(m), "sfx")
    for n in ["lift_motor", "conveyor", "slide_motor", "magnet_hum", "gate_motor"]:
        r[n] = (globals()[n], "loop")
    for s in ROLL:
        r["roll_" + s] = (roll_loop(s), "loop")
    for s in ROLL:
        for k in (1, 2, 3):
            r[f"bounce_{s}_{k}"] = (bounce(s, k), "sfx")
    return r
