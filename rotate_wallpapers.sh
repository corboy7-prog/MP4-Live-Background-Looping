#!/bin/bash

# Dynamically track the local directory path where the script lives
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
WALLPAPER_DIR="$SCRIPT_DIR/Wallpapers"

if [ ! -d "$WALLPAPER_DIR" ]; then
    exit 1
fi

# Wipe out old frozen tracks or conflicting video instances cleanly
pkill -f "mpvpaper" 2>/dev/null
pkill mpv 2>/dev/null
sleep 1

# Fire up the native mpvpaper slideshow module to shift videos every 15 minutes (900 seconds)
mpvpaper -o "loop=inf hwdec=auto-copy speed=1.0 --panscan=1.0 --video-unscaled=no" \
         --slideshow 900 \
         '*' "$WALLPAPER_DIR/" &
