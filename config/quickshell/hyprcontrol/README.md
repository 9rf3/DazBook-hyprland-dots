# HyprControl

A sharp-cornered Quickshell control panel for Hyprland, launched from Waybar.

## Files

```text
~/.config/quickshell/hyprcontrol/
├── shell.qml
├── settings.js
├── theme.js
├── BluetoothPanel.qml
├── AudioPanel.qml
└── BrightnessPanel.qml
```

## Dependencies

Install/check these on Arch:

```bash
sudo pacman -S quickshell bluez bluez-utils pipewire wireplumber brightnessctl
sudo systemctl enable --now bluetooth.service
```

Make sure PipeWire and WirePlumber are running in your user session.

## Install

Copy this folder to:

```bash
mkdir -p ~/.config/quickshell/hyprcontrol
```

Copy all included files into that directory.

Start the shell:

```bash
qs -c hyprcontrol
```

Keep it running in the background. Add this to your Hyprland config:

```ini
exec-once = qs -c hyprcontrol
```

If you already start this configuration another way, do not add a duplicate startup command.

## Waybar

Add these modules to your existing Waybar config. Keep your own icons if you already have them.

```jsonc
{
  "modules-right": [
    "custom/bluetooth",
    "custom/brightness",
    "custom/volume"
  ],

  "custom/bluetooth": {
    "format": "󰂯",
    "tooltip": "Bluetooth",
    "on-click": "qs ipc call hyprcontrol toggleBluetooth"
  },

  "custom/brightness": {
    "format": "󰃠",
    "tooltip": "Brightness",
    "on-click": "qs ipc call hyprcontrol toggleBrightness"
  },

  "custom/volume": {
    "format": "󰕾",
    "tooltip": "Audio mixer",
    "on-click": "qs ipc call hyprcontrol toggleAudio"
  }
}
```

You can change the icon strings to match your Nerd Font.

## Configuration

Edit `settings.js`:

```js
var settings = {
    trigger: {
        bluetooth: "click",
        audio: "click",
        brightness: "click"
    },
    panel: {
        width: 390,
        topMargin: 46,
        rightMargin: 10
    },
    brightness: {
        refreshInterval: 2500
    }
};
```

All corner radii are set to zero in `theme.js`.

## Test IPC

```bash
qs ipc show
qs ipc call hyprcontrol toggleBluetooth
qs ipc call hyprcontrol toggleAudio
qs ipc call hyprcontrol toggleBrightness
qs ipc call hyprcontrol close
```

## Notes / current scope

- Bluetooth uses Quickshell's BlueZ objects for adapter state and device connect, disconnect, pair and forget APIs. The Scan button invokes `bluetoothctl scan on/off`; discovered devices are reflected by BlueZ.
- Audio uses Quickshell's PipeWire integration for the default output, output selection, and active application streams. Some applications expose more than one stream.
- Brightness uses `brightnessctl`; the selected backlight device is whichever `brightnessctl` chooses by default.
- Bluetooth scanning and pairing depend on BlueZ and the device being discoverable / in pairing mode.
- The `trigger` values are configuration placeholders for future hover support. Waybar custom modules do not provide a generic hover command; this first version uses click actions.
- This is a starter implementation. Quickshell APIs can vary by installed version; if your package is older than 0.3.x, check the installed API before using the imports.
