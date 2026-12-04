"""Core DSP helpers for the Marbleworks offline audio generator (numpy/scipy only)."""
import numpy as np
from scipy import signal

SR = 44100
TWO_PI = 2.0 * np.pi


def rng(seed):
    return np.random.default_rng(seed)


def n_of(sec):
    return int(round(sec * SR))


def tt(n):
    return np.arange(n) / SR


def midi(m):
    return 440.0 * 2.0 ** ((np.asarray(m, dtype=float) - 69.0) / 12.0)


def db(x):
    return 10.0 ** (x / 20.0)


def to_db(x):
    return 20.0 * np.log10(max(float(x), 1e-12))


def decay_env(n, t60):
    """Exponential envelope falling 60 dB in t60 seconds."""
    return np.exp(-6.9078 * np.arange(n) / SR / max(t60, 1e-4))


# ---------------------------------------------------------------- filters
def _sos(kind, fc, order):
    nyq = SR / 2.0
    if isinstance(fc, (tuple, list)):
        fc = [min(max(f, 10.0), nyq * 0.98) / nyq for f in fc]
    else:
        fc = min(max(fc, 10.0), nyq * 0.98) / nyq
    return signal.butter(order, fc, btype=kind, output="sos")


def lp(x, fc, order=2):
    return signal.sosfilt(_sos("low", fc, order), x, axis=0)


def hp(x, fc, order=2):
    return signal.sosfilt(_sos("high", fc, order), x, axis=0)


def bp(x, lo, hi, order=2):
    return signal.sosfilt(_sos("band", (lo, hi), order), x, axis=0)


def biquad(x, b, a):
    return signal.lfilter(b, a, x, axis=0)


def peaking(x, fc, gain_db, q=1.0):
    A = 10 ** (gain_db / 40.0)
    w0 = TWO_PI * fc / SR
    al = np.sin(w0) / (2 * q)
    b = [1 + al * A, -2 * np.cos(w0), 1 - al * A]
    a = [1 + al / A, -2 * np.cos(w0), 1 - al / A]
    return biquad(x, np.array(b) / a[0], np.array(a) / a[0])


def high_shelf(x, fc, gain_db, q=0.707):
    A = 10 ** (gain_db / 40.0)
    w0 = TWO_PI * fc / SR
    al = np.sin(w0) / (2 * q)
    c = np.cos(w0)
    sq = 2 * np.sqrt(A) * al
    b = [A * ((A + 1) + (A - 1) * c + sq), -2 * A * ((A - 1) + (A + 1) * c), A * ((A + 1) + (A - 1) * c - sq)]
    a = [(A + 1) - (A - 1) * c + sq, 2 * ((A - 1) - (A + 1) * c), (A + 1) - (A - 1) * c - sq]
    return biquad(x, np.array(b) / a[0], np.array(a) / a[0])


def low_shelf(x, fc, gain_db, q=0.707):
    A = 10 ** (gain_db / 40.0)
    w0 = TWO_PI * fc / SR
    al = np.sin(w0) / (2 * q)
    c = np.cos(w0)
    sq = 2 * np.sqrt(A) * al
    b = [A * ((A + 1) - (A - 1) * c + sq), 2 * A * ((A - 1) - (A + 1) * c), A * ((A + 1) - (A - 1) * c - sq)]
    a = [(A + 1) + (A - 1) * c + sq, -2 * ((A - 1) + (A + 1) * c), (A + 1) + (A - 1) * c - sq]
    return biquad(x, np.array(b) / a[0], np.array(a) / a[0])


def resonator(x, fc, q):
    """Narrow band-pass (constant 0 dB peak) for ringing noise."""
    w0 = TWO_PI * fc / SR
    al = np.sin(w0) / (2 * q)
    b = np.array([al, 0, -al])
    a = np.array([1 + al, -2 * np.cos(w0), 1 - al])
    return biquad(x, b / a[0], a / a[0])


def circ(fn, x):
    """Apply a filtering function circularly so a loop stays seamless."""
    n = len(x)
    y = fn(np.concatenate([x, x, x], axis=0))
    return y[n:2 * n]


