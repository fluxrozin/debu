#!/usr/bin/env python3
"""Draws the app icon. Needs only Python: scripts/icon.py <AppIcon.appiconset>"""
import json
import math
import struct
import sys
import zlib
from pathlib import Path

SIZE = 1024
SAMPLES = 4
CENTER = (512, 668)
OUTER, INNER = 400, 236
NEEDLE_DEGREES, NEEDLE_LENGTH, HUB = 62, 345, 62
GAP = 7  # Half the gap between bands, in pixels.
# Upper end in degrees from the left, then color. Based on the JASSO gauge, simplified.
BANDS = [(42, "19A7F2"), (84, "22C77A"), (112, "FFD02E"), (138, "FF9A2E"), (160, "FF6B5E"), (180, "F0478F")]


def rgb(value):
    return tuple(int(value[i : i + 2], 16) for i in (0, 2, 4))


def gray(color):
    level = round(0.2126 * color[0] + 0.7152 * color[1] + 0.0722 * color[2])
    return (level,) * 3


def needle_distance(x, y):
    """Distance to a cone running from the hub circle to a small tip. Negative inside."""
    angle = math.radians(NEEDLE_DEGREES + 180)
    dx, dy = x - CENTER[0], y - CENTER[1]
    along = dx * math.cos(angle) + dy * math.sin(angle)
    across = abs(dy * math.cos(angle) - dx * math.sin(angle))
    tip = 9
    slope = (HUB - tip) / NEEDLE_LENGTH
    scale = math.sqrt(1 - slope * slope)
    position = along - across * slope / scale
    t = min(1, max(0, position / NEEDLE_LENGTH))
    return math.hypot(along - t * NEEDLE_LENGTH, across) - (HUB + (tip - HUB) * t)


def color_at(x, y, background, needle, bands):
    distance = needle_distance(x, y)
    if distance <= 0:
        return needle
    if distance <= 16:
        return background
    dx, dy = x - CENTER[0], y - CENTER[1]
    radius = math.hypot(dx, dy)
    if dy <= 0 and INNER <= radius <= OUTER:
        degrees = math.degrees(math.atan2(-dy, -dx))
        for upper, color in bands:
            if upper < 180 and abs(math.radians(degrees - upper)) * radius < GAP:
                return background
            if degrees < upper or upper == 180:
                return color
    return background


def png(background, needle, bands):
    offsets = [(i + 0.5) / SAMPLES for i in range(SAMPLES)]
    rows = bytearray()
    for y in range(SIZE):
        rows.append(0)
        for x in range(SIZE):
            # Only pixels whose corners differ need supersampling.
            corners = {color_at(x + i, y + j, background, needle, bands) for i in (0, 1) for j in (0, 1)}
            if len(corners) == 1:
                rows += bytes(corners.pop())
                continue
            samples = [color_at(x + i, y + j, background, needle, bands) for i in offsets for j in offsets]
            rows += bytes(round(sum(s[c] for s in samples) / len(samples)) for c in range(3))

    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))

    header = struct.pack(">IIBBBBB", SIZE, SIZE, 8, 2, 0, 0, 0)
    return (
        b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"sRGB", b"\0")
        + chunk(b"IDAT", zlib.compress(bytes(rows), 9)) + chunk(b"IEND", b"")
    )


out = Path(sys.argv[1])
bands = [(upper, rgb(color)) for upper, color in BANDS]
variants = {
    "light": (rgb("FFFFFF"), rgb("0B1533"), bands),
    "dark": (rgb("0A1128"), rgb("F5F7FF"), bands),
    "tinted": (rgb("000000"), rgb("FFFFFF"), [(upper, gray(color)) for upper, color in bands]),
}
images = []
for name, variant in variants.items():
    (out / f"{name}.png").write_bytes(png(*variant))
    image = {"filename": f"{name}.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"}
    if name != "light":
        image["appearances"] = [{"appearance": "luminosity", "value": name}]
    images.append(image)
contents = {"images": images, "info": {"author": "xcode", "version": 1}}
(out / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")
