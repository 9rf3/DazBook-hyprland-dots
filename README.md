<div align="center">

# DazBook — Hyprland Dotfiles

**A hand-tuned, daily-driver Hyprland desktop built on Arch/CachyOS.**

![Arch Linux](https://img.shields.io/badge/Arch%20Linux-CachyOS-1793D1?logo=archlinux&logoColor=white)
![Hyprland](https://img.shields.io/badge/WM-Hyprland-11111B)
![Shell](https://img.shields.io/badge/Shell-Fish-4A9A5E)
![Editor](https://img.shields.io/badge/Editor-Neovim-57A143?logo=neovim&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-4C1?logo=github)

<img src="assets/01-desktop.png" alt="DazBook Hyprland desktop" width="100%">

</div>

---

## What this is

This is the collection of configuration files behind my personal **Arch/CachyOS + Hyprland** workstation, nicknamed **DazBook**. It is the result of a lot of small, deliberate decisions: a minimal top bar, sharp corners, a restrained red accent, spring-based window animations, and shell/QML/Python glue that makes the desktop feel like one product instead of a pile of separate tools.

Everything here is **manual by design**. There is no dotfile manager, no symlink farm, and no bootstrap script — just readable configs you can copy into place and edit.

> [!NOTE]
> These are my personal configs, tuned for a 1920x1080 laptop. Treat them as a reference implementation: copy what you like, change the hardware-specific bits, and make it yours.

---

## Gallery

### Desktop

A clean workspace with the transparent Waybar on top, dwindle layout, and soft window shadows.

![Clean desktop with Waybar](assets/01-desktop.png)

### Application launcher

Rofi with the Tokyo Night palette, icons, and a centered 500px window.

![Rofi application launcher](assets/02-launcher.png)

### Terminal & system info

Kitty running Fish, with Fastfetch greeting on every new shell.

![Kitty terminal with Fastfetch](assets/03-terminal.png)

### Wallpaper pack

A curated set of seven wallpapers is included under [`wallpapers/`](wallpapers/). The lock screen uses `snowcapped-mountains.jpg`.

![Curated wallpaper pack](assets/wallpaper-pack.jpg)

---

## Highlights

- **Hyprland in Lua** — window rules, gestures, workspace keybinds, per-device input, and hand-tuned bezier/spring animations live in a single readable [`hyprland.lua`](config/hypr/hyprland.lua).
- **Waybar status bar** — workspaces, MPRIS, tray, WirePlumber volume, backlight, battery, clock, plus custom Bluetooth and Wi-Fi modules backed by a small [Python provider](config/waybar/quick_settings.py).
- **HyprControl** — a custom [Quickshell](https://quickshell.outfoxxed.me/) panel with audio, Bluetooth, brightness, and Wi-Fi surfaces that open from the bar.
- **Rofi wallpaper picker** — `Super + W` opens a thumbnail gallery and applies the selection with `awww` using a grow transition.
- **Hyprlock** — blurred wallpaper, large clock, profile photo, and a commented-in music widget powered by `playerctl`.
- **Developer setup** — Kitty with a red "Alucard" palette, Fish with a two-line prompt and useful aliases, LazyVim via `lazy.nvim`, Zed, btop, and Fastfetch.
- **Consistent visual language** — zero corner radius, 1px borders, subtle blur, and one accent color reused across Hyprland, Waybar, Rofi, Quickshell, Kitty, and Fish.

---

## Stack

| Component | Role | Config |
| --- | --- | --- |
| Hyprland | Wayland compositor (Lua config) | [`config/hypr/hyprland.lua`](config/hypr/hyprland.lua) |
| Hyprlock | Lock screen | [`config/hypr/hyprlock.conf`](config/hypr/hyprlock.conf) |
| Waybar | Top status bar | [`config/waybar/`](config/waybar/) |
| Quickshell | Control center panels | [`config/quickshell/hyprcontrol/`](config/quickshell/hyprcontrol/) |
| Rofi | App launcher & wallpaper picker | [`config/rofi/`](config/rofi/) |
| awww | Animated wallpaper daemon | used by `wallpaper.sh` |
| Kitty | Terminal emulator | [`config/kitty/`](config/kitty/) |
| Fish | Interactive shell | [`config/fish/config.fish`](config/fish/config.fish) |
| Fastfetch | System info on shell start | [`config/fastfetch/`](config/fastfetch/) |
| Neovim | LazyVim-based editor | [`config/nvim/`](config/nvim/) |
| btop | System monitor | [`config/btop/btop.conf`](config/btop/btop.conf) |
| Dolphin | File manager | [`config/dolphin/dolphinrc`](config/dolphin/dolphinrc) |
| Zen Browser | Daily browser | default keybind `Super + B` |

---

## Keybindings

### Window & workspace management

| Shortcut | Action |
| --- | --- |
| `Super + T` | Open Kitty |
| `Super + Q` | Close focused window |
| `Super + M` | Exit Hyprland |
| `Super + E` | Open Dolphin file manager |
| `Super + B` | Open Zen Browser |
| `Super + R` | Open hyprlauncher |
| `Super + Space` | Open Rofi app launcher |
| `Super + V` | Toggle floating window |
| `Super + F` | Toggle fullscreen |
| `Super + P` | Toggle pseudo-tiled |
| `Super + J` | Toggle split (dwindle) |
| `Super + W` | Wallpaper picker |
| `Super + arrows` | Move focus |
| `Super + 0–9` | Switch workspace |
| `Super + Shift + 0–9` | Move window to workspace |
| `Super + Shift + S` | Move window to scratchpad (`special:magic`) |
| `Super + mouse wheel` | Cycle workspaces |
| `Super + Z` / `Super + X` | Drag / resize window with mouse |
| Three-finger horizontal swipe | Switch workspace |

### Media & hardware

| Key | Action |
| --- | --- |
| `XF86AudioRaiseVolume` / `LowerVolume` | `wpctl` volume ±5% |
| `XF86AudioMute` / `MicMute` | Mute output / microphone |
| `XF86AudioNext` / `Prev` / `Play` | `playerctl` track control |
| `XF86MonBrightnessUp` / `Down` | `brightnessctl` ±5% |

---

## Color palette

| Role | Color |
| --- | --- |
| Accent | `#BC0202` |
| Bright accent | `#FF0000` |
| Background | `#141221` |
| Surface | `#1B1D2E` |
| Text | `#E0DEF4` |
| Muted | `#5B4950` |
| Tokyo cyan | `#94E2D5` |
| Tokyo blue | `#89B4FA` |

The accent is intentionally reused in window borders, active workspace underline, Rofi borders, Quickshell panels, and the Fish prompt.

---

## Repository layout

```text
dots/
├── assets/                     # screenshots used in this README
├── wallpapers/                 # curated wallpapers + upstream LICENSE
├── config/
│   ├── hypr/
│   │   ├── hyprland.lua        # compositor config & keybinds
│   │   ├── hyprlock.conf       # lock screen
│   │   └── scripts/
│   │       ├── wallpaper.sh    # Rofi thumbnail wallpaper picker
│   │       └── hyprlock-music.sh
│   ├── waybar/
│   │   ├── config.jsonc
│   │   ├── style.css
│   │   └── quick_settings.py   # Bluetooth & Wi-Fi JSON provider
│   ├── rofi/                   # launcher theme + Tokyo palette
│   ├── quickshell/hyprcontrol/ # QML control panels
│   ├── kitty/                  # config, active theme, extra themes
│   ├── fastfetch/              # config + logo image
│   ├── btop/
│   ├── fish/
│   ├── nvim/                   # LazyVim layout
│   ├── zed/
│   ├── micro/
│   ├── dolphin/                # file manager UI tweaks
│   └── shell/                  # .bashrc, .bash_profile, .zshrc
├── .gitignore
├── LICENSE
└── README.md
```

---

## Bring it to your machine

These commands copy the configs into place — no scripts, no hidden state.

```bash
# 1. Install the pieces you want (Arch / CachyOS)
sudo pacman -S hyprland hyprlock waybar rofi kitty fish fastfetch btop \
               python3 playerctl brightnessctl wireplumber pipewire \
               bluez bluez-utils networkmanager imagemagick curl dolphin

# Quickshell and awww are commonly taken from the AUR
yay -S quickshell awww

# 2. Copy configs
mkdir -p ~/.config
cp -r config/hypr ~/.config/
cp -r config/waybar ~/.config/
cp -r config/rofi ~/.config/
cp -r config/quickshell ~/.config/
cp -r config/kitty ~/.config/
cp -r config/fastfetch ~/.config/
cp -r config/btop ~/.config/
cp -r config/fish ~/.config/
cp -r config/nvim ~/.config/
cp -r config/zed ~/.config/
cp -r config/micro ~/.config/
cp config/dolphin/dolphinrc ~/.config/
cp config/shell/.bashrc config/shell/.bash_profile config/shell/.zshrc ~/

# 3. Wallpapers (the picker looks here by default)
mkdir -p ~/Pictures/Wallpapers
cp -r wallpapers/* ~/Pictures/Wallpapers/

# 4. Fonts used by the config
#    JetBrainsMono Nerd Font, plus SF Pro Display for the lock screen clock

# 5. Services & session
systemctl --user enable --now bluetooth.service
# Hyprland starts these on launch from hyprland.lua:
#   waybar, awww-daemon, qs -c hyprcontrol
```

### Before your first login

A few values are deliberately hardware/person specific:

- `hyprland.lua` sets a `1920x1080@60` monitor and assumes `intel_backlight` in Waybar. Adjust both for your machine.
- `hyprlock.conf` points at `~/Pictures/user.jpg` for the profile photo — replace it with your own image or remove that `image` block.
- The Fastfetch config brands the machine as *DazBook* and the user as *Dzi*; change the `format` fields to suit you.
- `Super + R` uses `hyprlauncher`; install it or point the bind at your preferred launcher.
- The lock-screen music widget is commented out. Uncomment it if you want album art and playback controls on the lock screen.

---

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| Waybar Wi-Fi/Bluetooth icons show as error | Ensure `nmcli` and `bluetoothctl` work, then `systemctl --user enable --now bluetooth.service`. |
| Quickshell panels do not open | Check `qs -c hyprcontrol` is running and that your Quickshell version supports the QML imports used. |
| Wallpaper picker shows nothing | Copy wallpapers into `~/Pictures/Wallpapers`, or set `WALLPAPER_DIR` before running the script. |
| Nerd Font icons render as boxes | Install a Nerd Font and restart Hyprland/Waybar. |
| Lock screen has no avatar | Add your photo at `~/Pictures/user.jpg` or edit the `image` block in `hyprlock.conf`. |

---

## Credits & license

Built and tuned by **Dzi** for the *DazBook* daily driver. Thanks to the Hyprland, Waybar, Quickshell, Rofi, Kitty, Fish, LazyVim, and Fastfetch communities for the tools and documentation.

- Dotfiles and scripts: [MIT](LICENSE).
- Bundled wallpapers: see [`wallpapers/LICENSE`](wallpapers/LICENSE) (GPL-2.0 from the upstream wallpaper collection).
- Third-party config themes (Kitty, Rofi, LazyVim) remain under their respective upstream terms.

<p align="center">If this helped you build your own setup, a star is appreciated.</p>
