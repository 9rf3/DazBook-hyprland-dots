#!/usr/bin/env python3
"""Report Waybar module geometry and the current cursor position.

Waybar does not expose module geometry through its own IPC. GTK does expose it
through the accessibility tree, which is what this helper reads. The cursor is
included so Quickshell can track hover even after a panel steals pointer focus.

Output is one JSON object per line:
    {"barHeight":33,"modules":{...},"cursor":{"x":1634,"y":16}}
"""

import json
import signal
import subprocess
import sys
import time

try:
    import gi

    gi.require_version("Atspi", "2.0")
    from gi.repository import Atspi
except Exception as exc:  # pragma: no cover - depends on the host
    print(
        json.dumps(
            {
                "barHeight": 0,
                "modules": {},
                "error": f"AT-SPI unavailable: {exc}",
            }
        ),
        flush=True,
    )
    while True:
        time.sleep(3600)


BLUETOOTH_GLYPHS = {
    0xF00AF,  # bluetooth
    0xF00B0,  # bluetooth-audio
    0xF00B1,  # bluetooth-connect
    0xF00B2,  # bluetooth-off
    0xF00B3,  # bluetooth-settings
    0xF00B4,  # bluetooth-transfer
    0xF293,   # fa-bluetooth
    0xF294,   # fa-bluetooth-b
}

AUDIO_GLYPHS = {
    0xF057E,  # volume-high
    0xF057F,  # volume-low
    0xF0580,  # volume-medium
    0xF0581,  # volume-off
    0xF075F,  # volume-mute
    0xF02CB,  # headphones
    0xF02CE,  # headset
}

BRIGHTNESS_GLYPHS = {
    0xF00DA,  # brightness-1
    0xF00DB,  # brightness-2
    0xF00DC,  # brightness-3
    0xF00DD,  # brightness-4
    0xF00DE,  # brightness-5
    0xF00DF,  # brightness-6
    0xF00E0,  # brightness-7
    0xF00E1,  # brightness-auto
}

WIFI_GLYPHS = {
    0xF05AA,  # wifi-off
    0xF091F,  # wifi-strength-1
    0xF0920,  # wifi-strength-1-alert
    0xF0921,  # wifi-strength-1-lock
    0xF0922,  # wifi-strength-2
    0xF0923,  # wifi-strength-2-alert
    0xF0924,  # wifi-strength-2-lock
    0xF0925,  # wifi-strength-3
    0xF0926,  # wifi-strength-3-alert
    0xF0927,  # wifi-strength-3-lock
    0xF0928,  # wifi-strength-4
    0xF0929,  # wifi-strength-4-alert
    0xF092A,  # wifi-strength-4-lock
    0xF092D,  # wifi-strength-off
    0xF092E,  # wifi-strength-off-outline
    0xF092F,  # wifi-strength-outline
}

_running = True


def _stop(_signum, _frame):
    global _running
    _running = False


def _extents(node):
    try:
        ext = node.get_extents(Atspi.CoordType.SCREEN)
    except Exception:
        return None
    if ext.width <= 0 or ext.height <= 0:
        return None
    if ext.x < -1000 or ext.y < -1000:
        return None
    return ext


def _rect(ext):
    return {"x": int(ext.x), "y": int(ext.y), "w": int(ext.width), "h": int(ext.height)}


def _module_rect(node):
    try:
        parent = node.get_parent()
        if parent and parent.get_role_name() == "panel":
            ext = _extents(parent)
            if ext:
                return ext
    except Exception:
        pass
    return _extents(node)


def _find_waybar():
    try:
        desktop = Atspi.get_desktop(0)
        for i in range(desktop.get_child_count()):
            app = desktop.get_child_at_index(i)
            if (app.get_name() or "").lower() == "waybar":
                return app
    except Exception:
        pass
    return None


def _walk(node, modules, depth=0):
    if depth > 8 or not _running:
        return

    try:
        role = node.get_role_name()
        text = node.get_name() or ""
    except Exception:
        return

    if role == "label" and text:
        glyphs = {ord(ch) for ch in text if ord(ch) >= 0xE000}
        module = None
        if glyphs & BLUETOOTH_GLYPHS:
            module = "bluetooth"
        elif glyphs & AUDIO_GLYPHS:
            module = "audio"
        elif glyphs & BRIGHTNESS_GLYPHS:
            module = "brightness"
        elif glyphs & WIFI_GLYPHS:
            module = "wifi"

        if module:
            ext = _module_rect(node)
            if ext:
                modules[module] = _rect(ext)

    try:
        for i in range(node.get_child_count()):
            _walk(node.get_child_at_index(i), modules, depth + 1)
    except Exception:
        pass


def _bar_height(app):
    try:
        frame = app.get_child_at_index(0)
        ext = _extents(frame)
        if ext:
            return int(ext.height)
    except Exception:
        pass
    return 0


def _cursor_pos():
    try:
        result = subprocess.run(
            ["hyprctl", "cursorpos"],
            capture_output=True,
            text=True,
            timeout=1,
            check=False,
        )
        line = result.stdout.strip().splitlines()[-1]
        x_str, y_str = line.split(",", 1)
        return {"x": int(x_str.strip()), "y": int(y_str.strip())}
    except Exception:
        return {"x": -1, "y": -1}


def main():
    signal.signal(signal.SIGINT, _stop)
    signal.signal(signal.SIGTERM, _stop)

    modules = {}
    bar_height = 0
    last_geometry = 0.0

    while _running:
        now = time.monotonic()

        # Accessibility is relatively expensive, so refresh it once a second.
        if now - last_geometry >= 1.0 or not modules:
            app = _find_waybar()
            modules = {}
            bar_height = 0
            if app:
                bar_height = _bar_height(app)
                _walk(app, modules)
            last_geometry = now

        print(
            json.dumps(
                {
                    "barHeight": bar_height,
                    "modules": modules,
                    "cursor": _cursor_pos(),
                },
                ensure_ascii=False,
                separators=(",", ":"),
            ),
            flush=True,
        )

        time.sleep(0.04)


if __name__ == "__main__":
    main()
