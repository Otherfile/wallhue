# Wallhue

**A Hyprland tool that makes your wallpapers feel a little more alive.**

Wallhue uses ffmpeg to render your image into a video with a looping hue shift, then hands that video to mpvpaper to display as your wallpaper. There are no shaders involved. The render takes a short while the first time, but once the video exists it never needs to be rendered again.

## Prerequisites

- [mpv](https://mpv.io/)
- [mpvpaper](https://github.com/GhostNaN/mpvpaper)
- [ffmpeg](https://www.ffmpeg.org/)

## Installation

1. Download `wallhue.sh`.
2. Make it executable and copy it into your `bin` folder:

```bash
chmod +x wallhue.sh
sudo cp wallhue.sh /usr/local/bin/wallhue
```

That's it. Setup is complete.

## Usage Generate Wallpaper/Set Wallpaper

```bash
wallhue set [PATH_TO_WALLPAPER] && wallhue speed [SPEED]
```
## Example

```bash
wallhue set ~/Pictures/wallpapers/wallpaper.png && wallhue speed 5
```
## Video Example

![Wallhue Demo](https://raw.githubusercontent.com/Otherfile/wallhue/main/demo.gif)
