#!/bin/bash

# Override these with environment variables if you keep wallpapers elsewhere.
WALLPAPER_DIR="${WALLPAPER_DIR:-$HOME/Pictures/Wallpapers}"
ROFI_THEME="${ROFI_THEME:-$HOME/.config/rofi/config.rasi}"

# Collect wallpapers
mapfile -d '' WALLPAPERS < <(
  find "$WALLPAPER_DIR" -type f \
    \( -iname "*.jpg" -o -iname "*.jpeg" \
    -o -iname "*.png" -o -iname "*.webp" \) \
    -print0 | sort -z
)

# Check wallpaper collection
if [ ${#WALLPAPERS[@]} -eq 0 ]; then
  notify-send "Wallpaper" "No wallpapers found!"
  exit 1
fi

# Build Rofi thumbnail gallery
SELECTED=$(
  for file in "${WALLPAPERS[@]}"; do
    printf '%s\0icon\x1f%s\n' "$(basename "$file")" "$file"
  done | rofi -dmenu \
    -i \
    -p "Wallpapers" \
    -show-icons \
    -format i \
    -theme "$ROFI_THEME" \
    -theme-str '
        window {
            width: 60%;
        }
        listview {
            columns: 3;
            lines: 1;
            fixed-height: false;
            spacing: 12px;
        }
        element {
            orientation: vertical;
            padding: 8px;
        }
        element-icon {
            size: 130px;
        }
        element-text {
            horizontal-align: 0.5;
        }
    '
)

# Apply selected wallpaper
if [[ "$SELECTED" =~ ^[0-9]+$ ]]; then
  awww img "${WALLPAPERS[$SELECTED]}" \
    --transition-type grow \
    --transition-duration 1
fi
