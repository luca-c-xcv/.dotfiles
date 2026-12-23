#!/usr/bin/env python3
"""Regenerate the qt6ct "halcyon" color scheme from the accent chosen in Halcyon's settings.

Surfaces use the same recipe as ~/.config/quickshell/Theme.qml: a neutral gray with a 6% tint of
the accent.
"""
import json
import os
import re
import sys

HOME = os.path.expanduser("~")
SETTINGS = os.path.join(HOME, ".config/hypr/qs-settings.json")
SCHEME = os.path.join(HOME, ".config/qt6ct/colors/halcyon.conf")
QT6CT_CONF = os.path.join(HOME, ".config/qt6ct/qt6ct.conf")
DEFAULT_ACCENT = "#8ab4f8"
TINT = 0.06


def read_accent():
    try:
        with open(SETTINGS, encoding="utf-8") as f:
            accent = str(json.load(f).get("accent", ""))
    except (OSError, ValueError):
        return DEFAULT_ACCENT
    return accent if re.fullmatch(r"#[0-9a-fA-F]{6}", accent) else DEFAULT_ACCENT


def rgb(color):
    return tuple(int(color[i:i + 2], 16) for i in (1, 3, 5))


def hex_color(r, g, b):
    return "#ff{:02x}{:02x}{:02x}".format(round(r), round(g), round(b))


def tinted(base, accent):
    return hex_color(*(base * (1 - TINT) + c * TINT for c in accent))


def gray(value):
    return hex_color(value, value, value)


def lighter(accent, amount):
    return hex_color(*(c + (255 - c) * amount for c in accent))


def palette(accent_hex, disabled=False):
    accent = rgb(accent_hex)
    text = gray(0x70) if disabled else gray(0xe0)
    highlight = tinted(53, accent) if disabled else "#ff" + accent_hex[1:]
    highlighted_text = gray(0x9e) if disabled else gray(0x10)
    link = gray(0x70) if disabled else "#ff" + accent_hex[1:]
    visited = gray(0x70) if disabled else lighter(accent, 0.3)
    roles = [
        text,                  # WindowText
        tinted(26, accent),    # Button
        tinted(53, accent),    # Light
        tinted(36, accent),    # Midlight
        tinted(4, accent),     # Dark
        tinted(30, accent),    # Mid
        text,                  # Text
        gray(0xff),            # BrightText
        text,                  # ButtonText
        tinted(8, accent),     # Base
        tinted(12, accent),    # Window
        gray(0),               # Shadow
        highlight,             # Highlight
        highlighted_text,      # HighlightedText
        link,                  # Link
        visited,               # LinkVisited
        tinted(17, accent),    # AlternateBase
        tinted(26, accent),    # ToolTipBase
        gray(0x9e) if disabled else gray(0xe0),  # ToolTipText
        gray(0x70) if disabled else gray(0x9e),  # PlaceholderText
        highlight,             # Accent
    ]
    return ", ".join(roles)


def main():
    accent = read_accent()
    content = "[ColorScheme]\n"
    content += "active_colors={}\n".format(palette(accent))
    content += "disabled_colors={}\n".format(palette(accent, disabled=True))
    content += "inactive_colors={}\n".format(palette(accent))

    try:
        with open(SCHEME, encoding="utf-8") as f:
            if f.read() == content:
                return 0
    except OSError:
        pass

    tmp = SCHEME + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        f.write(content)
    os.replace(tmp, SCHEME)
    # qt6ct reloads running apps when its main config changes
    os.utime(QT6CT_CONF, None)
    print("qt6ct halcyon scheme updated, accent " + accent)
    return 0


if __name__ == "__main__":
    sys.exit(main())
