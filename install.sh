#!/usr/bin/env bash
set -e

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()    { echo -e "${GREEN}[+]${NC} $1"; }
warn()    { echo -e "${YELLOW}[!]${NC} $1"; }
section() { echo -e "\n${GREEN}━━━ $1 ━━━${NC}"; }

# ─── Packages ────────────────────────────────────────────────────────────────

section "Installing packages (pacman)"

sudo pacman -S --needed --noconfirm \
    dex \
    xss-lock \
    networkmanager \
    network-manager-applet \
    bluez bluez-utils blueman \
    power-profiles-daemon \
    lazydocker \
    xorg-xrandr \
    picom \
    dunst \
    feh \
    polybar \
    rofi \
    pipewire pipewire-pulse wireplumber pavucontrol \
    brightnessctl \
    maim \
    xclip \
    playerctl \
    thunar \
    btop \
    i3lock \
    imagemagick \
    zsh \
    starship \
    zoxide \
    eza \
    bat \
    fzf \
    ghostty \
    chafa \
    neovim \
    tree-sitter-cli \
    ripgrep \
    fd \
    lazygit \
    yazi \
    wl-clipboard \
    zsh-syntax-highlighting \
    zsh-autosuggestions \
    fastfetch \
    ttf-jetbrains-mono-nerd \
    ttf-font-awesome

# ─── Hyprland (Wayland) ──────────────────────────────────────────────────────
# Alternativa Wayland al setup i3. Reutiliza rofi (XWayland) y dunst.

sudo pacman -S --needed --noconfirm \
    hyprland \
    hyprpaper \
    hyprlock \
    hypridle \
    hyprpolkitagent \
    waybar \
    xdg-desktop-portal-hyprland \
    qt5-wayland qt6-wayland \
    grim \
    slurp \
    wl-clipboard

# ─── Symlinks ────────────────────────────────────────────────────────────────

section "Linking configs"

link() {
    local src="$1"
    local dst="$2"
    mkdir -p "$(dirname "$dst")"
    if [ -e "$dst" ] && [ ! -L "$dst" ]; then
        warn "Backup: $dst -> $dst.bak"
        mv "$dst" "$dst.bak"
    fi
    ln -sfn "$src" "$dst"
    info "Linked: $dst"
}

link "$DOTFILES/config/dunst"        "$HOME/.config/dunst"
link "$DOTFILES/config/nvim"         "$HOME/.config/nvim"
link "$DOTFILES/config/ghostty"      "$HOME/.config/ghostty"
link "$DOTFILES/config/hypr"         "$HOME/.config/hypr"
link "$DOTFILES/config/waybar"       "$HOME/.config/waybar"
link "$DOTFILES/config/picom"        "$HOME/.config/picom"
link "$DOTFILES/config/polybar"      "$HOME/.config/polybar"
link "$DOTFILES/config/rofi"         "$HOME/.config/rofi"
link "$DOTFILES/config/starship.toml" "$HOME/.config/starship.toml"
link "$DOTFILES/config/brave-flags.conf" "$HOME/.config/brave-flags.conf"
link "$DOTFILES/config/pacman"       "$HOME/.config/pacman"
link "$DOTFILES/home/.zshrc"         "$HOME/.zshrc"
link "$DOTFILES/home/.zprofile"      "$HOME/.zprofile"

# ─── polybar scripts ─────────────────────────────────────────────────────────

chmod +x "$HOME/.config/polybar/launch.sh"
chmod +x "$HOME/.config/polybar/bluetooth.sh"
chmod +x "$HOME/.config/polybar/powerprofile.sh"
chmod +x "$HOME/.config/polybar/docker.sh"
chmod +x "$HOME/.config/rofi/powermenu.sh"
chmod +x "$HOME/.config/rofi/bluetooth.sh"
chmod +x "$HOME/.config/rofi/wifi.sh"
chmod +x "$HOME/.config/rofi/brightness.sh"

# ─── Wallpaper ───────────────────────────────────────────────────────────────

section "Installing wallpaper"

WALLPAPER="$HOME/Pictures/wallpapers/aurora-iceland.jpg"
if [ ! -f "$WALLPAPER" ]; then
    mkdir -p "$(dirname "$WALLPAPER")"
    cp "$DOTFILES/config/i3/wallpaper.png" "$WALLPAPER"
    info "Wallpaper -> $WALLPAPER"
else
    info "Wallpaper already present"
fi

# ─── Services ────────────────────────────────────────────────────────────────

# NetworkManager maneja wifi + DHCP. dhcpcd pelea con NM y tira la conexión;
# se apaga para que no corran juntos.
sudo systemctl disable --now dhcpcd 2>/dev/null || true
sudo systemctl enable --now NetworkManager || warn "Could not enable NetworkManager"

# power-profiles-daemon backs the polybar power-profile toggle.
# Do NOT run it alongside tlp / auto-cpufreq — they fight over the CPU governor.
sudo systemctl enable --now power-profiles-daemon || warn "Could not enable power-profiles-daemon"

# Ajustes del sistema: wifi sin iwd, zram, límites de logs, caché de pacman, logs de Docker
sudo bash "$DOTFILES/system/optimize.sh"

# Modo server: server.target + comando `modo` + entrada "Arch Linux (server)" en GRUB
sudo bash "$DOTFILES/system/server-mode.sh"

# ─── Shell ───────────────────────────────────────────────────────────────────

section "Setting zsh as default shell"

if [ "$SHELL" != "$(which zsh)" ]; then
    chsh -s "$(which zsh)"
    info "Default shell set to zsh (re-login to apply)"
else
    info "zsh already default"
fi

# ─── Done ────────────────────────────────────────────────────────────────────

echo ""
info "Done. Re-login or run: exec zsh"
