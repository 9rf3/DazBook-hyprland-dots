#!/usr/bin/env python3
"""Waybar status provider for the HyprControl Bluetooth and Wi-Fi modules.

Each module outputs a single Waybar JSON line with an icon in ``text`` and a
CSS class describing the current state.
"""

import argparse
import json
import subprocess
import sys

BLUETOOTH_ICONS = {
    "off": "\U000F00B2",       # bluetooth-off
    "on": "\U000F00AF",        # bluetooth
    "connected": "\U000F00B1", # bluetooth-connect
    "pairing": "\U000F00B4",   # bluetooth-transfer
    "error": "\U000F00B2",     # bluetooth-off, styled as an error
}

WIFI_ICON_OFF = "\U000F092D"       # wifi-strength-off
WIFI_ICON_ON = "\U000F092F"        # wifi-strength-outline
WIFI_ICON_SIGNAL = [
    "\U000F091F",                  # wifi-strength-1
    "\U000F0922",                  # wifi-strength-2
    "\U000F0925",                  # wifi-strength-3
    "\U000F0928",                  # wifi-strength-4
]
WIFI_ICON_ERROR = "\U000F05AA"     # wifi-off


def run(args):
    try:
        return subprocess.run(
            args,
            capture_output=True,
            text=True,
            timeout=3,
            check=False,
        )
    except (FileNotFoundError, subprocess.TimeoutExpired):
        return None


def bluetooth_state():
    show = run(["bluetoothctl", "show"])
    if show is None or show.returncode != 0:
        return "error", "Bluetooth unavailable"

    output = show.stdout
    if "Controller" not in output:
        return "error", "No Bluetooth adapter"

    powered = "Powered: yes" in output
    if not powered:
        return "off", "Bluetooth off"

    connected = run(["bluetoothctl", "devices", "Connected"])
    names = []
    if connected is not None and connected.returncode == 0:
        for line in connected.stdout.splitlines():
            parts = line.split(maxsplit=2)
            if len(parts) == 3 and parts[0] == "Device":
                names.append(parts[2])

    if names:
        suffix = f" (+{len(names) - 1})" if len(names) > 1 else ""
        return "connected", f"Connected to {names[0]}{suffix}"

    if "Discovering: yes" in output:
        return "pairing", "Pairing / scanning"

    return "on", "Bluetooth on"


def signal_icon(signal):
    if signal >= 75:
        return WIFI_ICON_SIGNAL[3]
    if signal >= 50:
        return WIFI_ICON_SIGNAL[2]
    if signal >= 25:
        return WIFI_ICON_SIGNAL[1]
    return WIFI_ICON_SIGNAL[0]


def wifi_state():
    general = run(["nmcli", "-t", "-f", "WIFI", "general"])
    if general is None or general.returncode != 0:
        return "error", WIFI_ICON_ERROR, "NetworkManager unavailable"

    lines = [line.strip() for line in general.stdout.splitlines() if line.strip()]
    if not lines or lines[0] != "enabled":
        return "off", WIFI_ICON_OFF, "Wi-Fi off"

    active = run(["nmcli", "-t", "-f", "NAME,TYPE,DEVICE", "connection", "show", "--active"])
    ssid = ""
    if active is not None and active.returncode == 0:
        for line in active.stdout.splitlines():
            parts = line.split(":", 2)
            if len(parts) == 3 and parts[1] == "802-11-wireless":
                ssid = parts[0]
                break

    if not ssid:
        return "on", WIFI_ICON_ON, "Wi-Fi on, not connected"

    signal = 0
    scan = run(["nmcli", "-t", "-f", "IN-USE,SIGNAL,SSID", "device", "wifi", "list", "--rescan", "no"])
    if scan is not None and scan.returncode == 0:
        for line in scan.stdout.splitlines():
            parts = line.split(":", 2)
            if parts and parts[0].strip() == "*":
                try:
                    signal = int(parts[1])
                except (ValueError, IndexError):
                    pass
                break

    return "connected", signal_icon(signal), f"Connected to {ssid}"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--module", default="bluetooth")
    args = parser.parse_args()

    if args.module == "bluetooth":
        state, tooltip = bluetooth_state()
        text = BLUETOOTH_ICONS[state]
    elif args.module == "wifi":
        state, text, tooltip = wifi_state()
    else:
        print(json.dumps({"text": "", "class": "error", "tooltip": "Unknown module"}))
        return

    print(
        json.dumps(
            {
                "text": text,
                "class": state,
                "tooltip": tooltip,
            },
            ensure_ascii=False,
        )
    )


if __name__ == "__main__":
    sys.exit(main())