# ---------------------------------------------------------------- envelopes / fades
def fade(x, fin=0.005, fout=0.005):
    x = np.array(x, dtype=float, copy=True)
    a, b = n_of(fin), n_of(fout)
    if a > 0:
        a = min(a, len(x))
        w = np.linspace(0, 1, a, endpoint=False)
        x[:a] *= (w if x.ndim == 1 else w[:, None])
    if b > 0:
        b = min(b, len(x))
        w = np.linspace(1, 0, b)
        x[-b:] *= (w if x.ndim == 1 else w[:, None])
    return x


def adsr_like(n, attack, t60):
    e = decay_env(n, t60)
    a = max(1, n_of(attack))
    e[:a] *= np.linspace(0, 1, a) ** 1.5 if a < n else 1
    return e


def place(buf, x, t, gain=1.0):
    """Add mono x into mono buf at time t (seconds), truncating."""
    s = n_of(t)
    if s >= len(buf) or s < 0:
        return buf
    e = min(len(buf), s + len(x))
    buf[s:e] += gain * x[:e - s]
    return buf


def pan_gains(p):
    ang = (p + 1.0) * np.pi / 4.0
    return np.cos(ang), np.sin(ang)


# ---------------------------------------------------------------- reverb
def _comb(x, d, g, damp):
    """Feedback comb with one-pole damping in the loop, processed block-wise (block = delay length)."""
    n = len(x)
    y = np.zeros(n)
    fprev = np.zeros(d)
    zi = np.zeros(1)
    bb, aa = [1 - damp], [1, -damp]
    for s in range(0, n, d):
        e = min(n, s + d)
        yk = x[s:e] + g * fprev[:e - s]
        y[s:e] = yk
        f, zi = signal.lfilter(bb, aa, yk, zi=zi)
        fprev[:e - s] = f
    return y


def _allpass(x, d, g):
    a = np.zeros(d + 1)
    a[0] = 1.0
    a[d] = -g
    b = np.zeros(d + 1)
    b[0] = -g
    b[d] = 1.0
    return signal.lfilter(b, a, x)


_COMBS_L = np.array([29.7, 37.1, 41.1, 43.7, 50.3, 53.9]) * 1e-3
_COMBS_R = np.array([30.9, 36.3, 42.3, 45.1, 51.7, 55.3]) * 1e-3


def reverb(x, rt60=1.8, size=1.0, damp=0.35, predelay=0.012, stereo=None, lowcut=120.0):
    """Schroeder reverb (6 damped combs + 2 allpasses per channel). Wet only.

    x mono -> returns stereo (n,2) if stereo else mono. Output has the same length as x."""
    x = np.asarray(x, dtype=float)
    if x.ndim == 2:
        x = x.mean(axis=1)
    if stereo is None:
        stereo = True
    pd = n_of(predelay)
    xin = np.concatenate([np.zeros(pd), x])[:len(x)]
    outs = []
    for delays in ([_COMBS_L, _COMBS_R] if stereo else [_COMBS_L]):
        acc = np.zeros(len(x))
        for dl in delays:
            d = max(2, int(dl * size * SR))
            g = 10 ** (-3.0 * (d / SR) / rt60)
            acc += _comb(xin, d, g, damp)
        acc /= len(delays) ** 0.5
        acc = _allpass(acc, int(0.0051 * SR), 0.7)
        acc = _allpass(acc, int(0.0017 * SR), 0.7)
        acc = hp(acc, lowcut, 1)
        outs.append(acc)
    return np.stack(outs, axis=1) if stereo else outs[0]


# ---------------------------------------------------------------- dynamics / mastering
def soft_clip(x, drive=1.0):
    return np.tanh(x * drive) / np.tanh(drive)


def _limiter_gain(mono, ceiling, la, release):
    from scipy.ndimage import minimum_filter1d
    need = np.minimum(1.0, ceiling / np.maximum(mono, 1e-9))
    g = minimum_filter1d(need, size=2 * la)           # dip before the peak (look-ahead)
    k = np.exp(-1.0 / (release * SR))
    sm = signal.lfilter([1 - k], [1, -k], g, zi=[k * g[0]])[0]   # fast-release smoothing, starts at unity-ish
    return np.minimum(np.minimum(sm, g), need)


