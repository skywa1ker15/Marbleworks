#!/usr/bin/env python3
"""Regenerate every audio asset deterministically into assets/audio/.

    python3 tools/audiogen/build_all.py [--only sfx|music|name,...] [--jobs N]
"""
import os
import sys
import zlib
import argparse
import numpy as np
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import dsp  # noqa: E402
import sfx  # noqa: E402

OUT = os.path.normpath(os.path.join(HERE, "..", "..", "assets", "audio"))
OGG_THRESHOLD_SEC = 2.0   # one-shots longer than this are stored as OGG
BASE_SEED = 20240611


def seed_for(name):
    return (zlib.crc32(name.encode()) ^ BASE_SEED) & 0x7FFFFFFF


def write(name, x, ogg=False, quality=0.45):
    os.makedirs(OUT, exist_ok=True)
    x = np.asarray(x, dtype=np.float64)
    if ogg:
        path = os.path.join(OUT, name + ".ogg")
        x = np.ascontiguousarray(x, dtype=np.float32)
        ch = 1 if x.ndim == 1 else x.shape[1]
        # NB: one-shot sf.write() of a long OGG segfaults in some libsndfile wheels; write in 1 s chunks.
        with sf.SoundFile(path, "w", dsp.SR, ch, format="OGG", subtype="VORBIS") as f:
            try:
                f.compression_level = quality   # newer soundfile only; default ~q4 otherwise
            except AttributeError:
                pass
            for i in range(0, len(x), dsp.SR):
                f.write(x[i:i + dsp.SR])
    else:
        path = os.path.join(OUT, name + ".wav")
        sf.write(path, np.clip(x, -1, 1), dsp.SR, subtype="PCM_16")
    return path


def add_smpl_loop(path, n_frames):
    """Append a RIFF 'smpl' chunk (one forward loop over the whole file) so Godot's WAV importer
    ('Detect From WAV') flags the stream as looping. AudioMgr also forces the loop flags at runtime."""
    import struct
    with open(path, "rb") as f:
        data = bytearray(f.read())
    smpl = struct.pack("<9I", 0, 0, int(1e9 / dsp.SR), 60, 0, 0, 0, 1, 0)
    smpl += struct.pack("<6I", 0, 0, 0, n_frames - 1, 0, 0)
    chunk = b"smpl" + struct.pack("<I", len(smpl)) + smpl
    data += chunk
    data[4:8] = struct.pack("<I", len(data) - 8)
    with open(path, "wb") as f:
        f.write(data)


def build_sfx(only=None):
    reg = sfx.registry()
    names = []
    for name, (fn, kind) in reg.items():
        if only and name not in only:
            continue
        rg = dsp.rng(seed_for(name))
        x = fn(rg)
        if kind == "loop":
            x = dsp.master_loop(x, -3.0)
            add_smpl_loop(write(name, x, False), len(x))
        else:
            x = dsp.master_sfx(x, -3.0)
            write(name, x, len(x) / dsp.SR > OGG_THRESHOLD_SEC)
        names.append(name)
    return names


def build_music(only=None):
    import music
    names = []
    for name in music.TRACKS:
        if only and name not in only:
            continue
        x = music.render(name)
        write("music_" + name, x, True)
        names.append("music_" + name)
    return names


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="")
    a = ap.parse_args()
    only = set(filter(None, a.only.split(",")))
    do_sfx = (not only) or ("sfx" in only) or bool(only - {"music", "sfx"} - {"menu", "world1", "world2", "world3"})
    do_music = (not only) or ("music" in only) or bool(only & {"menu", "world1", "world2", "world3"})
    only2 = only - {"sfx", "music"}
    if do_sfx:
        print("sfx:", len(build_sfx(only2 if only2 and not (only2 <= {"menu", "world1", "world2", "world3"}) else None)))
    if do_music:
        print("music:", build_music(only2 & {"menu", "world1", "world2", "world3"} or None))


if __name__ == "__main__":
    main()
