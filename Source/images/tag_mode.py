#!/usr/bin/env python3
"""Add a "VideoMode: XXXX" comment to PNGs whose colors match a video mode.

Usage: tag_mode.py [--dry-run] MODE FOLDER_OR_PNG...     (MODE: CGA or MCGA)

Only the comment is written: pixels, palette and all other data are kept
byte for byte. Files already tagged for ANY mode, or containing a color
outside the mode's palette, are listed and left alone. To re-tag a redrawn
placeholder that still says "VideoMode: EGA", add --retag.
"""
import sys, zlib
from pathlib import Path
from PIL import Image

COLORS = {
    "CGA": {"000000", "00ffff", "ff00ff", "ffffff", "343434"},
    "MCGA": {"000000", "005500", "00aa00", "00ff00", "343434"},
}
SIG = b"\x89PNG\r\n\x1a\n"


def chunks(data):
    if data[:8] != SIG:
        raise ValueError("not a PNG file")
    pos = 8
    while pos < len(data):
        n = int.from_bytes(data[pos:pos + 4], "big")
        yield data[pos + 4:pos + 8], data[pos + 8:pos + 8 + n], data[pos:pos + 12 + n]
        pos += 12 + n


def is_tag(kind, body):
    return kind == b"tEXt" and body.lower().startswith(b"comment\0videomode:")


def bad_colors(path, mode):
    with Image.open(path) as im:
        used = set(im.convert("RGBA").getdata())
    return sorted({"%02x%02x%02x" % c[:3] for c in used if c[3]} - COLORS[mode])


def tag(data, mode):
    body = b"comment\0VideoMode: " + mode.encode()
    new = len(body).to_bytes(4, "big") + b"tEXt" + body
    new += zlib.crc32(b"tEXt" + body).to_bytes(4, "big")
    out, done = SIG, False
    for kind, b, raw in chunks(data):
        if is_tag(kind, b):
            continue
        if kind == b"IDAT" and not done:
            out, done = out + new, True
        out += raw
    return out


def main(argv):
    flags = {a for a in argv if a.startswith("--")}
    args = [a for a in argv if not a.startswith("--")]
    if len(args) < 2 or args[0] not in COLORS or flags - {"--dry-run", "--retag"}:
        sys.exit(__doc__)
    mode, count = args[0], {"tagged": 0, "already": 0, "skipped": 0}
    for t in map(Path, args[1:]):
        for f in sorted(t.rglob("*.png")) if t.is_dir() else [t]:
            data = f.read_bytes()
            old = [b.split(b"\0", 1)[1].decode("latin-1") for k, b, _ in chunks(data) if is_tag(k, b)]
            if old == ["VideoMode: " + mode]:
                count["already"] += 1
                continue
            if old and "--retag" not in flags:
                print(f"SKIPPED {f}: says {old[0]}")
                count["skipped"] += 1
                continue
            bad = bad_colors(f, mode)
            if bad:
                print(f"SKIPPED {f}: other colors {', '.join(bad[:6])}")
                count["skipped"] += 1
                continue
            if "--dry-run" not in flags:
                f.write_bytes(tag(data, mode))
            count["tagged"] += 1
    print(", ".join(f"{v} {k}" for k, v in count.items()))


main(sys.argv[1:])
