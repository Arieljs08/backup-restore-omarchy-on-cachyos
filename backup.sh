#!/bin/bash
set -e

DIR="$(cd "$(dirname "$0")" && pwd)"
echo "=== Backup de dotfiles en $DIR ==="

# 1. Paquetes
echo ">>> Exportando lista de paquetes..."
pacman -Qqen > "$DIR/pkglist_official.txt"
pacman -Qqem > "$DIR/pkglist_aur.txt"
echo "   Oficiales: $(wc -l < "$DIR/pkglist_official.txt") | AUR: $(wc -l < "$DIR/pkglist_aur.txt")"

# 2. Configs
echo ">>> Copiando configs..."
for cfg in hypr waybar walker mako gtk-3.0 omarchy; do
    mkdir -p "$DIR/config/$cfg"
    cp -r "$HOME/.config/$cfg/"* "$DIR/config/$cfg/" 2>/dev/null || true
done

# Configs individuales
for f in user-dirs.dirs starship.toml; do
    [ -f "$HOME/.config/$f" ] && cp "$HOME/.config/$f" "$DIR/config/"
done

# Terminal configs
for term in alacritty foot kitty ghostty; do
    if [ -d "$HOME/.config/$term" ]; then
        mkdir -p "$DIR/config/$term"
        cp -r "$HOME/.config/$term/"* "$DIR/config/$term/" 2>/dev/null || true
    fi
done

# Git, btop, fastfetch, lazygit
for f in git/config btop/btop.conf fastfetch/config.jsonc lazygit/config.yml; do
    src="$HOME/.config/$f"
    dest="$DIR/config/$(echo "$f" | tr '/' '-')"
    [ -f "$src" ] && cp "$src" "$dest"
done

# 3. Wallpapers
echo ">>> Copiando wallpapers..."
mkdir -p "$DIR/wallpapers"
if [ -d "$HOME/Wallpapers" ]; then
    cp "$HOME/Wallpapers/"* "$DIR/wallpapers/" 2>/dev/null || true
fi
# También del tema activo
if [ -d "$HOME/.config/omarchy/current/theme/backgrounds" ]; then
    cp "$HOME/.config/omarchy/current/theme/backgrounds/"* "$DIR/wallpapers/" 2>/dev/null || true
fi

echo ""
echo "=== Backup completado. Archivos en $DIR ==="
echo "Para restaurar en una instalación fresca:"
echo "  1. Instalar CachyOS + Omarchy"
echo "  2. git clone <tu-repo> ~/dotfiles"
echo "  3. cd ~/dotfiles && ./restore.sh"
