#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

GRAY='\033[0;90m'
GREEN='\033[0;32m'
RED='\033[0;31m'
RESET='\033[0m'

info(){ printf '%b::%b %s\n' "$GRAY" "$RESET" "$1"; }
success(){ printf '%b::%b %s\n' "$GREEN" "$RESET" "$1"; }
error(){ printf '%b::%b %s\n' "$RED" "$RESET" "$1" >&2; }

ask(){
    local answer
    read -rp "$1 [Y/n]: " answer
    [[ -z "$answer" || "$answer" =~ ^[Yy]$ ]]
}

copy_item(){
    local source="$1" target="$2" relative backup_target

    if [[ ! -e "$source" && ! -L "$source" ]]; then
        info "Skipping missing file: $source"
        return 0
    fi

    if [[ -e "$target" || -L "$target" ]]; then
        relative="${target#/}"
        backup_target="$BACKUP/$relative"
        mkdir -p "$(dirname "$backup_target")"
        cp -a -- "$target" "$backup_target"
        info "Backup: $relative"
    fi

    mkdir -p "$(dirname "$target")"

    if [[ -d "$source" && -d "$target" && ! -L "$target" ]]; then
        cp -a -- "$source/." "$target/"
    else
        cp -a --remove-destination -- "$source" "$target"
    fi

    success "Installed: ${target#"$HOME"/}"
}

copy_config(){
    copy_item "$ROOT/.config/$1" "$HOME/.config/$1"
}