def limiter(x, ceiling=0.89, lookahead=0.004, release=0.08, circular=False):
    """Look-ahead peak limiter (gain smoothing, never clips). circular=True keeps loop seams exact."""
    x = np.asarray(x, dtype=float)
    mono = np.abs(x).max(axis=1) if x.ndim == 2 else np.abs(x)
    la = max(1, n_of(lookahead))
    if circular:
        n = len(mono)
        g = _limiter_gain(np.concatenate([mono, mono, mono]), ceiling, la, release)[n:2 * n]
    else:
        g = _limiter_gain(mono, ceiling, la, release)
    return x * (g[:, None] if x.ndim == 2 else g)


def remove_dc(x):
    return x - np.mean(x, axis=0)


def peak_norm(x, peak_db=-3.0):
    p = np.max(np.abs(x))
    return x * (db(peak_db) / max(p, 1e-9))


def k_weight(x):
    G = 3.999843853973347
    Q = 0.7071752369554196
    fc = 1681.9744509555319
    K = np.tan(np.pi * fc / SR)
    Vh = 10 ** (G / 20)
    Vb = Vh ** 0.4996667741545416
    a0 = 1 + K / Q + K * K
    b = [(Vh + Vb * K / Q + K * K) / a0, 2 * (K * K - Vh) / a0, (Vh - Vb * K / Q + K * K) / a0]
    a = [1, 2 * (K * K - 1) / a0, (1 - K / Q + K * K) / a0]
    y = signal.lfilter(b, a, x, axis=0)
    Q = 0.5003270373238773
    fc = 38.13547087602444
    K = np.tan(np.pi * fc / SR)
    a0 = 1 + K / Q + K * K
    a = [1, 2 * (K * K - 1) / a0, (1 - K / Q + K * K) / a0]
    return signal.lfilter([1, -2, 1], a, y, axis=0)


def lufs(x):
    """Approximate integrated loudness (BS.1770 K-weighting, gated)."""
    x = np.asarray(x, dtype=float)
    if x.ndim == 1:
        x = x[:, None]
    y = k_weight(x)
    blk = int(0.4 * SR)
    hop = int(0.1 * SR)
    if len(y) < blk:
        ms = np.sum(np.mean(y ** 2, axis=0))
        return -0.691 + 10 * np.log10(ms + 1e-12)
    zs = []
    for s in range(0, len(y) - blk + 1, hop):
        zs.append(np.sum(np.mean(y[s:s + blk] ** 2, axis=0)))
    zs = np.array(zs)
    l = -0.691 + 10 * np.log10(zs + 1e-12)
    keep = zs[l > -70]
    if len(keep) == 0:
        return -70.0
    rel = -0.691 + 10 * np.log10(keep.mean()) - 10
    keep = zs[l > rel]
    return -0.691 + 10 * np.log10(keep.mean() + 1e-12)


def master_sfx(x, peak_db=-3.0, fin=0.005, fout=0.012, drive=1.0):
    x = remove_dc(np.asarray(x, dtype=float))
    x = hp(x, 25, 1)
    x = peak_norm(x, -1.0)
    if drive != 1.0:
        x = soft_clip(x, drive)
    x = fade(x, fin, fout)
    x = remove_dc(x)
    return peak_norm(x, peak_db)


def master_loop(x, peak_db=-3.0, rms_db=-19.0, drive=1.0):
    """Mono seamless loop: circular DC removal, no fades. Level set by RMS (loops sit
    under one-shots) but never above peak_db."""
    x = remove_dc(np.asarray(x, dtype=float))
    x = circ(lambda y: hp(y, 30, 1), x)
    if drive != 1.0:
        x = soft_clip(x, drive)
    x = remove_dc(x)
    r = np.sqrt(np.mean(x ** 2))
    x = x * db(rms_db) / max(r, 1e-9)
    p = np.max(np.abs(x))
    if p > db(peak_db):
        x = x * db(peak_db) / p
    return x


def crossfade_loop(x, xf):
    """Make any buffer loop by crossfading its tail into its head (len shrinks by xf samples)."""
    n = len(x) - xf
    w = np.linspace(0, 1, xf)
    out = x[:n].copy()
    w = w if x.ndim == 1 else w[:, None]
    out[:xf] = x[:xf] * w + x[n:n + xf] * (1 - w)
    return out
