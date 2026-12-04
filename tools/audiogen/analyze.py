#!/usr/bin/env python3
"""Objective checks for every generated audio file + spectrogram PNGs.

    python3 tools/audiogen/analyze.py [--png] [--png-dir DIR] [--csv FILE]
Exit code 1 if any hard check fails (clipping, DC, silence, loop seam, missing files)."""
import os
import sys
import glob
import argparse
import numpy as np
import soundfile as sf
from scipy import signal

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import dsp  # noqa: E402

AUDIO = os.path.normpath(os.path.join(HERE, "..", "..", "assets", "audio"))
LOOPS = ["lift_motor", "conveyor", "slide_motor", "magnet_hum", "gate_motor"] + [f"roll_{s}" for s in ("wood", "metal", "glass", "rubber", "ceramic")]
MUSIC = ["music_menu", "music_world1", "music_world2", "music_world3"]
MATS = ["wood", "metal", "glass", "rubber", "ceramic"]

REQUIRED_SFX = ("ui_click ui_back ui_toggle ui_open ui_close ui_star ui_unlock ui_error level_start level_complete level_fail hint "
                "switch_flip button_press lever_clunk gate_open gate_close lift_arrive turntable_click clack_wood clack_metal clack_glass "
                "clack_rubber gem_collect goal_reach launcher_charge launcher_fire magnet_on magnet_off marble_drop release_click tick "
                "timed_warning seq_correct seq_wrong camera_reset whoosh").split()


def find(name):
    for ext in (".wav", ".ogg"):
        p = os.path.join(AUDIO, name + ext)
        if os.path.exists(p):
            return p
    return None


def load(name):
    p = find(name)
    x, sr = sf.read(p, always_2d=True)
    return x, sr, p


def centroid(x, sr, thresh_db=-40):
    m = x.mean(axis=1)
    f, t, S = signal.spectrogram(m, sr, nperseg=1024, noverlap=768)
    P = S.sum(axis=0)
    act = P > P.max() * 10 ** (thresh_db / 10)
    if not act.any():
        return 0.0
    Sa = S[:, act]
    w = Sa.sum(axis=1)
    return float((f * w).sum() / w.sum())


def seam(x):
    """Wrap discontinuity |x[0]-x[-1]| relative to the 99.5th percentile sample-to-sample step (<1 = seam is
    indistinguishable from the signal's own fastest movement)."""
    worst = 0
    for c in range(x.shape[1]):
        d = np.abs(np.diff(x[:, c]))
        typ = np.percentile(d, 99.5) + 1e-9
        j = abs(x[0, c] - x[-1, c])
        worst = max(worst, j / typ)
    return worst