install_packages(){
    if (( $# > 0 )); then
        sudo pacman -S --needed "$@"
    fi
}

install_aur(){
    if (( $# > 0 )); then
        "$AUR_HELPER" -S --needed "$@"
    fi
}

# System checks
if [[ "$EUID" -eq 0 ]]; then
    error 'Do not run this installer as root.'
    exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
    error 'This installer requires Arch Linux.'
    exit 1
fi

AUR_HELPER=''

if command -v paru >/dev/null 2>&1; then
    AUR_HELPER=paru
elif command -v yay >/dev/null 2>&1; then
    AUR_HELPER=yay
fi

# Component selection
clear
echo 'Select components:'
echo

DESKTOP=0
TERMINAL=0
FONTS=0
WALLPAPERS=0
AUDIO=0
VSCODE=0
OBSIDIAN=0
ZEN=0
SOUNDCLOUD=0
CLEANUP=0

if ask 'Hyprland and Waybar'; then DESKTOP=1; fi
if ask 'Terminal and Fish'; then TERMINAL=1; fi
if ask 'Fonts and icons'; then FONTS=1; fi
if ask 'Wallpapers'; then WALLPAPERS=1; fi
if ask 'Audio and EasyEffects'; then AUDIO=1; fi
if ask 'Visual Studio Code'; then VSCODE=1; fi
if ask 'Obsidian'; then OBSIDIAN=1; fi
if ask 'Zen Browser'; then ZEN=1; fi
if ask 'SoundCloud RPC'; then SOUNDCLOUD=1; fi
if ask 'Weekly automatic cleanup'; then CLEANUP=1; fi

if (( DESKTOP )); then
    TERMINAL=1
    FONTS=1
    WALLPAPERS=1
    AUDIO=1
    info 'Desktop dependencies selected automatically.'
fi

echo

if ! ask 'Continue with installation'; then
    info 'Installation cancelled.'
    exit 0
fi

if (( DESKTOP || VSCODE || ZEN || SOUNDCLOUD )) && [[ -z "$AUR_HELPER" ]]; then
    error 'An AUR helper (yay or paru) is required.'
    exit 1
fi

BACKUP="$(mktemp -d "$HOME/.dotfiles-backup.XXXXXXXX")"

# Desktop
if (( DESKTOP )); then
    info 'Installing desktop environment...'

    install_packages \
        hyprland waybar wofi mako awww grim slurp wl-clipboard \
        hyprshot hyprshutdown bluez bluez-utils networkmanager \
        power-profiles-daemon python python-gobject gtk3 gtk4 \
        gtk-layer-shell gtk4-layer-shell curl brightnessctl nwg-look \
        xsettingsd adw-gtk-theme papirus-icon-theme polkit-kde-agent \
        xdg-desktop-portal-hyprland xdg-utils

    install_aur \
        l1p0-menus-git matuwall-bin topgrade \
        xdg-desktop-portal-termfilechooser-hunkyburrito-git

    for config in \
        hypr waybar wofi mako l1p0-menu gtk-3.0 gtk-4.0 \
        nwg-look xsettingsd xdg-desktop-portal \
        xdg-desktop-portal-termfilechooser
    do
        copy_config "$config"
    done

    copy_item "$ROOT/.local/bin/l1p0-arcs" \
        "$HOME/.local/bin/l1p0-arcs"
fi

# Terminal
if (( TERMINAL )); then
    info 'Installing terminal environment...'

    install_packages kitty fish fastfetch btop cava yazi

    for config in kitty fish fastfetch btop cava yazi; do
        copy_config "$config"
    done
fi

# Fonts and icons
if (( FONTS )); then
    info 'Installing fonts and icons...'

    mapfile -t fonts < <(
        grep -Ev '^[[:space:]]*(#|$)' "$ROOT/fonts.txt"
    )

    install_packages "${fonts[@]}"

    copy_item "$ROOT/.local/share/icons/Moga-Black" \
        "$HOME/.local/share/icons/Moga-Black"

    copy_item "$ROOT/.local/share/icons/L1p0Arcs" \
        "$HOME/.local/share/icons/L1p0Arcs"

    fc-cache -f
fi

# Wallpapers
if (( WALLPAPERS )); then
    info 'Installing wallpapers...'

    mkdir -p "$HOME/Images/wallpapers"

    for wallpaper in "$ROOT"/wallpapers/*; do
        [[ -f "$wallpaper" ]] || continue

        copy_item "$wallpaper" \
            "$HOME/Images/wallpapers/$(basename "$wallpaper")"
    done
fi

# Audio
if (( AUDIO )); then
    info 'Installing audio components...'

    install_packages \
        pipewire pipewire-alsa pipewire-pulse wireplumber \
        easyeffects pavucontrol lsp-plugins lsp-plugins-lv2
fi

# Visual Studio Code
if (( VSCODE )); then
    info 'Installing Visual Studio Code...'

    install_aur visual-studio-code-bin

    for item in settings.json keybindings.json snippets; do
        copy_item "$ROOT/.config/Code/User/$item" \
            "$HOME/.config/Code/User/$item"
    done

    if [[ -f "$ROOT/vscode-extensions.txt" ]]; then
        while IFS= read -r extension; do
            [[ -z "$extension" || "$extension" == \#* ]] && continue
            code --install-extension "$extension" \
                || error "Could not install: $extension"
        done < "$ROOT/vscode-extensions.txt"
    fi
fi

# Obsidian
if (( OBSIDIAN )); then
    info 'Installing Obsidian...'

    install_packages obsidian

    read -rp 'Enter the full path to your Obsidian vault: ' vault
    vault="${vault/#\~/$HOME}"

    if [[ -d "$vault" ]]; then
        for item in themes appearance.json snippets; do
            copy_item "$ROOT/obsidian/.obsidian/$item" \
                "$vault/.obsidian/$item"
        done
    else
        error 'Vault not found. Theme installation skipped.'
    fi
fi

# Zen Browser
if (( ZEN )); then
    info 'Installing Zen Browser...'

    install_aur zen-browser-bin

    info 'Open Zen once to create a browser profile, then close it.'

    read -rp 'Enter the full path to your Zen profile: ' profile
    profile="${profile/#\~/$HOME}"

    if [[ -d "$profile" ]]; then
        copy_item "$ROOT/zen/chrome" "$profile/chrome"
    else
        error 'Profile not found. Theme installation skipped.'
    fi
fi

# SoundCloud RPC
if (( SOUNDCLOUD )); then
    info 'Installing SoundCloud RPC...'

    install_aur soundcloud-rpc-bin

    for item in soundcloud-rpc soundcloud-toggle; do
        copy_item "$ROOT/.local/bin/$item" "$HOME/.local/bin/$item"
        chmod +x "$HOME/.local/bin/$item"
    done

    for item in themes plugins; do
        copy_item "$ROOT/.config/soundcloud-rpc/$item" \
            "$HOME/.config/soundcloud-rpc/$item"
    done
fi

# Weekly cleanup
if (( CLEANUP )); then
    info 'Installing weekly cleanup...'

    copy_item "$ROOT/.local/bin/weekly-cleanup.sh" \
        "$HOME/.local/bin/weekly-cleanup.sh"

    copy_item "$ROOT/.config/systemd/user/weekly-cleanup.service" \
        "$HOME/.config/systemd/user/weekly-cleanup.service"

    copy_item "$ROOT/.config/systemd/user/weekly-cleanup.timer" \
        "$HOME/.config/systemd/user/weekly-cleanup.timer"

    chmod +x "$HOME/.local/bin/weekly-cleanup.sh"

    systemctl --user daemon-reload
    systemctl --user enable --now weekly-cleanup.timer

    success 'Weekly cleanup timer enabled.'
fi

# Finish
echo
success 'Installation completed.'
info "Backups: $BACKUP"
info 'Review monitor settings before restarting Hyprland.'
info 'Log out and log back in to apply desktop changes.'
