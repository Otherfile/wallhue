# Wallhue

**A Hyprland tool that makes your wallpapers feel a little more alive.**

Wallhue uses mpv to render your image into a video with a looping hue shift, then hands that video to mpvpaper to display as your wallpaper. There are no shaders involved. The render takes a short while the first time, but once the video exists it never needs to be rendered again.

## Prerequisites

- [mpv](https://mpv.io/)
- [mpvpaper](https://github.com/GhostNaN/mpvpaper)

## Installation

1. Download `wallhue.sh`.
2. Make it executable and copy it into your `bin` folder:

```bash
chmod +x wallhue.sh
sudo cp wallhue.sh /usr/local/bin/wallhue
```

That's it. Setup is complete.

## Usage

```bash
wallhue [PATH_TO_WALLPAPER] [SPEED]
```

Example:

```bash
wallhue ~/Pictures/wallpaper.png 5
```
