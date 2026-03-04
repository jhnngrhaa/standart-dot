# Monochrome Dots

Minimal monochrome dotfiles for an Arch Linux + Hyprland desktop.

This setup focuses on a clean black/white look with a vertical Waybar, custom Eww control center, and practical default keybinds.

## Stack

| Component | Package | Notes |
|---|---|---|
| WM | [Hyprland](https://github.com/hyprwm/Hyprland) | Main Wayland compositor |
| Bar | [Waybar](https://github.com/Alexays/Waybar) | Vertical bar layout |
| Widgets | [Eww](https://github.com/elkowar/eww) | Control center panel |
| Notifications | Dunst | Lightweight notifier |
| Lockscreen | Hyprlock | Lock UI |
| Idle | Hypridle | Idle/DPMS management |
| Terminal | Kitty | Default terminal |
| Launcher | Rofi | App launcher |
| File Manager | Nemo | Default file manager |

## Highlights

- Monochrome UI style across Hyprland, Waybar, Eww, GTK, and Rofi.
- Vertical Waybar modules for launcher, workspaces, battery, tray, clock, hardware usage, control center, and power menu.
- Eww control center with quick tabs for Wi-Fi, Bluetooth, clipboard, capture, and system controls.
- Ready-to-use scripts in `waybar/scripts/` and `eww/scripts/`.

## Install

```bash
git clone https://github.com/jihan431/hyprland-dark.git
cd hyprland-dark
chmod +x install.sh
./install.sh
```

Optional helper:

```bash
chmod +x setup.sh
./setup.sh
```

## Keybinds (Default)

| Shortcut | Action |
|---|---|
| `SUPER + RETURN` | Open terminal |
| `SUPER + Q` | Close active window |
| `SUPER + E` | Open file manager |
| `SUPER + SPACE` | Open launcher (Rofi) |
| `SUPER + W` | Toggle floating |
| `SUPER + F` | Toggle fullscreen |
| `SUPER + L` | Open power menu |
| `SUPER + R` | Run Waybar helper script |
| `SUPER + 1..4` | Switch workspace |
| `SUPER + SHIFT + 1..4` | Move window to workspace |
| `Print` | Full screenshot to clipboard |
| `SHIFT + Print` | Region screenshot to clipboard |
| `SUPER + ALT + Print` | Start/stop region recording |

Full bindings are in `hypr/bind.conf`.

## Repository Layout

```text
dotfiles/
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
