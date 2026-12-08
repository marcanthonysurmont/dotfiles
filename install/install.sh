#!/usr/bin/env bash
#
# Bootstrap a fresh machine (Ubuntu/Debian, incl. WSL2, or macOS) with these dotfiles.
# Safe to re-run: every step checks whether it has already been done.

set -eo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NVM_VERSION="v0.41.0"

info() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m!!  %s\033[0m\n' "$*"; }

is_linux=false; is_mac=false; is_wsl=false
case "$OSTYPE" in
    linux-gnu*) is_linux=true ;;
    darwin*)    is_mac=true ;;
    *) echo "Unsupported OS ($OSTYPE). On Windows, run this inside WSL." >&2; exit 1 ;;
esac
if $is_linux && grep -qi microsoft /proc/version 2>/dev/null; then is_wsl=true; fi

if $is_linux && ! command -v apt-get >/dev/null; then
    echo "This script only supports apt-based distros (Ubuntu/Debian)." >&2; exit 1
fi

# Ask for sudo once up front and keep it alive for the rest of the script
if $is_linux; then
    sudo -v
    while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &
fi

# --------------------------------------------------
# System packages
# --------------------------------------------------
info "Installing system packages..."
if $is_linux; then
    export DEBIAN_FRONTEND=noninteractive
    sudo -E apt-get update
    sudo -E apt-get upgrade -y
    sudo -E apt-get install -y \
        git curl ca-certificates gnupg unzip locales \
        zsh stow tree gh \
        php-cli php-curl php-mbstring php-xml php-zip composer

    # .zshrc sets LANG/LC_ALL to en_US.UTF-8; make sure that locale exists
    if ! locale -a 2>/dev/null | grep -qi '^en_US\.utf8$'; then
        sudo locale-gen en_US.UTF-8
    fi
else
    if ! command -v brew >/dev/null; then
        echo "Homebrew is required: https://brew.sh" >&2; exit 1
    fi
    brew update && brew upgrade
    brew install git curl php composer tree zsh stow gh
fi

# --------------------------------------------------
# Docker (needed by DDEV and the odoocker aliases)
# --------------------------------------------------
info "Checking Docker..."
if command -v docker >/dev/null; then
    echo "Docker is already available."
elif $is_linux; then
    if $is_wsl && [ ! -d /run/systemd/system ]; then
        warn "systemd is not enabled in this WSL distro, so Docker cannot run as a service."
        warn "Add '[boot]\nsystemd=true' to /etc/wsl.conf, run 'wsl --shutdown', or use Docker Desktop."
    fi
    echo "Installing Docker Engine..."
    sudo -E apt-get install -y docker.io docker-compose-v2 docker-buildx
    if [ -d /run/systemd/system ]; then
        sudo systemctl enable --now docker
    fi
    sudo usermod -aG docker "$USER"
else
    warn "Docker not found. Install Docker Desktop or OrbStack before using DDEV."
fi

# --------------------------------------------------
# DDEV
# --------------------------------------------------
info "Installing DDEV..."
if command -v ddev >/dev/null; then
    echo "DDEV is already installed."
elif $is_linux; then
    sudo install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://pkg.ddev.com/apt/gpg.key | gpg --dearmor | sudo tee /etc/apt/keyrings/ddev.gpg >/dev/null
    sudo chmod a+r /etc/apt/keyrings/ddev.gpg
    echo "deb [signed-by=/etc/apt/keyrings/ddev.gpg] https://pkg.ddev.com/apt/ * *" \
        | sudo tee /etc/apt/sources.list.d/ddev.list >/dev/null
    sudo -E apt-get update
    sudo -E apt-get install -y ddev
else
    brew install ddev/ddev/ddev
fi

# --------------------------------------------------
# Oh My Zsh
# --------------------------------------------------
info "Installing Oh My Zsh..."
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
else
    echo "Oh My Zsh is already installed."
fi

# --------------------------------------------------
# NVM + Node.js
# --------------------------------------------------
info "Installing NVM and Node.js LTS..."
export NVM_DIR="$HOME/.nvm"
if [ ! -s "$NVM_DIR/nvm.sh" ]; then
    # PROFILE=/dev/null: don't touch shell rc files, our .zshrc already loads nvm
    curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/install.sh" | PROFILE=/dev/null bash
else
    echo "NVM is already installed."
fi

# nvm isn't compatible with `set -e`, so relax it while we use nvm
set +e
. "$NVM_DIR/nvm.sh"
nvm install --lts && nvm alias default 'lts/*' && nvm use default
nvm_status=$?
set -e
[ "$nvm_status" -eq 0 ] || { echo "Node.js installation failed." >&2; exit 1; }

info "Installing global npm packages..."
npm install -g aicommits

# --------------------------------------------------
# Composer global packages
# --------------------------------------------------
info "Installing Laravel installer..."
composer global require laravel/installer

# --------------------------------------------------
# Dotfiles (stow)
# --------------------------------------------------
info "Linking dotfiles with stow..."
backup_dir="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# Move any real files that would block stow out of the way
backup_conflicts() {
    local pkg="$1" target="$2" file rel dest
    while IFS= read -r -d '' file; do
        rel="${file#"$DOTFILES_DIR/$pkg/"}"
        dest="$target/$rel"
        if [ -e "$dest" ] && [ ! -L "$dest" ]; then
            mkdir -p "$backup_dir/$pkg/$(dirname "$rel")"
            mv "$dest" "$backup_dir/$pkg/$rel"
            echo "Backed up existing $dest -> $backup_dir/$pkg/$rel"
        fi
    done < <(find "$DOTFILES_DIR/$pkg" -type f -print0)
}

link_pkg() {
    local pkg="$1" target="$2"
    mkdir -p "$target"
    backup_conflicts "$pkg" "$target"
    stow --dir="$DOTFILES_DIR" --target="$target" --no-folding --restow "$pkg"
}

link_pkg zsh  "$HOME"
link_pkg git  "$HOME"
link_pkg ddev "$HOME/.ddev"

# --------------------------------------------------
# Default shell
# --------------------------------------------------
info "Setting Zsh as default shell..."
zsh_path="$(command -v zsh)"
current_shell="$(getent passwd "$USER" 2>/dev/null | cut -d: -f7 || echo "$SHELL")"
if [ "$current_shell" != "$zsh_path" ]; then
    grep -qx "$zsh_path" /etc/shells || echo "$zsh_path" | sudo tee -a /etc/shells >/dev/null
    if $is_linux; then
        sudo chsh -s "$zsh_path" "$USER"
    else
        chsh -s "$zsh_path"
    fi
else
    echo "Zsh is already the default shell."
fi

# --------------------------------------------------
# Done
# --------------------------------------------------
info "Installation complete! 🎉"
echo "Next steps:"
if $is_wsl; then
    echo "  - Close this terminal, then run 'wsl --shutdown' in PowerShell and reopen,"
    echo "    so the new shell and the docker group take effect."
else
    echo "  - Log out and back in so the new shell and the docker group take effect."
fi
echo "  - Run 'gh auth login' (your .gitconfig uses gh for GitHub credentials)."
[ -d "$backup_dir" ] && echo "  - Replaced files were backed up to $backup_dir"
exit 0