def analyze(name):
    x, sr, p = load(name)
    mono = x.mean(axis=1)
    n = len(x)
    pk = np.abs(x).max()
    rms = np.sqrt(np.mean(x ** 2))
    r = dict(name=name, dur=n / sr, sr=sr, ch=x.shape[1], size=os.path.getsize(p),
             peak=dsp.to_db(pk), rms=dsp.to_db(rms), dc=float(np.abs(x.mean(axis=0)).max()),
             clip=int((np.abs(x) >= 0.999).sum()), centroid=centroid(x, sr))
    r["lufs"] = dsp.lufs(x) if (name in MUSIC or name in LOOPS or n / sr > 1.5) else None
    # silence: fraction of 50ms windows below -60 dBFS
    w = int(0.05 * sr)
    if n >= w:
        fr = x[:n // w * w].reshape(-1, w, x.shape[1])
        e = 10 * np.log10((fr ** 2).mean(axis=(1, 2)) + 1e-12)
        r["silent_frac"] = float((e < -60).mean())
        r["lead_silence"] = int(np.argmax(np.abs(mono) > 0.002)) / sr
    else:
        r["silent_frac"] = 0.0
        r["lead_silence"] = 0.0
    r["seam"] = seam(x) if (name in LOOPS or name in MUSIC) else None
    r["start"] = float(abs(x[0]).max())
    return r


def spectrogram_png(names, path, title):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    k = len(names)
    cols = min(k, 3)
    rows = (k + cols - 1) // cols
    fig, axs = plt.subplots(rows, cols, figsize=(5.2 * cols, 3.0 * rows), squeeze=False)
    for ax in axs.ravel():
        ax.axis("off")
    for ax, nm in zip(axs.ravel(), names):
        x, sr, _ = load(nm)
        m = x.mean(axis=1)[:int(min(len(x) / sr, 6.0) * sr)]
        ax.axis("on")
        ax.specgram(m, NFFT=1024, Fs=sr, noverlap=896, cmap="magma", vmin=-110, vmax=-20)
        ax.set_ylim(0, 12000)
        ax.set_title(nm, fontsize=9)
    fig.suptitle(title)
    fig.tight_layout()
    fig.savefig(path, dpi=70)
    plt.close(fig)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--png", action="store_true")
    ap.add_argument("--png-dir", default=os.path.join(HERE, "_analysis"))
    a = ap.parse_args()
    files = sorted(glob.glob(os.path.join(AUDIO, "*.wav")) + glob.glob(os.path.join(AUDIO, "*.ogg")))
    names = [os.path.splitext(os.path.basename(f))[0] for f in files]
    fails, warns = [], []
    for need in REQUIRED_SFX + LOOPS + MUSIC + [f"bounce_{m}_{k}" for m in MATS for k in (1, 2, 3)]:
        if need not in names:
            fails.append(f"MISSING {need}")
    res = {}
    print(f"{'name':22s} {'dur':>6s} {'ch':>2s} {'KB':>6s} {'peak':>6s} {'rms':>6s} {'lufs':>6s} {'dc':>7s} {'clip':>4s} {'centr':>6s} {'seam':>5s} {'lead':>5s}")
    total = 0
    for nm in names:
        r = analyze(nm)
        res[nm] = r
        total += r["size"]
        print(f"{nm:22s} {r['dur']:6.2f} {r['ch']:2d} {r['size']/1024:6.0f} {r['peak']:6.1f} {r['rms']:6.1f} "
              f"{(('%.1f' % r['lufs']) if r['lufs'] is not None else '-'):>6s} {r['dc']:7.5f} {r['clip']:4d} {r['centroid']:6.0f} "
              f"{(('%.1f' % r['seam']) if r['seam'] is not None else '-'):>5s} {r['lead_silence']:5.3f}")
        is_music = nm in MUSIC
        if r["clip"]:
            fails.append(f"{nm}: clipping {r['clip']}")
        if r["dc"] > 0.003:
            fails.append(f"{nm}: DC {r['dc']:.4f}")
        if not is_music and nm not in LOOPS and not (-4.5 < r["peak"] < -1.5):
            warns.append(f"{nm}: peak {r['peak']:.1f} not ~-3")
        if r["rms"] < -50:
            fails.append(f"{nm}: near silent")
        if r["seam"] is not None and r["seam"] > 2.0:
            fails.append(f"{nm}: loop seam jump {r['seam']:.1f}x")
        if nm not in LOOPS and not is_music and r["start"] > 0.01:
            warns.append(f"{nm}: starts at {r['start']:.3f} (click risk)")
        if not is_music and r["dur"] > 5:
            warns.append(f"{nm}: long ({r['dur']:.1f}s)")
        if is_music:
            if not (60 <= r["dur"] <= 100):
                fails.append(f"{nm}: duration {r['dur']:.1f}s outside 60-100")
            if not (-23 <= r["lufs"] <= -17):
                warns.append(f"{nm}: LUFS {r['lufs']:.1f}")
    print(f"\nTOTAL {total/1e6:.2f} MB across {len(names)} files")
    print("\nSpectral centroid by material class (Hz):")
    for grp, pat in [("bounce_2", "bounce_{}_2"), ("bounce_3", "bounce_{}_3"), ("clack", "clack_{}"), ("roll", "roll_{}")]:
        vals = {m: res[pat.format(m)]["centroid"] for m in MATS if pat.format(m) in res}
        order = sorted(vals, key=vals.get)
        print(f"  {grp:9s}: " + "  ".join(f"{m}={vals[m]:.0f}" for m in order))
    for grp, pat in [("bounce_2", "bounce_{}_2"), ("roll", "roll_{}")]:
        v = {m: res[pat.format(m)]["centroid"] for m in MATS if pat.format(m) in res}
        if v and not (v["rubber"] < v["wood"] < v["ceramic"] and v["wood"] < v["metal"] and v["wood"] < v["glass"]):
            warns.append(f"{grp}: material brightness ordering unexpected {sorted(v, key=v.get)}")
    if a.png:
        os.makedirs(a.png_dir, exist_ok=True)
        open(os.path.join(a.png_dir, ".gdignore"), "a").close()   # keep Godot from importing the PNGs
        spectrogram_png([f"bounce_{m}_2" for m in MATS], os.path.join(a.png_dir, "bounce.png"), "Impacts (medium)")
        spectrogram_png([f"roll_{m}" for m in MATS], os.path.join(a.png_dir, "roll.png"), "Rolling loops")
        spectrogram_png(["lift_motor", "conveyor", "slide_motor", "magnet_hum", "gate_motor", "level_complete"], os.path.join(a.png_dir, "loops.png"), "Motors + jingle")
        if any(m in names for m in MUSIC):
            spectrogram_png([m for m in MUSIC if m in names], os.path.join(a.png_dir, "music.png"), "Music")
        print("PNGs ->", a.png_dir)
    for w in warns:
        print("WARN", w)
    for f in fails:
        print("FAIL", f)
    print("RESULT:", "FAIL" if fails else "OK")
    sys.exit(1 if fails else 0)


if __name__ == "__main__":
    main()
