# Standart Dot

Arch Linux dotfiles for a clean Hyprland workflow.

This repo contains my daily desktop setup with Hyprland, Waybar, Eww, Kitty, and Rofi. The style is no longer strict monochrome; it is a practical standard setup with custom theming and scripts.

## Main Components

| Component | Tool |
|---|---|
| Window Manager | [Hyprland](https://github.com/hyprwm/Hyprland) |
| Status Bar | [Waybar](https://github.com/Alexays/Waybar) |
| Widgets | [Eww](https://github.com/elkowar/eww) |
| Terminal | Kitty |
| Launcher | Rofi |
| Notifications | Dunst |
| Lockscreen | Hyprlock |
| Idle Manager | Hypridle |

## Features

- Vertical Waybar layout with launcher, workspaces, tray, battery, and hardware info.
- Eww control center for quick toggles and utility actions.
- Hyprland keybinds tuned for daily use.
- Ready-to-use helper scripts in `waybar/scripts/` and `eww/scripts/`.

## Installation

Clone this repository:

```bash
git clone https://github.com/jhnngrhaa/standart-dot.git
cd standart-dot
```

Run full installer (packages + symlink + theme setup):

```bash
chmod +x install.sh
./install.sh
```

Run symlink-only setup (no package install):

```bash
chmod +x setup.sh
./setup.sh
```

## Default Keybinds

| Shortcut | Action |
|---|---|
| `SUPER + RETURN` | Open terminal |
| `SUPER + Q` | Close active window |
| `SUPER + E` | Open file manager |
| `SUPER + SPACE` | Open app launcher |
| `SUPER + W` | Toggle floating |
| `SUPER + F` | Toggle fullscreen |
| `SUPER + L` | Open power menu |
| `SUPER + 1..4` | Switch workspace |
| `SUPER + SHIFT + 1..4` | Move window to workspace |
| `Print` | Full screenshot to clipboard |
| `SHIFT + Print` | Region screenshot to clipboard |
| `SUPER + ALT + Print` | Start/stop region recording |

Full keybind list: `hypr/bind.conf`.

## Repository Layout

```text
standart-dot/
├── dunst/
├── eww/
├── fonts/
├── gtk-3.0/
├── gtk-4.0/
├── hypr/
├── hypridle/
├── kitty/
├── rofi/
├── waybar/
├── install.sh
└── setup.sh
```
