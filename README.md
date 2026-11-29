# MP4-Live-Background-Looping
This is a live background for my dual monitor set up. You may have to tweak it for your monitor size but this one is configured for ultra wide main monitor and a normal 16:9 side monitor. The read me just includes a command to start the download or you can copy and paste the entire install file into the terminal. This was made for Pop_Os! Cosmic

This is vibe coded

Put your mp4s in the Wallpapers folder

To install type this into the terminal:
chmod +x install.sh && ./install.sh

# Pop!_OS COSMIC Video Wallpaper Rotator (`mpvpaper`)

A lightweight, automated video wallpaper engine built specifically for **Pop!_OS with the COSMIC Desktop Environment**. It compiles `mpvpaper` from source against COSMIC's `wlr-layer-shell` Wayland implementation, deploys a self-contained script and media folder, and registers a COSMIC-native autostart entry.

*(Tip: You can keep this file as `~/Documents/scripts/README.md` or paste its contents into an AI assistant as full system context if you ever need help debugging or modifying your setup.)*

---

## Why This Setup Is Built for COSMIC

* **True Background Layer (`wlr-layer-shell`):** COSMIC's compositor (`cosmic-comp`) implements the `wlr-layer-shell` protocol, allowing `mpvpaper` to anchor directly behind desktop icons, application windows, and COSMIC's translucent panels/docks rather than opening as a floating window.
* **COSMIC Session Autostart:** Generates `~/.config/autostart/rotate-wallpapers.desktop` with `X-COSMIC-Autostart-enabled=true` so `cosmic-session` launches the wallpaper engine automatically at login.
* **Multi-Monitor Ready:** Targets `'*'` by default to apply video wallpapers across all active displays managed by `cosmic-randr`.

---

## Architecture & Directory Layout

```text
~/
├── .config/
│   └── autostart/
│       └── rotate-wallpapers.desktop   # COSMIC login autostart entry
└── Documents/
    └── scripts/
        ├── rotate_wallpapers.sh        # Background rotation & process cleanup script
        └── Wallpapers/                 # Place .mp4 / .webm / .mkv / .mov files here
```

### How the Scripts Work
1. **`install.sh` (Installer)**
   * Updates `apt` and installs build/media dependencies (`meson`, `ninja-build`, `libmpv-dev`, `libwayland-dev`, `wayland-protocols`, `git`, `build-essential`, `mpv`, `python3-gi`, `socat`).
   * Clones, compiles, and installs `mpvpaper` natively into `/usr/local/bin/mpvpaper`.
   * Creates `~/Documents/scripts/` and `~/Documents/scripts/Wallpapers/`, copies `rotate_wallpapers.sh`, and marks it executable (`chmod +x`).
   * Writes `~/.config/autostart/rotate-wallpapers.desktop` using the current user's `$HOME` path and launches the engine immediately.
2. **`rotate_wallpapers.sh` (Runtime Engine)**
   * Resolves its own directory dynamically (`SCRIPT_DIR`) so it always locates `./Wallpapers` regardless of working directory.
   * Exits cleanly (`exit 1`) if `~/Documents/scripts/Wallpapers/` does not exist.
   * Terminates existing `mpvpaper` and `mpv` instances (`pkill`) with a 1-second settle delay to prevent stacked video layers or memory leaks.
   * Starts `mpvpaper` in the background across all outputs (`'*'`) with GPU hardware decoding (`hwdec=auto-copy`), infinite single-file looping (`loop=inf`), and a **15-minute** slideshow rotation (`--slideshow 900`).

---

## Installation & Setup Guide

### Prerequisites
* Pop!_OS running a **COSMIC Wayland** session (`echo $XDG_SESSION_TYPE` should return `wayland`).
* `sudo` privileges to install APT packages and install the compiled binary to `/usr/local/bin/`.

### Setup Steps
1. Place `install.sh`, `rotate_wallpapers.sh`, and an optional `Wallpapers/` folder containing your videos in the same directory.
2. Before running `install.sh` on a new system, verify two lines in `install.sh`:
   * **Line 17 (`git clone`):** Ensure the full repository URL is present:
     ```bash
     git clone https://github.com/GhostNaN/mpvpaper.git
     ```
   * **Line 42 (`.desktop` header):** Ensure `[Desktop Entry]` has a space:
     ```ini
     [Desktop Entry]
     ```
3. Make the installer executable and run it:
   ```bash
   chmod +x install.sh
   ./install.sh
   ```
4. If you did not include a pre-populated `Wallpapers/` folder during installation, add your video files to:
   ```bash
   ~/Documents/scripts/Wallpapers/
   ```
5. Start or reload the wallpaper engine manually (or log out and back in):
   ```bash
   ~/Documents/scripts/rotate_wallpapers.sh
   ```

---

## Usage & Customization Guides

