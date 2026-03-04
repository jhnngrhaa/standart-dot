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
  fi
}

echo
log "Standart Dot Setup (Symlink Only)"
warn "No package installation will be performed."
warn "Existing config/files will be backed up with suffix .bak_${BACKUP_SUFFIX}."

read -r -p "Continue setup? [Y/n]: " answer
case "$answer" in
  ""|Y|y|YES|yes) ;;
  *)
    error "Setup cancelled."
    exit 1
    ;;
esac

mkdir -p "$CONFIG_DIR"

link_config "hypr"
link_config "waybar"
link_config "rofi"
link_config "eww"
link_config "gtk-3.0"
link_config "gtk-4.0"
link_config "kitty"
link_config "dunst"
link_config "hypridle"

link_home_file ".bashrc"
setup_fonts

echo
success "Setup complete. Restart your session if needed."
