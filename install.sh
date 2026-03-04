#!/usr/bin/env bash

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log() {
  echo -e "${BLUE}[INFO]${NC} $1"
}

success() {
  echo -e "${GREEN}[OK]${NC} $1"
}

warn() {
  echo -e "${YELLOW}[WARN]${NC} $1"
}

error() {
  echo -e "${RED}[ERROR]${NC} $1"
}

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config"
BACKUP_SUFFIX="$(date +%Y%m%d_%H%M%S)"

confirm_yes() {
  local prompt="$1"
  read -r -p "$prompt [Y/n]: " answer
  case "$answer" in
    ""|Y|y|YES|yes)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

install_packages() {
  local official_packages=(
    hyprland
    waybar
    rofi-wayland
    eww-wayland
    kitty
    dunst
    swww
    polkit-kde-agent
    nemo
    nemo-fileroller
    hyprlock
    hypridle
    file-roller
    jq
    qt6ct
    wireplumber
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
    grim
    slurp
    wl-clipboard
    wf-recorder
    cliphist
    pamixer
    brightnessctl
    bluez-utils
    networkmanager
    fastfetch
    gvfs
  )

  local aur_packages=(
    inverse-icon-theme-git
    bibata-cursor-theme
    visual-studio-code-bin
    google-chrome
    spotify
    scrcpy
  )

  if command -v yay >/dev/null 2>&1; then
    log "Installing packages with yay..."
    yay -S --needed "${official_packages[@]}" "${aur_packages[@]}" || warn "Some packages failed to install with yay."
    return
  fi

  if command -v paru >/dev/null 2>&1; then
    log "Installing packages with paru..."
    paru -S --needed "${official_packages[@]}" "${aur_packages[@]}" || warn "Some packages failed to install with paru."
    return
  fi

  warn "yay/paru not found. Package installation skipped."
  warn "Install manually if needed."
}

backup_target() {
  local target_path="$1"
  if [ -e "$target_path" ] || [ -L "$target_path" ]; then
    mv "$target_path" "${target_path}.bak_${BACKUP_SUFFIX}"
    success "Backup created: ${target_path}.bak_${BACKUP_SUFFIX}"
  fi
}

link_config() {
  local name="$1"
  local src="$DOTFILES_DIR/$name"
  local dst="$CONFIG_DIR/$name"

  if [ ! -e "$src" ]; then
    warn "Source not found, skipped: $src"
    return
  fi

  if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$src" ]; then
    success "$name already linked."
    return
  fi

  backup_target "$dst"
  ln -s "$src" "$dst"
  success "Linked: $dst -> $src"
}

link_home_file() {
  local file_name="$1"
  local src="$DOTFILES_DIR/$file_name"
  local dst="$HOME/$file_name"

  if [ ! -f "$src" ]; then
    warn "File not found, skipped: $src"
    return
  fi

  if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$src" ]; then
    success "$file_name already linked."
    return
  fi

  backup_target "$dst"
  ln -s "$src" "$dst"
  success "Linked: $dst -> $src"
}

setup_fonts() {
  local src="$DOTFILES_DIR/fonts"
  local dst_dir="$HOME/.local/share"
  local dst="$dst_dir/fonts"

  if [ ! -d "$src" ]; then
    warn "Fonts directory not found, skipped."
    return
  fi

  mkdir -p "$dst_dir"

  if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$src" ]; then
    success "Fonts already linked."
  else
    backup_target "$dst"
    ln -s "$src" "$dst"
    success "Linked fonts: $dst -> $src"
  fi

  if command -v fc-cache >/dev/null 2>&1; then
    fc-cache -fv >/dev/null 2>&1 || warn "fc-cache failed."
    success "Font cache refreshed."
  else
    warn "fc-cache not found."
  fi
}

apply_theme_settings() {
  if ! command -v gsettings >/dev/null 2>&1; then
    warn "gsettings not found, theme settings skipped."
    return
  fi

  log "Applying GTK/icon/cursor settings..."
  if [ ! -d "$HOME/.themes/MonoThemeDark" ]; then
    log "MonoThemeDark not found, cloning Mono GTK theme..."
    if command -v git >/dev/null 2>&1; then
      rm -rf /tmp/Mono-gtk-theme
      git clone https://github.com/witalihirsch/Mono-gtk-theme.git /tmp/Mono-gtk-theme >/dev/null 2>&1 || warn "Failed to clone Mono GTK theme."
      mkdir -p "$HOME/.themes"
      cp -r /tmp/Mono-gtk-theme/Mono* "$HOME/.themes/" 2>/dev/null || true
      rm -rf /tmp/Mono-gtk-theme
    else
      warn "git not found, cannot auto-install Mono GTK theme."
    fi
  fi

  gsettings set org.gnome.desktop.interface gtk-theme 'MonoThemeDark' 2>/dev/null || true
  gsettings set org.gnome.desktop.interface icon-theme 'Reversal-black-dark' 2>/dev/null || true
  gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Ice' 2>/dev/null || true

  if command -v nemo >/dev/null 2>&1; then
    gsettings set org.nemo.desktop show-desktop-icons false 2>/dev/null || true
    gsettings set org.nemo.window-state sidebar-width 200 2>/dev/null || true
  fi

  if command -v systemctl >/dev/null 2>&1; then
    systemctl --user restart xdg-desktop-portal-gtk.service 2>/dev/null || true
  fi

  success "Theme settings applied (where supported)."
}

echo
log "Standart Dot Installer"
warn "Existing config/files will be backed up with suffix .bak_${BACKUP_SUFFIX}."

if ! confirm_yes "Continue installation?"; then
  error "Installation cancelled."
  exit 1
fi

if confirm_yes "Install required packages?"; then
  install_packages
fi

mkdir -p "$CONFIG_DIR"

link_config "eww"
link_config "hypr"
link_config "waybar"
link_config "rofi"
link_config "gtk-3.0"
link_config "gtk-4.0"
link_config "kitty"
link_config "dunst"
link_config "hypridle"

link_home_file ".bashrc"
setup_fonts

if confirm_yes "Apply GTK/icon/cursor settings with gsettings?"; then
  apply_theme_settings
fi

echo
success "Install complete. Restart Hyprland session to apply everything."