### 1. Adding or Removing Wallpapers
* **Supported formats:** `.mp4`, `.webm`, `.mkv`, `.mov` (any format supported by `mpv`).
* Drop or delete files inside `~/Documents/scripts/Wallpapers/`.
* Reload the playlist immediately without logging out:
  ```bash
  ~/Documents/scripts/rotate_wallpapers.sh
  ```

### 2. Managing Autostart in COSMIC Settings
Because `~/.config/autostart/rotate-wallpapers.desktop` includes `X-COSMIC-Autostart-enabled=true`, you can manage it from the desktop UI:
* Open **COSMIC Settings** → **Desktop** → **Startup Applications** (or **Applications** → **Startup Applications**) to toggle **Video Wallpaper Rotator** on or off.

### 3. Changing the Rotation Interval
Edit `~/Documents/scripts/rotate_wallpapers.sh` and modify the `--slideshow` value (measured in seconds):
```bash
mpvpaper -o "loop=inf hwdec=auto-copy speed=1.0 --panscan=1.0 --video-unscaled=no" \
    --slideshow 900 \
    '*' "$WALLPAPER_DIR/" &
```
* `300` = 5 minutes
* `900` = 15 minutes (default)
* `1800` = 30 minutes
* `3600` = 1 hour

### 4. Tuning Video Scaling, Speed, Audio & GPU Decoding (`-o`)
Everything inside `-o "..."` is passed directly to `mpv`:

| Flag | Behavior |
| :--- | :--- |
| `loop=inf` | Loops the current video seamlessly until the `--slideshow` timer switches to the next file. |
| `hwdec=auto-copy` | Offloads video decoding to your GPU (AMD VA-API, Intel QSV, or NVIDIA NVDEC) to keep CPU usage minimal. |
| `--panscan=1.0` | Scales and crops video to fill the entire display with no black bars. Set to `0.0` to fit without cropping. |
| `--video-unscaled=no` | Allows scaling videos up or down to match your monitor's resolution. |
| `speed=1.0` | Controls playback speed (`0.5` = half speed, `1.0` = normal speed). |
| `no-audio` | *(Optional)* Add inside `-o "..."` to mute audio tracks embedded in wallpaper videos. |

### 5. Targeting a Specific Monitor on COSMIC
By default, `'*'` renders on all connected monitors. To run video wallpapers on only one display:
1. List your active COSMIC display names:
   ```bash
   cosmic-randr list
   ```
2. Replace `'*'` in `~/Documents/scripts/rotate_wallpapers.sh` with the target output name (for example, `'DP-1'` or `'HDMI-A-1'`).

### 6. Stopping or Uninstalling
* **Stop temporarily (until next login or manual start):**
  ```bash
  pkill -x mpvpaper
  ```
* **Uninstall completely:**
  ```bash
  pkill -x mpvpaper
  rm -f ~/.config/autostart/rotate-wallpapers.desktop
  rm -rf ~/Documents/scripts
  sudo rm -f /usr/local/bin/mpvpaper
  ```

---

## Troubleshooting Guide

### Common Issues & Fixes

| Symptom | Likely Cause | Solution |
| :--- | :--- | :--- |
| **Installer fails at Step 2 (`git clone`)** | `install.sh` points to `[https://github.com](https://github.com)` without the repository path. | Update line 17 in `install.sh` to `git clone [https://github.com/GhostNaN/mpvpaper.git](https://github.com/GhostNaN/mpvpaper.git)`. |
| **Wallpapers do not start on login** | Missing space in `[Desktop Entry]` header or script lacks executable permissions. | Confirm `~/.config/autostart/rotate-wallpapers.desktop` begins with `[Desktop Entry]`, contains `X-COSMIC-Autostart-enabled=true`, and run `chmod +x ~/Documents/scripts/rotate_wallpapers.sh`. |
| **Script exits immediately with no video** | `~/Documents/scripts/Wallpapers/` is missing or contains no valid video files. | Run `mkdir -p ~/Documents/scripts/Wallpapers` and verify at least one `.mp4`/`.webm`/`.mkv` file is inside. |
| **Static COSMIC wallpaper covers the video** | Compositor layer-order glitch after monitor sleep/wake or display hotplug. | Re-run `~/Documents/scripts/rotate_wallpapers.sh` to re-anchor `mpvpaper` to the background layer. |
| **High CPU usage during playback** | `hwdec=auto-copy` fell back to software CPU decoding. | Check GPU drivers via `vainfo` (AMD/Intel) or `nvidia-smi` (NVIDIA), and test `mpv --hwdec=auto <video.mp4>` in a terminal. |
| **Stuttering or dropped frames on NVIDIA laptops** | System is in Integrated/Compute graphics mode instead of Hybrid/NVIDIA. | Switch to **NVIDIA** or **Hybrid** graphics mode in
