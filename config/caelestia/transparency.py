#!/usr/bin/env python3
"""Caelestia postHook: make app backgrounds 60% opaque while text stays solid.

Caelestia regenerates these theme files on every wallpaper/scheme change,
so this re-applies the transparency each time (see cli.json -> theme.postHook).
"""
import json
import os
import re
from pathlib import Path

OPACITY = 0.60
A_HEX = f"{round(OPACITY * 255):02x}"  # 0.60 -> "99"
CFG = Path.home() / ".config"

colours = json.loads(os.environ.get("SCHEME_COLOURS", "{}"))
if not colours:
    colours = json.loads((Path.home() / ".local/state/caelestia/scheme.json").read_text())["colours"]

BG_KEYS = ["background", "surface", "surfaceDim", "surfaceContainerLowest",
           "surfaceContainerLow", "surfaceContainer", "surfaceContainerHigh",
           "surfaceContainerHighest", "surfaceBright"]
bg_hexes = {colours[k].lower() for k in BG_KEYS if k in colours}


def patch(path: Path, fn) -> None:
    if path.is_file():
        old = path.read_text()
        new = fn(old)
        if new != old:
            path.write_text(new)


# GTK 3/4 (Thunar, pavucontrol, etc.)
GTK_MARK = "/* caelestia-transparency */"


def gtk(css: str) -> str:
    if GTK_MARK in css:
        return css
    bg, surf, dim = colours["background"], colours["surface"], colours["surfaceDim"]
    return css + f"""
{GTK_MARK}
@define-color window_bg_color alpha(#{bg}, {OPACITY});
@define-color view_bg_color alpha(#{surf}, {OPACITY});
@define-color headerbar_bg_color alpha(#{dim}, {OPACITY});
@define-color sidebar_bg_color alpha(#{bg}, {OPACITY});
@define-color card_bg_color alpha(#{surf}, {OPACITY});
@define-color theme_bg_color alpha(#{bg}, {OPACITY});
@define-color theme_base_color alpha(#{surf}, {OPACITY});
"""


def thunar(css: str) -> str:
    # Turn solid scheme backgrounds into translucent ones
    def repl(m: re.Match) -> str:
        prop, hexc = m.group(1), m.group(2)
        if hexc.lower() in bg_hexes:
            return f"{prop}: alpha(#{hexc}, {OPACITY});"
        return m.group(0)
    return re.sub(r"(background(?:-color)?):\s*#([0-9a-fA-F]{6});", repl, css)


for v in ("gtk-3.0", "gtk-4.0"):
    patch(CFG / v / "gtk.css", gtk)
    patch(CFG / v / "thunar.css", thunar)

# fuzzel launcher
patch(CFG / "fuzzel/fuzzel.ini",
      lambda s: re.sub(r"^(background=[0-9a-fA-F]{6})[0-9a-fA-F]{2}$", rf"\g<1>{A_HEX}", s, flags=re.M))


# Zed editor
def zed(s: str) -> str:
    data = json.loads(s)
    for theme in data.get("themes", []):
        st = theme.get("style", {})
        st["background.appearance"] = "blurred"
        for k, val in list(st.items()):
            if (k == "background" or k.endswith(".background")) and isinstance(val, str) \
                    and re.fullmatch(r"#[0-9a-fA-F]{6}", val) and val[1:].lower() in bg_hexes:
                st[k] = val + A_HEX
    return json.dumps(data, indent=2)


patch(CFG / "zed/themes/caelestia.json", zed)
