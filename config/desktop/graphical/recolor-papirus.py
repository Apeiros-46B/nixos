# vibe coded
import colorsys
import functools
import json
import os
import re
import sys
from pathlib import Path

source, target = map(Path, sys.argv[1:])
palette = json.loads(os.environ["palette"])
hues = [(0, "red"), (30, "orange"), (60, "yellow"), (120, "green"),
        (180, "aqua"), (220, "blue"), (280, "purple"), (325, "red")]
paint = re.compile(
    r"""((?:\b(?:fill|stroke|color|stop-color|flood-color|lighting-color)\s*[:=])\s*["']?\s*)"""
    r"#([0-9a-f]{6}|[0-9a-f]{3})(?![\w-])", re.IGNORECASE
)
accents = {
    "5294e2": "blue",  # Default Papirus folder fill.
    "4285f4": "blue", "ff9800": "orange",  # Papirus color scheme roles.
    "4caf50": "green", "f44336": "red",
}
icon_text = re.compile(r"(\.ColorScheme-Text\s*\{\s*color:\s*)#[\da-fA-F]{6}")

def rgb(value):
    return tuple(int(value[i:i + 2], 16) / 255 for i in (0, 2, 4))

@functools.cache
def recolor(value):
    value = value.lower()
    if len(value) == 3:
        value = "".join(digit * 2 for digit in value)
    if value in accents:
        return palette[accents[value]]

    hue, light, saturation = colorsys.rgb_to_hls(*rgb(value))
    if saturation < 0.08:
        # Blend along the theme's neutral ramp.
        low, high = sorted(("fg2", "bg0"), key=lambda key: sum(rgb(palette[key])))
        channels = [a + (b - a) * light for a, b in zip(rgb(palette[low]), rgb(palette[high]))]
    else:
        angle = hue * 360
        _, accent = min(hues, key=lambda pair: abs((angle - pair[0] + 180) % 360 - 180))
        base = rgb(palette[accent])
        # Preserve lighter and darker details around the palette color.
        if light < 0.5:
            channels = [channel * (2 * light) for channel in base]
        else:
            channels = [channel + (1 - channel) * (2 * light - 1) for channel in base]
    return "".join(f"{round(channel * 255):02x}" for channel in channels)

target.mkdir()
index = (source / "index.theme").read_text()
index = re.sub(r"^Name=.*", f"Name={target.name}", index, flags=re.MULTILINE)
index = re.sub(r"^Inherits=.*", f"Inherits={source.name}", index, flags=re.MULTILINE)
(target / "index.theme").write_text(index)

# Keep the HiDPI aliases and the existing directory metadata.
for alias in source.glob("*@*"):
    if alias.is_symlink():
        (target / alias.name).symlink_to(alias.readlink())

# Resolve aliases once and reuse the generated SVG at every lookup path.
generated = {}
for directory, subdirs, files in os.walk(source, followlinks=True):
    subdirs[:] = sorted(name for name in subdirs if name != "apps" and "@" not in name)
    for name in sorted(files):
        if not name.endswith(".svg"):
            continue
        original = Path(directory) / name
        if not original.is_file():
            continue
        asset = original.resolve()
        output = target / original.relative_to(source)
        if asset in generated:
            alias = generated[asset]
            if alias is not None:
                output.parent.mkdir(parents=True, exist_ok=True)
                output.symlink_to(os.path.relpath(alias, output.parent))
            continue
        svg = asset.read_text(encoding="utf-8")
        colored = paint.sub(lambda match: match[1] + "#" + recolor(match[2]), svg)
        colored = icon_text.sub(lambda match: match[1] + "#" + palette["blue"], colored)
        generated[asset] = None
        if colored != svg:
            output.parent.mkdir(parents=True, exist_ok=True)
            output.write_text(colored, encoding="utf-8")
            generated[asset] = output
