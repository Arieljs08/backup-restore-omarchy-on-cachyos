#!/bin/bash
set -e

DIR="$(cd "$(dirname "$0")" && pwd)"
echo "=== Restaurando dotfiles en $DIR ==="

# 1. Paquetes oficiales
echo ">>> Instalando paquetes oficiales..."
sudo pacman -S --needed --noconfirm - < "$DIR/pkglist_official.txt"

# 2. Paquetes AUR
if [ -s "$DIR/pkglist_aur.txt" ]; then
    if command -v paru &>/dev/null; then
        echo ">>> Instalando paquetes AUR con paru..."
        paru -S --needed --noconfirm - < "$DIR/pkglist_aur.txt"
    elif command -v yay &>/dev/null; then
        echo ">>> Instalando paquetes AUR con yay..."
        yay -S --needed --noconfirm - < "$DIR/pkglist_aur.txt"
    else
        echo "!!! No se encontró paru ni yay. Instala los AUR manualmente:"
        cat "$DIR/pkglist_aur.txt"
    fi
fi

# 3. Configs
echo ">>> Restaurando configs..."
mkdir -p ~/.config
cp -r "$DIR/config/hypr" ~/.config/
cp -r "$DIR/config/waybar" ~/.config/
cp -r "$DIR/config/walker" ~/.config/
cp -r "$DIR/config/mako" ~/.config/
cp -r "$DIR/config/gtk-3.0" ~/.config/
cp "$DIR/config/user-dirs.dirs" ~/.config/
cp "$DIR/config/starship.toml" ~/.config/ 2>/dev/null || true
cp "$DIR/config/git-config" ~/.config/git/config 2>/dev/null || true

# Terminal configs
for term in alacritty foot kitty ghostty; do
    [ -d "$DIR/config/$term" ] && cp -r "$DIR/config/$term" ~/.config/
done

# 4. Omarchy - restaurar tema
echo ">>> Restaurando tema de Omarchy..."
if [ -d "$DIR/config/omarchy" ]; then
    cp -r "$DIR/config/omarchy" ~/.config/
    if [ -f ~/.config/omarchy/current/theme.name ]; then
        THEME=$(cat ~/.config/omarchy/current/theme.name)
        echo "   Aplicando tema: $THEME"
        omarchy theme set "$THEME" 2>/dev/null || echo "   (omarchy theme set falló, el tema ya está en los archivos)"
    fi
fi

# 5. Wallpapers
if [ "$(ls -A "$DIR/wallpapers" 2>/dev/null)" ]; then
    echo ">>> Restaurando wallpapers..."
    mkdir -p ~/Wallpapers
    cp "$DIR/wallpapers"/* ~/Wallpapers/
fi

# 6. Bookmarks de Nautilus en español
echo ">>> Configurando bookmarks de Nautilus..."
mkdir -p ~/Descargas ~/Documentos ~/Imágenes ~/Música ~/Vídeos ~/Proyectos 2>/dev/null || true

echo ""
echo "=== Restauración completada. ==="
echo "Reinicia sesión o ejecuta: omarchy restart waybar && hyprctl reload"
