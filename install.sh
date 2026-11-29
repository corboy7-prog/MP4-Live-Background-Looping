#!/bin/bash
set -e

echo "=================================================="
echo " Starting Seamless Local Wallpaper Engine Installation"
echo "=================================================="

# Step 1: Install core compilation and media prerequisites
echo "[1/4] Configuring system media dependencies..."
sudo apt update && sudo apt install -y \
    meson ninja-build libmpv-dev libwayland-dev \
    wayland-protocols git build-essential mpv \
    python3-gi socat

# Step 2: Compile the Wayland layer-shell engine natively from source
echo "[2/4] Compiling background display compositor hooks..."
if [ -d "mpvpaper" ]; then rm -rf mpvpaper; fi

git clone https://github.com
cd mpvpaper
meson setup build --prefix=/usr/local
ninja -C build
sudo ninja -C build install
cd .. && rm -rf mpvpaper

# Step 3: Establish local configuration paths under the current user profile
echo "[3/4] Structuring local script environments..."
TARGET_DIR="$HOME/Documents/scripts"
mkdir -p "$TARGET_DIR"
mkdir -p "$HOME/.config/autostart"

# Copy the background engine script and your Wallpapers folder together cleanly
cp rotate_wallpapers.sh "$TARGET_DIR/"
chmod +x "$TARGET_DIR/rotate_wallpapers.sh"

if [ -d "Wallpapers" ]; then
    cp -r Wallpapers "$TARGET_DIR/"
else
    mkdir -p "$TARGET_DIR/Wallpapers"
fi

# Step 4: Dynamically generate the Startup Entry file using the user's real home path
echo "[4/4] Registering auto-boot launcher payload..."
cat << EOF > "$HOME/.config/autostart/rotate-wallpapers.desktop"
[DesktopEntry]
Type=Application
Name=Video Wallpaper Rotator
Exec=$TARGET_DIR/rotate_wallpapers.sh
Terminal=false
NoDisplay=true
X-COSMIC-Autostart-enabled=true
EOF

echo "=================================================="
echo " Installation Complete! Initializing Live Engine..."
echo "=================================================="

# Immediately execute the background slideshow process right now
"$TARGET_DIR/rotate_wallpapers.sh"

echo "Success! Your videos are looping across all displays."
echo "You can manage or back up your files at: ~/Documents/scripts/"
echo "=================================================="
