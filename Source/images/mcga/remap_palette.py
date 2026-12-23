#!/usr/bin/env python3
"""Rewrite PNGs in place as indexed images with one fixed, ordered palette.

Usage: remap_palette.py [--dry-run] FOLDER_OR_PNG...
The last palette color (#343434) is the transparent one: transparent pixels
and opaque #343434 pixels both become entry 4, which is fully transparent.
Files with a color outside the palette, or partial transparency, are
reported and left untouched.
"""
import sys
from pathlib import Path
from PIL import Image
from PIL.ExifTags import Base

PALETTE = ["000000", "005500", "00aa00", "00ff00", "343434"]
RGB = [tuple(bytes.fromhex(c)) for c in PALETTE]
INDEX = {c: i for i, c in enumerate(RGB)}
CLEAR = 4  # palette entry that is transparent


def convert(path, dry_run):
    with Image.open(path) as im:
        rgba = im.convert("RGBA")
    raw = rgba.tobytes()
    out, bad, made_clear = bytearray(), set(), 0
    for r, g, b, a in zip(raw[0::4], raw[1::4], raw[2::4], raw[3::4]):
        if a == 0:
            out.append(CLEAR)
        elif a == 255 and (r, g, b) in INDEX:
            i = INDEX[r, g, b]
            out.append(i)
            made_clear += i == CLEAR
        else:
            out.append(0)
            bad.add("#%02x%02x%02x" % (r, g, b) + ("" if a == 255 else " alpha %d" % a))
    if bad:
        print(f"SKIPPED {path}: {', '.join(sorted(bad)[:8])}")
        return False
    if not dry_run:
        new = Image.frombytes("P", rgba.size, bytes(out))
        new.putpalette([v for c in RGB for v in c])
        new.getexif()[Base.UserComment] = 'VideoMode: MCGA'
        new.save(path, bits=3, transparency=CLEAR)
    print(f"{'would convert' if dry_run else 'converted'} {path}"
          + (f" ({made_clear} opaque #343434 pixels become transparent)" if made_clear else ""))
    return True


args = sys.argv[1:]
dry = "--dry-run" in args
targets = [Path(a) for a in args if a != "--dry-run"]
if not targets:
    sys.exit(__doc__)
files = [f for t in targets for f in (sorted(t.rglob("*.png")) if t.is_dir() else [t])]
results = [convert(f, dry) for f in files]
print(f"{sum(results)} ok, {len(results) - sum(results)} skipped")
sys.exit(0 if all(results) else 1)
