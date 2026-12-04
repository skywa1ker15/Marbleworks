#!/usr/bin/env python3
"""Extract a Godot 4.x .pck into a directory tree (res:// paths -> relative paths), verifying MD5s.
usage: extract_pck.py <in.pck> <out_dir> [--expect-major 4 --expect-minor 4]
Supports PCK format 2 (Godot 4.0-4.4) and 3 (4.5+). Unencrypted packs only."""
import hashlib, os, struct, sys

def main():
    a = sys.argv[1:]
    src, out = a[0], a[1]
    exp = {}
    for i, v in enumerate(a):
        if v == "--expect-major": exp["major"] = int(a[i + 1])
        if v == "--expect-minor": exp["minor"] = int(a[i + 1])
    f = open(src, "rb")
    u32 = lambda: struct.unpack("<I", f.read(4))[0]
    u64 = lambda: struct.unpack("<Q", f.read(8))[0]
    if f.read(4) != b"GDPC":
        sys.exit("not a Godot PCK (bad magic)")
    fmt, maj, mnr, rev = u32(), u32(), u32(), u32()
    if fmt not in (2, 3):
        sys.exit(f"unsupported PCK format version {fmt}")
    flags = u32(); file_base = u64(); dir_off = u64() if fmt >= 3 else None
    if flags & 1:
        sys.exit("encrypted PCK directory not supported")
    if flags & 2:   # PACK_REL_FILEBASE: offsets relative to pck start (== 0 here)
        pass
    for _ in range(16): u32()
    if dir_off is not None: f.seek(dir_off)
    n = u32()
    print(f"[pck] format {fmt}, engine {maj}.{mnr}.{rev}, {n} files")
    if exp.get("major", maj) != maj or exp.get("minor", mnr) != mnr:
        sys.exit(f"PCK was written by Godot {maj}.{mnr}, expected {exp}")
    ents = []
    for _ in range(n):
        ln = u32(); path = f.read(ln).rstrip(b"\0").decode("utf-8")
        ofs, size = u64(), u64(); md5 = f.read(16); fl = u32()
        if fl & 1: sys.exit(f"encrypted file {path}")
        ents.append((path, ofs + file_base, size, md5, fl))
    total = 0
    for path, ofs, size, md5, fl in ents:
        if fl & 2:  # removal marker (patch packs)
            continue
        rel = path[6:] if path.startswith("res://") else path   # Godot stores them with or without the res:// prefix
        rel = rel.lstrip("/")
        if rel.startswith("/") or ".." in rel.split("/"):
            sys.exit(f"unsafe path {path}")
        f.seek(ofs); data = f.read(size)
        if len(data) != size or hashlib.md5(data).digest() != md5:
            sys.exit(f"MD5/size mismatch for {path}")
        dst = os.path.join(out, rel)
        os.makedirs(os.path.dirname(dst) or out, exist_ok=True)
        with open(dst, "wb") as o: o.write(data)
        total += size
    print(f"[pck] extracted {len(ents)} files, {total} bytes -> {out}")

main()
